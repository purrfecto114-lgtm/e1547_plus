import 'dart:async';

import 'package:cached_query_flutter/cached_query_flutter.dart';
import 'package:e1547/query/data/loader.dart';
import 'package:e1547/shared/shared.dart';

export 'package:cached_query_flutter/cached_query_flutter.dart';

bool _liveFetch(Object key, Object? data, DateTime createdAt) => true;

bool _vendoredFetch(Object key, Object? data, DateTime createdAt) => false;

/// Cache normalisation intermediary
class QueryBridge<T, K> {
  QueryBridge({
    required this.cache,
    required this.baseKey,
    required this.getId,
  });

  final CachedQuery cache;
  final List<Object> baseKey;
  final K Function(T) getId;

  Query<T>? _getQuery(K id) => cache.getQuery<Query<T>>([...baseKey, id]);

  /// Identical for equal [vendored], so that a rebuild reuses the query facade
  /// instead of replacing it, which resets its state to [QueryInitial].
  static ShouldFetch<T> vendorFetch<T>(bool? vendored) =>
      (vendored ?? false) ? _vendoredFetch : _liveFetch;

  QueryConfig<T> getConfig({bool? vendored}) =>
      QueryConfig(shouldFetch: vendorFetch<T>(vendored));

  T? get(K id) {
    final itemQuery = _getQuery(id);
    return itemQuery?.state.data;
  }

  void update(K id, T Function(T) updateFn) {
    final itemQuery = _getQuery(id);
    if (itemQuery != null) {
      final current = itemQuery.state.data;
      if (current != null) {
        final updated = updateFn(current);
        if (updated != current) {
          itemQuery.setData(updated);
        }
      }
    }
  }

  void set(T item) =>
      cache.setQueryData<T>(key: [...baseKey, getId(item)], data: item);

  List<K> savePage(List<T> items) {
    for (final item in items) {
      set(item);
    }
    return items.map(getId).toList();
  }

  /// In-flight optimistic mutations per item.
  ///
  /// A failing mutation restores the state it saw at its start; without
  /// serialization, a concurrent success on the same item would be
  /// reverted by that rollback. Chaining mutations on the same item
  /// keeps every rollback scoped to its own changes.
  final Map<K, Completer<void>> _inFlight = {};

  QueryLoader<K, T> loader(
    Future<List<T>> Function(List<K> ids) load, {
    int? limit,
  }) => QueryLoader(
    (ids) async => {for (final T item in await load(ids)) getId(item): item},
    limit: limit,
  );

  Future<R> optimistic<R>(
    K id,
    T Function(T) updateFn,
    Future<R> Function() callback,
  ) async {
    final itemQuery = _getQuery(id);
    if (itemQuery == null) return callback();

    final Completer<void> turn = Completer<void>();
    final Completer<void> predecessor = _inFlight.putIfAbsent(id, () => turn);
    if (predecessor != turn) {
      // Claim the slot before waiting, so a third mutation chains onto
      // this one instead of the predecessor.
      _inFlight[id] = turn;
      // The mutation ahead has its failure handled by its own caller;
      // the settled chain never errors.
      await predecessor.future;
    }

    try {
      // The state may have moved while this mutation waited its turn.
      final current = itemQuery.state.data;
      if (current == null) return await callback();

      T previous = current;
      try {
        final updated = updateFn(current);
        if (updated != current) {
          itemQuery.setData(updated);
        }
        final result = await callback();
        return result;
      } on Object {
        itemQuery.setData(previous);
        rethrow;
      }
    } finally {
      turn.complete();
      if (identical(_inFlight[id], turn)) {
        _inFlight.remove(id);
      }
    }
  }

  void invalidate(K id) {
    final itemQuery = _getQuery(id);
    itemQuery?.invalidate();
  }
}

/// Whether a cached entry is one of [identity]'s queries.
///
/// Identity-scoped keys start with the identity tag and id (see
/// `identityQueryKey`), so the first two key elements name the owner.
bool _isIdentityQuery(Object unencoded, int identity) =>
    unencoded is List &&
    unencoded.length >= 2 &&
    unencoded[0] == identityKeyTag &&
    unencoded[1] == identity;

/// Deletes every cached query of [identity] from [cache].
Future<void> removeIdentityQueries({
  required CachedQuery cache,
  required int identity,
}) async {
  cache.deleteCache(
    filterFn: (unencoded, _) => _isIdentityQuery(unencoded, identity),
  );
}

/// Marks every cached query of [identity] stale instead of deleting it.
///
/// An account switch cancels the switched-away identity's in-flight
/// requests, and a cancellation that unwinds as an error latches onto
/// the query's state; the reader switching back sees the failure
/// instead of the data. Invalidating keeps the stored pages — an
/// offline reader still gets them — while the error clears and the
/// next mount refetches.
Future<void> invalidateIdentityQueries({
  required CachedQuery cache,
  required int identity,
}) {
  return cache.invalidateCache(
    filterFn: (unencoded, _) => _isIdentityQuery(unencoded, identity),
  );
}

extension QueryCacheBridging on CachedQuery {
  static K _dynamicGetId<T, K>(T item) {
    try {
      return (item as dynamic).id as K;
      // ignore: avoid_catching_errors
    } on NoSuchMethodError {
      throw ArgumentError(
        'Item does not have an id property. '
        'Either add an id property to the item or provide a custom getId function.',
      );
    }
  }

  QueryBridge<T, K> bridge<T, K>(List<Object> key, {K Function(T)? getId}) =>
      QueryBridge(cache: this, baseKey: key, getId: getId ?? _dynamicGetId);

  Future<void> invalidateKey(
    List<Object> key, {
    bool Function(QueryMap params)? where,
  }) => invalidateCache(
    filterFn: (unencoded, _) {
      if (unencoded is! List || unencoded.length < key.length) return false;
      for (int i = 0; i < key.length; i++) {
        if (unencoded[i] != key[i]) return false;
      }
      if (where == null) return true;
      final params = unencoded.elementAtOrNull(key.length);
      if (params is! QueryMap) return false;
      return where(params);
    },
  );
}
