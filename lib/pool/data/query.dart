import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';

final Logger _logger = Logger('Pools');

final Expando<QueryLoader<int, Pool>> _poolLoaders = Expando();

extension PoolQuerying on PoolClient {
  static const queryDomain = 'pools';

  List<Object> get queryKey => dio.identityQueryKey(queryDomain);

  CachedQuery get queryCache => dio.queryCache!;

  QueryBridge<Pool, int> get poolCache =>
      queryCache.bridge(queryKey, fromJson: Pool.fromJson);

  QueryLoader<int, Pool> get poolLoader => _poolLoaders[this] ??= poolCache
      .loader((ids) => byIds(ids: ids), limit: maxPageLimit);

  Query<Pool> useGet({required int id, bool? vendored}) => Query(
    cache: queryCache,
    key: [...queryKey, id],
    queryFn: () => poolLoader.require(id),
    config: poolCache.getConfig(vendored: vendored),
  );

  InfiniteQuery<List<int>, int> usePage({required QueryMap? query}) =>
      InfiniteQuery<List<int>, int>(
        cache: queryCache,
        key: [...queryKey, query],
        getNextArg: (state) => state.nextPage,
        config: pagedIdConfig(),
        queryFn: (key) =>
            page(page: key, query: query).then(poolCache.savePage),
      );

  Query<({Pool? previous, Pool? next})> useAdjacentChapters({
    required Pool pool,
  }) => Query<({Pool? previous, Pool? next})>(
    cache: queryCache,
    key: [...queryKey, 'chapters', pool.id],
    queryFn: () async {
      final PoolChapterInfo? info = parsePoolChapter(pool.name);
      final PoolDescriptionLinks descLinks = parsePoolDescriptionLinks(
        pool.description,
        currentPoolId: pool.id,
      );
      Pool? previous;
      Pool? next;

      if (info != null) {
        final List<Pool> candidates = await page(
          limit: 40,
          query: {
            'search[name_matches]': '${info.searchPrefix}*',
            // Name order keeps a long series together inside the page
            // window; a >40-chapter series cannot lose its real
            // neighbours to the pool list's default ordering.
            'search[order]': 'name',
          },
        );
        poolCache.savePage(candidates);
        final adj = findAdjacentChapters(pool, candidates);
        previous = adj.previous;
        next = adj.next;
      }

      // Fall back to explicit links found in the pool description when
      // naming conventions are irregular (issue #66).
      Future<Pool?> resolvePool(int? id) async {
        if (id == null || id == pool.id) return null;
        final cached = poolCache.get(id);
        if (cached != null) return cached;
        try {
          final fetched = await get(id: id);
          poolCache.savePage([fetched]);
          return fetched;
        } on Object catch (e) {
          // A link to a pool the server no longer has is a dead end the
          // chapter bar simply hides; anything else deserves a trace.
          if (e is ClientException && e.response?.statusCode == 404) {
            _logger.debug('Chapter link unresolved', {
              'pool': pool.id,
              'target': id,
            });
          } else {
            _logger.warn('Chapter link unresolved', {
              'pool': pool.id,
              'target': id,
            }, e);
          }
          return null;
        }
      }

      previous ??= await resolvePool(descLinks.previousId);
      next ??= await resolvePool(descLinks.nextId);
      if (previous == null && next == null && descLinks.allIds.length == 1) {
        next = await resolvePool(descLinks.allIds.first);
      }
      return (previous: previous, next: next);
    },
  );
}
