import 'dart:io';

import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/files/files.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late AppDatabase sqlite;
  late DriftFileCacheStorage repository;

  CacheObject object(
    String key, {
    DateTime? touched,
    String? path,
    int? length = 1024,
  }) => CacheObject(
    'https://example.test/data/$key.jpg',
    key: key,
    relativePath: path ?? '$key.jpg',
    validTill: DateTime(2030),
    eTag: '"$key"',
    length: length,
    touched: touched,
  );

  setUp(() async {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = DriftFileCacheStorage(
      repository: FileCacheRepository(database: sqlite),
      cache: fileCacheKey,
      flushDelay: const Duration(milliseconds: 10),
    );
    await repository.open();
  });

  tearDown(() async {
    await repository.close();
    await sqlite.close();
  });

  group('DriftFileCacheStorage', () {
    test('returns what it inserted, with an id', () async {
      final inserted = await repository.insert(object('a'));
      expect(inserted.id, isNotNull);

      final stored = await repository.get('a');
      expect(stored?.id, inserted.id);
      expect(stored?.relativePath, 'a.jpg');
      expect(stored?.eTag, '"a"');
      expect(stored?.length, 1024);
    });

    test('assigns its own id, ignoring any the caller sends', () async {
      final first = await repository.insert(object('a'));
      final second = await repository.insert(
        object('b').copyWith(id: first.id),
      );

      expect(second.id, isNot(first.id));
      expect((await repository.getAllObjects()).map((e) => e.key), ['a', 'b']);
    });

    test('a deferred update is visible before it is written', () async {
      final inserted = await repository.insert(object('a'));
      await repository.update(inserted.copyWith(relativePath: 'moved.jpg'));

      expect((await repository.get('a'))?.relativePath, 'moved.jpg');
    });

    test('a re-download keeps its new path and etag once written', () async {
      final inserted = await repository.insert(object('a'));
      await repository.update(
        inserted.copyWith(relativePath: 'moved.jpg', eTag: '"new"'),
      );
      await repository.getAllObjects();

      final stored = await repository.get('a');
      expect(stored?.relativePath, 'moved.jpg');
      expect(stored?.eTag, '"new"');
    });

    test('over capacity gives up the least recently touched', () async {
      var when = DateTime(2021);
      for (final key in ['old', 'middle', 'new']) {
        await repository.insert(
          object(key, touched: when),
          setTouchedToNow: false,
        );
        when = when.add(const Duration(days: 1));
      }

      final over = await repository.getObjectsOverCapacity(2);
      expect(over.map((e) => e.key), ['old']);
    });

    test('over a byte budget gives up the least recently touched', () async {
      final budgeted = DriftFileCacheStorage(
        repository: FileCacheRepository(database: sqlite),
        cache: fileCacheKey,
        // Two objects of 1024 bytes fit; the third does not.
        maxBytes: 2048,
        flushDelay: const Duration(milliseconds: 10),
      );
      await budgeted.open();
      addTearDown(budgeted.close);

      var when = DateTime(2021);
      for (final key in ['old', 'middle', 'new']) {
        await budgeted.insert(
          object(key, touched: when),
          setTouchedToNow: false,
        );
        when = when.add(const Duration(days: 1));
      }

      // The count budget alone is fine here; the byte budget trims the
      // least recently touched entry.
      final over = await budgeted.getObjectsOverCapacity(100);
      expect(over.map((e) => e.key), ['old']);
    });

    test('the newest entry survives a byte budget it busts alone', () async {
      final budgeted = DriftFileCacheStorage(
        repository: FileCacheRepository(database: sqlite),
        cache: fileCacheKey,
        maxBytes: 1024,
        flushDelay: const Duration(milliseconds: 10),
      );
      await budgeted.open();
      addTearDown(budgeted.close);

      var when = DateTime(2021);
      await budgeted.insert(
        object('small', touched: when, length: 512),
        setTouchedToNow: false,
      );
      when = when.add(const Duration(days: 1));
      // One oversized download lands on top of the cache.
      await budgeted.insert(
        object('huge', touched: when, length: 4096),
        setTouchedToNow: false,
      );

      // The oversized entry is the most recently touched one: it must
      // not evict itself together with everything older, which would
      // wipe the cache on every oversized fetch. The older entry gives
      // way instead.
      final over = await budgeted.getObjectsOverCapacity(100);
      expect(over.map((e) => e.key), ['small']);
    });

    test(
      'entries without a length do not count against the byte budget',
      () async {
        final budgeted = DriftFileCacheStorage(
          repository: FileCacheRepository(database: sqlite),
          cache: fileCacheKey,
          maxBytes: 4096,
          flushDelay: const Duration(milliseconds: 10),
        );
        await budgeted.open();
        addTearDown(budgeted.close);

        var when = DateTime(2021);
        for (final key in ['unknown', 'sized']) {
          // copyWith treats null as "keep", so an unknown length has to
          // come from the constructor.
          final entry = key == 'unknown'
              ? object(key, touched: when, length: null)
              : object(key, touched: when);
          await budgeted.insert(entry, setTouchedToNow: false);
          when = when.add(const Duration(days: 1));
        }

        final over = await budgeted.getObjectsOverCapacity(100);
        expect(over, isEmpty);
      },
    );

    test('old objects are the ones nothing touched', () async {
      await repository.insert(
        object('stale', touched: DateTime(2020)),
        setTouchedToNow: false,
      );
      await repository.insert(object('fresh'));
      await repository.getAllObjects();

      final old = await repository.getOldObjects(const Duration(days: 1));
      expect(old.map((e) => e.key), ['stale']);
    });

    test('deleting drops the row and any buffered write for it', () async {
      final inserted = await repository.insert(object('a'));
      await repository.update(inserted.copyWith(relativePath: 'moved.jpg'));

      expect(await repository.delete(inserted.id!), 1);
      expect(await repository.get('a'), isNull);
      expect(await repository.getAllObjects(), isEmpty);
    });

    test('only reports rows belonging to its own cache', () async {
      await repository.insert(object('a'));

      final other = DriftFileCacheStorage(
        repository: FileCacheRepository(database: sqlite),
        cache: 'somethingElse',
      );
      await other.open();
      addTearDown(other.close);

      expect(await other.get('a'), isNull);
      expect(await other.exists(), isFalse);
      expect(await repository.exists(), isTrue);
    });

    test(
      'degrades sqlite failures arriving from the background isolate',
      () async {
        // The production database runs on a background isolate, where sqlite
        // failures arrive wrapped as DriftRemoteException (the identity login
        // flow matches on exactly that shape). A second connection holding an
        // exclusive lock makes the next write fail, reproducing the storage
        // pressure of issue #178: the failure must degrade into a cache miss
        // instead of crashing the caller.
        final temp = await Directory.systemTemp.createTemp(
          'file-cache-isolate',
        );
        addTearDown(() => temp.delete(recursive: true));
        final file = File('${temp.path}/cache.db');
        final isolatedDb = AppDatabase(NativeDatabase.createInBackground(file));
        final storage = DriftFileCacheStorage(
          repository: FileCacheRepository(database: isolatedDb),
          cache: fileCacheKey,
          flushDelay: const Duration(milliseconds: 10),
        );
        await storage.open();
        addTearDown(isolatedDb.close);
        addTearDown(storage.close);

        await storage.insert(object('a'));

        final blocker = sqlite3.open(file.path);
        addTearDown(blocker.close);
        blocker.execute('BEGIN EXCLUSIVE');

        final stored = await storage.insert(object('b'));
        expect(stored.key, 'b'); // degraded to the fallback, not thrown
        expect(stored.id, isNull); // never received a database id
      },
    );

    test(
      'a parallel first insert of the same key returns the persisted row',
      () async {
        // Two cache managers (app and notifications) race the first
        // download of one key onto the unique (cache, key) index — the
        // loser must settle onto the winner's row instead of degrading
        // into an id-less object.
        final results = await Future.wait([
          repository.insert(object('k')),
          repository.insert(object('k')),
        ]);

        expect(results.first.id, isNotNull);
        expect(results.last.id, isNotNull);
        expect(results.last.id, results.first.id);

        final rows = await repository.repository.all(fileCacheKey);
        expect(rows, hasLength(1));
      },
    );

    test('an update after a lost insert race succeeds', () async {
      final results = await Future.wait([
        repository.insert(object('k')),
        repository.insert(object('k')),
      ]);
      final raced = results.first;

      await repository.update(raced.copyWith(validTill: DateTime(2031)));
      // reading flushes the deferred update, so the write has landed
      await repository.getAllObjects();

      final row = await repository.repository.get(fileCacheKey, 'k');
      expect(row?.validTill, DateTime(2031));
    });
  });
}
