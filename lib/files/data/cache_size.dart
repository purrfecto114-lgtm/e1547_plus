import 'dart:ffi';

/// The user-facing budget the file cache holds itself to.
///
/// Explicit tiers pin the budget regardless of platform. Each platform
/// keeps its own app data, so no tier follows the platform: the fresh
/// install starts on the phone budget, and a desktop that wants more
/// picks it.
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

  /// 1 GiB, the historical full budget.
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
  /// desktops — the split the deleted automatic tier used to carry.
  static CacheSize get platformDefault => switch (Abi.current()) {
    Abi.androidArm ||
    Abi.androidIA32 ||
    Abi.androidArm64 ||
    Abi.androidX64 ||
    Abi.androidRiscv64 ||
    Abi.iosArm64 => CacheSize.medium,
    _ => CacheSize.large,
  };
}
