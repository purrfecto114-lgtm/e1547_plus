import 'package:cached_query/cached_query.dart';
import 'package:e1547/logs/logs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a failing infinite query is logged with its key', () async {
    final Logs logs = Logs();
    logs.connect();
    addTearDown(logs.close);

    final CachedQuery cache = CachedQuery.asNewInstance()
      ..config(observers: [const QueryErrorObserver()]);
    addTearDown(cache.deleteCache);

    // Infinite queries carry their failure in InfiniteQueryError, a
    // sibling of QueryError: the observer must not skip them, or every
    // page-backed list fails without a line.
    final InfiniteQuery<int, int> query = InfiniteQuery<int, int>(
      key: 'infinite-failure',
      queryFn: (_) async => throw StateError('boom'),
      getNextArg: (_) => 0,
      cache: cache,
    );
    // The failed fetch completes into an error state rather than
    // throwing; the observer sees the state change.
    await query.fetch();

    expect(
      logs.entries.where((entry) => entry.event.contains('infinite-failure')),
      hasLength(1),
    );
    expect(logs.entries.single.level, LogLevel.warn);
  });
}
