import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
  test('explicit cache size tiers map to their byte budgets', () {
    expect(CacheSize.small.maxBytes, 128 * 1024 * 1024);
    expect(CacheSize.medium.maxBytes, 256 * 1024 * 1024);
    expect(CacheSize.huge.maxBytes, 512 * 1024 * 1024);
    expect(CacheSize.large.maxBytes, 1024 * 1024 * 1024);
  });

  // The test VM runs on the desktop ABI, where the platform default
  // keeps the historical full budget; CI shards run there too.
  test('the platform default resolves a budget on the running platform', () {
    expect(CacheSize.platformDefault.maxBytes, isPositive);
    expect(CacheSize.platformDefault.maxBytes, 1024 * 1024 * 1024);
  });

  group('DriftFileCacheStorage budget retuning', () {
    late AppDatabase sqlite;
    late DriftFileCacheStorage storage;

    CacheObject object(String key, {DateTime? touched, int length = 1000}) =>
        CacheObject(
          'https://example.test/data/$key.jpg',
          key: key,
          relativePath: '$key.jpg',
          validTill: DateTime(2030),
          eTag: '"$key"',
          length: length,
          touched: touched,
        );

    setUp(() async {
      sqlite = AppDatabase(NativeDatabase.memory());
      storage = DriftFileCacheStorage(
        repository: FileCacheRepository(database: sqlite),
        cache: fileCacheKey,
        flushDelay: const Duration(milliseconds: 10),
      );
      await storage.open();
    });

    tearDown(() async {
      await storage.close();
      await sqlite.close();
    });

    test('a shrunk budget gives the over-budget tail up', () async {
      final start = DateTime(2026);
      for (final key in ['a', 'b', 'c', 'd']) {
        await storage.insert(
          object(key, touched: start.add(Duration(hours: 'abcd'.indexOf(key)))),
        );
      }

      storage.maxBytes = 2500;
      final removals = await storage.getObjectsOverCapacity(500);

      // The newest two entries fit the shrunk budget; the rest go.
      expect(removals.map((object) => object.key), ['b', 'a']);
    });

    test('a grown budget keeps entries that now fit', () async {
      final start = DateTime(2026);
      for (final key in ['a', 'b', 'c', 'd']) {
        await storage.insert(
          object(key, touched: start.add(Duration(hours: 'abcd'.indexOf(key)))),
        );
      }

      storage.maxBytes = 500;
      final cramped = await storage.getObjectsOverCapacity(500);
      expect(cramped.map((object) => object.key), ['c', 'b', 'a']);

      storage.maxBytes = 4000;
      final roomy = await storage.getObjectsOverCapacity(500);
      expect(roomy, isEmpty);
    });
  });

  group('readCacheBudgetPreference', () {
    test('a stored tier reads as its byte budget', () async {
      SharedPreferences.setMockInitialValues({'cacheSize': 'small'});
      expect(await readCacheBudgetPreference(), CacheSize.small.maxBytes);
    });

    test('missing or unknown values keep the platform budget', () async {
      SharedPreferences.setMockInitialValues({});
      expect(
        await readCacheBudgetPreference(),
        CacheSize.platformDefault.maxBytes,
      );
      SharedPreferences.setMockInitialValues({'cacheSize': 'unheard of'});
      expect(
        await readCacheBudgetPreference(),
        CacheSize.platformDefault.maxBytes,
      );
    });

    test('a stored automatic tier migrates onto the platform budget', () async {
      // The automatic tier is gone from the enum; an install that
      // picked it keeps its platform budget instead.
      SharedPreferences.setMockInitialValues({'cacheSize': 'automatic'});
      expect(
        await readCacheBudgetPreference(),
        CacheSize.platformDefault.maxBytes,
      );
    });
  });
}
