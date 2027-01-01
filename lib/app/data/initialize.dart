import 'dart:async';
import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

export 'package:e1547/logs/logs.dart' show LogErrors, Logs;
export 'package:e1547/settings/settings.dart' show AppInfo;
export 'package:window_manager/window_manager.dart' show WindowManager;

/// Initializes an AppInfo with default production values.
Future<void> initializeAppInfo() => AppInfo.initializePlatform(
  developer: 'binaryfloof',
  github: 'purrfecto114-lgtm/e1547_plus',
  discord: 'MRwKGqfmUz',
  website: 'e1547.clynamic.net',
  kofi: 'binaryfloof',
  email: 'support@clynamic.net',
  forumTopicId: 25854,
);

Future<String> getTemporaryAppDirectory() => getTemporaryDirectory().then(
  (dir) => join(dir.path, AppInfo.instance.appName),
);

Future<String> getAppDatabasePath() =>
    getApplicationSupportDirectory().then((dir) => join(dir.path, 'app.db'));

/// How many recent log files the startup sweep keeps.
///
/// The threshold and the sublist below derive from this one constant;
/// they used to drift apart (clean above 50, keep 10), which let the
/// directory grow in between instead of trimming steadily.
const int maxLogFiles = 10;

final Logger _frameworkLogger = Logger('Flutter');

/// Initializes the logger used by the app with default production values.
Future<Logs> initializeLogger({
  String? path,
  String? postfix,
  List<LogPrinter>? printers,
  LogLevel? level,
}) async {
  setLogLevel(level ?? verboseLogLevel(verbose: false));
  path ??= await getTemporaryAppDirectory();

  final logFile = createLogFile(path, postfix);
  final logs = Logs(
    printers: [
      ...?printers,
      JsonLogPrinter(logFile),
      const ConsoleLogPrinter(),
    ],
  );

  logs.connect();

  registerFlutterErrorHandler(
    (error, trace) =>
        _frameworkLogger.error('Uncaught framework error', null, error, trace),
  );
  return logs;
}

LogLevel verboseLogLevel({required bool verbose}) {
  if (verbose) return LogLevel.trace;
  return kDebugMode ? LogLevel.debug : LogLevel.info;
}

File createLogFile(String directoryPath, String? postfix) {
  File logFile = File(
    join(
      directoryPath,
      '${logFileDateFormat.format(DateTime.now())}${postfix != null ? '.$postfix' : ''}$logFileExtension',
    ),
  );

  Directory dir = Directory(directoryPath);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }
  List<({File file, DateTime date})> logFiles = [];
  // A name without a parseable timestamp hides its file from the logs page;
  // the modification date is the only age such a file has for the sweep.
  List<File> undatedFiles = [];
  for (final entity in dir.listSync().whereType<File>()) {
    if (!entity.path.endsWith(logFileExtension)) continue;
    try {
      logFiles.add((file: entity, date: LogFileInfo.parse(entity.path).date));
    } on FormatException {
      undatedFiles.add(entity);
    }
  }

  logFiles.sort((a, b) => b.date.compareTo(a.date));

  if (logFiles.length > maxLogFiles * 5) {
    // The oldest file the sweep keeps marks the retention horizon: an
    // undated file last written before it is as expired as the dated
    // files below. The file this run is about to write is never touched.
    final DateTime horizon = logFiles[maxLogFiles - 1].date;
    for (final File stale in undatedFiles) {
      if (stale.path == logFile.path) continue;
      try {
        if (stale.lastModifiedSync().isBefore(horizon)) stale.deleteSync();
      } on FileSystemException {
        continue;
      }
    }
    for (final old in logFiles.sublist(maxLogFiles)) {
      try {
        old.file.deleteSync();
      } on FileSystemException {
        continue;
      }
    }
  }

  return logFile;
}

/// Registers an error callback for uncaught exceptions and flutter errors.
void registerFlutterErrorHandler(
  void Function(Object error, StackTrace? trace) handler,
) {
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    handler(error, stack);
    return false;
  };
  FlutterError.onError = (details) => handler(details.exception, details.stack);
}

