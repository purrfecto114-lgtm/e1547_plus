import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';

final Logger _logger = Logger('Updater');

/// Downloads and installs a release asset, in-app.
///
/// The updater used to stop at `launch(releaseUrl)`: the browser took
/// over and the app lost all control over what the user ended up
/// installing. This class walks the whole path: download through the
/// proxy-aware app transport, verify the sha256 against GitHub's own
/// asset digest (the one guarantee that does not depend on a
/// certificate chain the user might have re-rooted with a debugging
/// proxy), then hand the verified file to the platform install flow.
///
/// Resumable transfer failures keep the partial file and its metadata so
/// the next attempt can continue; completed or invalid files are cleaned up.
class UpdateInstaller {
  UpdateInstaller({Dio? dio, InstallPlatform? platform})
    : _externalDio = dio,
      _platform = platform ?? installPlatform {
    // A caller-provided dio (tests) owns its own transport; the
    // proxy-aware adapter and the loggers are what the app's own dio
    // gets.
    if (_externalDio == null) {
      _dio.httpClientAdapter = mediaAdapter(systemProxy.value);
      _dio.interceptors.add(LoggingDioInterceptor());
      _dio.interceptors.add(ClientExceptionInterceptor());
    }
  }

  /// A dio instance used instead of the default one; tests provide a
  /// mock transport through it.
  final Dio? _externalDio;

  /// The platform hooks the install step dispatches through.
  final InstallPlatform _platform;

  final Set<CancelToken> _downloads = {};

