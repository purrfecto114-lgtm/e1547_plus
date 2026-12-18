import 'dart:async';

import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

typedef GetItemQuery<T> = Query<T> Function(int id);

typedef PageQueryBuilderCallback<T, Arg> =
    Widget Function(
      BuildContext context,
      InfiniteQueryStatus<List<T>, Arg> state,
      InfiniteQuery<List<Arg>, Arg> query,
    );

class PagedQueryBuilder<T, Arg> extends StatefulWidget {
  const PagedQueryBuilder({
    super.key,
    required this.query,
    required this.getItem,
    required this.builder,
    this.enabled = true,
  });

  final InfiniteQuery<List<int>, Arg> query;
  final GetItemQuery<T> getItem;
  final QueryBuilderCallback<InfiniteQueryStatus<List<T>, Arg>> builder;
  final bool enabled;

  @override
  State<PagedQueryBuilder<T, Arg>> createState() =>
      _PagedQueryBuilderState<T, Arg>();
}

class _PagedQueryBuilderState<T, Arg> extends State<PagedQueryBuilder<T, Arg>> {
  final Map<int, StreamSubscription<QueryState<T>>> subscriptions = {};
  final Map<int, T?> items = {};

  InfiniteQueryStatus<List<int>, Arg>? lastState;
  InfiniteQueryStatus<List<T>, Arg>? cachedState;

  /// Resolved page cache: a page's fingerprint (ids + revisions) →
  /// the resolved list handed to the builder. A page whose ids and
  /// their items have not changed hands back the same list instance,
  /// so one item's update rebuilds only its own page (and the tiles
  /// that depend on it) instead of every page of the timeline.
  final Map<String, List<T>> _resolvedPages = {};

  /// Revisions of the items: bumped on every item change so a page's
  /// cache key reflects the data its items hold, not just the ids.
  final Map<int, int> _itemRevisions = {};

  /// A setState scheduled but not yet run.
  ///
  /// Emissions from the item queries arrive in bursts — a page landing
  /// fires every item query on it, each with a fetch-start and a data
  /// emission — and each one used to pay its own rebuild. Scheduling one
  /// setState per microtask window folds a whole burst into a single
  /// rebuild instead of one per emission.
  bool _setStateScheduled = false;

  @override
  void dispose() {
    for (final subscription in subscriptions.values) {
      subscription.cancel();
    }
    subscriptions.clear();
    items.clear();
    _itemRevisions.clear();
    _resolvedPages.clear();
    super.dispose();
  }

  void _scheduleSetState() {
    if (_setStateScheduled) return;
    _setStateScheduled = true;
    scheduleMicrotask(() {
      if (!mounted) return;
      _setStateScheduled = false;
      // ignore: no_op_in_public_api
      setState(() {});
    });
  }

  void subscribeToItem(int id) {
    if (subscriptions.containsKey(id)) return;

    final itemQuery = widget.getItem(id);
    subscriptions[id] = itemQuery.stream.listen((state) {
      // An emission that lands the same data as the last one leaves the
      // resolved list unchanged: re-resolving it would rebuild every
      // tile for nothing.
      if (items[id] == state.data) return;
      items[id] = state.data;
      _itemRevisions[id] = (_itemRevisions[id] ?? 0) + 1;
      cachedState = null;
      _scheduleSetState();
    });

    items[id] = itemQuery.state.data;
  }

  void unsubscribeFromItem(int id) {
    subscriptions[id]?.cancel();
    subscriptions.remove(id);
    items.remove(id);
    _itemRevisions.remove(id);
  }

  InfiniteQueryStatus<List<T>, Arg> _pending(DateTime timeCreated) =>
      InfiniteQueryStatus<List<T>, Arg>.loading(
        timeCreated: timeCreated,
        data: null,
        isRefetching: false,
        isFetchingNextPage: false,
        isInitialFetch: true,
      );

