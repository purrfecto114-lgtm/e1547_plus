import 'dart:io';

import 'package:async/async.dart';
import 'package:collection/collection.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/data/client.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

class FollowSync {
  FollowSync({
    required this.repository,
    required this.identity,
    required this.traits,
    required this.postsClient,
    this.poolsClient,
    this.tagsClient,
    this.force,
  });

  late final Logger logger = Logger('FollowSync', {
    'identity': identity.id,
    'user': identity.usernameOrAnon,
    'host': identity.host,
  });

  final int refreshAmount = 5;
  final Duration refreshRate = const Duration(hours: 1);

  final FollowRepository repository;
  final Identity identity;
  final ValueNotifier<Traits> traits;
  final PostClient postsClient;
  final PoolClient? poolsClient;
  final TagClient? tagsClient;
  final bool? force;

  CancelableOperation<void>? _operation;

  bool get running => _operation != null;

  bool get completed => _operation?.isCompleted ?? false;

  bool get cancelled => _operation?.isCanceled ?? false;

  void cancel() {
    final int? total = _total;
    logger.info('Sync cancelled', {
      'total': total,
      'done': (total ?? 0) - (_remaining.valueOrNull ?? 0),
    });
    _operation?.cancel();
  }

  Object? get error => _error;
  Object? _error;

  Stream<double> get progress => _remaining.stream
      // The controller's own listener below logs the error and records
      // it; a progress listener takes numbers only, and the StreamBuilder
      // reading this stream has no onError to receive one.
      .handleError((Object _) {})
      .map((e) {
        // An empty first batch sets the total to zero — 0/0 answered
        // NaN — and a later, larger batch pushed the remaining count
        // past it, answering a value outside 0..1. Both readings are
        // clamped to the range the progress listeners render.
        final total = _total;
        if (total == null || total <= 0) return 0.0;
        return (e / total).clamp(0.0, 1.0);
      });

  // Typed as the concrete subject: cancel() and the done handler read
  // the last remaining count back from it.
  late final BehaviorSubject<int> _remaining = BehaviorSubject()
    ..stream.listen(
      (value) => logger.debug('Synced {done} of {total} follows', {
        'done': (_total ?? 0) - value,
        'total': _total,
      }),
      onError: (exception, stacktrace) {
        _error = exception;
        // an Error means we are wrong, an Exception means the world is
        if (exception is Error) {
          logger.error(
            'Sync failed for {user} on {host}',
            null,
            exception,
            stacktrace,
          );
        } else {
          logger.warn(
            'Sync failed for {user} on {host}',
            null,
            exception,
            stacktrace,
          );
        }
      },
      onDone: () {
        if (_error != null) {
          // The failure itself is logged above with its stack trace.
          logger.warn('Sync finished with errors', {
            'total': _total,
            'done': (_total ?? 0) - (_remaining.valueOrNull ?? 0),
          });
        } else {
          logger.info('Synced {total} follows for {user} on {host}', {
            'total': _total,
          });
        }
      },
    );

  int? _total;

  List<String> _previousTags = [];

  void _checkNoDuplicates(List<String> tags) {
    // A full page that no follow can claim leaves every follow in the
    // batch without a new progress marker, so the next pass collects
    // the same tags again — and would repeat the same request forever.
    // This check ran as an assert before, which release builds strip,
    // so in the wild the loop just spun. Thrown as a dedicated signal,
    // the sync run ends instead; the next regular sync retries the
    // batch.
    if (const DeepCollectionEquality().equals(_previousTags, tags)) {
      throw _SyncStalled();
    }
    _previousTags = tags;
  }

  Future<void> run() async {
    _operation ??= CancelableOperation.fromFuture(_run());
    await _operation!.valueOrCancellation();
  }

  Future<void> _run() async {
    logger.info('Sync started for {user} on {host}');
    try {
      if (force ?? false) {
        logger.debug('Force refreshing all follows');
        await repository.transaction(() async {
          List<Follow> follows = await repository.all(
            types: [FollowType.notify, FollowType.update],
            identity: identity.id,
          );
          for (final follow in follows) {
            await repository.replace(follow.copyWith(updated: null));
          }
        });
      }

      while (!cancelled) {
        List<Follow> follows = [];

        follows.addAll(
          await repository.outdated(
            minAge: refreshRate,
            types: [FollowType.notify, FollowType.update],
            identity: identity.id,
          ),
        );

        follows.addAll(
          await repository.fresh(
            types: [FollowType.bookmark],
            identity: identity.id,
          ),
        );

        _total ??= follows.length;
        _remaining.add(_total! - follows.length);

        List<Follow> singles = follows.where((e) => e.isSingle).toList();
        if (singles.isNotEmpty) {
          final updates = await _refreshSingles(singles);
          if (cancelled) break;
          await repository.transaction(() async {
            for (final (:stale, :fresh) in updates) {
              await repository.replaceSynced(stale, fresh);
            }
          });
          continue;
        }

        List<Follow> multiples = follows.whereNot(singles.contains).toList();
        if (multiples.isNotEmpty) {
          Follow update = await _refreshMultiples(multiples);
          if (cancelled) break;
          await repository.replaceSynced(multiples.first, update);
          continue;
        }

        break;
      }
    } on _SyncStalled {
      // Not a failure: the batch left had nothing to claim, so no
      // follow moved and the next regular sync picks it up again.
      logger.warn(
        'Sync stalled on a pass that updated no follow for {user} on {host}',
      );
    } on Object catch (error, stacktrace) {
      _error = error;
      _remaining.addError(error, stacktrace);
    } finally {
      _remaining.close();
    }
  }

