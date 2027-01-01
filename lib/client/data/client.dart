import 'package:dio/dio.dart';
import 'package:e1547/account/account.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/flag/flag.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/history/history.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/reply/reply.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:e1547/topic/topic.dart';
import 'package:e1547/traits/traits.dart';
import 'package:e1547/user/user.dart';
import 'package:e1547/wiki/wiki.dart';
import 'package:flutter/foundation.dart';

export 'package:dio/dio.dart' show CancelToken;

final Logger _logger = Logger('Recommendations');

class Client with Disposable {
  Client({
    required this.identity,
    required this.traits,
    required this.storage,
    bool ownsTraitsNotifier = false,
    ({String host, int port})? proxy,
  }) : _ownsTraitsNotifier = ownsTraitsNotifier,
       dio = createDefaultDio(
         identity,
         queryCache: storage.queryCache,
         proxy: proxy,
       );

  final Dio dio;
  final AppStorage storage;
  final Identity identity;
  final ValueNotifier<Traits> traits;

  /// Cancels the requests [dio] still has in flight when this client
  /// goes away.
  ///
  /// Disposal used to close the dio — and with it the platform's
  /// request engine — while requests like the follow sync were still
  /// running, which the engine answers with an IllegalStateException
  /// on Android and leaves the requests torn down mid-flight. The
  /// token cancellations let every in-flight request unwind through
  /// its own cancellation path first, so the engine closes clean.
  InFlightInterceptor get inFlight =>
      dio.interceptors.whereType<InFlightInterceptor>().first;

  /// Whether [dispose] owns [traits].
  ///
  /// Factory-made clients hold the streamed traits notifier created for
  /// them; disposing it cancels its database subscription. Clients built
  /// directly (mostly tests) leave the notifier to their caller.
  final bool _ownsTraitsNotifier;

  late final AccountClient accounts = AccountClient(
    dio: dio,
    identity: identity,
    traits: traits,
    postsService: posts,
  );
  late final UserClient users = UserClient(dio: dio);

  late final PostClient posts = PostClient(
    dio: dio,
    pools: pools,
    tags: tags,
    traits: traits,
    identity: identity,
    recommendationSeeds: _collectRecommendationSeeds,
    recommendationViewedIds: _collectViewedPostIds,
    recommendationMode: () => RecommendationMode.fromName(
      storage.preferences.getString('recommendationMode'),
    ),
    recommendationFilterSeen: () =>
        storage.preferences.getBool('recommendationFilterSeen') ?? true,
    // The switches live in the settings' preference store, which this
    // client already owns; reading the keys directly keeps the engine
    // answerable without threading a Settings through the clients.
    // Recommendations are always enabled by default on Home (no setting toggle).
    recommendationsEnabled: () => true,
    denylistEnabled: () =>
        storage.preferences.getBool('denylistEnabled') ?? true,
  );

  Future<Set<int>> _collectViewedPostIds() async {
    final Set<int> viewed = {};
    try {
      // Best-effort: one recent page of post-view history. Older entries
      // beyond the cap may reappear in recommendations.
      // The link parameter takes plain text (the server layer wraps it in
      // an escaped regex), so only categories and types may be used here;
      // the post id is recovered by the plain regex below.
      final List<History> recent = await histories.page(
        limit: 500,
        query: const HistoryParams(
          categories: {HistoryCategory.items},
          types: {HistoryType.posts},
        ).toQuery(),
      );
      final RegExp pattern = RegExp(r'/posts/(\d+)');
      for (final History entry in recent) {
        final RegExpMatch? postMatch = pattern.firstMatch(entry.link);
        if (postMatch != null) {
          viewed.add(int.parse(postMatch.group(1)!));
        }
      }
    } on Object catch (e, s) {
      // Ignore history read errors when filtering optional seen posts.
      _logger.warn(
        'Recommendation seeds unavailable',
        {'source': 'history'},
        e,
        s,
      );
    }
    return viewed;
  }