  InfiniteQueryStatus<List<T>, Arg> resolveState(
    InfiniteQueryStatus<List<int>, Arg> state,
  ) {
    if (cachedState != null && lastState == state) {
      return cachedState!;
    }

    final pages = state.data?.pages ?? [];

    final allIds = pages.expand((page) => page).toSet();

    for (final id in allIds) {
      subscribeToItem(id);
    }

    final idsToRemove = subscriptions.keys
        .where((id) => !allIds.contains(id))
        .toList();

    for (final id in idsToRemove) {
      unsubscribeFromItem(id);
    }

    final resolvedPages = <List<T>>[];
    final seenIds = <int>{};

    for (final page in pages) {
      // A page resolves through the ids its earlier pages have not
      // already served (overlapping pages keep their dedupe). The
      // fingerprint of those ids and their revisions keys the cache:
      // a page where nothing changed resolves to the very same list
      // instance as the last build — only the page holding the changed
      // item pays a new list.
      final outstanding = [
        for (final id in page)
          if (!seenIds.contains(id)) id,
      ];
      final fingerprint = [
        for (final id in outstanding) id,
        for (final id in outstanding) _itemRevisions[id] ?? 0,
      ].join(' ');

      final cached = _resolvedPages[fingerprint];
      if (cached != null) {
        resolvedPages.add(cached);
        seenIds.addAll(outstanding);
        continue;
      }

      final resolvedPage = <T>[];
      for (final id in outstanding) {
        final item = items[id];
        if (item != null) {
          resolvedPage.add(item);
          seenIds.add(id);
        }
      }
      // The cache grows one entry per (page, revision): revisions of
      // pages long gone never collide with a key again, so a cheap cap
      // keeps it bounded — dropping entries only costs a rebuild.
      if (_resolvedPages.length > 512) {
        _resolvedPages.clear();
      }
      _resolvedPages[fingerprint] = resolvedPage;
      resolvedPages.add(resolvedPage);
    }

    final data = resolvedPages.isNotEmpty
        ? InfiniteQueryData<List<T>, Arg>(
            pages: resolvedPages,
            args: state.data?.args ?? [],
          )
        : null;

    if (state is! InfiniteQueryError &&
        pages.any((page) => page.isNotEmpty) &&
        resolvedPages.every((page) => page.isEmpty)) {
      final pending = _pending(state.timeCreated);
      lastState = state;
      cachedState = pending;
      return pending;
    }

    final resolved = switch (state) {
      InfiniteQueryInitial() => InfiniteQueryStatus<List<T>, Arg>.initial(
        timeCreated: state.timeCreated,
        data: data,
      ),
      InfiniteQueryLoading() => InfiniteQueryStatus<List<T>, Arg>.loading(
        timeCreated: state.timeCreated,
        data: data,
        isRefetching: state.isRefetching,
        isFetchingNextPage: state.isFetchingNextPage,
        isInitialFetch: state.isInitialFetch,
      ),
      InfiniteQuerySuccess() => InfiniteQueryStatus<List<T>, Arg>.success(
        timeCreated: state.timeCreated,
        // A success state without data happens when the first page
        // failed and the query was invalidated for a retry: fall back to
        // an empty page list so the builder renders the retryable empty
        // state instead of crashing on the null assertion this replaced.
        data:
            data ??
            InfiniteQueryData<List<T>, Arg>(pages: const [], args: const []),
        // ignore: deprecated_member_use
        hasReachedMax: state.hasReachedMax,
        hasNextPage: state.hasNextPage,
        hasPreviousPage: state.hasPreviousPage,
      ),
      InfiniteQueryError() => InfiniteQueryStatus<List<T>, Arg>.error(
        timeCreated: state.timeCreated,
        data: data,
        error: state.error,
        stackTrace: state.stackTrace,
      ),
    };

    lastState = state;
    cachedState = resolved;

    return resolved;
  }

  @override
  Widget build(BuildContext context) {
    final bool skeleton = isSkeleton(context);
    return QueryBuilder(
      query: widget.query,
      enabled: widget.enabled && !skeleton,
      builder: (context, state) => widget.builder(
        context,
        skeleton ? _pending(state.timeCreated) : resolveState(state),
      ),
    );
  }
}