/// Initializes the storages used by the app with default production values.
Future<AppStorage> initializeAppStorage() async {
  final String temporaryFiles = await getTemporaryAppDirectory();
  await completeDbImport();
  // The bundled modern roots back every media and transfer request; load
  // them before the first page can fetch a thumbnail, so a device whose
  // system store predates the cdn hosts' current authority never falls
  // back to it at all.
  await loadTrustedRoots();
  final AppDatabase sqlite = AppDatabase(
    driftDatabase(
      name: 'app',
      native: const DriftNativeOptions(
        shareAcrossIsolates: true,
        databasePath: getAppDatabasePath,
      ),
    ),
  );
  await discardLegacyFileCache();
  final preferences = await SharedPreferences.getInstance();
  // The settings assemble through their bare constructor, which skips the
  // stored preference migrations; they run here, where the singleton is
  // created, so every reader sees migrated values.
  await Settings.migratePreferences(preferences);
  final Stream<ConnectionStatus> connections = apiHostConnectionStream(
    // The proxy is re-read every cycle: a proxy switched on after
    // boot was previously unreachable without a restart, and the
    // probe must cross it to see the hosts the way requests do.
    resolveProxy: () async {
      await resolveSystemProxy();
      return systemProxy.value;
    },
    // Connectivity answers for the host the active identity
    // browses. The old probe accepted any family host's DNS
    // answer, which reported "connected" forever to an e621
    // account behind a region block — e926 answered even as every
    // e621 request failed, so the offline banner never showed and
    // failed queries were never retried.
    activeHost: () async {
      final IdentityRepository identities = IdentityRepository(sqlite);
      final int id = preferences.getInt('identity') ?? 1;
      final Identity? identity = await (identities.select(
        identities.identitiesTable,
      )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
      if (identity != null) {
        return normalizeHostUrl(identity.host);
      }
      final Identity? fallback = (await identities.page(
        page: 1,
        limit: 1,
      )).singleOrNull;
      return fallback == null ? null : normalizeHostUrl(fallback.host);
    },
  );
  final CachedQuery queryCache = CachedQuery.asNewInstance()
    ..configFlutter(
      // A query's failure lives only in its state; the observer is what
      // gets it into the log, with the key that names the page.
      observers: const [QueryErrorObserver()],
      config: const GlobalQueryConfig(
        staleDuration: Duration(minutes: 5),
        refetchOnResume: false,
        // Transport failures retry briefly on their own: the disturbances
        // that read as offline are short (a proxy or VPN hop, the client
        // rebuild an identity switch triggers), and a refetch a few
        // hundred milliseconds later lands after the tunnel is back.
        // Server answers (4xx, 5xx) mean the request reached its host
        // and retrying would only repeat it.
        retryConfig: RetryConfig(
          maxRetries: 3,
          whenError: retryConnectionErrors,
        ),
        // Leaving refetchOnConnection at its default (true), so queries
        // with active listeners refetch when the network returns. The
        // stream below replaces the default example.com probe, which
        // reads as offline on the restricted networks this app's users
        // are often behind, leaving failed queries un-retried until a
        // manual pull.
      ),
      connectionStream: connections,
    );
  // The transition refetch above only fires when the probe stream flips
  // from disconnected to connected. A disturbance shorter than the
  // probe's period — switching accounts re-keys every identity-scoped
  // query and refetches at once, hopping VPNs tears the tunnel
  // mid-flight — never flips it, and the failed queries would hold
  // their offline verdict until a manual pull. The sweeper retries
  // them on every successful probe, so the next cycle after the
  // network settles clears the errors by itself.
  ConnectionErrorSweeper(cache: queryCache).attach(connections);
  return AppStorage(
    preferences: preferences,
    temporaryFiles: temporaryFiles,
    // TODO: query storage is disabled because a page of writes costs a frame
    queryCache: queryCache,
    sqlite: sqlite,
  );
}

/// The [RetryConfig.whenError] predicate of the global query config:
/// only transport failures retry, server answers do not.
FutureOr<bool> retryConnectionErrors(Object error, int attempt) =>
    isConnectionError(error);

Future<void> backfillOnboardingSeen(AppStorage storage) async {
  if (storage.preferences.getBool(onboardingSeenKey) ?? false) return;
  final identities = await IdentityRepository(storage.sqlite).all();
  final defaultHost = ClientFactory().createDefaultIdentity().host;
  final existing =
      identities.length > 1 ||
      identities.any((identity) => identity.host != defaultHost);
  if (existing) {
    await storage.preferences.setBool(onboardingSeenKey, true);
  }
}

Future<void> completeDbImport() async {
  // An encrypted export or import that died between writing the decrypted
  // database and its finally-cleanup leaves credential-bearing plaintext
  // in the temporary directory. Nothing else touches those names after
  // the run ends, so the boot sequence sweeps them before anything can
  // read them. The staged import candidate lives under a different name
  // in the database directory and is handled below.
  for (final String name in ['e1547_import.db', 'e1547_export.db']) {
    final String path = join(await getTemporaryAppDirectory(), name);
    for (final String suffix in ['', '-wal', '-shm', '-journal']) {
      final File leftover = File('$path$suffix');
      if (leftover.existsSync()) {
        await leftover.delete();
        Logger('Storage').warn('Swept a leftover temporary database');
      }
    }
  }
  final dbPath = await getAppDatabasePath();
  final newDbPath = await pendingImportPath();
  final markerPath = await pendingImportMarkerPath();
  final confirmPath = await pendingImportConfirmPath();
  final newDbFile = File(newDbPath);

  if (newDbFile.existsSync()) {
    // A staged import only takes over when the user consented to it:
    // validation alone is not consent. A crash or a dismissed dialog
    // before the restart leaves the candidate behind, and the boot
    // sequence then keeps the live database untouched.
    if (!await stagedImportConfirmed(newDbPath, markerPath, confirmPath)) {
      Logger('Storage').warn('Discarded an unconfirmed staged import');
      await discardStagedImport();
      return;
    }
    await swapDatabase(newDbFile, dbPath);
    // the markers served their purpose once the candidate is installed
    await discardStagedImport();
  }
}

/// Installs the staged import at [newDbFile] over the database at [dbPath],
/// keeping the previous database as one recoverable generation.
///
/// The old database first moves aside as `app.db.bak` (its journal
/// companions following), a stale journal next to the fresh file is
/// removed, and only then does the candidate take the live path. Should
/// the swap fail midway, the backup moves back, so the app keeps a
/// working database instead of none. The backup itself stays until the
/// next import replaces it; the backup rules keep it out of cloud backups.
Future<void> swapDatabase(File newDbFile, String dbPath) async {
  final logger = Logger('Storage');
  const companions = ['-wal', '-shm', '-journal'];
  final oldDbFile = File(dbPath);
  final backupPath = '$dbPath.bak';
  final backupFile = File(backupPath);
  // An earlier swap that died after renaming the live database aside
  // left the live path empty and the old generation sitting in .bak.
  // That backup is the only copy of the user's data, so it must survive
  // this install: the steps below may not touch it.
  final interrupted = !oldDbFile.existsSync() && backupFile.existsSync();
  try {
    if (!interrupted) {
      if (backupFile.existsSync()) await backupFile.delete();
      for (final suffix in companions) {
        final stale = File('$backupPath$suffix');
        if (stale.existsSync()) await stale.delete();
      }
      if (oldDbFile.existsSync()) {
        await oldDbFile.rename(backupPath);
        for (final suffix in companions) {
          final companion = File('$dbPath$suffix');
          if (!companion.existsSync()) continue;
          try {
            await companion.rename('$backupPath$suffix');
          } on FileSystemException {
            await companion.delete();
          }
        }
      }
    }
    for (final suffix in companions) {
      final stale = File('$dbPath$suffix');
      if (stale.existsSync()) await stale.delete();
    }
    try {
      await newDbFile.rename(dbPath);
    } on Exception {
      // Cross-directory renames can fail where a copy works.
      await newDbFile.copy(dbPath);
      await newDbFile.delete();
    }
  } on Exception catch (e, s) {
    // The swap failed midway: put the backup back so the app keeps a
    // working database instead of none, and leave the staged candidate
    // for discardStagedImport to clean up.
    // False only when the backup holding the user's only copy cannot move
    // back: the report below must not claim a restoration that did not
    // happen.
    bool restored = oldDbFile.existsSync() || !backupFile.existsSync();
    if (!restored) {
      try {
        await backupFile.rename(dbPath);
        for (final suffix in companions) {
          final companion = File('$backupPath$suffix');
          if (companion.existsSync()) {
            try {
              await companion.rename('$dbPath$suffix');
            } on FileSystemException {
              await companion.delete();
            }
          }
        }
        restored = true;
      } on FileSystemException catch (restoreError, restoreStack) {
        // The backup is the only copy of the user's data; its failure to
        // move back is logged with its own cause, then the outcome below.
        logger.error(
          'Restoring the previous database failed',
          null,
          restoreError,
          restoreStack,
        );
      }
    }
    // The import is discarded either way, so the user's import is lost:
    // that is an error, not a warning.
    logger.error(
      restored
          ? 'Staged import install failed; previous database restored, import discarded'
          : 'Staged import install failed; the previous database could not be restored',
      null,
      e,
      s,
    );
  }
}

/// Reads `PRAGMA user_version` (header offset 60, big endian) without
/// opening the database. Returns null if [path] is not a SQLite file.
Future<int?> readSqliteUserVersion(String path) async {
  final file = File(path);
  if (!file.existsSync()) return null;
  final handle = await file.open();
  try {
    final header = await handle.read(64);
    if (header.length < 64) return null;
    if (String.fromCharCodes(header.take(15)) != 'SQLite format 3') return null;
    // getUint32 reads big endian by default, which is the SQLite format.
    return ByteData.sublistView(header, 60, 64).getUint32(0);
  } finally {
    await handle.close();
  }
}

const MethodChannel _storageChannel = MethodChannel('e1547/storage');

Future<void> excludeFileFromBackup(String path) async {
  if (!Platform.isIOS) return;
  try {
    await _storageChannel.invokeMethod('excludeFromBackup', {'path': path});
  } on PlatformException catch (e, s) {
    Logger(
      'Storage',
    ).warn('Failed to exclude file from backup', {'path': path}, e, s);
  } on MissingPluginException {
    // platform without the handler; nothing to do
  }
}

/// Excludes the standard-defaults plist (the lock pin hash and its
/// backoff counters) from OS backups, closing the gap the database
/// family never had on iOS. A missing plist (nothing written yet) is a
/// no-op on the handler side.
Future<void> excludePreferencesFromBackup() async {
  if (!Platform.isIOS) return;
  try {
    await _storageChannel.invokeMethod('excludePreferencesFromBackup');
  } on PlatformException catch (e, s) {
    Logger(
      'Storage',
    ).warn('Failed to exclude preferences from backup', {}, e, s);
  } on MissingPluginException {
    // platform without the handler; nothing to do
  }
}

/// Excludes the database and its sidecar/staging files from OS backups.
///
/// The backup generation an import leaves behind (app.db.bak) carries the
/// same credentials as the live database, so it is excluded just the same;
/// the android backup rules name it in their xml.
Future<void> excludeDatabaseFromBackup() async {
  final dbPath = await getAppDatabasePath();
  for (final suffix in [
    '',
    '-journal',
    '-wal',
    '-shm',
    '.new',
    '.new-journal',
    '.new-wal',
    '.new-shm',
    '.bak',
    '.bak-journal',
    '.bak-wal',
    '.bak-shm',
  ]) {
    final file = File('$dbPath$suffix');
    if (file.existsSync()) await excludeFileFromBackup(file.path);
  }
}

/// Returns an initialized WindowManager or null the current Platform is unsupported.
Future<WindowManager?> initializeWindowManager() async {
  if ([Platform.isWindows, Platform.isLinux, Platform.isMacOS].any((e) => e)) {
    WindowManager manager = WindowManager.instance;
    await manager.ensureInitialized();
    return manager;
  }
  return null;
}
