import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _sha256Of(List<int> bytes) async {
  final sink = Sha256().newHashSink();
  sink.add(bytes);
  sink.close();
  final digest = await sink.hash();
  return digest.bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

/// Serves a fixed body for every request, like a download host that
/// only ever hosts one file.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.body);

  final List<int> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromBytes(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/octet-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Serves the whole body, then never closes the response stream.
///
/// A connection whose close event never reaches dart — a proxied cdn
/// path that delivers every byte and drops the close — leaves the
/// download waiting for a done event that never comes.
class NoCloseAdapter implements HttpClientAdapter {
  NoCloseAdapter(this.body);

  final List<int> body;
  final StreamController<Uint8List> _controller = StreamController();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    _controller.add(Uint8List.fromList(body));
    return ResponseBody(
      _controller.stream,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/octet-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {
    _controller.close();
  }
}

void main() {
  group('UpdateInstaller.download', () {
    late Directory dir;
    late String targetPath;
    late FakeInstallPlatform platform;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_installer');
      targetPath = '${dir.path}${Platform.pathSeparator}update.apk';
      platform = FakeInstallPlatform(targetPath: targetPath);
    });

    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    UpdateInstaller installerWith(List<int> body) {
      final dio = Dio();
      dio.httpClientAdapter = FakeAdapter(body);
      return UpdateInstaller(dio: dio, platform: platform);
    }

    test('downloads, hashes and accepts a matching digest', () async {
      final body = 'update bytes here'.codeUnits;
      final installer = installerWith(body);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      final path = await installer.download(asset, (r, t) {});
      expect(path, targetPath);
      expect(await File(path).readAsBytes(), body);
      installer.dispose();
    });

    test('completes the download when the close event never arrives', () async {
      final body = 'update bytes here'.codeUnits;
      final dio = Dio();
      dio.httpClientAdapter = NoCloseAdapter(body);
      final installer = UpdateInstaller(dio: dio, platform: platform);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      // Without the length check the await below never settles: the
      // timeout turns the hang the field saw — a bar at 100% and a
      // dialog stuck on "downloading" — into a failing test.
      final path = await installer
          .download(asset, (r, t) {})
          .timeout(const Duration(seconds: 5));
      expect(path, targetPath);
      expect(await File(path).readAsBytes(), body);
      installer.dispose();
    });

    test('rejects a tampered download and deletes the partial file', () async {
      final installer = installerWith('tampered bytes'.codeUnits);
      const asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: 5,
        digest: 'deadbeef',
      );
      await expectLater(
        installer.download(asset, (r, t) {}),
        throwsA(isA<UpdateDownloadException>()),
      );
      expect(
        File(targetPath).existsSync(),
        isFalse,
        reason: 'the tampered file must not stay behind',
      );
      installer.dispose();
    });

    test('refuses an asset without a digest', () async {
      final installer = installerWith('bytes'.codeUnits);
      const asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: 5,
      );
      await expectLater(
        installer.download(asset, (r, t) {}),
        throwsA(isA<UpdateDownloadException>()),
      );
      expect(File(targetPath).existsSync(), isFalse);
      installer.dispose();
    });
  });

  group('InstallPlatform.pickAsset', () {
    test('android falls back to the universal apk', () {
      final platform = AndroidInstallPlatform();
      final assets = [
        const AppAsset(name: 'e1547-setup.exe', url: '', size: 1),
        const AppAsset(name: 'e1547-universal.apk', url: '', size: 1),
      ];
      // The host runner's Platform.version names no arm arch, so the
      // abi probe falls through to the universal apk.
      expect(platform.pickAsset(assets)?.name, 'e1547-universal.apk');
      expect(platform.pickAsset(null), isNull);
    });

    test('desktop picks its package by extension', () {
      final platform = DesktopInstallPlatform();
      final assets = [
        const AppAsset(name: 'e1547-setup.exe', url: '', size: 1),
        const AppAsset(name: 'e1547.deb', url: '', size: 1),
      ];
      expect(
        platform.pickAsset(assets)?.name,
        Platform.isWindows ? 'e1547-setup.exe' : 'e1547.deb',
      );
    });

    test('unsupported installs nothing', () {
      final platform = UnsupportedInstallPlatform();
      expect(platform.canInstallInApp, isFalse);
      expect(platform.pickAsset(const []), isNull);
    });
  });
}

/// An install platform whose download target sits in a temp dir.
class FakeInstallPlatform extends InstallPlatform {
  FakeInstallPlatform({required this.targetPath});

  final String targetPath;

  @override
  bool get canInstallInApp => true;

  @override
  AppAsset? pickAsset(List<AppAsset>? assets) => assets?.first;

  @override
  Future<String> downloadTarget(String name) async => targetPath;

  @override
  Future<void> install(String path) async {}
}
