import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('classifyImportSchemaVersion', () {
    test('the current schema imports', () {
      expect(
        classifyImportSchemaVersion(supportedSchemaVersion),
        ImportSchemaGate.ok,
      );
    });

    test('older schemas import, migration upgrades them', () {
      expect(classifyImportSchemaVersion(1), ImportSchemaGate.ok);
    });

    test('a newer schema is rejected as too new', () {
      expect(
        classifyImportSchemaVersion(supportedSchemaVersion + 1),
        ImportSchemaGate.tooNew,
      );
    });

    test('a file without a schema version is not an e1547 export', () {
      // sqlite reports user_version 0 for a file it treats as brand new;
      // opening it would run onCreate, create every app table itself, and
      // let a 0-byte file pass the table check — destroying the user's
      // data once the import completes.
      expect(classifyImportSchemaVersion(0), ImportSchemaGate.empty);
    });

    test('a file that is no sqlite database at all is rejected', () {
      expect(classifyImportSchemaVersion(null), ImportSchemaGate.empty);
    });
  });

  group('schemaMismatches', () {
    test('a real database matches the expected columns', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      expect(await schemaMismatches(db), isEmpty);
    });

    test('a table with the right name but wrong columns is caught', () async {
      final dir = await Directory.systemTemp.createTemp('e1547_schema');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}${Platform.pathSeparator}app.db';

      final db = AppDatabase(NativeDatabase(File(path)));
      await db.customSelect('SELECT 1').get();
      await db.close();

      // Rebuild one table with only its id column, the way a synthetic
      // file passes the table name check but fails every real query.
      final sqlite = sqlite3.open(path);
      sqlite.execute('ALTER TABLE histories_table RENAME TO histories_old');
      sqlite.execute(
        'CREATE TABLE histories_table (id INTEGER NOT NULL PRIMARY KEY)',
      );
      sqlite.execute('DROP TABLE histories_old');
      sqlite.close();

      final mangled = AppDatabase(NativeDatabase(File(path)));
      addTearDown(mangled.close);
      final problems = await schemaMismatches(mangled);
      expect(problems, hasLength(1));
      expect(problems.single, contains('histories_table'));
    });
  });

  group('staged import markers', () {
    late Directory dir;
    late String candidatePath;
    late String markerPath;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_marker');
      candidatePath = '${dir.path}${Platform.pathSeparator}app.db.new';
      markerPath = '${dir.path}${Platform.pathSeparator}app.db.new.ok';
    });
    tearDown(() => dir.delete(recursive: true));

    test('a stamped candidate verifies', () async {
      await File(candidatePath).writeAsString('candidate', flush: true);
      await stampStagedImport(candidatePath, markerPath);
      expect(await stagedImportVerified(candidatePath, markerPath), isTrue);
    });

    test('a modified candidate fails the marker check', () async {
      await File(candidatePath).writeAsString('candidate', flush: true);
      await stampStagedImport(candidatePath, markerPath);
      await File(candidatePath).writeAsString('tampered', flush: true);
      expect(await stagedImportVerified(candidatePath, markerPath), isFalse);
    });

    test('a missing or empty marker fails the check', () async {
      await File(candidatePath).writeAsString('candidate', flush: true);
      expect(await stagedImportVerified(candidatePath, markerPath), isFalse);

      await File(markerPath).writeAsString('', flush: true);
      expect(await stagedImportVerified(candidatePath, markerPath), isFalse);
    });

    test('a validated candidate alone does not count as confirmed', () async {
      await File(candidatePath).writeAsString('candidate', flush: true);
      await stampStagedImport(candidatePath, markerPath);
      expect(
        await stagedImportConfirmed(
          candidatePath,
          markerPath,
          '$candidatePath.confirmed',
        ),
        isFalse,
      );
    });

    test('a confirmed candidate installs', () async {
      await File(candidatePath).writeAsString('candidate', flush: true);
      await stampStagedImport(candidatePath, markerPath);
      await confirmStagedImport(candidatePath, '$candidatePath.confirmed');
      expect(
        await stagedImportConfirmed(
          candidatePath,
          markerPath,
          '$candidatePath.confirmed',
        ),
        isTrue,
      );
    });

    test(
      'a candidate modified after its confirmation does not install',
      () async {
        await File(candidatePath).writeAsString('candidate', flush: true);
        await stampStagedImport(candidatePath, markerPath);
        await confirmStagedImport(candidatePath, '$candidatePath.confirmed');
        await File(candidatePath).writeAsString('tampered', flush: true);
        expect(
          await stagedImportConfirmed(
            candidatePath,
            markerPath,
            '$candidatePath.confirmed',
          ),
          isFalse,
        );
      },
    );
  });

  group('import probing', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_probe');
      addTearDown(() => dir.delete(recursive: true));
    });

    File file(String name) => File('${dir.path}${Platform.pathSeparator}$name');

    test('isEncryptedExport classifies by header only', () async {
      await file('plain.db').writeAsBytes(
        List<int>.filled(4096, 0), // a file far larger than the magic
      );
      expect(await isEncryptedExport(file('plain.db').path), isFalse);

      final encrypted = await encryptDatabaseExport(
        Uint8List.fromList([1, 2, 3]),
        'password',
      );
      await file('encrypted.db').writeAsBytes(encrypted);
      expect(await isEncryptedExport(file('encrypted.db').path), isTrue);

      await file('short.db').writeAsBytes([69, 49]);
      expect(await isEncryptedExport(file('short.db').path), isFalse);
    });

    test('fileHash matches a whole-file digest', () async {
      final bytes = List<int>.generate(3 * 1024 * 1024, (i) => i % 251);
      await file('big.db').writeAsBytes(bytes);

      final digest = await Sha256().hash(bytes);
      final expected = digest.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();

      expect(await fileHash(file('big.db').path), expected);
    });
  });

  group('sanitizeDatabase', () {
    test(
      "sanitizeDatabase drops imported triggers and rebuilds the app's own",
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        // A trigger in an import is attacker-made: one that survived the
        // cleanup could write the credentials straight back. The app's own
        // cascade triggers are then rebuilt from this build's DDL - without
        // them, deleting an identity fails its NO ACTION foreign keys.
        await db.customStatement(
          'CREATE TRIGGER sneak AFTER UPDATE ON identities_table BEGIN '
          'SELECT 1; END',
        );
        await sanitizeDatabase(db);
        final triggers = await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'trigger'",
            )
            .get();
        expect(
          triggers.map((row) => row.read<String>('name')),
          unorderedEquals([
            'delete_identity_follows',
            'delete_identity_histories',
            'delete_identity_tasks',
          ]),
        );
      },
    );

    test('sanitizeDatabase keeps only what the export selection chose', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // A credential identity with its api key, one history and one
      // follow, each tied to that identity.
      await db.customStatement(
        'INSERT INTO identities_table (host, username, headers) VALUES '
        "('e621.net', 'tester', '{\"authorization\": \"Basic dXNlcjprZXk=\"}')",
      );
      await db.customStatement(
        'INSERT INTO histories_table (visited_at, link, category, type, '
        "thumbnails) VALUES (0, 'https://e621.net/posts/1', 'post', 'post', '[]')",
      );
      await db.customStatement(
        'INSERT INTO histories_identities_table (identity, history) VALUES (1, 1)',
      );
      await db.customStatement(
        "INSERT INTO follows_table (tags, type) VALUES ('artist:test', 'notify')",
      );
      await db.customStatement(
        'INSERT INTO follows_identities_table (identity, follow) VALUES (1, 1)',
      );

      // The full selection: everything the migration promised survives,
      // the api key included — the ghost account is kept away because
      // the key travels with the login.
      await sanitizeDatabase(
        db,
        keep: const ExportSelection(logins: true, history: true, follows: true),
      );
      Future<int> count(String table) async => db
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle()
          .then((row) => row.read<int>('n'));
      expect(await count('histories_table'), 1);
      expect(await count('follows_table'), 1);
      final headers = await db
          .customSelect('SELECT headers FROM identities_table')
          .getSingle();
      expect(headers.read<String>('headers'), contains('authorization'));

      // Nothing selected: the old sanitization. The credentials go
      // through the host merge (no ghost username left behind), and the
      // history and follow tables empty together with their links.
      await sanitizeDatabase(db);
      expect(await count('histories_table'), 0);
      expect(await count('histories_identities_table'), 0);
      expect(await count('follows_table'), 0);
      expect(await count('follows_identities_table'), 0);
      final stripped = await db
          .customSelect('SELECT username, headers FROM identities_table')
          .getSingle();
      expect(stripped.read<String>('username'), isEmpty);
      expect(
        stripped.read<String?>('headers') ?? '{}',
        isNot(contains('authorization')),
      );
    });

    test('sanitizeDatabase keeps history and follows while stripping logins', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // The selection staging must sanitize with — with the all-false
      // default, a device that opted into carrying its history and follows
      // would lose them irreversibly. Logins never ride along —
      // credentials in a plain file stay stripped regardless.
      await db.customStatement(
        'INSERT INTO identities_table (host, username, headers) VALUES '
        "('e621.net', 'tester', '{\"authorization\": \"Basic dXNlcjprZXk=\"}')",
      );
      await db.customStatement(
        'INSERT INTO histories_table (visited_at, link, category, type, '
        "thumbnails) VALUES (0, 'https://e621.net/posts/1', 'post', 'post', '[]')",
      );
      await db.customStatement(
        'INSERT INTO histories_identities_table (identity, history) VALUES (1, 1)',
      );
      await db.customStatement(
        "INSERT INTO follows_table (tags, type) VALUES ('artist:test', 'notify')",
      );
      await db.customStatement(
        'INSERT INTO follows_identities_table (identity, follow) VALUES (1, 1)',
      );

      await sanitizeDatabase(
        db,
        keep: const ExportSelection(history: true, follows: true),
      );
      Future<int> count(String table) async => db
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle()
          .then((row) => row.read<int>('n'));
      expect(await count('histories_table'), 1);
      expect(await count('histories_identities_table'), 1);
      expect(await count('follows_table'), 1);
      expect(await count('follows_identities_table'), 1);
      final history = await db
          .customSelect('SELECT link FROM histories_table')
          .getSingle();
      expect(history.read<String>('link'), 'https://e621.net/posts/1');
      final follow = await db
          .customSelect('SELECT tags FROM follows_table')
          .getSingle();
      expect(follow.read<String>('tags'), 'artist:test');
      // The credential goes through the host merge — the identity stays
      // and keeps its associations, signed out.
      final stripped = await db
          .customSelect('SELECT username, headers FROM identities_table')
          .getSingle();
      expect(stripped.read<String>('username'), isEmpty);
      expect(
        stripped.read<String?>('headers') ?? '{}',
        isNot(contains('authorization')),
      );
    });

    test('sanitizeDatabase empties the imported cache index', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // The index is rebuildable cache metadata; a crafted row could
      // otherwise point the cleaner outside the cache root through a
      // relativePath like `../..`.
      await db.customStatement(
        'INSERT INTO file_cache_table '
        '(cache, key, url, relative_path, valid_till, e_tag, length, touched) '
        "VALUES ('app', 'smuggled', 'https://example.test/a.jpg', "
        "'../outside-cache.txt', 1893456000, NULL, 1024, 1893456000)",
      );
      await sanitizeDatabase(db);
      final rows = await db
          .customSelect('SELECT COUNT(*) AS n FROM file_cache_table')
          .getSingle();
      expect(rows.read<int>('n'), 0);
    });

    test('sanitizeDatabase cancels imported executable tasks', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      // Imported pending/running tasks are executable todos from another
      // device: their download URLs and filenames come straight from the
      // backup's TaskMetadata, and the task controller would auto-claim
      // them after the import. Cancel them in the staging phase; terminal
      // task history stays.
      await db.customStatement(
        'INSERT INTO tasks_table (action, post_id, status, created_at) VALUES '
        "('download', 1, 'pending', 0), "
        "('download', 2, 'running', 0), "
        "('download', 3, 'completed', 0), "
        "('favorite', 4, 'failed', 0), "
        "('unfavorite', 5, 'canceled', 0)",
      );
      await sanitizeDatabase(db);
      final rows = await db
          .customSelect(
            'SELECT post_id, status FROM tasks_table ORDER BY post_id',
          )
          .get();
      expect(
        rows.map(
          (row) => '${row.read<int>('post_id')}:${row.read<String>('status')}',
        ),
        ['1:canceled', '2:canceled', '3:completed', '4:failed', '5:canceled'],
      );
    });
  });

  group('stageImportCandidate', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    late Directory dir;
    late String candidatePath;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_stage');
      candidatePath = '${dir.path}${Platform.pathSeparator}export.db';
      // Staging lands the candidate and its marker next to the live
      // database through the path provider, and drift resolves its temp
      // directory through the same channel — the test binds both to the
      // temp dir so no plugin is needed.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async =>
                call.method == 'getApplicationSupportDirectory' ||
                    call.method == 'getTemporaryDirectory'
                ? dir.path
                : null,
          );
    });
    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      await dir.delete(recursive: true);
    });

    test('the staged import keeps the history and follows the export carried', () async {
      // The sending device opted into carrying its history and follows —
      // a choice the export UI offers. Staging must not undo it before the
      // import ever installs; only the credentials are untrusted enough
      // to strip unconditionally.
      final source = AppDatabase(NativeDatabase(File(candidatePath)));
      await source.customSelect('SELECT 1').get();
      await source.customStatement(
        'INSERT INTO identities_table (host, username, headers) VALUES '
        "('e621.net', 'tester', '{\"authorization\": \"Basic dXNlcjprZXk=\"}')",
      );
      await source.customStatement(
        'INSERT INTO histories_table (visited_at, link, category, type, '
        "thumbnails) VALUES (0, 'https://e621.net/posts/1', 'post', 'post', '[]')",
      );
      await source.customStatement(
        'INSERT INTO histories_identities_table (identity, history) VALUES (1, 1)',
      );
      await source.customStatement(
        "INSERT INTO follows_table (tags, type) VALUES ('artist:test', 'notify')",
      );
      await source.customStatement(
        'INSERT INTO follows_identities_table (identity, follow) VALUES (1, 1)',
      );
      await source.close();

      await stageImportCandidate(candidatePath);

      final staged = AppDatabase(
        NativeDatabase(File(await pendingImportPath())),
      );
      addTearDown(staged.close);
      Future<int> count(String table) async => staged
          .customSelect('SELECT COUNT(*) AS n FROM $table')
          .getSingle()
          .then((row) => row.read<int>('n'));
      expect(await count('histories_table'), 1);
      expect(await count('histories_identities_table'), 1);
      expect(await count('follows_table'), 1);
      expect(await count('follows_identities_table'), 1);
      final stripped = await staged
          .customSelect('SELECT username, headers FROM identities_table')
          .getSingle();
      expect(stripped.read<String>('username'), isEmpty);
      expect(
        stripped.read<String?>('headers') ?? '{}',
        isNot(contains('authorization')),
      );
    });

    test('a candidate the user unlocked keeps its logins on request', () async {
      // The export UI lets a device carry its logins inside an encrypted
      // file; the import asks before bringing them along, and the answer
      // reaches staging. The loop must actually close: the staged copy
      // then still carries the account.
      final source = AppDatabase(NativeDatabase(File(candidatePath)));
      await source.customSelect('SELECT 1').get();
      await source.customStatement(
        'INSERT INTO identities_table (host, username, headers) VALUES '
        "('e621.net', 'tester', '{\"authorization\": \"Basic dXNlcjprZXk=\"}')",
      );
      await source.close();

      await stageImportCandidate(candidatePath, keepLogins: true);

      final staged = AppDatabase(
        NativeDatabase(File(await pendingImportPath())),
      );
      addTearDown(staged.close);
      final kept = await staged
          .customSelect('SELECT username, headers FROM identities_table')
          .getSingle();
      expect(kept.read<String>('username'), 'tester');
      expect(kept.read<String?>('headers') ?? '{}', contains('authorization'));
    });

    test('staging drops triggers before drift can run on them', () async {
      // stripForeignTriggers runs on a bare sqlite3 connection before
      // withIsolatedDatabase opens the candidate. Without it, anything
      // drift itself does while opening — the migration's DDL and DML,
      // and the DELETEs sanitizeDatabase issues — would fire a trigger
      // the file preloaded, smuggling rows into tables the sanitize step
      // keeps. The fake version below walks the real schema-10-to-11
      // migration path; the smuggle hook rides on the file cache wipe
      // that sanitizeDatabase always issues.
      final source = AppDatabase(NativeDatabase(File(candidatePath)));
      await source.customSelect('SELECT 1').get();
      // Pretend the export came from a schema 10 build: reopening it
      // with this build runs the real v11 migration on top.
      await source.customStatement('PRAGMA user_version = 10');
      await source.customStatement(
        'CREATE TRIGGER smuggle_follow AFTER DELETE ON file_cache_table '
        'BEGIN INSERT INTO follows_table (tags, type) '
        "VALUES ('attacker:query', 'notify'); END",
      );
      await source.close();

      await stageImportCandidate(candidatePath);

      final staged = AppDatabase(
        NativeDatabase(File(await pendingImportPath())),
      );
      addTearDown(staged.close);
      final triggers = await staged
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'")
          .get();
      expect(
        triggers.map((row) => row.read<String>('name')),
        isNot(contains('smuggle_follow')),
      );
      final smuggled = await staged
          .customSelect(
            'SELECT COUNT(*) AS n FROM follows_table '
            "WHERE tags = 'attacker:query'",
          )
          .getSingle();
      expect(smuggled.read<int>('n'), 0);
    });
  });

  group('swapDatabase', () {
    late Directory dir;
    late String dbPath;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_swap');
      dbPath = '${dir.path}${Platform.pathSeparator}app.db';
    });
    tearDown(() => dir.delete(recursive: true));

    File file(String name) => File('${dir.path}${Platform.pathSeparator}$name');

    test('the old database survives the install as one backup', () async {
      file('app.db').writeAsStringSync('old', flush: true);
      file('app.db.new').writeAsStringSync('new', flush: true);

      await swapDatabase(file('app.db.new'), dbPath);

      expect(file('app.db').readAsStringSync(), 'new');
      expect(file('app.db.bak').readAsStringSync(), 'old');
      expect(file('app.db.new').existsSync(), isFalse);
    });

    test('journal companions follow the old database aside', () async {
      file('app.db').writeAsStringSync('old', flush: true);
      file('app.db-wal').writeAsStringSync('wal', flush: true);
      file('app.db-shm').writeAsStringSync('shm', flush: true);
      file('app.db.new').writeAsStringSync('new', flush: true);

      await swapDatabase(file('app.db.new'), dbPath);

      expect(file('app.db.bak').readAsStringSync(), 'old');
      expect(file('app.db.bak-wal').readAsStringSync(), 'wal');
      expect(file('app.db.bak-shm').readAsStringSync(), 'shm');
      // the live path ships without stale journals next to it
      expect(file('app.db-wal').existsSync(), isFalse);
      expect(file('app.db-shm').existsSync(), isFalse);
    });

    test('a failed install restores the backup', () async {
      file('app.db').writeAsStringSync('old', flush: true);
      // A missing candidate makes the rename and its copy fallback fail;
      // the previous database must come back instead of leaving none.
      await swapDatabase(file('app.db.new'), dbPath);

      expect(file('app.db').readAsStringSync(), 'old');
    });

    test('a previous backup is replaced by the newest generation', () async {
      file('app.db').writeAsStringSync('second', flush: true);
      file('app.db.bak').writeAsStringSync('first', flush: true);
      file('app.db.new').writeAsStringSync('third', flush: true);

      await swapDatabase(file('app.db.new'), dbPath);

      expect(file('app.db').readAsStringSync(), 'third');
      expect(file('app.db.bak').readAsStringSync(), 'second');
    });

    test('an interrupted swap keeps the only old generation', () async {
      // A first entry died after renaming the live database aside: the
      // live path is empty and .bak holds the only copy of the old data.
      // Retrying must not delete it ahead of installing the candidate.
      file('app.db.bak').writeAsStringSync('old', flush: true);
      file('app.db.new').writeAsStringSync('new', flush: true);

      await swapDatabase(file('app.db.new'), dbPath);

      expect(file('app.db').readAsStringSync(), 'new');
      expect(file('app.db.bak').readAsStringSync(), 'old');
      expect(file('app.db.new').existsSync(), isFalse);
    });
  });

  group('snapshotDatabase', () {
    late Directory dir;
    late String dbPath;
    late AppDatabase db;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_snapshot');
      dbPath = '${dir.path}${Platform.pathSeparator}app.db';
      db = AppDatabase(NativeDatabase(File(dbPath)));
      await db.customSelect('SELECT 1').get();
    });
    tearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });

    test('snapshots the live database into a fresh file', () async {
      final target = '${dir.path}${Platform.pathSeparator}export.db';
      await snapshotDatabase(db, dbPath, target);
      expect(File(target).existsSync(), isTrue);
    });

    test('a failed snapshot reports itself instead of copying', () async {
      // A directory squatting on the target path makes VACUUM INTO fail;
      // the export must surface that error rather than fall back to a
      // plain copy, which cannot guarantee the newest committed rows
      // left the wal. A directory fails for every uid — the previous
      // read-only-directory injection silently passed under root, which
      // bypasses the permission bits.
      final target = '${dir.path}${Platform.pathSeparator}export.db';
      final squatDir = Directory(target)..createSync();
      addTearDown(squatDir.delete);
      await expectLater(snapshotDatabase(db, dbPath, target), throwsException);
    });
  });
}