  late final Dio _dio =
      _externalDio ??
      Dio(
        BaseOptions(
          headers: {HttpHeaders.userAgentHeader: AppInfo.instance.userAgent},
          connectTimeout: const Duration(seconds: 15),
          // Dio applies this between chunks, so a slow transfer can
          // continue while a stalled one offers a retry.
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

  void dispose() {
    for (final download in _downloads) {
      if (!download.isCancelled) download.cancel();
    }
    if (_externalDio == null) _dio.close(force: true);
  }

  /// The asset this platform installs from a release's asset list.
  ///
  /// Android picks its abi's apk, desktops pick their package; iOS has
  /// no in-app install at all and gets null.
  AppAsset? pickAsset(List<AppAsset>? assets) => _platform.pickAsset(assets);

  /// Whether this build may install updates in-app at all.
  bool get canInstallInApp => _platform.canInstallInApp;

  /// Downloads [asset] to a platform-appropriate install location,
  /// verifying its sha256 against the asset's digest on the way.
  ///
  /// Throws [UpdateDownloadException] when the download fails, the
  /// digest is missing (the in-app updater never installs an
  /// unverifiable file), or the bytes do not match. The partial file
  /// is kept for resumable failures and deleted when digest verification
  /// fails or the download metadata no longer matches.
  Future<String> download(
    AppAsset asset,
    void Function(int received, int total) onProgress,
  ) async {
    final expectedDigest = asset.digest;
    if (expectedDigest == null || expectedDigest.isEmpty) {
      throw const UpdateDownloadException('the asset has no digest to verify');
    }
    if (asset.size <= 0) {
      throw const UpdateDownloadException('the asset has no valid size');
    }

    final request = CancelToken();
    _downloads.add(request);
    final normalizedDigest = expectedDigest.toLowerCase();
    File? partial;
    File? metaFile;
    var discardPartial = false;
    try {
      final target = File(await _platform.downloadTarget(asset.name));
      await target.parent.create(recursive: true);
      partial = File('${target.path}.part');
      metaFile = File('${target.path}.part.json');

      var offset = _resumableOffset(
        partial: partial,
        metaFile: metaFile,
        url: asset.url,
        digest: normalizedDigest,
        size: asset.size,
      );

      if (offset == asset.size) {
        onProgress(offset, asset.size);
        final matches = await Isolate.run(
          () => _fileMatchesDigest(partial!.path, normalizedDigest),
        );
        if (matches) {
          if (request.cancelError case final error?) throw error;
          await partial.rename(target.path);
          await _deleteQuietly(metaFile);
          return target.path;
        }
        await _deleteQuietly(partial);
        await _deleteQuietly(metaFile);
        offset = 0;
      }

      if (offset == 0) {
        await metaFile.writeAsString(
          jsonEncode({
            'url': asset.url,
            'digest': normalizedDigest,
            'size': asset.size,
          }),
          flush: true,
        );
      }

      Response<ResponseBody> response = await _openAssetStream(
        url: asset.url,
        offset: offset,
        cancelToken: request,
      );
      if (offset > 0 &&
          response.statusCode == HttpStatus.requestedRangeNotSatisfiable) {
        await _deleteQuietly(partial);
        await _deleteQuietly(metaFile);
        offset = 0;
        await metaFile.writeAsString(
          jsonEncode({
            'url': asset.url,
            'digest': normalizedDigest,
            'size': asset.size,
          }),
          flush: true,
        );
        response = await _openAssetStream(
          url: asset.url,
          offset: 0,
          cancelToken: request,
        );
      }

      final int? statusCode = response.statusCode;
      final String? contentRange = response.headers.value(
        HttpHeaders.contentRangeHeader,
      );
      final bool appending =
          offset > 0 &&
          statusCode == HttpStatus.partialContent &&
          _contentRangeStartsAt(contentRange, offset);

      var received = appending ? offset : 0;
      if (appending) {
        onProgress(received, asset.size);
      } else if (offset > 0 && statusCode == HttpStatus.partialContent) {
        // Server returned a mismatched range; restart cleanly from 0.
        // The body of this response carries the server's bytes from
        // wherever its range actually starts, not from our offset, so
        // the request itself must be re-issued — writing this body at
        // 0 produced a corrupt download that only the digest gate
        // caught. The 416 branch above does the same dance.
        await _deleteQuietly(partial);
        await _deleteQuietly(metaFile);
        offset = 0;
        await metaFile.writeAsString(
          jsonEncode({
            'url': asset.url,
            'digest': normalizedDigest,
            'size': asset.size,
          }),
          flush: true,
        );
        response = await _openAssetStream(
          url: asset.url,
          offset: 0,
          cancelToken: request,
        );
      }

      final output = await partial.open(
        mode: appending ? FileMode.append : FileMode.write,
      );
      try {
        await for (final chunk in response.data!.stream) {
          received += chunk.length;
          if (received > asset.size) {
            discardPartial = true;
            throw const UpdateDownloadException(
              'the asset is larger than expected',
            );
          }
          await output.writeFrom(chunk);
          onProgress(received, asset.size);
          // The release provides both an exact size and a digest. Once
          // the last byte arrives, verification can proceed even if the
          // server or proxy leaves the stream open.
          if (received == asset.size) break;
        }
        if (received != asset.size) {
          throw const UpdateDownloadException(
            'the asset download is incomplete',
          );
        }
        await output.flush();
      } finally {
        await output.close();
      }

      final matches = await Isolate.run(
        () => _fileMatchesDigest(partial!.path, normalizedDigest),
      );
      if (!matches) {
        discardPartial = true;
        throw const UpdateDownloadException('the asset digest does not match');
      }
      if (request.cancelError case final error?) throw error;
      await partial.rename(target.path);
      await _deleteQuietly(metaFile);
      return target.path;
    } on FileSystemException catch (error) {
      throw UpdateDownloadException(error.message);
    } finally {
      // The Dio response stream can detach while the adapter is still
      // receiving. Cancel the underlying request even on success.
      if (!request.isCancelled) request.cancel();
      _downloads.remove(request);
      if (discardPartial) {
        await _deleteQuietly(partial);
        await _deleteQuietly(metaFile);
      }
    }
  }

  Future<Response<ResponseBody>> _openAssetStream({
    required String url,
    required int offset,
    required CancelToken cancelToken,
  }) => _dio.get<ResponseBody>(
    url,
    options: Options(
      responseType: ResponseType.stream,
      headers: offset > 0 ? {HttpHeaders.rangeHeader: 'bytes=$offset-'} : null,
      validateStatus: (status) =>
          status != null &&
          ((status >= 200 && status < 300) ||
              status == HttpStatus.requestedRangeNotSatisfiable),
    ),
    cancelToken: cancelToken,
  );

  int _resumableOffset({
    required File partial,
    required File metaFile,
    required String url,
    required String digest,
    required int size,
  }) {
    if (!partial.existsSync() || !metaFile.existsSync()) return 0;
    try {
      final decoded = jsonDecode(metaFile.readAsStringSync());
      if (decoded is! Map<String, dynamic>) return 0;
      if (decoded['url'] != url ||
          decoded['digest'] != digest ||
          decoded['size'] != size) {
        return 0;
      }
      final length = partial.lengthSync();
      if (length <= 0 || length > size) return 0;
      return length;
    } on Object catch (e) {
      _logger.debug('Update resume metadata discarded', {
        'error': e.runtimeType.toString(),
      });
      return 0;
    }
  }

  bool _contentRangeStartsAt(String? header, int offset) {
    if (header == null) return false;
    final match = RegExp(
      r'^bytes\s+(\d+)-',
      caseSensitive: false,
    ).firstMatch(header.trim());
    return match != null && int.tryParse(match.group(1)!) == offset;
  }

  Future<void> _deleteQuietly(File? file) async {
    if (file == null) return;
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // Cleanup can fail if the app's storage is no longer available.
    }
  }

  /// Reuses a verified download the update flow left behind.
  ///
  /// The system installer can be dismissed before it finishes; the
  /// file survives that, and re-downloading it is the expensive part
  /// the user already paid. When the file on disk is the download's
  /// own output — exact size and digest — the flow installs straight
  /// from it.
  Future<String?> reuseExisting(AppAsset asset) async {
    final expectedDigest = asset.digest;
    if (expectedDigest == null || expectedDigest.isEmpty) return null;
    if (asset.size <= 0) return null;
    try {
      final file = File(await _platform.downloadTarget(asset.name));
      if (!file.existsSync()) return null;
      if (file.lengthSync() != asset.size) return null;
      if (!await Isolate.run(
        () => _fileMatchesDigest(file.path, expectedDigest),
      )) {
        return null;
      }
      return file.path;
    } on FileSystemException catch (e) {
      // The file is there but cannot be read; the flow downloads again.
      _logger.debug('Update reuse probe failed', {
        'asset': asset.name,
        'error': e.message,
      });
      return null;
    }
  }

  /// Whether the file a pending record names still is the download it
  /// claims to be.
  ///
  /// The record was written when the file proved itself; the disk may
  /// have moved since. A record with a digest re-runs the proof a
  /// fresh download carries — exact size, then sha256 — so a file that
  /// drifted since (edited, swapped, truncated) never reaches the
  /// install flow again. A record without one answers the plain
  /// existence check the resume flow always did.
  /// The files this session already proved, by path and digest,
  /// mapped to the mtime the proof covered. A resume re-checks on
  /// every return to the foreground; an unchanged file must not pay
  /// for the same megabytes twice.
  static final Map<String, ({DateTime modified, int size, int mode})>
  _provenFiles = {};

  Future<bool> verifiesRecord(PendingInstall record) async {
    try {
      final file = File(record.path);
      if (!file.existsSync()) return false;
      if (record.size case final size?) {
        if (file.lengthSync() != size) return false;
      }
      if (record.digest case final digest?) {
        final stat = file.statSync();
        final fingerprint = (
          modified: stat.modified,
          size: stat.size,
          mode: stat.mode,
        );
        final key = '${record.path}::$digest';
        if (_provenFiles[key] == fingerprint) return true;
        if (!await Isolate.run(() => _fileMatchesDigest(record.path, digest))) {
          return false;
        }
        _provenFiles[key] = fingerprint;
      }
      return true;
    } on Object catch (e, s) {
      // A probe that cannot answer answers nothing: whatever kept the
      // target location from being read — a vanished storage volume, a
      // platform plugin a test never mocked — the flow downloads again
      // instead of failing.
      _logger.warn(
        'Pending install verification failed',
        {'asset': record.asset, 'build': record.build},
        e,
        s,
      );
      return false;
    }
  }

  /// Hands a verified download to the platform install flow.
  ///
  /// Android opens the system installer through a FileProvider uri;
  /// desktops open the file itself; the call is always user-initiated
  /// (a button press), never a background callback.
  Future<void> install(String path) => _platform.install(path);
}

/// The verified update download waiting for its install to complete.
///
/// The system installer is a separate surface the user can dismiss
/// before the install finishes — by a stray back press, by a reboot.
/// The record survives both, so the app can notice a half-done
/// install and offer it again without touching the network.
/// Hashes [path] and compares it to [digest], on an isolate of its
/// own: a hundred-megabyte apk hashed on the main isolate would
/// freeze whatever flow asked for the proof.
Future<bool> _fileMatchesDigest(String path, String digest) async {
  final sink = Sha256().newHashSink();
  await for (final chunk in File(path).openRead()) {
    sink.add(chunk);
  }
  sink.close();
  final hash = await sink.hash();
  final hex = hash.bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return hex == digest.toLowerCase();
}

@immutable
class PendingInstall {
  const PendingInstall({
    required this.path,
    required this.build,
    this.digest,
    this.size,
  });

