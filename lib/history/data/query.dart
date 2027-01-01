import 'package:e1547/history/history.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';

final Logger _logger = Logger('History');

extension HistoryQuerying on HistoryClient {
  static const queryDomain = 'histories';

  List<Object> get queryKey => dio.identityQueryKey(queryDomain);

  CachedQuery get queryCache => dio.queryCache!;

  QueryBridge<History, int> get historyCache => queryCache.bridge(queryKey);

  Query<History> useGet({required int id, bool? vendored}) => Query(
    cache: queryCache,
    key: [...queryKey, id],
    queryFn: () => get(id: id),
    config: historyCache.getConfig(vendored: vendored),
  );

  InfiniteQuery<List<int>, int> usePage({required QueryMap? query}) =>
      InfiniteQuery<List<int>, int>(
        cache: queryCache,
        key: [...queryKey, query],
        getNextArg: (state) => state.nextPage,
        queryFn: (key) =>
            page(page: key, query: query).then(historyCache.savePage),
      );

  Query<int> useCount() => Query(
    cache: queryCache,
    key: [...queryKey, 'count'],
    queryFn: () => count(),
  );

  Query<List<DateTime>> useDays() => Query(
    cache: queryCache,
    key: [...queryKey, 'days'],
    queryFn: () => days(),
  );

  // The mutations never rethrow: a failure stays in the mutation state,
  // and an entry the server did not take is lost with no other trace.
  Mutation<void, HistoryRequest> useAdd() => Mutation(
    mutationFn: (request) => add(request),
    onSuccess: (_, __) => queryCache.invalidateKey(queryKey),
    onError: (request, e, __) => _logger.error('History {op} failed', {
      'op': 'add',
      'link': request.link,
      'type': request.type.name,
    }, e),
  );

  Mutation<void, List<int>> useRemove() => Mutation(
    mutationFn: (ids) => removeAll(ids),
    onSuccess: (_, __) => queryCache.invalidateKey(queryKey),
    onError: (ids, e, __) => _logger.error('History {op} failed', {
      'op': 'remove',
      'count': ids.length,
    }, e),
  );

  Mutation<void, void> useClear() => Mutation(
    mutationFn: (_) => removeAll(null),
    onSuccess: (_, __) => queryCache.invalidateKey(queryKey),
    onError: (_, e, __) =>
        _logger.error('History {op} failed', {'op': 'clear'}, e),
  );
}
