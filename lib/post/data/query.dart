import 'dart:math';

import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';

final Logger _logger = Logger('PostQuery');

/// The highest page number e621 serves, past which it rejects requests.
const int maxSitePage = 750;

/// The `order` values that keep results in descending id order.
///
/// Only these orders honor `b<id>` cursor pagination on the server; any other
/// order makes it silently ignore the cursor and restart from the newest
/// posts, which would duplicate and skip entries. Searches with those orders
/// must therefore paginate by page number, capped at [maxSitePage].
const Set<String?> cursorOrders = {null, 'new', 'id', 'id_desc'};

/// Whether posts for [query] are served in descending id order, making cursor
/// pagination usable for it.
bool servesNewestFirst(QueryMap? query) =>
    cursorOrders.contains(TagMap(query?['tags'])['order']);

/// Bridges per client, so the optimistic-mutation serialization inside
/// [QueryBridge] spans every caller of the same client instead of only the
/// mutations that happened to share one bridge instance — batch tasks and
/// single-item widgets alike.
final Expando<QueryBridge<Post, int>> _postCacheBridges =
    Expando<QueryBridge<Post, int>>();

final Expando<QueryLoader<int, Post>> _postLoaders = Expando();

extension PostQuerying on PostClient {
  static const queryDomain = 'posts';

  List<Object> get queryKey => dio.identityQueryKey(queryDomain);

  CachedQuery get queryCache => dio.queryCache!;

  QueryBridge<Post, int> get postCache =>
      _postCacheBridges[this] ??= queryCache.bridge(queryKey);

  QueryBridge<PartialPost, int> get partialPostCache =>
      queryCache.bridge([...queryKey, 'partial']);

  QueryLoader<int, Post> get postLoader => _postLoaders[this] ??= postCache
      .loader((ids) => byIds(ids: ids, hidden: true), limit: maxPageLimit);

  Query<Post> useGet({required int id, bool? vendored}) => Query(
    cache: queryCache,
    key: [...queryKey, id],
    queryFn: () => postLoader.require(id),
    config: postCache.getConfig(vendored: vendored),
  );

  Query<List<PartialPost>> useArtistRecommendations({required int id}) => Query(
    cache: queryCache,
    key: [...queryKey, 'recommendations', 'artist', id],
    queryFn: () async {
      final List<PartialPost> posts = await artistRecommendations(id: id);
      partialPostCache.savePage(posts);
      return posts;
    },
  );

  InfiniteQuery<List<int>, Object> usePageOfIds({required List<int> ids}) =>
      InfiniteQuery<List<int>, Object>(
        cache: queryCache,
        key: [...queryKey, 'page_of_ids', ids.join(',')],
        getNextArg: (state) => state == null || state.args.isEmpty ? 1 : null,
        queryFn: (_) => byIds(ids: ids, hidden: true).then(postCache.savePage),
      );

  InfiniteQuery<List<int>, Object> usePage({required QueryMap? query}) {
    final normalized = _normalize(query);
    final tags = TagMap(normalized?['tags']);
    final order = tags['order'];
    final username = identity.username;

    if (tags.length == 2 && order == 'pool') {
      final poolId = int.tryParse(tags['pool'] ?? '');
      if (poolId != null) return useByPool(id: poolId);
    }
    if (tags['id'] case final id? when tags.length == 1 && id.contains(',')) {
      final List<int?> ids = id.split(',').map(int.tryParse).toList();
      if (!ids.contains(null)) return usePageOfIds(ids: ids.nonNulls.toList());
    }
    if (tags.length == 2 && order == 'id') {
      final parentId = int.tryParse(tags['parent'] ?? '');
      if (parentId != null) return useByParent(id: parentId);
    }
    if (tags.length == 2 &&
        order == 'fav' &&
        username != null &&
        tags['fav'] == username) {
      return useFavorites();
    }
    if (order == PostOrder.recommended.value) {
      return useRecommended(query: normalized);
    }

    return _usePage(query: normalized);
  }

  QueryMap? _normalize(QueryMap? query) {
    final tags = TagMap(query?['tags']);
    if (tags.length != 1) return query;
    if (tags['order'] != null) return query;

    if (int.tryParse(tags['pool'] ?? '') != null) {
      tags['order'] = 'pool';
      return {...?query, 'tags': tags.toString()};
    }
    final username = identity.username;
    if (username != null && tags['fav'] == username) {
      tags['order'] = 'fav';
      return {...?query, 'tags': tags.toString()};
    }
    return query;
  }