  /// Where the verified file sits on disk.
  final String path;

  /// The file name of [path], which is the asset the file came from.
  ///
  /// Logs name the pending install by it: the full path is an
  /// app-private location that says nothing about which package waits.
  String get asset => path.split(RegExp(r'[\\/]')).last;

  /// The build that downloaded the file. A running build at or past
  /// this number has already installed it.
  final int build;

  /// The digest the file must still prove before a resume installs it,
  /// when the record carries one.
  final String? digest;

  /// The recorded size of the verified download, when the record
  /// carries one.
  final int? size;

  /// Decodes the stored record; null when it is absent, unreadable or
  /// incomplete.
  static PendingInstall? decode(String? record) {
    if (record == null || record.isEmpty) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(record);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;
    final path = decoded['path'];
    final build = decoded['build'];
    final digest = decoded['digest'];
    final size = decoded['size'];
    if (path is! String || path.isEmpty || build is! int) return null;
    return PendingInstall(
      path: path,
      build: build,
      digest: digest is String && digest.isNotEmpty ? digest : null,
      size: size is int ? size : null,
    );
  }

  String encode() => jsonEncode({
    'path': path,
    'build': build,
    if (digest != null) 'digest': digest,
    if (size != null) 'size': size,
  });

  @override
  bool operator ==(Object other) =>
      other is PendingInstall &&
      other.path == path &&
      other.build == build &&
      other.digest == digest &&
      other.size == size;

  @override
  int get hashCode => Object.hash(path, build, digest, size);
}

/// A failure in the update download or its verification.
class UpdateDownloadException implements Exception {
  const UpdateDownloadException(this.message);

  final String message;

  @override
  String toString() => 'UpdateDownloadException: $message';
}
