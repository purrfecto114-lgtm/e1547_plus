import 'dart:ffi';

import 'package:e1547/app/app.dart';
import 'package:e1547/files/data/cache_size.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:notified_preferences/notified_preferences.dart';

final Logger _logger = Logger('Settings');

/// The storage key behind `Settings.onboardingSeen`, so startup code
/// can backfill the flag before any settings engine exists.
const String onboardingSeenKey = 'onboardingSeen';

class Settings extends NotifiedSettings {
  Settings(this.preferences) : super(preferences);

  /// The raw preference store the settings read and write. Components
  /// that persist their own blobs beside the settings — the video
  /// playback progress — ride on the same store.
  final SharedPreferences preferences;

  static Future<Settings> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    await migratePreferences(prefs);
    return Settings(prefs);
  }

  /// Runs the stored preference migrations over [prefs].
  ///
  /// Production code wires this into [initializeAppStorage], where the
  /// shared preferences singleton is created; the app assembles settings
  /// through the bare constructor, which skips everything below, so an
  /// un-migrated store would fall back to defaults or, worse, collide
  /// old and new enum names.
  static Future<void> migratePreferences(SharedPreferences prefs) async {
    await _migrateLegacyDefaults(prefs);
    await _migrateQualityTiers(prefs);
    await _migrateTranslationApiKey(prefs);
  }

  /// Copies the translation API key from plain preferences into secure
  /// storage, once, and clears the plain copy.
  ///
  /// The key used to be a plain preference; anything that can read the
  /// app sandbox could read it. The migration runs once, keeps whatever
  /// the user already has in secure storage on a race, and removes the
  /// plain value so it stops riding along with preference backups.
  static Future<void> _migrateTranslationApiKey(SharedPreferences prefs) async {
    if (prefs.getBool(SecureStringSetting.migrationMarker) ?? false) {
      return;
    }
    String? plain = prefs.getString('translationApiKey');
    if (plain != null && plain.isNotEmpty) {
      try {
        await const FlutterSecureStorage().write(
          key: 'translationApiKey',
          value: plain,
        );
      } on Object catch (e, s) {
        _logger.warn('Translation key migration deferred', null, e, s);
        return; // try again on the next boot
      }
    }
    await prefs.remove('translationApiKey');
    await prefs.setBool(SecureStringSetting.migrationMarker, true);
  }

  /// Resets settings that were persisted with outdated defaults.
  ///
  /// Older versions defaulted `muteVideos` to false and wrote that default
  /// into storage for every user who never touched the setting, so those
  /// installs kept playing video sound after the default flipped. The
  /// stale value is cleared once; a sound preference chosen afterwards
  /// survives, guarded by the marker key.
  static Future<void> _migrateLegacyDefaults(SharedPreferences prefs) async {
    const marker = 'legacyDefaultsMigrated';
    if (prefs.getBool(marker) ?? false) return;
    if (prefs.getBool('muteVideos') == false) {
      await prefs.remove('muteVideos');
    }
    await prefs.setBool(marker, true);
  }

  /// Rewrites the quality settings into their tiered successors.
  ///
  /// The video resolution five-step enum collapsed into three tiers and
  /// the tile size slider snapped to the same three, so values stored
  /// under the old schemes are mapped onto their nearest tier once,
  /// guarded by the marker key. Fresh installs store nothing under
  /// these keys and pass through untouched.
  static Future<void> _migrateQualityTiers(SharedPreferences prefs) async {
    const marker = 'qualityTiersMigrated';
    if (prefs.getBool(marker) ?? false) return;

    const legacyVideoResolutions = {
      'standard': 'low',
      'high': 'medium',
      'full': 'high',
      'ultra': 'high',
      'source': 'high',
    };
    final resolution = prefs.getString('videoResolution');
    if (resolution != null && legacyVideoResolutions.containsKey(resolution)) {
      await prefs.setString(
        'videoResolution',
        legacyVideoResolutions[resolution]!,
      );
    }

    final tileSize = prefs.getInt('tileSize');
    if (tileSize != null) {
      final String tier;
      if (tileSize <= 175) {
        tier = 'small';
      } else if (tileSize <= 250) {
        tier = 'medium';
      } else {
        tier = 'large';
      }
      // The key changes type from a free pixel count to a tier name;
      // removing it first keeps stores that key by type consistent.
      await prefs.remove('tileSize');
      await prefs.setString('tileSize', tier);
    }

    await prefs.setBool(marker, true);
  }

  late final ValueNotifier<int> identity = createSetting(
    key: 'identity',
    initialValue: 1,
  );

  late final ValueNotifier<bool> onboardingSeen = createSetting<bool>(
    key: onboardingSeenKey,
    initialValue: false,
  );

  late final ValueNotifier<AppTheme> theme = createEnumSetting(
    key: 'theme',
    initialValue: AppTheme.values.first,
    values: AppTheme.values,
  );
  late final ValueNotifier<ThumbnailQuality> thumbnailQuality =
      createEnumSetting(
        key: 'thumbnailQuality',
        initialValue: ThumbnailQuality.medium,
        values: ThumbnailQuality.values,
      );

  late final ValueNotifier<Handedness> handedness = createEnumSetting(
    key: 'handedness',
    initialValue: Handedness.right,
    values: Handedness.values,
  );

  /// Whether the whole layout mirrors, moving drawers and lists to the
  /// side of the preferred hand. Text keeps reading in its own script
  /// direction; only the layout start flips.
  late final ValueNotifier<bool> layoutMirror = createSetting<bool>(
    key: 'layoutMirror',
    initialValue: false,
  );

  /// The app language, stored as a locale string.
  ///
  /// A null value follows the system language.
  late final ValueNotifier<String?> language = createSetting<String?>(
    key: 'language',
    initialValue: null,
  );

  late final ValueNotifier<TileSize> tileSize = createEnumSetting(
    key: 'tileSize',
    initialValue: TileSize.medium,
    values: TileSize.values,
  );
  late final ValueNotifier<GridQuilt> quilt = createEnumSetting(
    key: 'quilt',
    initialValue: GridQuilt.square,
    values: GridQuilt.values,
  );

  /// How many columns the post grid lays out, relative to what the tile
  /// size implies: auto keeps the computed count, dense adds a column
  /// and loose removes one.
  late final ValueNotifier<GridDensity> gridDensity = createEnumSetting(
    key: 'gridDensity',
    initialValue: GridDensity.auto,
    values: GridDensity.values,
  );

  late final ValueNotifier<bool> filterUnseenFollows = createSetting(
    key: 'filterUnseenFollows',
    initialValue: false,
  );

  /// The storage key behind `Settings.hideNotificationContent`, so the
  /// background follow task can read the preference without a Settings
  /// instance.
  static const String hideNotificationContentKey = 'hideNotificationContent';

  /// Whether follow notifications hide their content.
  ///
  /// When enabled, notifications use a generic title and body, drop their
  /// thumbnails and, on Android, are hidden from the lock screen. The
  /// screen saver only covers the app window, so this is the only way to
  /// keep followed tags off the system notification preview.
  late final ValueNotifier<bool> hideNotificationContent = createSetting<bool>(
    key: hideNotificationContentKey,
    initialValue: false,
  );

  /// Whether the denylist enforces itself at all.
  ///
  /// The master switch the denylist page carries: off, the entries stay
  /// editable data, but nothing reads them — no post is hidden, no tag
  /// is marked. On by default: a list the user curates works by
  /// default, and the switch exists to silence it, not to guard it.
  late final ValueNotifier<bool> denylistEnabled = createSetting<bool>(
    key: 'denylistEnabled',
    initialValue: true,
  );

  /// Whether the user declined the notification permission.
  ///
  /// A declined request is remembered across restarts, so a cold start
  /// does not ask for the permission again. Any later grant — through
  /// the prompt or the system settings — clears the flag.
  late final ValueNotifier<bool> deniedNotifications = createSetting<bool>(
    key: 'deniedNotifications',
    initialValue: false,
  );
  late final ValueNotifier<bool> showPostInfo = createSetting<bool>(
    key: 'showPostInfo',
    initialValue: false,
  );

  /// Minimum and maximum allowed custom eye care reminder interval (minutes).
  static const int minEyeCareIntervalMinutes = 10;
  static const int maxEyeCareIntervalMinutes = 120;

  /// Clamps a custom eye care interval into the supported `[10, 120]` range.
  static int clampEyeCareInterval(int minutes) =>
      minutes.clamp(minEyeCareIntervalMinutes, maxEyeCareIntervalMinutes);

  late final ValueNotifier<bool> eyeCare = createSetting<bool>(
    key: 'eyeCare',
    initialValue: true,
  );
  late final ValueNotifier<int> eyeCareIntervalMinutes = createSetting<int>(
    key: 'eyeCareIntervalMinutes',
    initialValue: 20,
  );
  late final ValueNotifier<bool> rotateVideosToAspect = createSetting<bool>(
    key: 'rotateVideosToAspect',
    initialValue: true,
  );
  late final ValueNotifier<bool> resumeVideoPlayback = createSetting<bool>(
    key: 'resumeVideoPlayback',
    initialValue: true,
  );
  late final ValueNotifier<String> recommendationMode = createSetting<String>(
    key: 'recommendationMode',
    initialValue: 'balanced',
  );
  late final ValueNotifier<bool> recommendationFilterSeen = createSetting<bool>(
    key: 'recommendationFilterSeen',
    initialValue: true,
  );
  late final ValueNotifier<bool> upvoteFavs = createSetting<bool>(
    key: 'upvoteFavs',
    initialValue: false,
  );
  late final ValueNotifier<bool> swipeToClose = createSetting<bool>(
    key: 'swipeToClose',
    initialValue: true,
  );
  late final ValueNotifier<String?> downloadPath = createSetting<String?>(
    key: 'downloadPath',
    initialValue: null,
  );

  /// Whether videos start muted.
  ///
  /// Sound is opt-in: scrolling a public space should not blare audio,
  /// so every fresh install defaults to muted and users unmute per
  /// taste via the video overlay or this setting.
  late final ValueNotifier<bool> muteVideos = createSetting<bool>(
    key: 'muteVideos',
    initialValue: true,
  );

  /// The playback speed videos open and keep playing at.
  late final ValueNotifier<double> videoPlaybackSpeed = createSetting<double>(
    key: 'videoPlaybackSpeed',
    initialValue: 1,
  );
  late final ValueNotifier<VideoResolution> videoResolution = createEnumSetting(
    key: 'videoResolution',
    initialValue: _defaultVideoResolution(),
    values: VideoResolution.values,
  );

  /// Whether opening a video also prefetches the videos next to it.
  ///
  /// Opening a video always loads it; this setting only controls the
  /// prefetch of its neighbours in the fullscreen gallery. Defaults to
  /// off, so scrolling a timeline stays data-free.
  late final ValueNotifier<bool> autoLoadVideos = createSetting<bool>(
    key: 'autoLoadVideos',
    initialValue: false,
  );

  late final ValueNotifier<bool> secureDisplay = createSetting<bool>(
    key: 'secureDisplay',
    initialValue: false,
  );
  late final ValueNotifier<bool> incognitoKeyboard = createSetting<bool>(
    key: 'incognitoKeyboard',
    initialValue: false,
  );

  /// Whether the incognito keyboard also forces a password-style
  /// keyboard on single-line fields.
  ///
  /// Old keyboards ignore the learning flag; the password keyboard was
  /// the switch they all respect. But on LineageOS's LatinIME it
  /// breaks typing altogether, and on multiline fields it costs CJK
  /// input its candidates, so the coercion now needs the reader's own
  /// word. Android only.
  late final ValueNotifier<bool> incognitoKeyboardStrict = createSetting<bool>(
    key: 'incognitoKeyboardStrict',
    initialValue: false,
  );
  late final ValueNotifier<String?> appPin = createSetting(
    key: 'appPin',
    initialValue: null,
  );

  /// Failed pin unlock attempts since the last success.
  ///
  /// Security bookkeeping for the lockout backoff: the counter persists,
  /// so restarting the app does not reset the price of guessing. The
  /// hash itself lives in [appPin]; these two keys hold no secret.
  late final ValueNotifier<int> appPinFailures = createSetting<int>(
    key: 'appPinFailures',
    initialValue: 0,
  );

  /// Epoch milliseconds until which pin entry stays locked out.
  late final ValueNotifier<int> appPinLockedUntil = createSetting<int>(
    key: 'appPinLockedUntil',
    initialValue: 0,
  );
  late final ValueNotifier<bool> biometricAuth = createSetting<bool>(
    key: 'biometricAuth',
    initialValue: false,
  );

  /// Whether the updater offers the latest releases, including pre-releases.
  ///
  /// Debug builds skip update checks entirely unless this is enabled, so the
  /// updater stays testable during development.
  late final ValueNotifier<bool> updaterBeta = createSetting<bool>(
    key: 'updaterBeta',
    initialValue: false,
  );

  late final ValueNotifier<bool> verboseLogs = createSetting<bool>(
    key: 'verboseLogs',
    initialValue: false,
  );

  late final ValueNotifier<bool> showDev = createSetting<bool>(
    key: 'showDev',
    initialValue: false,
  );

  /// Whether downloading a work again asks first. The duplicate dialog
  /// names the count of already downloaded posts in the batch; turning
  /// it off through its bottom-left option stores false here.
  late final ValueNotifier<bool> askOnDuplicateDownload = createSetting<bool>(
    key: 'askOnDuplicateDownload',
    initialValue: true,
  );

  /// The storage key behind `Settings.cacheSize`, so the background
  /// follow task can read the budget without a Settings instance.
  static const String cacheSizeKey = 'cacheSize';

  /// The disk budget the media file cache holds itself to.
  ///
  /// Defaults to the platform's own budget, which keeps a quarter of
  /// the desktop budget on phones; explicit tiers pin it. The running
  /// cache follows changes without a restart, and a smaller budget
  /// frees its over-budget tail at once.
  late final ValueNotifier<CacheSize> cacheSize = createEnumSetting(
    key: cacheSizeKey,
    // Unknown values from older installs fall back to the current
    // platform default.
    initialValue: CacheSize.platformDefault,
    values: CacheSize.values,
  );

  /// Whether the translation is on.
  ///
  /// The feature ships as a beta: it starts off, and the switch lives
  /// in the settings rather than on a page. The parts below it split
  /// the feature: a part turned off here stays original wherever a
  /// page has no override of its own, and the page's own switches
  /// still answer for their page alone.
  late final ValueNotifier<bool> translationEnabled = createSetting<bool>(
    key: 'translationEnabled',
    initialValue: false,
  );

  /// Whether the reader dismissed the translation disclaimer dialog.
  late final ValueNotifier<bool> translationDisclaimerDismissed =
      createSetting<bool>(
        key: 'translationDisclaimerDismissed',
        initialValue: false,
      );

  /// Whether post descriptions translate while the master switch is
  /// on. A page's own part switch overrides this for that page.
  late final ValueNotifier<bool> translationCategoryDescription =
      createSetting<bool>(
        key: 'translationCategoryDescription',
        initialValue: true,
      );

  /// Whether comments translate while the master switch is on.
  late final ValueNotifier<bool> translationCategoryComment =
      createSetting<bool>(
        key: 'translationCategoryComment',
        initialValue: true,
      );

  /// Whether tag labels translate while the master switch is on.
  late final ValueNotifier<bool> translationCategoryLabel = createSetting<bool>(
    key: 'translationCategoryLabel',
    initialValue: true,
  );

  /// The verified update download waiting for its install to finish,
  /// encoded as a [PendingInstall] record, or null.
  late final ValueNotifier<String?> pendingInstall = createSetting<String?>(
    key: 'pendingInstall',
    initialValue: null,
  );

  /// The address MyMemory's daily quota is lifted under, or null.
  ///
  /// The service caps an anonymous address at five thousand
  /// characters a day; an address it can reach answers fifty
  /// thousand. The address rides the `de` parameter of every request
  /// and is not an api key: no other engine reads it.
  late final ValueNotifier<String?> translationContactEmail =
      createSetting<String?>(
        key: 'translationContactEmail',
        initialValue: null,
      );

  /// Which engine the translations come from.
  late final ValueNotifier<String> translationService = createSetting<String>(
    key: 'translationService',
    initialValue: 'google',
  );

  /// The chat completions url of the user's own engine.
  late final ValueNotifier<String?> translationEndpoint =
      createSetting<String?>(key: 'translationEndpoint', initialValue: null);

  /// The model the user's own engine is asked for.
  late final ValueNotifier<String?> translationModel = createSetting<String?>(
    key: 'translationModel',
    initialValue: null,
  );

  /// The key of the user's own engine.
  ///
  /// Backed by the platform's secure storage instead of shared
  /// preferences: translation keys are often valuable, reused master
  /// keys, and preferences are plain files in the app sandbox.
  late final SecureStringSetting translationApiKey = SecureStringSetting(
    key: 'translationApiKey',
  );

  /// Azure Translator resource region. Global resources may leave it blank.
  late final ValueNotifier<String?> translationRegion = createSetting<String?>(
    key: 'translationRegion',
    initialValue: null,
  );

  /// Whether resuming the app checks the clipboard for e621/e926 links.
  late final ValueNotifier<bool> clipboardLinkDetection = createSetting<bool>(
    key: 'clipboardLinkDetection',
    initialValue: defaultTargetPlatform != TargetPlatform.iOS,
  );

  /// Whether artists who posted any trigger tag are automatically blocked.
  late final ValueNotifier<bool> artistTagBlockEnabled = createSetting<bool>(
    key: 'artistTagBlockEnabled',
    initialValue: false,
  );

  /// Whether downloads stay inside app-private storage with a `.nomedia`
  /// marker and `.bin` extension so system galleries skip indexing them.
  late final ValueNotifier<bool> hideDownloadsFromGallery = createSetting<bool>(
    key: 'hideDownloadsFromGallery',
    initialValue: true,
  );

  /// Whether swiping between posts is disabled while viewing a fullscreen video.
  late final ValueNotifier<bool> disableFullscreenVideoSwipe =
      createSetting<bool>(
        key: 'disableFullscreenVideoSwipe',
        initialValue: false,
      );

  /// Tags that trigger automatic artist blocking when [artistTagBlockEnabled] is on.
  late final ValueNotifier<List<String>> artistTagBlockTriggers =
      createSetting<List<String>>(
        key: 'artistTagBlockTriggers',
        initialValue: const ['ai_generated', 'ai_assisted'],
      );

  /// Normalized artist tags discovered and blocked by [artistTagBlockEnabled].
  late final ValueNotifier<List<String>> artistTagBlockedArtists =
      createSetting<List<String>>(
        key: 'artistTagBlockedArtists',
        initialValue: const [],
      );

  /// Whether [EyeCareOverlay] displays a remaining countdown pill.
  late final ValueNotifier<bool> eyeCareCountdown = createSetting<bool>(
    key: 'eyeCareCountdown',
    initialValue: true,
  );
}

