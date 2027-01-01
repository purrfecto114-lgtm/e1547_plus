import 'dart:io';

import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

/// The indexes the v13 upgrade adds: every one guards a hot query path.
const List<String> hotPathIndexes = [
  'tasks_post_action_status',
  'tasks_status_created_at',
  'follows_tags',
];

void main() {
  Future<Set<String>> indexNames(AppDatabase db) async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    return rows.map((row) => row.read<String>('name')).toSet();
  }

  test('a fresh database carries the hot-path indexes', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await indexNames(db), containsAll(hotPathIndexes));
  });

  test('the v13 upgrade recreates the hot-path indexes', () async {
    final dir = await Directory.systemTemp.createTemp('e1547-migration-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}db.sqlite');

    // Create the current schema, then rewind the stored version to 12
    // and drop the indexes, so reopening walks the 12 -> 13 step of a
    // real upgrade with nothing pre-created.
    final created = AppDatabase(NativeDatabase(file));
    for (final name in hotPathIndexes) {
      await created.customStatement('DROP INDEX IF EXISTS $name');
    }
    await created.customStatement('PRAGMA user_version = 12');
    await created.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    expect(await indexNames(db), containsAll(hotPathIndexes));
  });

  test('a v10 database upgrades past the stale-translation sweep', () async {
    final dir = await Directory.systemTemp.createTemp('e1547-migration-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}db.sqlite');

    // Create the current schema, then rewind to the v10 state: drop the
    // tables the v11 upgrade introduces and reset the version, so
    // reopening walks every step a real <= v10 -> 14 upgrade walks.
    // Regression: the sweep of corrupted translation caches used to run
    // before the table it sweeps existed, killing the whole upgrade.
    final created = AppDatabase(NativeDatabase(file));
    await created.customStatement('DROP TABLE translations_table');
    await created.customStatement('DROP TABLE tag_dictionary_table');
    await created.customStatement('PRAGMA user_version = 10');
    await created.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    expect(await indexNames(db), containsAll(hotPathIndexes));
  });

  test('the v14 upgrade drops the query storage table', () async {
    final dir = await Directory.systemTemp.createTemp('e1547-migration-test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}db.sqlite');

    // Create the current schema, then rewind to the v13 state: recreate
    // the table and indexes the v14 upgrade drops, so reopening walks the
    // 13 -> 14 step of a real upgrade.
    final created = AppDatabase(NativeDatabase(file));
    await created.customStatement('''
      CREATE TABLE query_storage_table (
        key TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        duration INTEGER,
        expires_at INTEGER
      )
    ''');
    await created.customStatement(
      'CREATE INDEX query_storage_created_at '
      'ON query_storage_table (created_at)',
    );
    await created.customStatement(
      'CREATE INDEX query_storage_expires_at '
      'ON query_storage_table (expires_at)',
    );
    await created.customStatement('PRAGMA user_version = 13');
    await created.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();

    final leftover = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type IN ('table', 'index') "
          "AND name LIKE 'query_storage_%'",
        )
        .get();
    expect(leftover, isEmpty);
  });
}
