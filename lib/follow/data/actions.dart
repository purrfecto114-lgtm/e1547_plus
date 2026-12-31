import 'package:collection/collection.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/tag/tag.dart';

extension Updating on Follow {
  String get name => title ?? tagToName(tags);

  bool get isSingle => !(tags.contains(' ') || tags.contains(':'));

  Follow withTitle(String title) {
    Follow updated = this;
    if (this.title != title) {
      updated = updated.copyWith(title: title);
    }
    return updated;
  }

  Follow withAlias(String alias) {
    Follow updated = this;
    if (this.alias != alias) {
      updated = updated.copyWith(alias: alias);
    }
    return updated;
  }

  Follow withPool(Pool pool) {
    Follow updated = this;
    updated = updated.withTitle(tagToName(pool.name));
    if (!pool.active) {
      updated = updated.copyWith(type: FollowType.bookmark);
    }
    return updated;
  }

  Follow withTimestamp() {
    Follow updated = this;
    if (updated.updated == null ||
        DateTime.now().difference(updated.updated!) >
            const Duration(minutes: 10)) {
      updated = updated.copyWith(updated: DateTime.now());
    }
    return updated;
  }

  Follow withSeen() {
    Follow updated = this;
    if ((updated.unseen ?? 0) > 0) {
      updated = updated.copyWith(unseen: 0);
    }
    return updated;
  }

  Follow withLatest(Post? post, {String? thumbnail, bool foreground = false}) {
    Follow updated = this;
    if (foreground && updated.unseen != 0) {
      updated = updated.copyWith(unseen: 0);
    }
    if (post != null) {
      final resolved =
          thumbnail ?? post.sample ?? post.preview ?? updated.thumbnail;
      if (updated.latest == null || updated.latest! < post.id) {
        updated = updated.copyWith(latest: post.id, thumbnail: resolved);
      } else {
        if (updated.thumbnail != resolved) {
          updated = updated.copyWith(thumbnail: resolved);
        }
      }
    }

    return updated.withTimestamp();
  }

  Follow withUnseen(List<Post> posts) {
    Follow updated = this;
    if (posts.isNotEmpty) {
      posts.sort((a, b) => b.id.compareTo(a.id));
      Post? newest = posts.first;
      final thumbnail = posts
          .map((e) => e.sample ?? e.preview)
          .nonNulls
          .firstOrNull;
      if (updated.latest != null) {
        // takeWhile assumes a descending batch; the sync's assign() builds
        // these lists in api order, so a batch that is not newest-first
        // would stop at its first old post and drop the newer ones after
        // it. Counting by comparison instead of by prefix keeps the
        // tally correct for any order.
        int length = posts.where((e) => e.id > updated.latest!).length;
        if (length > 0) {
          // A fresh follow can carry latest without unseen (the server
          // writes them independently); the bare ! used to kill the
          // whole sync round on that shape.
          updated = updated.copyWith(unseen: (updated.unseen ?? 0) + length);
        }
      } else {
        updated = updated.copyWith(unseen: 0);
      }
      updated = updated.withLatest(newest, thumbnail: thumbnail);
    }

    return updated.withTimestamp();
  }
}

/// Synchronous category bucket for subscription management (issue #5).
///
/// The local follows table does not store e621's tag category metadata
/// (artist vs general), so single tags are grouped separately from pool
/// series and multi-token/metatag queries without requiring a DB migration.
enum FollowCategory { all, pool, single, query }

final RegExp _poolFollowPattern = RegExp(r'^pool:\d+$');

extension FollowCategorization on Follow {
  /// Whether this follow tracks a specific pool/comic series (`pool:<id>`).
  bool get isPool => _poolFollowPattern.hasMatch(tags.trim());

  /// Classifies this follow into its tab bucket for quick browsing.
  FollowCategory get followCategory {
    if (isPool) return FollowCategory.pool;
    return isSingle ? FollowCategory.single : FollowCategory.query;
  }
}
