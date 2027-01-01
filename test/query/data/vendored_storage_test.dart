import 'dart:convert';

import 'package:e1547/query/query.dart';
import 'package:flutter_test/flutter_test.dart';

/// An in-memory [StorageInterface].
///
/// The vendored cache restores from whatever storage its config carries;
/// a map keeps that path under test without a database behind it. Data
/// round-trips through json, as it did through the sql storage, so the
/// deserializers read the maps a real storage hands them.
class MemoryStorage implements StorageInterface {
  final Map<String, StoredQuery> entries = {};

  @override
  Future<StoredQuery?> get(String key) async {
    final stored = entries[key];
    return stored?.copyWith(data: jsonDecode(stored.data! as String));
  }

  @override
  void put(StoredQuery query) {
    entries[query.key] = query.copyWith(data: jsonEncode(query.data));
  }

  @override
  void delete(String key) {
    entries.remove(key);
  }

  @override
  void deleteAll() {
    entries.clear();
  }

  @override
  void close() {}
}

/// Reads stored pages of ids back the way the paged queries stored them.
InfiniteQueryData<List<int>, int> pagedIdsFromJson(dynamic json) =>
    InfiniteQueryData<List<int>, int>.fromJson(
      json,
      pagesConverter: (pages) =>
          pages.map((page) => (page as List).cast<int>()).toList(),
      argsConverter: (args) => args.cast<int>(),
    );

/// Stores every result for a day and reads it back through [fromJson].
///
/// A vendored query never fetches, so its data can only come from storage.
QueryConfig<T> storedConfig<T>({
  bool vendored = false,
  Deserializer<T>? fromJson,
}) => QueryConfig<T>(
  shouldFetch: QueryBridge.vendorFetch<T>(vendored),
  storeQuery: true,
  storageDuration: const Duration(days: 1),
  storageDeserializer: fromJson,
);

void main() {
  late MemoryStorage storage;
  late CachedQuery cache;

  CachedQuery cacheWithStorage() =>
      CachedQuery.asNewInstance()..config(storage: storage);

  setUp(() {
    storage = MemoryStorage();
    cache = cacheWithStorage();
  });

  tearDown(() => cache.dispose());

  Query<Map<String, dynamic>> build({required bool vendored}) {
    return Query<Map<String, dynamic>>(
      cache: cache,
      key: const ['ident', 1, 'posts', 5],
      queryFn: () async => {'id': 5, 'source': 'network'},
      config: storedConfig<Map<String, dynamic>>(
        vendored: vendored,
        fromJson: (json) => (json as Map).cast<String, dynamic>(),
      ),
    );
  }

  test('a live query restores from storage', () async {
    await build(vendored: false).fetch();
    await cache.dispose();

    cache = cacheWithStorage();

    final restored = build(vendored: false);
    await restored.fetch();
    expect(restored.state.data, isNotNull);
  });

  test('a vendored query restores from storage', () async {
    await build(vendored: false).fetch();
    await cache.dispose();

    cache = cacheWithStorage();

    final restored = build(vendored: true);
    await restored.fetch();
    expect(
      restored.state.data,
      isNotNull,
      reason: 'a vendored query must still read local storage',
    );
  });

  test('an infinite query restores its pages from storage', () async {
    QueryBridge<Map<String, dynamic>, int> bridgeFor(CachedQuery cache) =>
        cache.bridge<Map<String, dynamic>, int>(const [
          'ident',
          1,
          'posts',
        ], getId: (item) => item['id'] as int);

    InfiniteQuery<List<int>, int> pageFor(
      CachedQuery cache, {
      required bool offline,
    }) => InfiniteQuery<List<int>, int>(
      cache: cache,
      key: const ['ident', 1, 'posts', 'page'],
      getNextArg: (state) => (state?.pages.isEmpty ?? true) ? 1 : null,
      config: storedConfig<InfiniteQueryData<List<int>, int>>(
        fromJson: pagedIdsFromJson,
      ),
      queryFn: (page) async {
        if (offline) throw StateError('network is unavailable');
        return bridgeFor(cache).savePage([
          {'id': 5, 'source': 'network'},
        ]);
      },
    );

    await pageFor(cache, offline: false).fetch();
    await cache.dispose();

    cache = cacheWithStorage();

    final restored = pageFor(cache, offline: true);
    await restored.fetch();
    expect(restored.state.data?.pages.first, [
      5,
    ], reason: 'the page must restore without the network');
  });

  test('savePage persists the items it vendors', () async {
    final bridge = cache.bridge<Map<String, dynamic>, int>(const [
      'ident',
      1,
      'posts',
    ], getId: (item) => item['id'] as int);
    bridge.savePage([
      {'id': 5, 'source': 'vendored'},
    ]);

    Query<Map<String, dynamic>>(
      cache: cache,
      key: const ['ident', 1, 'posts', 5],
      config: storedConfig<Map<String, dynamic>>(
        vendored: true,
        fromJson: (json) => (json as Map).cast<String, dynamic>(),
      ),
      queryFn: () async => {'id': 5, 'source': 'network'},
    );

    final stored = await storage.get('["ident",1,"posts",5]');
    expect(
      stored,
      isNotNull,
      reason: 'vendored items must reach storage to survive a restart',
    );
  });
}