  /// The refreshed rows of [singles], each beside the row the sync read
  /// before its request flew: the write merges the two (see
  /// `replaceSynced`) so edits made meanwhile survive.
  Future<List<({Follow stale, Follow fresh})>> _refreshSingles(
    List<Follow> singles,
  ) async {
    List<Follow> follows = singles.take(40).toList();
    // The alias step below swaps a follow for a copy with the alias set,
    // so the row as read is looked up by id when the pair is built.
    final staleById = {for (final follow in follows) follow.id: follow};
    List<String> tags = follows.map((e) => e.tags).toList();
    _checkNoDuplicates(tags);

    int limit = follows.length * refreshAmount;
    List<Post> allPosts = await rateLimit(
      postsClient.byTags(tags: tags, page: 1, limit: limit),
    );

    Map<Follow, List<Post>> assign(List<Follow> follows, List<Post> posts) {
      Map<Follow, List<Post>> result = {};
      for (final follow in follows) {
        result.putIfAbsent(follow, () => []);
        for (final post in posts) {
          if (post.hasTag(follow.alias ?? follow.tags)) {
            result.update(follow, (value) => value..add(post));
          }
        }
      }
      return result;
    }

    Map<Follow, List<Post>> updates = assign(follows, allPosts);

    bool hasLeftovers() {
      List<Post> picked = updates.values.flattened.toList();
      List<Post> leftovers = allPosts.whereNot(picked.contains).toList();
      if (leftovers.isNotEmpty) {
        logger.info('Sync found {count} leftover posts', {
          'count': leftovers.length,
          'posts': leftovers.map((e) => e.id).toList(),
        });
      }
      return leftovers.isNotEmpty;
    }

    if (hasLeftovers() && tagsClient != null) {
      // The alias lookups fly through a small pool — three at a time —
      // before the assignment walk below consumes them: the resolves
      // no longer stack one round-trip at a time, and the walk keeps
      // its own order and its early exit.
      final List<Follow> needsAlias = [
        for (final update in Map.from(updates).entries)
          if (update.value.isEmpty) update.key,
      ];
      final aliasAnswers = await mapBounded<Follow, String?>(
        needsAlias,
        3,
        (follow) => rateLimit(
          tagsClient!.aliases(query: {'search[antecedent_name]': follow.tags}),
        ),
      );
      if (cancelled) return [];
      final aliases = {
        for (final (i, follow) in needsAlias.indexed) follow: aliasAnswers[i],
      };
      for (final update in Map.from(updates).entries) {
        Follow follow = update.key;
        List<Post> posts = update.value;
        if (posts.isNotEmpty) continue;
        String? alias = aliases[follow];
        if (alias != follow.alias) {
          Follow updated = follow.copyWith(alias: alias);
          updates[updated] = updates.remove(follow)!;
          await repository.replaceSynced(follow, updated);
          updates = assign(updates.keys.toList(), allPosts);
          if (!hasLeftovers()) break;
        }
      }
    }

    final result = <({Follow stale, Follow fresh})>[];
    for (final update in updates.entries) {
      Follow follow = update.key;
      List<Post> posts = update.value;
      bool limitReached = posts.length >= 5;
      bool latestReached = posts.any((e) => e.id == follow.latest);
      bool depleted = allPosts.length < limit;
      if ([limitReached, latestReached, depleted].any((e) => e)) {
        posts.removeWhere((e) => e.isDeniedBy(traits.value.denylist));
        result.add((
          stale: staleById[follow.id]!,
          fresh: follow.withUnseen(posts),
        ));
      }
    }
    return result;
  }

  Future<Follow> _refreshMultiples(List<Follow> multiples) async {
    Follow follow = multiples.first;
    _checkNoDuplicates([follow.tags]);

    List<Post> posts = await rateLimit(
      postsClient.page(query: {'tags': follow.tags}, limit: refreshAmount),
    );
    posts.removeWhere((e) => e.isDeniedBy(traits.value.denylist));
    follow = follow.withUnseen(posts);
    if (poolsClient != null) {
      RegExpMatch? match = poolRegex().firstMatch(follow.tags);
      if (follow.title == null && match != null) {
        try {
          follow = follow.withPool(
            await poolsClient!.get(id: int.parse(match.namedGroup('id')!)),
          );
        } on ClientException catch (e) {
          if (e.response?.statusCode == HttpStatus.notFound) {
            follow = follow.copyWith(type: FollowType.bookmark);
            logger.info('No pool for {tags}, set to bookmarked', {
              'tags': follow.tags,
            });
          } else {
            rethrow;
          }
        }
      }
    }
    return follow;
  }
}

/// Signals that a sync pass would have refreshed the same batch of
/// follows it just refreshed: nothing in it made progress, so the run
/// ends rather than repeat the same requests forever.
class _SyncStalled implements Exception {}
