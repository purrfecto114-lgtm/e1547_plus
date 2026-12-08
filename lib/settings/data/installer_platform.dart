import 'dart:io';

import 'package:e1547/settings/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// The platform hooks of the in-app updater.
///
/// One implementation per platform family: Android installs apks
/// through the system installer, desktops open the downloaded package
/// with the OS handler, iOS declines in-app installs outright (App
/// Review forbids downloading executable code, and an App Store build
/// cannot install over itself). The indirection keeps the download and
/// verify path in shared dart while the install step stays native.
abstract class InstallPlatform {
  /// Whether this platform can install updates in-app.
  bool get canInstallInApp;

  /// The asset of [assets] this platform installs, or null when the
  /// release ships nothing for it.
  AppAsset? pickAsset(List<AppAsset>? assets);

  /// Where the asset named [name] downloads to.
  Future<String> downloadTarget(String name);

  /// Hands the verified file at [path] to the OS install flow.
  Future<void> install(String path);
}

/// The method channel the install step talks to the host through.
///
/// Android implements the apk handoff in Kotlin (FileProvider uri +
/// ACTION_VIEW); desktops shell out to the OS open handler, which dart
/// can do without a host hop.
@visibleForTesting
const MethodChannel installChannel = MethodChannel('e1547/install');

/// The install platform of the current build.
final InstallPlatform installPlatform = _pick();

InstallPlatform _pick() {
  if (Platform.isAndroid) return AndroidInstallPlatform();
  if (Platform.isIOS) return UnsupportedInstallPlatform();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    return DesktopInstallPlatform();
  }
  return UnsupportedInstallPlatform();
}

/// Android: downloads to the app-specific external Download directory
/// (no storage permission needed under scoped storage) and opens the
/// system installer through a FileProvider uri.
class AndroidInstallPlatform extends InstallPlatform {
  @override
  bool get canInstallInApp => true;

  @override
  AppAsset? pickAsset(List<AppAsset>? assets) {
    if (assets == null) return null;
    // The abi preference: a 64 bit device wants the arm64 apk, a 32
    // bit one the armv7, and the universal apk serves both when the
    // specific one is missing from a release. The runtime tells the
    // word size of the process, which is the apk's abi.
    final is64Bit = _runtimeIs64Bit();
    final names = assets.map((asset) => asset.name).toSet();
    final preferred = is64Bit ? 'e1547-arm64.apk' : 'e1547-armv7.apk';
    for (final name in [preferred, 'e1547-universal.apk']) {
      if (names.contains(name)) {
        return assets.firstWhere((asset) => asset.name == name);
      }
    }
    return null;
  }

  /// Whether this process runs the 64 bit apk. [Platform.version]
  /// carries the runtime's architecture on Android; when it says
  /// nothing recognizable, no specific abi is preferred and the
  /// universal apk answers for both.
  static bool _runtimeIs64Bit() {
    final version = Platform.version.toLowerCase();
    if (version.contains('x86_64') || version.contains('arm64')) {
      return true;
    }
    return false;
  }

  @override
  Future<String> downloadTarget(String name) async {
    // getExternalStorageDirectories gives the app-specific external
    // storage (Android/data/<pkg>/files) without any storage
    // permission; the Download subdirectory is where the FileProvider
    // paths config points the install uri at.
    final dirs = await getExternalStorageDirectories();
    final dir = dirs?.first.path;
    if (dir == null) {
      throw const FileSystemException('no external files directory');
    }
    return '$dir${Platform.pathSeparator}Download'
        '${Platform.pathSeparator}$name';
  }

  @override
  Future<void> install(String path) async {
    try {
      await installChannel.invokeMethod('installApk', {'path': path});
    } on PlatformException catch (e) {
      throw InstallException('the system installer refused the file', e);
    } on MissingPluginException {
      throw const InstallException('the host does not install apks');
    }
  }
}

/// Desktop (Windows/Linux/macOS): downloads into the app support
/// directory and opens the package with the OS handler — the user
/// confirms inside the installer, as they always have.
class DesktopInstallPlatform extends InstallPlatform {
  @override
  bool get canInstallInApp => true;

  @override
  AppAsset? pickAsset(List<AppAsset>? assets) {
    if (assets == null) return null;
    final extension = Platform.isWindows
        ? 'exe'
        : Platform.isLinux
        ? 'deb'
        : 'tar.gz';
    final suffix = '.$extension';
    for (final asset in assets) {
      if (asset.name.endsWith(suffix)) return asset;
    }
    return null;
  }

  @override
  Future<String> downloadTarget(String name) async {
    final dir = await getApplicationSupportDirectory();
    return '${dir.path}${Platform.pathSeparator}updates'
        '${Platform.pathSeparator}$name';
  }

  @override
  Future<void> install(String path) async {
    // explorer/xdg-open hand the file to the OS's own handler: the
    // setup.exe wizard on Windows, the package installer the desktop
    // environment picks on Linux. Their exit codes are unreliable
    // (explorer returns before the wizard closes), so a nonzero code
    // is surfaced but not treated as a failed install.
    final result = await Process.run(
      Platform.isWindows ? 'explorer' : 'xdg-open',
      [path],
    );
    if (result.exitCode != 0) {
      throw InstallException(
        'the OS refused to open the file: ${result.stderr}',
      );
    }
  }
}

/// iOS (and anything unknown): no in-app install. The update dialog
/// falls back to the store link the way it always did.
class UnsupportedInstallPlatform extends InstallPlatform {
  @override
  bool get canInstallInApp => false;

  @override
  AppAsset? pickAsset(List<AppAsset>? assets) => null;

  @override
  Future<String> downloadTarget(String name) => throw UnsupportedError(
    'this platform cannot install updates in-app',
  );

  @override
  Future<void> install(String path) => throw UnsupportedError(
    'this platform cannot install updates in-app',
  );
}

/// A failure of the platform install step.
class InstallException implements Exception {
  const InstallException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'InstallException: $message';
}