  InfiniteQuery<List<int>, Object> _usePage({required QueryMap? query}) {
    final cursor = servesNewestFirst(query);
    return InfiniteQuery<List<int>, Object>(
      cache: queryCache,
      key: [...queryKey, query],
      getNextArg: (state) => cursor
          ? state.nextCursorPage()
          : state.nextPageArg(maxPage: maxSitePage),
      queryFn: (page) =>
          this.page(page: page, query: query).then(postCache.savePage),
    );
  }

  InfiniteQuery<List<int>, Object> useRecommended({QueryMap? query}) {
    // The collected profile must stay the same across a feed's pages:
    // a page-two reshuffle would change the recall clause under the
    // paginator. One collection per query, then — the cache lives out
    // here, outside the per-page closure the queryFn is.
    List<RecommendationSeed>? collected;
    Set<int>? collectedViewed;
    final RecommendationMode mode =
        recommendationMode?.call() ?? RecommendationMode.balanced;
    final bool filterSeen = recommendationFilterSeen?.call() ?? true;
    return InfiniteQuery<List<int>, Object>(
      cache: queryCache,
      key: [...queryKey, 'recommended', query, mode.name, filterSeen],
      getNextArg: (state) => state.nextPageArg(maxPage: maxSitePage),
      queryFn: (page) async {
        final TagMap baseTags = TagMap(query?['tags']);
        baseTags.remove('order');

        bool denylistOn() => denylistEnabled?.call() ?? true;
        List<String> denylist() =>
            denylistOn() ? traits.value.denylist : const [];

        if (recommendationsEnabled != null && !recommendationsEnabled!()) {
          // The host can still disable the engine: the page falls back to
          // rank over the user's own filters, the way a cold profile does.
          baseTags['order'] = PostOrder.rank.value;
          final QueryMap fallback = {...?query, 'tags': baseTags.toString()};
          return this
              .page(page: page, query: fallback)
              .then(postCache.savePage);
        }

        final List<RecommendationSeed> seeds = collected ??=
            await recommendationSeeds?.call() ?? const [];
        final Set<int> viewedIds = filterSeen
            ? (collectedViewed ??=
                  await recommendationViewedIds?.call() ?? const {})
            : const {};
        final LocalTagProfile profile = LocalRecommendationEngine.buildProfile(
          seeds,
          denylist: denylist(),
          extraSeenPostIds: viewedIds,
        );

        if (profile.isColdStart) {
          baseTags['order'] = PostOrder.rank.value;
          final QueryMap fallback = {...?query, 'tags': baseTags.toString()};
          return this
              .page(page: page, query: fallback)
              .then(postCache.savePage);
        }

        // Reserve tag slots for user-supplied filters and fill remaining
        // slots up to e621's 40-tag cap with thematically driven seed tags.
        final int budget = max(1, min(18, 38 - baseTags.length));
        final List<String> seedTags = profile.topSeedTags(
          limit: budget,
          maxArtistTags: mode.maxArtistSeedTags,
        );
        final String orClause = seedTags.map((t) => '~$t').join(' ');
        final String baseStr = baseTags.toString();
        final String combined = [
          if (baseStr.isNotEmpty) baseStr,
          if (orClause.isNotEmpty) orClause,
        ].join(' ');

        // Personal and discovery pages are fetched in parallel — two
        // sequential round trips would double the feed's first paint.
        final TagMap discoveryTags = TagMap(baseStr);
        discoveryTags['order'] = PostOrder.rank.value;
        final bool wantsDiscovery = mode.discoveryLimit > 0;
        final Future<List<Post>> personalFetch = this.page(
          page: page,
          query: {...?query, 'tags': combined},
        );
        final Future<List<Post>> discoveryFetch = wantsDiscovery
            ? this
                  .page(
                    page: page,
                    limit: mode.discoveryLimit,
                    query: {...?query, 'tags': discoveryTags.toString()},
                  )
                  // Discovery blend is best-effort; keep personal
                  // candidates when its request fails.
                  .catchError((Object e) {
                    _logger.debug('Discovery page {page} failed', {
                      'page': page,
                      'error': '$e',
                    });
                    return const <Post>[];
                  })
            : Future.value(const <Post>[]);
        final List<List<Post>> fetched = await Future.wait([
          personalFetch,
          discoveryFetch,
        ]);
        final List<Post> personalCandidates = fetched[0];
        final List<Post> discoveryCandidates = fetched[1];

        final List<String> activeDenylist = denylist();
        final List<Post> rankedPersonal =
            LocalRecommendationEngine.rankCandidates(
              personalCandidates,
              profile: profile,
              denylist: activeDenylist,
              excludeSeen: filterSeen,
              mode: mode,
            );
        final Set<int> blockedByDenylist = activeDenylist.isEmpty
            ? const {}
            : {
                for (final p in discoveryCandidates)
                  if (p.getDeniers(activeDenylist).isNotEmpty) p.id,
              };
        final List<Post> filteredDiscovery = [
          for (final p in discoveryCandidates)
            if (p.isDisplayable &&
                !blockedByDenylist.contains(p.id) &&
                (!filterSeen || !profile.seenPostIds.contains(p.id)))
              p,
        ];
        final List<Post> blended = LocalRecommendationEngine.blendPools(
          personal: rankedPersonal,
          discovery: filteredDiscovery,
          mode: mode,
        );
        return postCache.savePage(blended);
      },
    );
  }

