import 'package:e1547/pool/pool.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';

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
      if (info == null) return (previous: null, next: null);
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
      return findAdjacentChapters(pool, candidates);
    },
  );
}
