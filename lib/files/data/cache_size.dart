import 'dart:ffi';

/// The user-facing budget the file cache holds itself to.
///
/// Explicit tiers pin the budget regardless of platform. A fresh install
/// starts with the platform-specific default (256 MiB on mobile, 1 GiB on
/// desktop); the user can select another tier at any time.
///
/// Lives apart from the cache it configures so the settings, which read
/// it at startup and on every change, do not drag the cache's client
/// dependencies into their import cycle.
enum CacheSize {
  /// 128 MiB, for devices tight on storage.
  small,

  /// 256 MiB, the phone budget.
  medium,

  /// 512 MiB, for phones that keep more.
  huge,

  /// 1 GiB, the desktop default and largest selectable budget.
  large;

  static const int _mib = 1024 * 1024;

  /// The byte budget this tier bounds the file cache to.
  int get maxBytes => switch (this) {
    CacheSize.small => 128 * _mib,
    CacheSize.medium => 256 * _mib,
    CacheSize.huge => 512 * _mib,
    CacheSize.large => 1024 * _mib,
  };

  /// The budget a fresh install starts on: 256 MiB on phones, 1 GiB on
  /// desktops, so each platform starts with a practical budget.
  static CacheSize get platformDefault => switch (Abi.current()) {
    Abi.androidArm ||
    Abi.androidIA32 ||
    Abi.androidArm64 ||
    Abi.androidX64 ||
    Abi.androidRiscv64 ||
    Abi.iosArm64 ||
    Abi.iosX64 => CacheSize.medium,
    _ => CacheSize.large,
  };
}