// Decoding high tier videos can push low end Android devices, especially
// 32 bit ones, over their memory limits. iOS kills equally greedy apps
// through Jetsam, so its 64 bit devices get the same tier as Android's.
// Such devices default to the low tier; users can still raise it in the
// settings. Intel iOS simulators (iosX64) are a development-only
// scenario on desktop-class hardware and keep the high tier.
VideoResolution _defaultVideoResolution() {
  switch (Abi.current()) {
    case Abi.androidArm:
    case Abi.androidIA32:
      return VideoResolution.low;
    case Abi.androidArm64:
    case Abi.androidX64:
    case Abi.androidRiscv64:
    case Abi.iosArm64:
      return VideoResolution.medium;
    default:
      return VideoResolution.high;
  }
}

/// Reads the hide-notification-content preference from raw storage.
///
/// Mirrors [Settings.hideNotificationContent] for contexts without a
/// Settings instance, like the background follow task. Missing or
/// unreadable storage hides nothing.
Future<bool> readHideNotificationContentPreference() async {
  try {
    return (await SharedPreferences.getInstance()).getBool(
          Settings.hideNotificationContentKey,
        ) ??
        false;
  } on Exception catch (e) {
    _logger.warn('Preference read failed', {
      'setting': Settings.hideNotificationContentKey,
    }, e);
    return false;
  }
}

/// Reads the file cache's byte budget from raw storage.
///
/// Mirrors [Settings.cacheSize] for contexts without a Settings
/// instance, like the background follow task's own cache. Missing or
/// unreadable storage keeps the platform budget.
Future<int> readCacheBudgetPreference() async {
  try {
    final stored = (await SharedPreferences.getInstance()).getString(
      Settings.cacheSizeKey,
    );
    final size = CacheSize.values.asNameMap()[stored];
    return (size ?? CacheSize.platformDefault).maxBytes;
  } on Exception catch (e) {
    _logger.warn('Preference read failed', {
      'setting': Settings.cacheSizeKey,
    }, e);
    return CacheSize.platformDefault.maxBytes;
  }
}