  InfiniteQuery<List<int>, Object> useFavorites() =>
      InfiniteQuery<List<int>, Object>(
        cache: queryCache,
        key: [...queryKey, 'favorites'],
        getNextArg: (state) => state.nextPageArg(maxPage: maxSitePage),
        queryFn: (page) => favorites(page: page).then(postCache.savePage),
      );

  /// Revalidates every favorites list of this identity — the dedicated
  /// list and every search on `fav:<username>` — after a favorite
  /// changed outside those lists, so they agree with the item cache.
  Future<void> invalidateFavorites() async {
    await queryCache.invalidateKey([...queryKey, 'favorites']);
    final String? username = identity.username;
    if (username != null) {
      await queryCache.invalidateKey(
        queryKey,
        where: (params) {
          final Object? tags = params['tags'];
          return tags is String && tags.contains('fav:$username');
        },
      );
    }
  }

  /// Fires [invalidateFavorites] without holding the mutation open: the
  /// favorite itself has already succeeded, so a failed revalidation
  /// costs freshness and nothing else, and must not fail the mutation.
  void _revalidateFavorites() {
    invalidateFavorites().catchError((Object e) {
      _logger.warn('Invalidating favorites failed', {'error': '$e'});
    });
  }

  InfiniteQuery<List<int>, Object> useByPool({required int id}) =>
      InfiniteQuery<List<int>, Object>(
        cache: queryCache,
        key: [...queryKey, 'by_pool', id],
        getNextArg: (state) => state.nextPageArg(),
        queryFn: (page) async {
          final poolQuery = pools.useGet(id: id);
          await poolQuery.fetch();
          final pool = poolQuery.state.data;
          if (pool == null) return const [];
          final perPage = traits.value.perPage ?? 75;
          final ids = pool.postIds;
          final lower = ((page as int) - 1) * perPage;
          if (lower >= ids.length) return const [];
          final slice = ids.sublist(lower, min(lower + perPage, ids.length));
          final fetched = await byIds(ids: slice);
          return postCache.savePage(fetched);
        },
      );

  InfiniteQuery<List<int>, Object> useByParent({required int id}) {
    final QueryMap query = {'tags': 'parent:$id order:id'};
    final List<int> children =
        postCache.get(id)?.relationships.children ?? const [];
    return InfiniteQuery<List<int>, Object>(
      cache: queryCache,
      key: [...queryKey, query],
      getNextArg: (state) {
        if (state == null || state.args.isEmpty) return 1;
        if (children.isNotEmpty && children.length <= maxPageLimit) {
          return null;
        }
        return state.nextPageArg();
      },
      queryFn: (page) => this
          .page(page: page, limit: maxPageLimit, query: query)
          .then(postCache.savePage),
    );
  }