  Future<List<RecommendationSeed>> _collectRecommendationSeeds() async {
    final List<RecommendationSeed> seeds = [];

    try {
      // A heavy account follows thousands of artists: the profile they
      // feed is a ranking hint, not a census, so the read caps itself
      // and keeps the co-occurrence bookkeeping bounded with it.
      final List<Follow> followed = await follows.all(limit: 500);
      for (final Follow item in followed) {
        final List<String> tokens = TagMap(
          item.tags,
        ).keys.where((t) => !t.contains(':') && !t.startsWith('-')).toList();
        if (tokens.isEmpty) continue;
        // Follow entries track artists: filing them under 'artist' feeds
        // the engine's author weights instead of the generic tag pool.
        seeds.add(
          RecommendationSeed(
            source: RecommendationSignalSource.followed,
            tagsByCategory: {'artist': tokens},
            interactedAt: item.updated,
          ),
        );
      }
    } on Object catch (e, s) {
      // Ignore database read errors when collecting optional local seeds.
      _logger.warn(
        'Recommendation seeds unavailable',
        {'source': 'follows'},
        e,
        s,
      );
    }

    try {
      final List<History> recent = await histories.page(
        limit: 120,
        // The link parameter takes plain text (escaped into a literal
        // regex by the server layer), so it must not carry regex syntax.
        query: const HistoryParams(
          categories: {HistoryCategory.items},
          types: {HistoryType.posts},
        ).toQuery(),
      );
      for (final History entry in recent) {
        final RegExpMatch? postMatch = RegExp(
          r'/posts/(\d+)',
        ).firstMatch(entry.link);
        final int? postId = postMatch == null
            ? null
            : int.parse(postMatch.group(1)!);
        if (postId == null) continue;
        final Post? cached = posts.postCache.get(postId);
        if (cached == null) continue;
        final RecommendationSignalSource source;
        if ((cached.vote ?? 0) > 0) {
          source = RecommendationSignalSource.liked;
        } else if (cached.isFavorited) {
          source = RecommendationSignalSource.favorited;
        } else {
          source = RecommendationSignalSource.history;
        }
        seeds.add(
          RecommendationSeed(
            source: source,
            postId: cached.id,
            tagsByCategory: cached.tags,
            interactedAt: entry.visitedAt,
          ),
        );
      }
    } on Object catch (e, s) {
      // Ignore history read errors when collecting optional local seeds.
      _logger.warn(
        'Recommendation seeds unavailable',
        {'source': 'history'},
        e,
        s,
      );
    }

    return seeds;
  }

  late final TagClient tags = TagClient(dio: dio);
  late final WikiClient wikis = WikiClient(dio: dio);

  late final CommentClient comments = CommentClient(dio: dio);

  late final PoolClient pools = PoolClient(dio: dio);
  // TODO: add Sets

  late final TopicClient topics = TopicClient(dio: dio);
  late final ReplyClient replies = ReplyClient(dio: dio);

  late final FlagClient flags = FlagClient(dio: dio);
  late final TicketClient tickets = TicketClient(dio: dio);

  late final FollowClient follows = FollowClient(
    database: storage.sqlite,
    identity: identity,
    dio: dio,
  );

  late final FollowServer followServer = FollowServer(
    database: storage.sqlite,
    identity: identity,
    traits: traits,
    postsClient: posts,
    poolsClient: pools,
    tagsClient: tags,
    onSynced: () => dio.queryCache?.invalidateKey(follows.queryKey),
  );

  late final HistoryServer historyServer = HistoryServer(
    database: storage.sqlite,
    identity: identity,
    traits: traits,
  );

  late final HistoryClient histories = HistoryClient(
    server: historyServer,
    dio: dio,
  );

  @override
  void dispose() {
    // In-flight requests unwinding through their cancellation paths
    // must reach the engine before it goes; sub-clients' disposals
    // (the follow server cancels its sync) can trigger that unwind, so
    // they run before the dio itself closes.
    for (final client in [
      accounts,
      users,
      posts,
      tags,
      wikis,
      comments,
      pools,
      topics,
      replies,
      flags,
      tickets,
      follows,
      followServer,
      historyServer,
      histories,
    ]) {
      Disposable.tryDispose(client);
    }
    dio.shutdown();
    // The streamed notifier's subscription only ends with its dispose;
    // owning it means every identity switch frees the previous one.
    if (_ownsTraitsNotifier) traits.dispose();
    super.dispose();
  }
}

extension ClientExtension on Client {
  String get host => identity.host;
  bool get hasLogin => identity.username != null;
  String withHost(String path) => identity.withHost(path);
}
