import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';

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
/// Every failure path leaves no partial file behind.
class UpdateInstaller {
  UpdateInstaller({Dio? dio, InstallPlatform? platform})
    : _externalDio = dio,
      _platform = platform ?? installPlatform {
    // A caller-provided dio (tests) owns its own transport; the
    // proxy-aware adapter and the loggers are what the app's own dio
    // gets.
    if (_externalDio == null) {
      // The updater's transport rides the dart http stack like the
      // media client, not the cronet engine the default adapter
      // picks. The cronet path delivered a response stream whose
      // completion event never reached dart on android: the download
      // walked to its last chunk, the progress bar sat at 100% and
      // the dialog never moved past "downloading" — no done state, no
      // install button, nothing to hand to the system installer. The
      // dart stack's stream completes the way dart expects, and the
      // digest check stays the final arbiter of what gets installed.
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

  late final Dio _dio =
      _externalDio ??
      Dio(
        BaseOptions(
          headers: {HttpHeaders.userAgentHeader: AppInfo.instance.userAgent},
          connectTimeout: const Duration(seconds: 15),
          // An install file is tens of megabytes; the receive side
          // must not time out on a slow connection mid-body.
          receiveTimeout: const Duration(minutes: 10),
        ),
      );

  void dispose() {
    if (_externalDio == null) _dio.close();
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
  /// is deleted on every failure.
  Future<String> download(
    AppAsset asset,
    void Function(int received, int total) onProgress,
  ) async {
    final target = await _platform.downloadTarget(asset.name);
    final file = File(target);
    if (file.existsSync()) await file.delete();
    final sink = file.openWrite();
    final verifier = Sha256().newHashSink();
    var received = 0;
    try {
      // dio's download() only accepts a path or a name-picking callback,
      // not a stream consumer; the response stream is fetched and
      // drained here so the digest can be computed over the same bytes
      // that hit the disk, chunk by chunk.
      final response = await _dio.get<ResponseBody>(
        asset.url,
        options: Options(responseType: ResponseType.stream),
      );
      await for (final List<int> chunk in response.data!.stream) {
        sink.add(chunk);
        verifier.add(chunk);
        received += chunk.length;
        onProgress(received, asset.size);
        // The download is complete the moment every byte of the asset's
        // size has arrived — waiting for the stream's own done event
        // left the updater hanging on connections whose close never
        // came through: a proxied cdn path can deliver every byte and
        // drop the close packet, and the bar sat at 100% while the
        // dialog never left "downloading", on both the cronet and the
        // dart stack. The size is the content length the file was
        // served with; the digest check below stays the arbiter of
        // whether the bytes that arrived are the bytes worth
        // installing.
        if (received >= asset.size) break;
      }
      await sink.flush();
      await sink.close();
      verifier.close();
      final digest = await verifier.hash();
      final hex = digest.bytes
          .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
          .join();
      if (asset.digest == null) {
        throw const UpdateDownloadException(
          'the asset has no digest to verify against',
        );
      }
      if (hex != asset.digest) {
        throw const UpdateDownloadException('the asset digest does not match');
      }
      return target;
    } on Object {
      await _cleanup(sink, file);
      rethrow;
    }
  }

  Future<void> _cleanup(IOSink sink, File file) async {
    try {
      await sink.close();
    } on Object {
      // already closed or never opened
    }
    try {
      if (file.existsSync()) await file.delete();
    } on Object {
      // nothing left to clean
    }
  }

  /// Hands a verified download to the platform install flow.
  ///
  /// Android opens the system installer through a FileProvider uri;
  /// desktops open the file itself; the call is always user-initiated
  /// (a button press), never a background callback.
  Future<void> install(String path) => _platform.install(path);
}

/// A failure in the update download or its verification.
class UpdateDownloadException implements Exception {
  const UpdateDownloadException(this.message);

  final String message;

  @override
  String toString() => 'UpdateDownloadException: $message';
}
