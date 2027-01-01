import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/logs/logs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

final Logger _logger = Logger('MediaCache');

const String fileCacheKey = DefaultCacheManager.key;

/// A [CacheManager] that closes the [Dio] it downloads through.
///
/// The media client has no credentials to send (see [createMediaDio]), so
/// its lifecycle is the cache's own: disposing the manager releases the
/// connection pool instead of leaking it per identity switch.
class MediaCacheManager extends CacheManager {
  MediaCacheManager._(this._dio, this._storage, super.config);

  final Dio _dio;
  final DriftFileCacheStorage _storage;

  Listenable? _budgetSource;
  VoidCallback? _budgetListener;

  /// Subscribes the cache to the user's cache size setting.
  ///
  /// Applies the current value at once and follows later changes, so a
  /// budget picked in the settings reaches the running cache without a
  /// restart. Unsubscribes itself again on [dispose].
  void bindBudget(ValueListenable<CacheSize> budget) {
    _budgetSource?.removeListener(_budgetListener!);
    _budgetListener = () => unawaited(_applyBudget(budget.value.maxBytes));
    budget.addListener(_budgetListener!);
    _budgetSource = budget;
    unawaited(_applyBudget(budget.value.maxBytes));
  }

  /// Applies a budget nobody waits on: a trim that fails (a store the OS
  /// wiped, see [DriftFileCacheStorage]) is on record and otherwise
  /// dropped, since there is no caller left to tell.
  Future<void> _applyBudget(int maxBytes) {
    return updateBudget(maxBytes).catchError((Object e, StackTrace s) {
      _logger.warn(
        'Cache budget could not be applied',
        {'max_bytes': maxBytes},
        e,
        s,
      );
    });
  }

  /// Retunes the cache's byte budget and frees the over-budget tail.
  ///
  /// The capacity queries read the budget at trim time, so a smaller
  /// budget also gives up the entries that no longer fit right away,
  /// instead of waiting for the store's next cleanup to notice.
  Future<void> updateBudget(int maxBytes) async {
    _storage.maxBytes = maxBytes;
    await trimToBudget();
  }

  /// Removes cache rows and files until the cache fits its budgets,
  /// mirroring the store's own cleanup: capacity first, least recently
  /// touched first, and the newest entry always kept.
  Future<void> trimToBudget() async {
    final removals = await _storage.getObjectsOverCapacity(
      config.maxNrOfCacheObjects,
    );
    if (removals.isEmpty) return;
    await Future.wait(
      removals.map((object) async {
        final file = await config.fileSystem.createFile(object.relativePath);
        // A file that vanished or refuses deletion loses only its
        // bytes; its row goes regardless, so the trim never stalls on
        // one stubborn entry.
        try {
          if (file.existsSync()) file.deleteSync();
        } on FileSystemException {
          // already gone or locked by the OS
        }
      }),
    );
    await _storage.deleteAll([for (final object in removals) object.id!]);
  }

  /// Whether [url] answers this cache's download channel.
  ///
  /// A one-shot reachability ask over the same transport the downloads
  /// ride: the answer separates a host the app cannot reach at all
  /// from one only a specific client stumbles on. A status is enough —
  /// even a refusal proves the round trip — while anything the
  /// transport throws means no.
  Future<bool> serves(String url) async {
    try {
      await _dio.head<void>(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return true;
    } on Object catch (e, s) {
      // The host and path only: a media url can carry signed access
      // parameters in its query.
      final Uri? uri = Uri.tryParse(url);
      _logger.warn(
        'Media channel probe failed',
        {'url': uri == null ? null : '${uri.host}${uri.path}'},
        e,
        s,
      );
      return false;
    }
  }

  @override
  Future<void> dispose() async {
    _budgetSource?.removeListener(_budgetListener!);
    _budgetSource = null;
    _budgetListener = null;
    // closing without cancelling hit the cronet engine's shutdown while
    // downloads were still running, which threw out of the dispose;
    // the shutdown also drains, so the engine closes behind them
    await _dio.shutdown();
    return super.dispose();
  }
}

MediaCacheManager createFileCache({
  required GeneratedDatabase database,
  Duration stalePeriod = const Duration(days: 7),
  // e621 originals are large; the old default of 2000 objects could pile
  // up gigabytes on old devices, filling their storage and inviting the
  // OS to wipe the cache directory altogether (see issue #178).
  int maxNrOfCacheObjects = 500,
  // A count-only budget still admits 500 large originals, so a byte
  // budget bounds the cache regardless of file sizes; entries are given
  // up least-recently-touched first.
  int maxCacheBytes = 1024 * 1024 * 1024,
  // Tests inject an in-memory file system: the real one builds its
  // directory through dart:io, whose events the fake test clock never
  // delivers, stalling every file-touching call mid-test.
  FileSystem? fileSystem,
}) {
  // Media URLs come from API responses and may point at any host, so the
  // downloads deliberately travel without the identity's credentials.
  final dio = createMediaDio();
  final storage = DriftFileCacheStorage(
    repository: FileCacheRepository(database: database),
    cache: fileCacheKey,
    maxBytes: maxCacheBytes,
  );
  return MediaCacheManager._(
    dio,
    storage,
    Config(
      fileCacheKey,
      stalePeriod: stalePeriod,
      maxNrOfCacheObjects: maxNrOfCacheObjects,
      repo: storage,
      fileSystem: fileSystem ?? IOFileSystem(fileCacheKey),
      fileService: DioFileService(dio),
    ),
  );
}

/// Deletes the index and files of the cache the database-backed store
/// replaced. Best-effort: the leftover only costs disk space, so a
/// failure must not take the startup down with it.
Future<void> discardLegacyFileCache() async {
  try {
    final File index = File(
      join((await getApplicationSupportDirectory()).path, '$fileCacheKey.json'),
    );
    if (!index.existsSync()) return;
    await index.delete();
    final Directory files = Directory(
      join((await getTemporaryDirectory()).path, fileCacheKey),
    );
    if (files.existsSync()) {
      await files.delete(recursive: true);
    }
  } on Object catch (e, s) {
    _logger.warn('Legacy cache could not be discarded', null, e, s);
  }
}