  InfiniteQuery<List<int>, Object> useByTags({required List<String> tags}) {
    // The chunks the search splits the tags into: with more than 40
    // tags, the client asks one chunk at a time, and one timeline page
    // spans a whole chunk round — every chunk's own page of the same
    // site page. A chunk with nothing left answers empty without
    // ending the timeline, because another chunk may still have posts;
    // only a round where every chunk is empty does.
    final chunks = tags.isEmpty ? 1 : (tags.length / 40).ceil();
    return InfiniteQuery<List<int>, Object>(
      cache: queryCache,
      key: [...queryKey, 'by_tags', tags],
      // The site page runs to where the round's mixed page numbers
      // still fit under the site's own cap.
      getNextArg: (state) => state.nextPageArg(maxPage: maxSitePage ~/ chunks),
      queryFn: (page) async {
        final site = page as int;
        final fetched = <Post>[];
        for (var chunk = 1; chunk <= chunks; chunk++) {
          // byTags maps a mixed page number onto its own chunk round:
          // site page s, chunk c. One timeline page asks every chunk
          // of its own site page, so no chunk's empty page ends the
          // timeline while another still has posts.
          fetched.addAll(
            await byTags(
              tags: tags,
              page: ((site - 1) * chunks) + chunk,
              limit: maxPageLimit,
            ),
          );
        }
        postCache.savePage(fetched);
        // The search splits tags into chunks, and every chunk answers
        // newest-first on its own. Gluing those answers together shows
        // chunk-local orderings, which reads as "the newest sort is
        // broken" on a timeline. Sorting the whole page by id — and
        // dropping ids an earlier chunk already served — keeps the
        // merged list globally newest-first.
        final seen = servedByTagsIds(tags);
        return [
          for (final id in [
            ...fetched.map((e) => e.id),
          ]..sort((a, b) => b.compareTo(a)))
            if (seen.add(id)) id,
        ];
      },
    );
  }

  /// The ids already served by the tag search at [tags], or null before
  /// its first page lands. Feeds the duplicate check of the next page.
  Set<int> servedByTagsIds(List<String> tags) => {
    ...?queryCache
        .getQuery<InfiniteQuery<List<int>, Object>>([
          ...queryKey,
          'by_tags',
          tags,
        ])
        ?.state
        .data
        ?.pages
        .expand((page) => page),
  };

  Query<List<Post>> useByIds({required List<int> ids}) => Query(
    cache: queryCache,
    key: [...queryKey, 'ids', ids],
    queryFn: () => byIds(ids: ids, hidden: true).then((fetched) {
      postCache.savePage(fetched);
      return fetched;
    }),
  );

  Mutation<void, PostEdit> useUpdate({required int id}) => Mutation(
    mutationFn: (edit) {
      final body = edit.toForm();
      if (body == null) return Future.value();
      return postCache.optimistic(
        id,
        edit.applyTo,
        () => update(id: id, data: body),
      );
    },
    // The refetch only refreshes the cached copy; the mutation has already
    // succeeded, so a failure costs freshness and nothing else, and must
    // not hold the mutation open or fail it.
    onSuccess: (_, _) {
      get(id: id).then(postCache.set).catchError((Object e) {
        _logger.debug('Post {post_id} refetch after edit failed', {
          'post_id': id,
          'error': '$e',
        });
      });
    },
  );

  Mutation<void, VoteRequest> useVote({required int id}) => Mutation(
    mutationFn: (p) {
      final (:upvote, :replace) = p;
      return postCache.optimistic(
        id,
        (post) => post.withVote(upvote: upvote, replace: replace),
        () async {
          final int? score = await vote(
            id: id,
            upvote: upvote,
            replace: replace,
          );
          // The server's total is authoritative: concurrent votes make
          // the optimistic arithmetic drift, and the answer closes the
          // gap. The vote value stays as computed — the response's own
          // vote reports 0 for a kept same-score vote (no_unvote), which
          // would wrongly clear the arrow.
          if (score != null) {
            postCache.update(id, (post) => post.copyWith(score: score));
          }
        },
      );
    },
  );

  Mutation<void, int> useAddFavorite() => Mutation(
    mutationFn: (postId) => postCache.optimistic(
      postId,
      (post) => post.copyWith(isFavorited: true, favCount: post.favCount + 1),
      () async {
        final int? favCount = await addFavorite(postId);
        // The server's count is authoritative for the same reason the
        // vote score is; the favorited flag itself stays as computed.
        if (favCount != null) {
          postCache.update(postId, (post) => post.copyWith(favCount: favCount));
        }
      },
    ),
    onSuccess: (_, _) => _revalidateFavorites(),
  );

  Mutation<void, int> useRemoveFavorite() => Mutation(
    mutationFn: (postId) => postCache.optimistic(
      postId,
      (post) => post.copyWith(isFavorited: false, favCount: post.favCount - 1),
      () async {
        final int? favCount = await removeFavorite(postId);
        if (favCount != null) {
          postCache.update(postId, (post) => post.copyWith(favCount: favCount));
        }
      },
    ),
    onSuccess: (_, _) => _revalidateFavorites(),
  );
}
