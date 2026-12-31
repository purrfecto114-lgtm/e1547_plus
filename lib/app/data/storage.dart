import 'package:drift/drift.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/history/history.dart';
import 'package:e1547/identity/data/database.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/task/task.dart';
import 'package:e1547/traits/traits.dart';
import 'package:notified_preferences/notified_preferences.dart';

// ignore: always_use_package_imports
import 'storage.drift.dart';

/// The cascade triggers that keep the identity-bound tables consistent
/// when an identity row is deleted.
///
/// The association tables reference identities with NO ACTION, so the
/// triggers carry the deletion: dropping a follow/history/task row makes
/// its CASCADE association row disappear, which is what lets the identity
/// delete satisfy NO ACTION. database_porter.dart rebuilds these after
/// sanitizing an import, which is why this string has to stay public.
const String identityCascadeTriggers = '''
    CREATE TRIGGER delete_identity_follows
    AFTER DELETE ON identities_table
    BEGIN
        DELETE FROM follows_table
        WHERE id IN (SELECT follow FROM follows_identities_table WHERE identity = OLD.id);
    END;
    CREATE TRIGGER delete_identity_histories
    AFTER DELETE ON identities_table
    BEGIN
        DELETE FROM histories_table
        WHERE id IN (SELECT history FROM histories_identities_table WHERE identity = OLD.id);
    END;
    CREATE TRIGGER delete_identity_tasks
    AFTER DELETE ON identities_table
    BEGIN
        DELETE FROM tasks_table
        WHERE id IN (SELECT task FROM tasks_identities_table WHERE identity = OLD.id);
    END;
''';

@DriftDatabase(
  tables: [
    IdentitiesTable,
    TraitsTable,
    HistoriesTable,
    HistoriesIdentitiesTable,
    FollowsTable,
    FollowsIdentitiesTable,
    TasksTable,
    TasksIdentitiesTable,
    QueryStorageTable,
    FileCacheTable,
    TranslationsTable,
    TagDictionaryTable,
  ],
)
class AppDatabase extends $AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) {
      return m.createAll().then((_) async {
        await customStatement(identityCascadeTriggers);
      });
    },
    onUpgrade: (m, from, to) async {
      // The stale-translation sweep below must run after the v11 block
      // creates translations_table: databases upgrading straight from
      // v10 or older do not have the table yet, and the sweep used to
      // kill their entire upgrade before it started.
      if (from < 4) {
        await customStatement('''
              DELETE FROM identities_table
              WHERE type != 'e621';
              ''');
        await m.alterTable(TableMigration(identitiesTable));
        await m.alterTable(
          TableMigration(
            traitsTable,
            newColumns: [traitsTable.userId, traitsTable.perPage],
          ),
        );
      }
      if (from < 5) {
        await m.alterTable(
          TableMigration(
            traitsTable,
            newColumns: [traitsTable.writeHistory, traitsTable.trimHistory],
          ),
        );
      }
      if (from < 6) {
        final existing = await customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'tasks_table'",
        ).get();
        if (existing.isEmpty) {
          await m.createTable(tasksTable);
          await m.createTable(tasksIdentitiesTable);
          await customStatement('''
                CREATE TRIGGER delete_identity_tasks
                AFTER DELETE ON identities_table
                BEGIN
                    DELETE FROM tasks_table
                    WHERE id IN (SELECT task FROM tasks_identities_table WHERE identity = OLD.id);
                END;
              ''');
        }
      }
      if (from >= 6 && from < 7) {
        await m.addColumn(tasksTable, tasksTable.metadata);
      }
      if (from < 8) {
        await m.createTable(queryStorageTable);
      }
      if (from < 9) {
        await m.createTable(fileCacheTable);
        // createTable does not create indexes, unlike createAll.
        await m.create(fileCacheLookup);
        await m.create(fileCacheTouched);
      }
      if (from < 10) {
        // History queries order, range-filter and trim by visitedAt, so
        // an index keeps them from scanning the whole table. Written by
        // hand instead of m.create, because the generated index objects
        // are only available after the next build run.
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_history_visited_at '
          'ON histories_table (visited_at)',
        );
      }
      if (from < 11) {
        // The translation caches are filled on demand and their loss
        // costs a request, not data. createTable does not create the
        // indexes, unlike createAll, so they are written by hand.
        await m.createTable(translationsTable);
        await m.createTable(tagDictionaryTable);
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS translation_lookup '
          'ON translations_table (service, target, source)',
        );
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS tag_dictionary_lookup '
          'ON tag_dictionary_table (language, tag)',
        );
      }
      if (from < 12) {
        // The placeholder runes the engines mangle (issue #59: the
        // closing rune answers as the opening one, a pair answers
        // displaced from its content) left cached translations with
        // empty container pairs — the bare frame, its text outside —
        // and with stray private-use runes the older restores kept.
        // A cached row bypasses the restore on every read, so the
        // only way a reader stops seeing one is a re-translation,
        // which starts by forgetting the row.
        await customStatement('''
              DELETE FROM translations_table
              WHERE translation LIKE '%' || char(57344) || '%'
                 OR translation LIKE '%' || char(57345) || '%'
                 OR replace(translation, ' ', '') LIKE '%[quote][/quote]%'
                 OR replace(translation, ' ', '') LIKE '%[spoiler][/spoiler]%'
                 OR replace(translation, ' ', '') LIKE '%[spoilers][/spoilers]%'
                 OR replace(translation, ' ', '') LIKE '%[section][/section]%'
                 OR replace(translation, ' ', '') LIKE '%[code][/code]%';
              ''');
      }
      if (from < 13) {
        // The hot query paths — query-storage eviction and expiry,
        // task queueing, deduplication and claiming, follow lookups —
        // sort or range-filter their tables, so indexes keep them from
        // scanning on every write. Written by hand instead of m.create,
        // because the generated index objects are only available after
        // the next build run.
        await customStatement(
          'CREATE INDEX IF NOT EXISTS query_storage_created_at '
          'ON query_storage_table (created_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS query_storage_expires_at '
          'ON query_storage_table (expires_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS tasks_post_action_status '
          'ON tasks_table (post_id, action, status)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS tasks_status_created_at '
          'ON tasks_table (status, created_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS follows_tags '
          'ON follows_table (tags)',
        );
      }
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Holds various databases for the app.
class AppStorage {
  const AppStorage({
    required this.preferences,
    required this.temporaryFiles,
    required this.queryCache,
    required this.sqlite,
  });

  final SharedPreferences preferences;
  final String temporaryFiles;
  final CachedQuery queryCache;
  final AppDatabase sqlite;

  Future<void> close() async {
    queryCache.deleteCache();
    await sqlite.close();
  }
}
