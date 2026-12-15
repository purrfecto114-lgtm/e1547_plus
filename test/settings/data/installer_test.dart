import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/services.dart' show MethodCall, MethodChannel;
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

/// Sends the configured bytes and keeps the connection open.
class NoCloseAdapter implements HttpClientAdapter {
  NoCloseAdapter(this.body);

  final List<int> body;
  final cancelled = Completer<void>();
  late final StreamController<Uint8List> _controller = StreamController(
    onCancel: cancelled.complete,
  );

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
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UpdateInstaller.download', () {
    late Directory dir;
    late Directory updates;
    late String targetPath;
    late FakeInstallPlatform platform;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_installer');
      updates = Directory('${dir.path}${Platform.pathSeparator}updates');
      targetPath = '${updates.path}${Platform.pathSeparator}update.apk';
      platform = FakeInstallPlatform(targetPath: targetPath);
    });

    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    UpdateInstaller installerWith(List<int> body) {
      final dio = Dio();
      dio.httpClientAdapter = FakeAdapter(body);
      addTearDown(dio.close);
      return UpdateInstaller(dio: dio, platform: platform);
    }

    test(
      'creates a first-time download directory and verifies the file',
      () async {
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
        expect(await updates.list().map((entry) => entry.path).toList(), [
          path,
        ]);
        installer.dispose();
      },
    );

    test('completes the download when the close event never arrives', () async {
      final body = 'update bytes here'.codeUnits;
      final dio = Dio();
      final adapter = NoCloseAdapter(body);
      dio.httpClientAdapter = adapter;
      addTearDown(dio.close);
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
      await adapter.cancelled.future.timeout(const Duration(seconds: 5));
      installer.dispose();
    });

    test('times out and removes an almost complete stalled download', () async {
      final body = List.filled(999, 17);
      final dio = Dio(
        BaseOptions(receiveTimeout: const Duration(milliseconds: 250)),
      );
      dio.httpClientAdapter = NoCloseAdapter(body);
      addTearDown(dio.close);
      final installer = UpdateInstaller(dio: dio, platform: platform);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: 1000,
        digest: await _sha256Of([...body, 17]),
      );
      await expectLater(
        installer.download(asset, (r, t) {}),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.receiveTimeout,
          ),
        ),
      );
      expect(await updates.list().isEmpty, isTrue);
      installer.dispose();
    });

    test('cancels the active request and cleans up on dismissal', () async {
      final body = 'update bytes here'.codeUnits;
      final dio = Dio();
      final adapter = NoCloseAdapter(body);
      dio.httpClientAdapter = adapter;
      addTearDown(dio.close);
      final installer = UpdateInstaller(dio: dio, platform: platform);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length + 1,
        digest: await _sha256Of([...body, 17]),
      );
      await expectLater(
        installer.download(asset, (r, t) => installer.dispose()),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await adapter.cancelled.future.timeout(const Duration(seconds: 5));
      expect(await updates.list().isEmpty, isTrue);
    });

    for (final sizeDifference in [-1, 1]) {
      test(
        'rejects bytes differing from release size by $sizeDifference',
        () async {
          final body = 'update bytes here'.codeUnits;
          final installer = installerWith(body);
          final asset = AppAsset(
            name: 'update.apk',
            url: 'https://github.test/update.apk',
            size: body.length + sizeDifference,
            digest: await _sha256Of(body),
          );
          await expectLater(
            installer.download(asset, (r, t) {}),
            throwsA(isA<UpdateDownloadException>()),
          );
          expect(await updates.list().isEmpty, isTrue);
          installer.dispose();
        },
      );
    }

    test('rejects a tampered download and deletes the partial file', () async {
      final body = 'tampered bytes'.codeUnits;
      final installer = installerWith(body);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of('intended bytes'.codeUnits),
      );
      await expectLater(
        installer.download(asset, (r, t) {}),
        throwsA(isA<UpdateDownloadException>()),
      );
      expect(
        await updates.list().isEmpty,
        isTrue,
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

  group('UpdateInstaller.reuseExisting', () {
    late Directory dir;
    late String targetPath;
    late FakeInstallPlatform platform;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_reuse');
      targetPath =
          '${dir.path}${Platform.pathSeparator}updates'
          '${Platform.pathSeparator}update.apk';
      platform = FakeInstallPlatform(targetPath: targetPath);
    });

    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    UpdateInstaller plainInstaller() {
      final dio = Dio();
      addTearDown(dio.close);
      return UpdateInstaller(dio: dio, platform: platform);
    }

    test('a file that proves its digest answers its path', () async {
      final body = 'update bytes here'.codeUnits;
      final installer = plainInstaller();
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(body);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      expect(await installer.reuseExisting(asset), targetPath);
    });

    test('a file whose bytes drifted is refused', () async {
      final body = 'update bytes here'.codeUnits;
      final installer = plainInstaller();
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      // The same size as the asset: only the digest can tell it apart.
      await file.writeAsBytes('drifted bytes here'.codeUnits);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      expect(await installer.reuseExisting(asset), isNull);
    });

    test('a file of the wrong size is refused', () async {
      final body = 'update bytes here'.codeUnits;
      final installer = plainInstaller();
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes('short'.codeUnits);
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      expect(await installer.reuseExisting(asset), isNull);
    });

    test('no file at all is no reuse', () async {
      final body = 'update bytes here'.codeUnits;
      final installer = plainInstaller();
      final asset = AppAsset(
        name: 'update.apk',
        url: 'https://github.test/update.apk',
        size: body.length,
        digest: await _sha256Of(body),
      );
      expect(await installer.reuseExisting(asset), isNull);
    });
  });

  group('UpdateInstaller.verifiesRecord', () {
    late Directory dir;
    late String targetPath;
    late FakeInstallPlatform platform;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('e1547_verify');
      targetPath =
          '${dir.path}${Platform.pathSeparator}updates'
          '${Platform.pathSeparator}update.apk';
      platform = FakeInstallPlatform(targetPath: targetPath);
    });

    tearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    UpdateInstaller plainInstaller() {
      final dio = Dio();
      addTearDown(dio.close);
      return UpdateInstaller(dio: dio, platform: platform);
    }

    test('the file the record named still passes its proof', () async {
      final body = 'update bytes here'.codeUnits;
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(body);
      final installer = plainInstaller();
      expect(
        await installer.verifiesRecord(
          PendingInstall(
            path: targetPath,
            build: 279,
            digest: await _sha256Of(body),
            size: body.length,
          ),
        ),
        isTrue,
      );
    });

    test('a file that drifted since fails its proof', () async {
      final body = 'update bytes here'.codeUnits;
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes('drifted bytes here'.codeUnits);
      final installer = plainInstaller();
      expect(
        await installer.verifiesRecord(
          PendingInstall(
            path: targetPath,
            build: 279,
            digest: await _sha256Of(body),
            size: body.length,
          ),
        ),
        isFalse,
      );
    });

    test('a record without a proof only checks existence', () async {
      final file = File(targetPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes('whatever'.codeUnits);
      final installer = plainInstaller();
      expect(
        await installer.verifiesRecord(
          PendingInstall(path: targetPath, build: 279),
        ),
        isTrue,
      );
    });
  });

  group('PendingInstall', () {
    test('a record round-trips', () {
      const record = PendingInstall(path: '/tmp/update.apk', build: 279);
      expect(PendingInstall.decode(record.encode()), record);
    });

    test('garbage answers null', () {
      expect(PendingInstall.decode(null), isNull);
      expect(PendingInstall.decode(''), isNull);
      expect(PendingInstall.decode('not json'), isNull);
      expect(PendingInstall.decode('"just a string"'), isNull);
      expect(PendingInstall.decode('{"path": "", "build": 279}'), isNull);
      expect(PendingInstall.decode('{"path": "/x", "build": "279"}'), isNull);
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

    test(
      'Windows and Linux pick their own installer from the same release',
      () {
        const assets = [
          AppAsset(name: 'e1547-setup.exe', url: '', size: 1),
          AppAsset(name: 'e1547.deb', url: '', size: 1),
          AppAsset(name: 'e1547.tar.gz', url: '', size: 1),
        ];
        expect(
          DesktopInstallPlatform.windows().pickAsset(assets)?.name,
          'e1547-setup.exe',
        );
        expect(
          DesktopInstallPlatform.linux().pickAsset(assets)?.name,
          'e1547.deb',
        );
      },
    );

    test('unsupported installs nothing', () {
      final platform = UnsupportedInstallPlatform();
      expect(platform.canInstallInApp, isFalse);
      expect(platform.pickAsset(const []), isNull);
    });
  });

  test(
    'Android sends the verified path to the APK installer channel',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const path = '/updates/e1547-arm64.apk';
      MethodCall? request;
      messenger.setMockMethodCallHandler(installChannel, (call) async {
        request = call;
        return true;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(installChannel, null),
      );

      await AndroidInstallPlatform().install(path);
      expect(request?.method, 'installApk');
      expect(request?.arguments, {'path': path});
    },
  );

  test(
    'desktop opens a local package through the system file handler',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final path = Uri.base.resolve('update package.deb').toFilePath();
      MethodCall? request;
      var handled = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        request = call;
        return handled;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final platform = DesktopInstallPlatform.linux();
      await platform.install(path);
      expect(request?.method, 'launch');
      expect(
        request?.arguments,
        containsPair('url', Uri.file(path).toString()),
      );

      handled = false;
      await expectLater(
        platform.install(path),
        throwsA(isA<InstallException>()),
      );
    },
  );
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
