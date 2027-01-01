import 'package:cached_query/cached_query.dart';
import 'package:e1547/logs/logs.dart';

/// Routes cached_query failures into the log.
///
/// A query's error lives in its state and nothing else observes it, so
/// a page that failed to parse its payload or read its database never
/// left a trace — only the http interceptor's line, when the failure
/// was an http one. Every query and mutation failure now lands in the
/// log with its key; the features add their own context on top.
class QueryErrorObserver implements QueryObserver {
  const QueryErrorObserver();

  static final Logger _logger = Logger('Query');

  @override
  void onChange(Cacheable<dynamic> query, QueryState<dynamic> nextState) {
    // Infinite queries carry their failure in a sibling class, not in
    // QueryError: skipping it would leave the feed, comments, pools,
    // wiki, topics, replies, history and follow - every page-backed
    // list - without a line.
    final (Object? error, StackTrace? stackTrace) = switch (nextState) {
      QueryError(:final error, :final stackTrace) => (error, stackTrace),
      InfiniteQueryError(:final error, :final stackTrace) => (
        error,
        stackTrace,
      ),
      _ => (null, null),
    };
    if (error == null) return;
    _logger.warn(
      'Query ${query.key} failed',
      {'query': query.key},
      error,
      stackTrace,
    );
  }

  @override
  void onMutationChange(
    Mutation<dynamic, dynamic> mutation,
    MutationState<dynamic> nextState,
  ) {
    if (nextState is! MutationError) return;
    _logger.warn(
      'Mutation ${mutation.key} failed',
      {'mutation': mutation.key},
      nextState.error,
      nextState.stackTrace,
    );
  }

  // The remaining hooks exist for devtools-style tracing; the log only
  // wants the failures, which the state changes above already carry.
  @override
  void onError(Cacheable<dynamic> query, StackTrace stackTrace) {}

  @override
  void onMutationError(
    Mutation<dynamic, dynamic> mutation,
    StackTrace stackTrace,
  ) {}

  @override
  void onMutationCreation(Mutation<dynamic, dynamic> query) {}

  @override
  void onMutationReuse(Mutation<dynamic, dynamic> query) {}

  @override
  void onQueryCreation(Cacheable<dynamic> query) {}

  @override
  void onQueryDeletion(Object? key) {}
}
