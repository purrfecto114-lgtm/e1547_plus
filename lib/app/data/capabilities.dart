import 'dart:io';

import 'package:flutter/foundation.dart';

/// Provides information about what features are available on this Platform.
abstract final class PlatformCapabilities {
  /// Whether this platform supports background workers.
  /// This returns false on iOS < 13 because the old API is unsupported.
  static bool get hasBackgroundWorker {
    if (Platform.isIOS) {
      return backgroundWorkerForVersion(Platform.operatingSystemVersion);
    }
    return Platform.isAndroid;
  }

  /// Decides background worker support from an operating system version
  /// string, so the probe stays testable.
  ///
  /// [Platform.operatingSystemVersion] is a human readable string
  /// ("Version 17.5.1 (Build 21F90)") whose layout is not contractual.
  /// The probe is defensive: it runs during startup, and a thrown
  /// RangeError or FormatException here would keep the app from
  /// launching at all. Unparseable input counts as a modern iOS,
  /// because Flutter itself no longer runs on the versions worth
  /// guarding against.
  @visibleForTesting
  static bool backgroundWorkerForVersion(String version) {
    // The pattern intentionally has no capture group; the match itself
    // carries the leading integer, so group(0) is the version.
    final match = RegExp(r'\d+').firstMatch(version);
    if (match == null) return true;
    final int? major = int.tryParse(match.group(0)!);
    return major == null || major >= 13;
  }

  /// Whether this platform supports sending notifications.
  /// Note that this only returns true if the platform also returns true for [hasBackgroundWorker]
  /// because we usually send notifications from background workers.
  static bool get hasNotifications =>
      hasBackgroundWorker && [Platform.isAndroid, Platform.isIOS].any((e) => e);

  /// Whether this platform supports playing videos.
  /// Renders through media_kit's texture pipeline, so desktop
  /// builds play videos too; CI ships libmpv for them.
  static bool get hasVideos => true;

  /// Whether this platform supports the translation feature.
  ///
  /// The engines' transports and the overlay's text plumbing prove
  /// unreliable on iOS 14, and the feature reads worse than no
  /// feature there, so iOS 14 declares itself without translation:
  /// the holder never mounts, the settings lose their entry and the
  /// post pages lose their toggle. Every reader of the translation
  /// scopes already handles their absence — the scopes are nullable
  /// and the widgets that consult them shrink away on a null read.
  static bool get hasTranslation {
    if (Platform.isIOS) {
      return translationForVersion(Platform.operatingSystemVersion);
    }
    return true;
  }

  /// Decides translation support from an operating system version
  /// string, so the probe stays testable.
  ///
  /// The same defensive reading as [backgroundWorkerForVersion]:
  /// [Platform.operatingSystemVersion] is a human readable string
  /// whose layout is not contractual, the probe runs during startup
  /// where a throw would keep the app from launching at all, and
  /// unparseable input counts as a modern iOS — Flutter itself no
  /// longer runs on the versions worth guarding against.
  @visibleForTesting
  static bool translationForVersion(String version) {
    final match = RegExp(r'\d+').firstMatch(version);
    if (match == null) return true;
    final int? major = int.tryParse(match.group(0)!);
    return major == null || major >= 15;
  }

  /// Whether this platform supports secure display.
  /// This means that the platform supports hiding the app from the app switcher.
  static bool get hasSecureDisplay =>
      [Platform.isAndroid, Platform.isIOS].any((e) => e);

  /// Whether this platform supports deep links.
  /// This means that the platform supports opening the app from a URL.
  /// iOS carries neither a custom scheme nor a universal-link
  /// entitlement, so only Android actually receives links; claiming
  /// otherwise only registers a listener that never fires.
  static bool hasDeepLinks = Platform.isAndroid;

  /// Whether this platform is experimental.
  /// Experimental platforms receive builds but no support.
  static bool get isExperimental =>
      [Platform.isWindows, Platform.isLinux].any((e) => e);
}
