import 'dart:ffi';

/// The user-facing budget the file cache holds itself to.
///
/// The automatic tier follows the platform — phones keep a quarter of
/// the desktop budget, whose full budget stays the historical default
/// there — mirroring the platform split of the video resolution
/// default. Explicit tiers pin the budget regardless of platform.
///
/// Lives apart from the cache it configures so the settings, which read
/// it at startup and on every change, do not drag the cache's client
/// dependencies into their import cycle.
enum CacheSize {
  /// Follows the platform: 256 MiB on phones, 1 GiB on desktops.
  automatic,

  /// 128 MiB, for devices tight on storage.
  small,

  /// 256 MiB, the phone budget pinned in place.
  medium,

  /// 1 GiB, the historical full budget.
  large;

  static const int _mib = 1024 * 1024;

  /// The byte budget this tier bounds the file cache to.
  int get maxBytes => switch (this) {
    CacheSize.automatic => switch (Abi.current()) {
      Abi.androidArm ||
      Abi.androidIA32 ||
      Abi.androidArm64 ||
      Abi.androidX64 ||
      Abi.androidRiscv64 ||
      Abi.iosArm64 => 256 * _mib,
      _ => 1024 * _mib,
    },
    CacheSize.small => 128 * _mib,
    CacheSize.medium => 256 * _mib,
    CacheSize.large => 1024 * _mib,
  };
}
