import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// The app name.
  ///
  /// In en, this message translates to:
  /// **'e1547'**
  String get appName;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoad;

  /// A link taken from a post or a message does not parse as a url.
  ///
  /// In en, this message translates to:
  /// **'This link is malformed and cannot be opened.'**
  String get malformedLink;

  /// A link taken from a post or a message does not use http or https, so the app refuses to hand it to the system.
  ///
  /// In en, this message translates to:
  /// **'This link is not a web link and cannot be opened.'**
  String get blockedLink;

  /// No description provided for @nothingToSeeHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing to see here'**
  String get nothingToSeeHere;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get actionCancel;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @actionDownload.
  ///
  /// In en, this message translates to:
  /// **'DOWNLOAD'**
  String get actionDownload;

  /// No description provided for @actionImport.
  ///
  /// In en, this message translates to:
  /// **'IMPORT'**
  String get actionImport;

  /// No description provided for @actionExport.
  ///
  /// In en, this message translates to:
  /// **'EXPORT'**
  String get actionExport;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'CLEAR'**
  String get actionClear;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionRestartNow.
  ///
  /// In en, this message translates to:
  /// **'RESTART NOW'**
  String get actionRestartNow;

  /// No description provided for @failedToLoadSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load suggestions'**
  String get failedToLoadSuggestions;

  /// Number of selected items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String selectionItemCount(num count);

  /// No description provided for @actionAbort.
  ///
  /// In en, this message translates to:
  /// **'Abort'**
  String get actionAbort;

  /// No description provided for @actionSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get actionSelectAll;

  /// Confirmation after saving a file.
  ///
  /// In en, this message translates to:
  /// **'File saved as {name}'**
  String fileSavedAs(String name);

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @saveFile.
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get saveFile;

  /// No description provided for @filterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTooltip;

  /// No description provided for @rangeInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get rangeInvalidFormat;

  /// No description provided for @failedToInitialize.
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize'**
  String get failedToInitialize;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHot.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get navHot;

  /// No description provided for @navRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get navRecommended;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get navTimeline;

  /// No description provided for @navSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// No description provided for @navBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get navBookmarks;

  /// No description provided for @navPools.
  ///
  /// In en, this message translates to:
  /// **'Pools'**
  String get navPools;

  /// No description provided for @navForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get navForum;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get sectionAccount;

  /// No description provided for @sectionUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get sectionUser;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// No description provided for @sectionStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get sectionStorage;

  /// No description provided for @sectionDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Development'**
  String get sectionDevelopment;

  /// No description provided for @settingsBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Blacklist'**
  String get settingsBlacklist;

  /// No description provided for @blacklistEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable blacklist'**
  String get blacklistEnable;

  /// No description provided for @blacklistEnableHint.
  ///
  /// In en, this message translates to:
  /// **'When off, nothing is hidden by the blacklist'**
  String get blacklistEnableHint;

  /// No description provided for @updaterPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'The downloaded update was not installed yet'**
  String get updaterPendingTitle;

  /// No description provided for @updaterPendingAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updaterPendingAction;

  /// No description provided for @translationQuotaExhausted.
  ///
  /// In en, this message translates to:
  /// **'The translation engine\'s daily allowance is used up. Another engine skips the cap entirely; the allowance resets on its own.'**
  String get translationQuotaExhausted;

  /// No description provided for @tagsBlocked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag blocked} other{{count} tags blocked}}'**
  String tagsBlocked(num count);

  /// No description provided for @settingsFollows.
  ///
  /// In en, this message translates to:
  /// **'Follows'**
  String get settingsFollows;

  /// No description provided for @searchesFollowed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 search followed} other{{count} searches followed}}'**
  String searchesFollowed(num count);

  /// No description provided for @settingsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get settingsHistory;

  /// No description provided for @pagesVisited.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page visited} other{{count} pages visited}}'**
  String pagesVisited(num count);

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'dark'**
  String get themeDark;

  /// No description provided for @themeAmoled.
  ///
  /// In en, this message translates to:
  /// **'amoled'**
  String get themeAmoled;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get themeLight;

  /// No description provided for @themeBlue.
  ///
  /// In en, this message translates to:
  /// **'blue'**
  String get themeBlue;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get themeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @settingsHandedness.
  ///
  /// In en, this message translates to:
  /// **'Preferred hand'**
  String get settingsHandedness;

  /// No description provided for @handRight.
  ///
  /// In en, this message translates to:
  /// **'Right hand'**
  String get handRight;

  /// No description provided for @handLeft.
  ///
  /// In en, this message translates to:
  /// **'Left hand'**
  String get handLeft;

  /// No description provided for @settingsHandednessHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons and quick actions move within reach of this hand.'**
  String get settingsHandednessHint;

  /// No description provided for @thumbnailQuality.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail quality'**
  String get thumbnailQuality;

  /// No description provided for @settingsQuilt.
  ///
  /// In en, this message translates to:
  /// **'Quilt'**
  String get settingsQuilt;

  /// No description provided for @gridTitle.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get gridTitle;

  /// No description provided for @quiltSquare.
  ///
  /// In en, this message translates to:
  /// **'tiles are quadratic'**
  String get quiltSquare;

  /// No description provided for @quiltVertical.
  ///
  /// In en, this message translates to:
  /// **'tiles expand vertically'**
  String get quiltVertical;

  /// No description provided for @settingsPostInfo.
  ///
  /// In en, this message translates to:
  /// **'Post info'**
  String get settingsPostInfo;

  /// Title of the setting that periodically blinks a dark mask over the app.
  ///
  /// In en, this message translates to:
  /// **'Eye care reminder'**
  String get settingsEyeCare;

  /// Description of the eye care reminder setting.
  ///
  /// In en, this message translates to:
  /// **'Blinks a dark mask every 20 minutes'**
  String get settingsEyeCareSubtitle;

  /// Title of the setting that rotates the screen to a fullscreen video's aspect ratio.
  ///
  /// In en, this message translates to:
  /// **'Rotate videos to their shape'**
  String get settingsRotateVideos;

  /// Subtitle while the rotation setting is on.
  ///
  /// In en, this message translates to:
  /// **'A landscape video turns the screen sideways while it plays fullscreen'**
  String get settingsRotateVideosOnHint;

  /// Subtitle while the rotation setting is off.
  ///
  /// In en, this message translates to:
  /// **'Videos play at whatever the device is held at'**
  String get settingsRotateVideosOffHint;

  /// No description provided for @postInfoShown.
  ///
  /// In en, this message translates to:
  /// **'info on post tiles'**
  String get postInfoShown;

  /// No description provided for @postInfoHidden.
  ///
  /// In en, this message translates to:
  /// **'image tiles only'**
  String get postInfoHidden;

  /// No description provided for @settingsDownloadLocation.
  ///
  /// In en, this message translates to:
  /// **'Download location'**
  String get settingsDownloadLocation;

  /// No description provided for @settingsTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation (Beta)'**
  String get settingsTranslation;

  /// No description provided for @translationEnabled.
  ///
  /// In en, this message translates to:
  /// **'Translate posts and comments'**
  String get translationEnabled;

  /// No description provided for @translationDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Translations are machine-generated and may be inaccurate or awkward. They are not a substitute for the original text.'**
  String get translationDisclaimer;

  /// No description provided for @translationEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Show the description and comments in the app\'s language'**
  String get translationEnabledHint;

  /// No description provided for @settingsTranslationService.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get settingsTranslationService;

  /// No description provided for @translationServiceGoogle.
  ///
  /// In en, this message translates to:
  /// **'Built-in engine'**
  String get translationServiceGoogle;

  /// No description provided for @translationServiceCustom.
  ///
  /// In en, this message translates to:
  /// **'Own engine (OpenAI compatible)'**
  String get translationServiceCustom;

  /// No description provided for @translationServiceDeepl.
  ///
  /// In en, this message translates to:
  /// **'DeepL'**
  String get translationServiceDeepl;

  /// No description provided for @translationServiceLibreTranslate.
  ///
  /// In en, this message translates to:
  /// **'LibreTranslate'**
  String get translationServiceLibreTranslate;

  /// No description provided for @translationServiceGemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get translationServiceGemini;

  /// No description provided for @translationServiceMicrosoft.
  ///
  /// In en, this message translates to:
  /// **'Microsoft Translator'**
  String get translationServiceMicrosoft;

  /// No description provided for @translationServiceMyMemory.
  ///
  /// In en, this message translates to:
  /// **'MyMemory (free)'**
  String get translationServiceMyMemory;

  /// No description provided for @translationContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact email (optional)'**
  String get translationContactEmail;

  /// No description provided for @translationMymemoryQuotaHint.
  ///
  /// In en, this message translates to:
  /// **'Anonymous use is capped at 5,000 characters a day; an email lifts it to 50,000'**
  String get translationMymemoryQuotaHint;

  /// No description provided for @translationServiceGlm.
  ///
  /// In en, this message translates to:
  /// **'GLM (free)'**
  String get translationServiceGlm;

  /// No description provided for @translationTranslatePost.
  ///
  /// In en, this message translates to:
  /// **'Translate this post'**
  String get translationTranslatePost;

  /// No description provided for @translationShowOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get translationShowOriginal;

  /// No description provided for @translationEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get translationEndpoint;

  /// No description provided for @translationModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get translationModel;

  /// No description provided for @translationApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get translationApiKey;

  /// No description provided for @translationCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get translationCategoryDescription;

  /// No description provided for @translationCategoryComment.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get translationCategoryComment;

  /// No description provided for @translationCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag labels'**
  String get translationCategoryLabel;

  /// No description provided for @translationGlmKeyHint.
  ///
  /// In en, this message translates to:
  /// **'A free Zhipu account key — register at open.bigmodel.cn'**
  String get translationGlmKeyHint;

  /// No description provided for @menuSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get menuSeeAll;

  /// No description provided for @translationApiKeyOptional.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get translationApiKeyOptional;

  /// No description provided for @translationRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get translationRegion;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation failed'**
  String get translationFailed;

  /// No description provided for @translationImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import tag descriptions'**
  String get translationImportTitle;

  /// No description provided for @translationImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a JSON file of tag names and descriptions.'**
  String get translationImportDescription;

  /// No description provided for @translationImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get translationImportButton;

  /// No description provided for @translationImportEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file held no readable descriptions.'**
  String get translationImportEmpty;

  /// No description provided for @translationImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large to import'**
  String get translationImportTooLarge;

  /// Shown after a tag description file was imported.
  ///
  /// In en, this message translates to:
  /// **'{count} descriptions imported.'**
  String translationImportDone(int count);

  /// No description provided for @settingsCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache size'**
  String get settingsCacheSize;

  /// No description provided for @cacheSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'128 MiB'**
  String get cacheSizeSmall;

  /// No description provided for @cacheSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'256 MiB'**
  String get cacheSizeMedium;

  /// No description provided for @cacheSizeHuge.
  ///
  /// In en, this message translates to:
  /// **'512 MiB'**
  String get cacheSizeHuge;

  /// No description provided for @cacheSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'1 GiB'**
  String get cacheSizeLarge;

  /// No description provided for @cacheSizeNote.
  ///
  /// In en, this message translates to:
  /// **'Default: 256 MiB on phones and tablets, and 1 GiB on desktops. Choose a size below to adjust it manually; reducing the budget frees excess entries immediately.'**
  String get cacheSizeNote;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get settingsClearCache;

  /// No description provided for @clearCacheBody.
  ///
  /// In en, this message translates to:
  /// **'All cached images and files are deleted and re-download as you browse.'**
  String get clearCacheBody;

  /// Snackbar after the file cache was cleared, naming the freed size.
  ///
  /// In en, this message translates to:
  /// **'Cleared {size}'**
  String cacheCleared(String size);

  /// No description provided for @settingsUpvoteFavorites.
  ///
  /// In en, this message translates to:
  /// **'Upvote favorites'**
  String get settingsUpvoteFavorites;

  /// No description provided for @upvoteFavoritesOn.
  ///
  /// In en, this message translates to:
  /// **'upvote and favorite'**
  String get upvoteFavoritesOn;

  /// No description provided for @upvoteFavoritesOff.
  ///
  /// In en, this message translates to:
  /// **'favorite only'**
  String get upvoteFavoritesOff;

  /// No description provided for @settingsVideoVolume.
  ///
  /// In en, this message translates to:
  /// **'Video volume'**
  String get settingsVideoVolume;

  /// No description provided for @videoMuted.
  ///
  /// In en, this message translates to:
  /// **'muted'**
  String get videoMuted;

  /// No description provided for @videoWithSound.
  ///
  /// In en, this message translates to:
  /// **'with sound'**
  String get videoWithSound;

  /// No description provided for @videoSilent.
  ///
  /// In en, this message translates to:
  /// **'no audio'**
  String get videoSilent;

  /// No description provided for @videoSeekSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String videoSeekSeconds(Object seconds);

  /// No description provided for @videoResSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get videoResSource;

  /// No description provided for @videoResNote.
  ///
  /// In en, this message translates to:
  /// **'Videos are not always available in standard sizes; the size closest to the selection is used.'**
  String get videoResNote;

  /// No description provided for @qualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get qualityLow;

  /// No description provided for @qualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get qualityMedium;

  /// No description provided for @qualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get qualityHigh;

  /// No description provided for @settingsAutoLoadVideos.
  ///
  /// In en, this message translates to:
  /// **'Preload neighbouring videos'**
  String get settingsAutoLoadVideos;

  /// No description provided for @autoLoadVideosOn.
  ///
  /// In en, this message translates to:
  /// **'the videos next to the one you open load ahead of time'**
  String get autoLoadVideosOn;

  /// No description provided for @autoLoadVideosOff.
  ///
  /// In en, this message translates to:
  /// **'videos load only when you open one'**
  String get autoLoadVideosOff;

  /// No description provided for @autoLoadVideosDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Preload neighbouring videos?'**
  String get autoLoadVideosDialogTitle;

  /// No description provided for @autoLoadVideosDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Opening a video also downloads the videos next to it in full. This can consume a lot of data on metered connections.'**
  String get autoLoadVideosDialogBody;

  /// No description provided for @videoQuality.
  ///
  /// In en, this message translates to:
  /// **'Video quality'**
  String get videoQuality;

  /// No description provided for @videoSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get videoSpeed;

  /// No description provided for @videoPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback speed & quality'**
  String get videoPlayback;

  /// No description provided for @settingsSecureDisplay.
  ///
  /// In en, this message translates to:
  /// **'Secure display'**
  String get settingsSecureDisplay;

  /// No description provided for @secureDisplayOn.
  ///
  /// In en, this message translates to:
  /// **'screen protected'**
  String get secureDisplayOn;

  /// No description provided for @secureDisplayOff.
  ///
  /// In en, this message translates to:
  /// **'screen visible'**
  String get secureDisplayOff;

  /// No description provided for @settingsIncognitoKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Incognito keyboard'**
  String get settingsIncognitoKeyboard;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get disabled;

  /// No description provided for @settingsPinLock.
  ///
  /// In en, this message translates to:
  /// **'PIN lock'**
  String get settingsPinLock;

  /// No description provided for @pinEnabled.
  ///
  /// In en, this message translates to:
  /// **'PIN enabled'**
  String get pinEnabled;

  /// No description provided for @pinDisabled.
  ///
  /// In en, this message translates to:
  /// **'PIN disabled'**
  String get pinDisabled;

  /// No description provided for @settingsBiometricLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric lock'**
  String get settingsBiometricLock;

  /// No description provided for @biometricsEnabled.
  ///
  /// In en, this message translates to:
  /// **'biometrics enabled'**
  String get biometricsEnabled;

  /// No description provided for @biometricsDisabled.
  ///
  /// In en, this message translates to:
  /// **'biometrics disabled'**
  String get biometricsDisabled;

  /// No description provided for @biometricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'no biometric hardware found on this device'**
  String get biometricsUnavailable;

  /// No description provided for @biometricsNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'biometric hardware found, but no fingerprints are enrolled yet'**
  String get biometricsNotEnrolled;

  /// No description provided for @biometricsRequiresPin.
  ///
  /// In en, this message translates to:
  /// **'set a pin first: the biometric lock falls back to it when the sensor fails'**
  String get biometricsRequiresPin;

  /// No description provided for @settingsUpdaterBeta.
  ///
  /// In en, this message translates to:
  /// **'Latest updates'**
  String get settingsUpdaterBeta;

  /// No description provided for @updaterBetaOn.
  ///
  /// In en, this message translates to:
  /// **'Stable and pre-release versions'**
  String get updaterBetaOn;

  /// No description provided for @updaterBetaOff.
  ///
  /// In en, this message translates to:
  /// **'Stable versions only'**
  String get updaterBetaOff;

  /// No description provided for @settingsDeveloperMode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get settingsDeveloperMode;

  /// No description provided for @devOptionsShown.
  ///
  /// In en, this message translates to:
  /// **'options shown'**
  String get devOptionsShown;

  /// No description provided for @devOptionsHidden.
  ///
  /// In en, this message translates to:
  /// **'options hidden'**
  String get devOptionsHidden;

  /// No description provided for @errorsLogged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error logged} other{{count} errors logged}}'**
  String errorsLogged(num count);

  /// No description provided for @settingsDatabase.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get settingsDatabase;

  /// No description provided for @databaseExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting database...'**
  String get databaseExporting;

  /// No description provided for @databaseExported.
  ///
  /// In en, this message translates to:
  /// **'Database exported successfully'**
  String get databaseExported;

  /// No description provided for @databaseExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get databaseExportFailed;

  /// No description provided for @databaseExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get databaseExport;

  /// No description provided for @databaseImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing database...'**
  String get databaseImporting;

  /// No description provided for @databaseInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid database file: {error}'**
  String databaseInvalidFile(String error);

  /// No description provided for @databaseImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String databaseImportFailed(String error);

  /// Shown when the picked import file exceeds the size budget.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to import.'**
  String get databaseImportTooLarge;

  /// No description provided for @databaseImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Database'**
  String get databaseImportTitle;

  /// No description provided for @databaseRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart Required'**
  String get databaseRestartTitle;

  /// No description provided for @databaseRestartBody.
  ///
  /// In en, this message translates to:
  /// **'The app needs to restart to apply changes.'**
  String get databaseRestartBody;

  /// No description provided for @databaseImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get databaseImport;

  /// No description provided for @lockEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get lockEnterPin;

  /// No description provided for @lockEnterNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter new PIN'**
  String get lockEnterNewPin;

  /// No description provided for @lockConfirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm new PIN'**
  String get lockConfirmNewPin;

  /// No description provided for @lockFailedAuth.
  ///
  /// In en, this message translates to:
  /// **'Failed to authenticate'**
  String get lockFailedAuth;

  /// No description provided for @lockPleaseAuth.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate'**
  String get lockPleaseAuth;

  /// No description provided for @lockRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get lockRetry;

  /// No description provided for @lockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock.'**
  String get lockBiometricReason;

  /// No description provided for @lockBiometricFailure.
  ///
  /// In en, this message translates to:
  /// **'Severe failure in biometric authentication'**
  String get lockBiometricFailure;

  /// No description provided for @lockWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get lockWrongPin;

  /// No description provided for @lockPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get lockPinMismatch;

  /// Cooldown message while the pin keypad waits out the backoff.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts, try again in {seconds}s'**
  String lockPinCooldown(int seconds);

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @updaterFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching updates...'**
  String get updaterFetching;

  /// No description provided for @updaterCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to check for updates'**
  String get updaterCheckFailed;

  /// No description provided for @updaterNewest.
  ///
  /// In en, this message translates to:
  /// **'You have the newest version'**
  String get updaterNewest;

  /// No description provided for @updaterNewer.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available: {version}'**
  String updaterNewer(String version);

  /// No description provided for @updaterNewerHeader.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available: '**
  String get updaterNewerHeader;

  /// No description provided for @updaterInstallAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updaterInstallAction;

  /// Label of the button that retries the install itself after an install failure, while the downloaded file is still on disk.
  ///
  /// In en, this message translates to:
  /// **'Retry installation'**
  String get updaterInstallRetry;

  /// No description provided for @updaterDownloadDone.
  ///
  /// In en, this message translates to:
  /// **'Download verified. Install it now?'**
  String get updaterDownloadDone;

  /// No description provided for @updaterDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the new version…'**
  String get updaterDownloading;

  /// No description provided for @updaterDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading update'**
  String get updaterDownloadTitle;

  /// No description provided for @aboutExperimentalPlatform.
  ///
  /// In en, this message translates to:
  /// **'Experimental platform'**
  String get aboutExperimentalPlatform;

  /// No description provided for @aboutExperimentalBody.
  ///
  /// In en, this message translates to:
  /// **'This platform is not supported. Expect bugs and missing features.'**
  String get aboutExperimentalBody;

  /// No description provided for @aboutGitHub.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get aboutGitHub;

  /// No description provided for @aboutIssues.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get aboutIssues;

  /// No description provided for @aboutUpstream.
  ///
  /// In en, this message translates to:
  /// **'Upstream'**
  String get aboutUpstream;

  /// No description provided for @aboutUpstreamBody.
  ///
  /// In en, this message translates to:
  /// **'This app is a fork of clragon/e1547'**
  String get aboutUpstreamBody;

  /// No description provided for @aboutDiscord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get aboutDiscord;

  /// No description provided for @aboutForum.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get aboutForum;

  /// No description provided for @aboutForumTopic.
  ///
  /// In en, this message translates to:
  /// **'e621 thread #{id}'**
  String aboutForumTopic(num id);

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @aboutKofi.
  ///
  /// In en, this message translates to:
  /// **'Ko-fi'**
  String get aboutKofi;

  /// No description provided for @aboutEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get aboutEmail;

  /// No description provided for @aboutPlaystore.
  ///
  /// In en, this message translates to:
  /// **'Playstore'**
  String get aboutPlaystore;

  /// No description provided for @aboutDonors.
  ///
  /// In en, this message translates to:
  /// **'Donors'**
  String get aboutDonors;

  /// No description provided for @aboutDonorsThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping me keep up development!'**
  String get aboutDonorsThanks;

  /// No description provided for @aboutDonorsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch donors'**
  String get aboutDonorsFailed;

  /// No description provided for @aboutDonorsNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not on the list? Contact us!'**
  String get aboutDonorsNotListed;

  /// No description provided for @developerUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You are now a developer!'**
  String get developerUnlocked;

  /// No description provided for @databaseErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading database'**
  String get databaseErrorLoading;

  /// No description provided for @databaseUnknownSize.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get databaseUnknownSize;

  /// No description provided for @databaseExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Database'**
  String get databaseExportTitle;

  /// No description provided for @databaseExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save a backup copy of your database'**
  String get databaseExportSubtitle;

  /// No description provided for @databaseImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current database with imported one'**
  String get databaseImportSubtitle;

  /// No description provided for @databaseImportWarning.
  ///
  /// In en, this message translates to:
  /// **'This will replace your current database. \nAll data will be lost. This cannot be undone!'**
  String get databaseImportWarning;

  /// No description provided for @databaseImportNewerFile.
  ///
  /// In en, this message translates to:
  /// **'This file was created by a newer app version and cannot be imported.'**
  String get databaseImportNewerFile;

  /// No description provided for @databaseImportSanitized.
  ///
  /// In en, this message translates to:
  /// **'For safety, saved logins were removed from the imported file.'**
  String get databaseImportSanitized;

  /// No description provided for @databaseImportKeepLoginsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore saved logins?'**
  String get databaseImportKeepLoginsTitle;

  /// No description provided for @databaseImportKeepLoginsBody.
  ///
  /// In en, this message translates to:
  /// **'This file was unlocked with its password, so it may carry the saved logins of the account that exported it. Restore them on this device? Without them, every account in the file stays signed out.'**
  String get databaseImportKeepLoginsBody;

  /// No description provided for @databaseImportLoginsRestored.
  ///
  /// In en, this message translates to:
  /// **'The saved logins from the encrypted file were restored.'**
  String get databaseImportLoginsRestored;

  /// No description provided for @databaseImportHostsWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: the imported file contains accounts on other sites: {hosts}'**
  String databaseImportHostsWarning(String hosts);

  /// No description provided for @databaseImportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import cancelled'**
  String get databaseImportCancelled;

  /// No description provided for @postsTitle.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get postsTitle;

  /// No description provided for @favoritesOf.
  ///
  /// In en, this message translates to:
  /// **'{user}\'s Favorites'**
  String favoritesOf(String user);

  /// No description provided for @favoritesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Favorites are unavailable for anonymous users'**
  String get favoritesUnavailable;

  /// No description provided for @favoriteOrder.
  ///
  /// In en, this message translates to:
  /// **'Favorite order'**
  String get favoriteOrder;

  /// No description provided for @orderAdded.
  ///
  /// In en, this message translates to:
  /// **'added order'**
  String get orderAdded;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'id order'**
  String get orderId;

  /// No description provided for @menuShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get menuShare;

  /// No description provided for @menuDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get menuDownload;

  /// No description provided for @menuBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get menuBrowse;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get menuComment;

  /// No description provided for @menuReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get menuReport;

  /// No description provided for @menuFlag.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get menuFlag;

  /// No description provided for @actionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get actionOpen;

  /// No description provided for @actionFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get actionFollow;

  /// No description provided for @actionUnfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get actionUnfollow;

  /// No description provided for @actionMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get actionMute;

  /// No description provided for @actionNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get actionNotify;

  /// No description provided for @actionBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get actionBookmark;

  /// No description provided for @actionUnbookmark.
  ///
  /// In en, this message translates to:
  /// **'Unbookmark'**
  String get actionUnbookmark;

  /// No description provided for @actionBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get actionBlock;

  /// No description provided for @actionUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get actionUnblock;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get actionSubtract;

  /// The semantics label the tile badge carries for a post the reader upvoted.
  ///
  /// In en, this message translates to:
  /// **'you upvoted this post'**
  String get upvoted;

  /// The semantics label the tile badge carries for a post the reader favorited.
  ///
  /// In en, this message translates to:
  /// **'you favorited this post'**
  String get favorited;

  /// Semantics label of the star shown on post tiles whose artist is on the follow list.
  ///
  /// In en, this message translates to:
  /// **'Followed artist'**
  String get tileFollowedArtist;

  /// No description provided for @selectionPost.
  ///
  /// In en, this message translates to:
  /// **'post #{id}'**
  String selectionPost(num id);

  /// No description provided for @selectionPostsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} posts}}'**
  String selectionPostsCount(num count);

  /// No description provided for @noPosts.
  ///
  /// In en, this message translates to:
  /// **'No posts'**
  String get noPosts;

  /// No description provided for @failedToLoadPosts.
  ///
  /// In en, this message translates to:
  /// **'Failed to load posts'**
  String get failedToLoadPosts;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing cached data.'**
  String get offlineBanner;

  /// No description provided for @offlineNoData.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineNoData;

  /// No description provided for @postListPageSummary.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · {count, plural, one{{count} post} other{{count} posts}}'**
  String postListPageSummary(num count, Object page);

  /// No description provided for @postListPageLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the server\'s page limit. Please narrow your search terms.'**
  String get postListPageLimit;

  /// No description provided for @postListJumpToPage.
  ///
  /// In en, this message translates to:
  /// **'Jump to page'**
  String get postListJumpToPage;

  /// No description provided for @postListJumpPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page number'**
  String get postListJumpPageLabel;

  /// No description provided for @postListJumpPageRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a page number between 1 and {max}'**
  String postListJumpPageRange(Object max);

  /// No description provided for @loginRequiredVote.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to vote!'**
  String get loginRequiredVote;

  /// No description provided for @loginRequiredFavorite.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to favorite!'**
  String get loginRequiredFavorite;

  /// No description provided for @loginRequiredEdit.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to edit posts!'**
  String get loginRequiredEdit;

  /// No description provided for @loginRequiredComment.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to comment!'**
  String get loginRequiredComment;

  /// No description provided for @loginRequiredReport.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to report posts!'**
  String get loginRequiredReport;

  /// No description provided for @loginRequiredFlag.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to flag posts!'**
  String get loginRequiredFlag;

  /// Number of posts currently blocked by the blacklist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{blocked 1 post} other{blocked {count} posts}}'**
  String postsBlocked(num count);

  /// Error shown when saving the blacklist failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update blacklist!'**
  String get blacklistUpdateFailed;

  /// Title of the prompt that adds a tag to the blacklist.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get blacklistAddTag;

  /// Title of the prompt that edits a blacklist entry.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get blacklistEditTag;

  /// No description provided for @denylistEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Blacklist entry removed'**
  String get denylistEntryDeleted;

  /// Tooltip of the toolbar button that adds the AI preset tags to the denylist.
  ///
  /// In en, this message translates to:
  /// **'Block AI content'**
  String get denylistPresetAi;

  /// Confirmation after the AI preset tags joined the denylist.
  ///
  /// In en, this message translates to:
  /// **'Blocked AI-generated content'**
  String get denylistPresetAiAdded;

  /// Notice that the AI preset is already fully on the denylist.
  ///
  /// In en, this message translates to:
  /// **'The blacklist already covers AI content'**
  String get denylistPresetAiExisting;

  /// Message shown when the blacklist contains no entries.
  ///
  /// In en, this message translates to:
  /// **'Your blacklist is empty'**
  String get blacklistEmpty;

  /// Hint text of the filter field on the blacklist page.
  ///
  /// In en, this message translates to:
  /// **'Filter blacklist'**
  String get blacklistFilterHint;

  /// Message shown when the filter matches no blacklist entries.
  ///
  /// In en, this message translates to:
  /// **'No entries match the filter'**
  String get blacklistNoMatch;

  /// Menu item that deletes an item.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get menuDelete;

  /// Name of the score filter.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get filterScore;

  /// Name of the favorite count filter.
  ///
  /// In en, this message translates to:
  /// **'Favorite count'**
  String get filterFavoriteCount;

  /// Name of the sort order filter.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get filterSortBy;

  /// Sort order option that sorts by newest posts.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// Sort order option that sorts by rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get filterRank;

  /// Sort order option that sorts randomly.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get filterRandom;

  /// Choice that leaves a filter at its default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get filterDefault;

  /// Name of the rating filter.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get filterRating;

  /// The safe rating.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get filterSafe;

  /// The questionable rating.
  ///
  /// In en, this message translates to:
  /// **'Questionable'**
  String get filterQuestionable;

  /// The explicit rating.
  ///
  /// In en, this message translates to:
  /// **'Explicit'**
  String get filterExplicit;

  /// Choice that does not restrict a filter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Name of the pool filter.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get filterPool;

  /// Description of the pool filter.
  ///
  /// In en, this message translates to:
  /// **'Has pool'**
  String get filterHasPool;

  /// Name of the child post filter.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get filterChild;

  /// Description of the child post filter.
  ///
  /// In en, this message translates to:
  /// **'Is child post'**
  String get filterIsChildPost;

  /// Name of the parent post filter.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get filterParent;

  /// Description of the parent post filter.
  ///
  /// In en, this message translates to:
  /// **'Is parent post'**
  String get filterIsParentPost;

  /// Name of the upload date filter.
  ///
  /// In en, this message translates to:
  /// **'Upload date'**
  String get filterUploadDate;

  /// Upload date option for the last day.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get filterLastDay;

  /// Upload date option for the last week.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get filterLastWeek;

  /// Upload date option for the last month.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get filterLastMonth;

  /// Upload date option for the last year.
  ///
  /// In en, this message translates to:
  /// **'Last Year'**
  String get filterLastYear;

  /// Name of the post status filter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// The active post status.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// The pending post status.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// The deleted post status.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get filterDeleted;

  /// The flagged post status.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get filterFlagged;

  /// Post status option that allows any status.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @filterFileType.
  ///
  /// In en, this message translates to:
  /// **'File type'**
  String get filterFileType;

  /// No description provided for @filterUploader.
  ///
  /// In en, this message translates to:
  /// **'Uploader'**
  String get filterUploader;

  /// No description provided for @filterWidth.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get filterWidth;

  /// No description provided for @filterHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get filterHeight;

  /// No description provided for @filterTagCount.
  ///
  /// In en, this message translates to:
  /// **'Tag count'**
  String get filterTagCount;

  /// No description provided for @filterTrue.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get filterTrue;

  /// No description provided for @filterFalse.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get filterFalse;

  /// No description provided for @filterImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get filterImages;

  /// No description provided for @filterVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get filterVideos;

  /// Name of the topic title filter.
  ///
  /// In en, this message translates to:
  /// **'Title contains'**
  String get filterTitleContains;

  /// Name of the category filter.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// The general topic category.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get filterGeneral;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'Site Bug Reports & Feature Requests'**
  String get filterSiteBugReports;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'Tag/Wiki Projects and Questions'**
  String get filterTagWikiProjects;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'Tag Alias and Implication Suggestions'**
  String get filterTagAliasSuggestions;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'Art Talk'**
  String get filterArtTalk;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'Off Topic'**
  String get filterOffTopic;

  /// A topic category.
  ///
  /// In en, this message translates to:
  /// **'e621 Tools and Applications'**
  String get filterE621Tools;

  /// Sort order option that sorts by newest topics first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get filterNewestFirst;

  /// Sort order option that sorts by oldest topics first.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get filterOldestFirst;

  /// Name of the sticky filter.
  ///
  /// In en, this message translates to:
  /// **'Sticky'**
  String get filterSticky;

  /// Description of the sticky filter.
  ///
  /// In en, this message translates to:
  /// **'Is sticky'**
  String get filterIsSticky;

  /// Name of the locked filter.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get filterLocked;

  /// Description of the locked filter.
  ///
  /// In en, this message translates to:
  /// **'Is locked'**
  String get filterIsLocked;

  /// Name of the pool description filter.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get filterDescription;

  /// Name of the pool creator filter.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get filterCreator;

  /// Description of the active pool filter.
  ///
  /// In en, this message translates to:
  /// **'Is active'**
  String get filterIsActive;

  /// The series pool category.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get filterSeries;

  /// The collection pool category.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get filterCollection;

  /// Sort order option that sorts pools by name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get filterName;

  /// Sort order option that sorts pools by creation date.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get filterCreated;

  /// Sort order option that sorts pools by update date.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get filterUpdated;

  /// Sort order option that sorts pools by post count.
  ///
  /// In en, this message translates to:
  /// **'Post count'**
  String get filterPostCount;

  /// Error shown when updating a post failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update post #{id}'**
  String postUpdateFailed(num id);

  /// Confirmation shown after updating a post.
  ///
  /// In en, this message translates to:
  /// **'Updated post #{id}'**
  String postUpdated(num id);

  /// Error shown when a single post failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load post'**
  String get failedToLoadPost;

  /// Message shown when a post does not exist.
  ///
  /// In en, this message translates to:
  /// **'Post not found'**
  String get postNotFound;

  /// Title of the comment list drawer.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// Title of a post's comment page.
  ///
  /// In en, this message translates to:
  /// **'#{postId} comments'**
  String commentsOfPost(num postId);

  /// Label of the comment sorting switch.
  ///
  /// In en, this message translates to:
  /// **'Comment order'**
  String get commentOrder;

  /// Message shown when there are no comments.
  ///
  /// In en, this message translates to:
  /// **'No comments'**
  String get noComments;

  /// Error shown when comments failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comments'**
  String get failedToLoadComments;

  /// Title of the comment loading page.
  ///
  /// In en, this message translates to:
  /// **'Comment #{id}'**
  String commentTitle(num id);

  /// Error shown when a comment failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load comment'**
  String get failedToLoadComment;

  /// Message shown when a comment does not exist.
  ///
  /// In en, this message translates to:
  /// **'Comment not found'**
  String get commentNotFound;

  /// Title of the comment editor.
  ///
  /// In en, this message translates to:
  /// **'#{postId} comment'**
  String commentEditorTitle(num postId);

  /// Error shown when sending a comment failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send comment!'**
  String get commentSendFailed;

  /// Confirmation shown after sending a comment.
  ///
  /// In en, this message translates to:
  /// **'Comment sent!'**
  String get commentSent;

  /// Tooltip of the hidden comment indicator.
  ///
  /// In en, this message translates to:
  /// **'This comment is hidden'**
  String get commentHidden;

  /// Error shown when upvoting a comment failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upvote comment #{id}'**
  String commentUpvoteFailed(num id);

  /// Error shown when downvoting a comment failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to downvote comment #{id}'**
  String commentDownvoteFailed(num id);

  /// Error shown when editing a comment requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to edit comments!'**
  String get commentLoginRequiredEdit;

  /// Error shown when replying to a comment requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to reply to comments!'**
  String get commentLoginRequiredReply;

  /// Error shown when reporting a comment requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to report comments!'**
  String get commentLoginRequiredReport;

  /// Confirmation shown after copying a comment id.
  ///
  /// In en, this message translates to:
  /// **'Copied comment id #{id}'**
  String commentCopiedId(num id);

  /// Warning attached to a comment or reply whose author was warned.
  ///
  /// In en, this message translates to:
  /// **'User received a warning for this message'**
  String get warningUserWarned;

  /// Warning attached to a comment or reply whose author received a record.
  ///
  /// In en, this message translates to:
  /// **'User received a record for this message'**
  String get warningUserRecorded;

  /// Warning attached to a comment or reply whose author was banned.
  ///
  /// In en, this message translates to:
  /// **'User was banned for this message'**
  String get warningUserBanned;

  /// Title of the reply list drawer.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get repliesTitle;

  /// Label of the reply sorting switch.
  ///
  /// In en, this message translates to:
  /// **'Reply order'**
  String get replyOrder;

  /// Title of the reply loading page.
  ///
  /// In en, this message translates to:
  /// **'Reply #{id}'**
  String replyTitle(num id);

  /// Error shown when a reply failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reply'**
  String get failedToLoadReply;

  /// Message shown when a reply does not exist.
  ///
  /// In en, this message translates to:
  /// **'Reply not found'**
  String get replyNotFound;

  /// Title of the reply editor.
  ///
  /// In en, this message translates to:
  /// **'#{topicId} reply'**
  String replyEditorTitle(num topicId);

  /// Error shown when sending a reply failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send reply!'**
  String get replySendFailed;

  /// Confirmation shown after sending a reply.
  ///
  /// In en, this message translates to:
  /// **'Reply sent!'**
  String get replySent;

  /// Tooltip of the hidden reply indicator.
  ///
  /// In en, this message translates to:
  /// **'This reply is hidden'**
  String get replyHidden;

  /// Error shown when editing a reply requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to edit replies!'**
  String get replyLoginRequiredEdit;

  /// Error shown when replying requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to reply!'**
  String get replyLoginRequiredReply;

  /// Error shown when reporting a reply requires a login.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to report replies!'**
  String get replyLoginRequiredReport;

  /// Confirmation shown after copying a reply id.
  ///
  /// In en, this message translates to:
  /// **'Copied reply id #{id}'**
  String replyCopiedId(num id);

  /// Menu item that replies to an item.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get menuReply;

  /// Menu item that copies an id to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy ID'**
  String get menuCopyId;

  /// Menu item that refreshes a list.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get menuRefresh;

  /// Tooltip of copy buttons.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// Button that saves changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Tooltip to reveal a hidden value.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get actionShow;

  /// Tooltip to hide a visible value.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get actionHide;

  /// Warning that a destructive action is permanent.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get actionCannotBeUndone;

  /// Label of info buttons and sections.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// Title of the wiki loading page. The placeholder is an id reference like '#123' or a wiki title.
  ///
  /// In en, this message translates to:
  /// **'Wiki {idOrTitle}'**
  String wikiTitle(String idOrTitle);

  /// Error shown when a wiki page failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load wiki'**
  String get failedToLoadWiki;

  /// Message shown when a wiki page does not exist.
  ///
  /// In en, this message translates to:
  /// **'Wiki not found'**
  String get wikiNotFound;

  /// Confirmation shown after copying a wiki id.
  ///
  /// In en, this message translates to:
  /// **'Copied wiki id #{id}'**
  String wikiCopiedId(num id);

  /// Label of the wiki id info row.
  ///
  /// In en, this message translates to:
  /// **'id'**
  String get wikiInfoId;

  /// Label of the wiki alias info row.
  ///
  /// In en, this message translates to:
  /// **'alias'**
  String get wikiInfoAlias;

  /// Label of the wiki creation date info row.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get wikiInfoCreated;

  /// Label of the wiki update date info row.
  ///
  /// In en, this message translates to:
  /// **'updated'**
  String get wikiInfoUpdated;

  /// Label of the wiki lock info row.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get wikiInfoLocked;

  /// Positive value of info rows.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get wikiInfoYes;

  /// Negative value of info rows.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get wikiInfoNo;

  /// No description provided for @userSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get userSectionAbout;

  /// No description provided for @userSectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get userSectionInfo;

  /// Title of the user loading page. The placeholder is an id reference like '#123' or a username.
  ///
  /// In en, this message translates to:
  /// **'User {idOrName}'**
  String userTitle(String idOrName);

  /// Error shown when a user failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load user'**
  String get failedToLoadUser;

  /// Message shown when a user does not exist.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// Header of the commission info section on the user page.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get userComission;

  /// Label of the user id info row.
  ///
  /// In en, this message translates to:
  /// **'id'**
  String get userId;

  /// Label of the join date info row.
  ///
  /// In en, this message translates to:
  /// **'joined'**
  String get userJoined;

  /// Label of the user rank info row.
  ///
  /// In en, this message translates to:
  /// **'rank'**
  String get userRank;

  /// Label of the user post count info row.
  ///
  /// In en, this message translates to:
  /// **'posts'**
  String get userPosts;

  /// Label of the user post edit count info row.
  ///
  /// In en, this message translates to:
  /// **'edits'**
  String get userEdits;

  /// No description provided for @userStatus.
  ///
  /// In en, this message translates to:
  /// **'status'**
  String get userStatus;

  /// No description provided for @userPermissions.
  ///
  /// In en, this message translates to:
  /// **'permissions'**
  String get userPermissions;

  /// No description provided for @userFeedback.
  ///
  /// In en, this message translates to:
  /// **'feedback'**
  String get userFeedback;

  /// No description provided for @userUploadSlots.
  ///
  /// In en, this message translates to:
  /// **'upload slots'**
  String get userUploadSlots;

  /// No description provided for @userUploadKarma.
  ///
  /// In en, this message translates to:
  /// **'upload karma'**
  String get userUploadKarma;

  /// No description provided for @userNoteEdits.
  ///
  /// In en, this message translates to:
  /// **'note edits'**
  String get userNoteEdits;

  /// No description provided for @userWikiEdits.
  ///
  /// In en, this message translates to:
  /// **'wiki edits'**
  String get userWikiEdits;

  /// No description provided for @userArtistEdits.
  ///
  /// In en, this message translates to:
  /// **'artist edits'**
  String get userArtistEdits;

  /// No description provided for @userPoolEdits.
  ///
  /// In en, this message translates to:
  /// **'pool edits'**
  String get userPoolEdits;

  /// Label of the user favorite count info row.
  ///
  /// In en, this message translates to:
  /// **'favorites'**
  String get userFavorites;

  /// Label of the user comment count info row.
  ///
  /// In en, this message translates to:
  /// **'comments'**
  String get userComments;

  /// Label of the user forum post count info row.
  ///
  /// In en, this message translates to:
  /// **'forum'**
  String get userForum;

  /// Confirmation shown after copying a user id.
  ///
  /// In en, this message translates to:
  /// **'Copied user id #{id}'**
  String userCopiedId(num id);

  /// Title of the logs page.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logsTitle;

  /// Title of the logs page for a specific date.
  ///
  /// In en, this message translates to:
  /// **'Logs - {date}'**
  String logsTitleDate(String date);

  /// Number of selected log entries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} logs}}'**
  String selectionLogsCount(num count);

  /// Number of selected log files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} log files}}'**
  String selectionLogsFilesCount(num count);

  /// Header of the log level filter section.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get logsLevels;

  /// Header of the log recording settings section.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get logsRecording;

  /// Switch that records verbose logs.
  ///
  /// In en, this message translates to:
  /// **'Verbose'**
  String get logsVerbose;

  /// Subtitle of the verbose switch when all levels are recorded.
  ///
  /// In en, this message translates to:
  /// **'all levels recorded'**
  String get logsVerboseAll;

  /// Subtitle of the verbose switch naming the minimum recorded level.
  ///
  /// In en, this message translates to:
  /// **'{level} and above'**
  String logsVerboseMinimum(String level);

  /// Title of the log file list page.
  ///
  /// In en, this message translates to:
  /// **'Log Files'**
  String get logFilesTitle;

  /// Error shown when log files failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load log files!'**
  String get failedToLoadLogFiles;

  /// Message shown when there are no log files.
  ///
  /// In en, this message translates to:
  /// **'No log files available!'**
  String get noLogFiles;

  /// Label of the live log source tile in the log file list.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get logsLive;

  /// Message shown when there are no log entries.
  ///
  /// In en, this message translates to:
  /// **'No logs'**
  String get noLogs;

  /// Error shown when a log file failed to read.
  ///
  /// In en, this message translates to:
  /// **'Failed to read the log'**
  String get failedToReadLog;

  /// Message shown when no errors have been logged.
  ///
  /// In en, this message translates to:
  /// **'No errors logged'**
  String get noErrorsLogged;

  /// Number of errors logged in the current session.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error} other{{count} errors}}'**
  String logsErrorsCount(num count);

  /// Button that opens the full logs page.
  ///
  /// In en, this message translates to:
  /// **'All logs'**
  String get logsAll;

  /// Button that dismisses all logged errors.
  ///
  /// In en, this message translates to:
  /// **'Dismiss all'**
  String get logsDismissAll;

  /// Title of the log file deletion dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} log files?'**
  String logsDeleteTitle(num count);

  /// Header of the account list in the identity picker.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get identityAccounts;

  /// Title of the page that adds an account.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get identityAdd;

  /// Title of the page that edits an account.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get identityEdit;

  /// Title of the account removal dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove account?'**
  String get identityRemoveTitle;

  /// Body of the account removal dialog.
  ///
  /// In en, this message translates to:
  /// **'All its data will be permanently removed, including history and follows.'**
  String get identityRemoveBody;

  /// Name shown for identities without a username.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get identityAnonymous;

  /// Reason shown when the host rejected the login credentials.
  ///
  /// In en, this message translates to:
  /// **'The site rejected these credentials. Check your username and API key.'**
  String get identityCredentialsRejected;

  /// Reason shown when the host could not be reached to verify the credentials.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the site to verify these credentials.'**
  String get identityVerifyUnreachable;

  /// Error shown when adding a duplicate identity.
  ///
  /// In en, this message translates to:
  /// **'You already have an identity under this host and username.'**
  String get identityDuplicate;

  /// Error shown when logging in failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to log in. \n{reason}'**
  String identityLoginFailed(String reason);

  /// Fallback reason shown when logging in failed without details.
  ///
  /// In en, this message translates to:
  /// **'Check your network connection and login details'**
  String get identityLoginCheckDetails;

  /// Label of the account host input field.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get identitySite;

  /// Error shown when the host field is empty.
  ///
  /// In en, this message translates to:
  /// **'You must provide a host URL.'**
  String get identityHostRequired;

  /// Error shown when the host URL is invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid host URL'**
  String get identityHostInvalid;

  /// Tooltip of the read-only host field.
  ///
  /// In en, this message translates to:
  /// **'Site can\'t be changed. Add a new account to use a different one.'**
  String get identityHostReadOnly;

  /// Label of the account username input field.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get identityUsernameLabel;

  /// Error shown when the username field is empty.
  ///
  /// In en, this message translates to:
  /// **'You must provide a username.'**
  String get identityUsernameRequired;

  /// Label of the account api key input field.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get identityApikeyLabel;

  /// Link that opens the api key page of the current site.
  ///
  /// In en, this message translates to:
  /// **'Where do I find my API key?'**
  String get identityApikeyHelp;

  /// Error shown when the api key field is empty.
  ///
  /// In en, this message translates to:
  /// **'You must provide an API key.\ne.g. 1ca1d165e973d7f8d35b7deb7a2ae54c'**
  String get identityApikeyRequired;

  /// Error shown when the api key is malformed.
  ///
  /// In en, this message translates to:
  /// **'the API key is a sequence of 24 or 32 latin letters and digits\nfor example 1ca1d165e973d7f8d35b7deb7a2ae54c'**
  String get identityApikeyInvalid;

  /// Link that opens the registration page of the current site.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up here'**
  String get identitySignupPrompt;

  /// Hint below the account host input field.
  ///
  /// In en, this message translates to:
  /// **'The site that hosts your account and posts.'**
  String get identityHostHint;

  /// No description provided for @identityInsecureHostBody.
  ///
  /// In en, this message translates to:
  /// **'This address uses http://, so your username and API key travel the network unencrypted. Anyone on the same network could read them. Continue only on networks you trust.'**
  String get identityInsecureHostBody;

  /// No description provided for @identityInsecureHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with an insecure site?'**
  String get identityInsecureHostTitle;

  /// Segment that selects the sign-in mode of the account form.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get identitySignIn;

  /// Segment that selects the guest mode of the account form.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get identityGuest;

  /// Button that logs in with the entered credentials.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get identityLogin;

  /// Button that continues without an account.
  ///
  /// In en, this message translates to:
  /// **'Browse anonymously'**
  String get identityBrowseAnonymously;

  /// Message of the login loading dialog.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {host} as {username}…'**
  String identityConnecting(String host, String username);

  /// No description provided for @identityActivateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to activate identity: {error}'**
  String identityActivateFailed(Object error);

  /// No description provided for @traitsActivateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to activate traits: {error}'**
  String traitsActivateFailed(Object error);

  /// Error shown when identities failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load identities'**
  String get failedToLoadIdentities;

  /// Button that returns to the previous onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// Button that advances to the next onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Title of the welcome onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {app}'**
  String onboardingWelcomeTitle(String app);

  /// Body of the welcome onboarding step.
  ///
  /// In en, this message translates to:
  /// **'A sophisticated booru browser.'**
  String get onboardingWelcomeBody;

  /// Title of the theme onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Pick a look'**
  String get onboardingThemeTitle;

  /// Body of the theme onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Try one on. You can always change your mind later.'**
  String get onboardingThemeBody;

  /// No description provided for @onboardingQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Tune your media'**
  String get onboardingQualityTitle;

  /// No description provided for @onboardingQualityBody.
  ///
  /// In en, this message translates to:
  /// **'Pick how heavy videos and thumbnails load. You can change this later in the settings.'**
  String get onboardingQualityBody;

  /// Title of the login onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Connect an account'**
  String get onboardingLoginTitle;

  /// Title of the language onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get onboardingLanguageTitle;

  /// Prompt title for adding a tag to the subscriptions page.
  ///
  /// In en, this message translates to:
  /// **'Add to subscriptions'**
  String get followAddToSubscriptions;

  /// Empty state of the subscriptions page.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions'**
  String get followNoSubscriptions;

  /// Error state of the subscriptions page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load subscriptions'**
  String get followFailedToLoadSubscriptions;

  /// Prompt title for adding a tag to the bookmarks page.
  ///
  /// In en, this message translates to:
  /// **'Add to bookmarks'**
  String get followAddToBookmarks;

  /// Empty state of the bookmarks page.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks'**
  String get followNoBookmarks;

  /// Error state of the bookmarks page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load bookmarks'**
  String get followFailedToLoadBookmarks;

  /// Title of the unseen posts tile in the subscriptions drawer.
  ///
  /// In en, this message translates to:
  /// **'unseen posts'**
  String get followUnseenPosts;

  /// Subtitle of the unseen posts tile, marking posts as seen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{mark 1 post as seen} other{mark {count} posts as seen}}'**
  String followMarkPostsSeen(num count);

  /// Subtitle of the unseen posts tile when nothing is unseen.
  ///
  /// In en, this message translates to:
  /// **'no unseen posts'**
  String get followNoUnseenPosts;

  /// Title of the unseen filter switch in the subscriptions drawer.
  ///
  /// In en, this message translates to:
  /// **'show unseen first'**
  String get followShowUnseenFirst;

  /// Subtitle of the unseen filter switch when filtering.
  ///
  /// In en, this message translates to:
  /// **'filtering for unseen'**
  String get followFilteringUnseen;

  /// Subtitle of the unseen filter switch when not filtering.
  ///
  /// In en, this message translates to:
  /// **'all posts shown'**
  String get followAllPostsShown;

  /// Title of the force sync tile in the subscriptions drawer.
  ///
  /// In en, this message translates to:
  /// **'Force sync'**
  String get followForceSync;

  /// Subtitle of the force sync tile when idle.
  ///
  /// In en, this message translates to:
  /// **'sync all follows'**
  String get followSyncAllFollows;

  /// Subtitle of the force sync tile while syncing, with a progress value.
  ///
  /// In en, this message translates to:
  /// **'syncing follows... {progress}'**
  String followSyncingFollows(String progress);

  /// Title of the follow editor page.
  ///
  /// In en, this message translates to:
  /// **'Edit follows'**
  String get followEditorTitle;

  /// Section title of the subscription list in the follow editor.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get followSubscribe;

  /// Prompt title for editing a follow's tags.
  ///
  /// In en, this message translates to:
  /// **'Edit follow'**
  String get followEditPrompt;

  /// Label of the text field renaming a follow.
  ///
  /// In en, this message translates to:
  /// **'Follow title'**
  String get followTitlePrompt;

  /// Menu action marking a follow as read.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get followMarkAsRead;

  /// Menu action disabling notifications of a follow.
  ///
  /// In en, this message translates to:
  /// **'Disable notifications'**
  String get followDisableNotifications;

  /// Menu action enabling notifications of a follow.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get followEnableNotifications;

  /// Menu action renaming a follow.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get followRename;

  /// Unseen counter label on a follow tile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new post} other{{label} new posts}}'**
  String followNewPosts(num count, String label);

  /// Title of the follow selection app bar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follow} other{{count} follows}}'**
  String followSelectionCount(num count);

  /// Alias label on a follow tile.
  ///
  /// In en, this message translates to:
  /// **'alias {alias}'**
  String followAlias(String? alias);

  /// Title of the history selection app bar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String historySelectionCount(num count);

  /// No description provided for @historyEntriesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 history entry} other{Deleted {count} history entries}}'**
  String historyEntriesDeleted(int count);

  /// Title of the clear history tile in the history drawer.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get historyClear;

  /// Subtitle of the clear history tile.
  ///
  /// In en, this message translates to:
  /// **'Delete all entries'**
  String get historyClearSubtitle;

  /// Title of the clear history confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get historyClearConfirm;

  /// Body of the clear history confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'All history entries will be permanently deleted. This action cannot be undone.'**
  String get historyClearConfirmBody;

  /// Confirmation button of the clear history dialog.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get historyClearAction;

  /// Title of the history limit dialog.
  ///
  /// In en, this message translates to:
  /// **'History limit'**
  String get historyLimit;

  /// Body of the history limit dialog explaining its effects.
  ///
  /// In en, this message translates to:
  /// **'Enabling history limit means all history entries beyond {amount} and all entries older than {months} months are automatically deleted.'**
  String historyLimitEnableBody(String amount, num months);

  /// Title of the history limit switch in the history drawer.
  ///
  /// In en, this message translates to:
  /// **'Limit history'**
  String get historyLimitTitle;

  /// Subtitle of the history limit switch when enabled.
  ///
  /// In en, this message translates to:
  /// **'Limited to newer than {months} months or less than {amount} entries.'**
  String historyLimitOn(String amount, num months);

  /// Subtitle of the history limit switch when disabled.
  ///
  /// In en, this message translates to:
  /// **'history is infinite'**
  String get historyLimitOff;

  /// Section header of the history category filters.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get historyEntries;

  /// Section header of the history type filters.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get historyType;

  /// Category filter showing visited items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get historyItems;

  /// Category filter showing visited searches.
  ///
  /// In en, this message translates to:
  /// **'Searches'**
  String get historySearches;

  /// Type filter showing wiki history entries.
  ///
  /// In en, this message translates to:
  /// **'Wikis'**
  String get historyWikis;

  /// Type filter showing user history entries.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get historyUsers;

  /// Empty state of the history page.
  ///
  /// In en, this message translates to:
  /// **'Your history is empty'**
  String get historyEmpty;

  /// Error state of the history page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history'**
  String get historyFailedToLoad;

  /// Placeholder shown when a history entry has no description.
  ///
  /// In en, this message translates to:
  /// **'no description'**
  String get historyNoDescription;

  /// Name of the hot posts search in the history.
  ///
  /// In en, this message translates to:
  /// **'Hot posts'**
  String get historyHotPosts;

  /// Name of a visited post in the history.
  ///
  /// In en, this message translates to:
  /// **'Post #{id}'**
  String historyLinkPost(num id);

  /// Name of a visited user in the history.
  ///
  /// In en, this message translates to:
  /// **'User #{id}'**
  String historyLinkUser(num id);

  /// Name of a visited wiki page in the history.
  ///
  /// In en, this message translates to:
  /// **'Wiki #{id}'**
  String historyLinkWiki(num id);

  /// Name of a visited user page in the history, looked up by name.
  ///
  /// In en, this message translates to:
  /// **'{id} - User'**
  String historyLinkUserByName(String id);

  /// Name of a visited wiki page in the history, looked up by title.
  ///
  /// In en, this message translates to:
  /// **'{id} - Wiki'**
  String historyLinkWikiByName(String id);

  /// Name of a visited search in the history, combining its type and query.
  ///
  /// In en, this message translates to:
  /// **'{type} - {query}'**
  String historySearchQuery(String type, String query);

  /// Menu action opening the wiki of a searched tag.
  ///
  /// In en, this message translates to:
  /// **'Wiki'**
  String get historyWiki;

  /// Empty state of the pools page.
  ///
  /// In en, this message translates to:
  /// **'No pools'**
  String get poolEmpty;

  /// Error state of the pools page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load pools'**
  String get poolFailedToLoadPools;

  /// Label of the pool title search filter.
  ///
  /// In en, this message translates to:
  /// **'Pool title'**
  String get poolTitle;

  /// Info row label of the post count of a pool.
  ///
  /// In en, this message translates to:
  /// **'posts'**
  String get poolInfoPosts;

  /// Info row label of the id of a pool.
  ///
  /// In en, this message translates to:
  /// **'id'**
  String get poolInfoId;

  /// Info row label of the activity state of a pool.
  ///
  /// In en, this message translates to:
  /// **'activity'**
  String get poolInfoActivity;

  /// Info row value of an active pool.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get poolInfoActive;

  /// Info row value of an inactive pool.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get poolInfoInactive;

  /// Info row label of the creation date of a pool.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get poolInfoCreated;

  /// Info row label of the last update of a pool.
  ///
  /// In en, this message translates to:
  /// **'updated'**
  String get poolInfoUpdated;

  /// Snackbar shown after copying the id of a pool.
  ///
  /// In en, this message translates to:
  /// **'Copied pool id #{id}'**
  String poolCopiedId(num id);

  /// Title of the pool loading page.
  ///
  /// In en, this message translates to:
  /// **'Pool #{id}'**
  String poolLink(num id);

  /// Error state of the pool loading page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load pool'**
  String get poolFailedToLoadPool;

  /// Empty state of the pool loading page.
  ///
  /// In en, this message translates to:
  /// **'Pool not found'**
  String get poolNotFound;

  /// Title of the pool order switch in the pool drawer.
  ///
  /// In en, this message translates to:
  /// **'Pool order'**
  String get poolOrder;

  /// Subtitle of the pool order switch when sorting oldest first.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get poolOldestFirst;

  /// Subtitle of the pool order switch when sorting newest first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get poolNewestFirst;

  /// Title of the pool reader mode switch in the pool drawer.
  ///
  /// In en, this message translates to:
  /// **'Pool reader mode'**
  String get poolReaderMode;

  /// Subtitle of the pool reader mode switch when enabled.
  ///
  /// In en, this message translates to:
  /// **'large images'**
  String get poolReaderLargeImages;

  /// Subtitle of the pool reader mode switch when disabled.
  ///
  /// In en, this message translates to:
  /// **'normal grid'**
  String get poolReaderNormalGrid;

  /// Title of the topics page.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topicsTitle;

  /// Title of the tag edit switch in the topics drawer.
  ///
  /// In en, this message translates to:
  /// **'Hide tags edits'**
  String get topicHideTagEdits;

  /// Subtitle of the tag edit switch when hidden.
  ///
  /// In en, this message translates to:
  /// **'hidden'**
  String get topicTagEditsHidden;

  /// Subtitle of the tag edit switch when visible.
  ///
  /// In en, this message translates to:
  /// **'visible'**
  String get topicTagEditsVisible;

  /// Title of the topic loading page.
  ///
  /// In en, this message translates to:
  /// **'Topic #{id}'**
  String topicLink(num id);

  /// Error state of the topic loading page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load topic'**
  String get topicFailedToLoadTopic;

  /// Empty state of the topic loading page.
  ///
  /// In en, this message translates to:
  /// **'Topic not found'**
  String get topicNotFound;

  /// Empty state of the topics page.
  ///
  /// In en, this message translates to:
  /// **'No topics'**
  String get topicEmpty;

  /// Error state of the topics page.
  ///
  /// In en, this message translates to:
  /// **'Failed to load topics'**
  String get topicFailedToLoadTopics;

  /// Info row label of the reply count of a topic.
  ///
  /// In en, this message translates to:
  /// **'replies'**
  String get topicInfoReplies;

  /// Info row label of the id of a topic.
  ///
  /// In en, this message translates to:
  /// **'id'**
  String get topicInfoId;

  /// Snackbar shown after copying the id of a topic.
  ///
  /// In en, this message translates to:
  /// **'Copied topic id #{id}'**
  String topicCopiedId(num id);

  /// Info row label of the locked state of a topic.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get topicInfoLocked;

  /// Info row value confirming a topic state.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get topicInfoYes;

  /// Info row value denying a topic state.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get topicInfoNo;

  /// Info row label of the creation date of a topic.
  ///
  /// In en, this message translates to:
  /// **'created'**
  String get topicInfoCreated;

  /// Info row label of the last update of a topic.
  ///
  /// In en, this message translates to:
  /// **'updated'**
  String get topicInfoUpdated;

  /// Name of the tags filter used by the tag prompt.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get filterTags;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to perform this action.'**
  String get loginRequired;

  /// No description provided for @actionChooseIdentity.
  ///
  /// In en, this message translates to:
  /// **'Choose identity'**
  String get actionChooseIdentity;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// Button on the post detail page opening the comment section.
  ///
  /// In en, this message translates to:
  /// **'COMMENTS ({count})'**
  String detailCommentsButton(num count);

  /// Section header of the file info of a post.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get detailFile;

  /// Section header of the sources of a post.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get detailSources;

  /// Placeholder shown when a post has no sources.
  ///
  /// In en, this message translates to:
  /// **'no sources'**
  String get detailNoSources;

  /// Section header listing the child posts of a post.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get detailChildren;

  /// Section header of the deletion flag reason of a post.
  ///
  /// In en, this message translates to:
  /// **'Deletion'**
  String get detailDeletion;

  /// Section header listing the blacklist entries that blocked a post.
  ///
  /// In en, this message translates to:
  /// **'Blacklisted'**
  String get detailBlacklisted;

  /// Placeholder shown when a post has no artist tags.
  ///
  /// In en, this message translates to:
  /// **'no artist'**
  String get detailNoArtist;

  /// Post count of a pool shown on a pool relation tile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 post} other{{count} posts}}'**
  String detailPoolPosts(num count);

  /// Snackbar shown after copying the id of a post.
  ///
  /// In en, this message translates to:
  /// **'Copied post id #{id}'**
  String postCopiedId(num id);

  /// Error shown when upvoting a post failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upvote Post #{id}'**
  String postUpvoteFailed(num id);

  /// Error shown when downvoting a post failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to downvote Post #{id}'**
  String postDownvoteFailed(num id);

  /// Error shown when adding a post to favorites failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add Post #{id} to favorites'**
  String postAddFavoriteFailed(num id);

  /// Error shown when removing a post from favorites failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove Post #{id} from favorites'**
  String postRemoveFavoriteFailed(num id);

  /// Tooltip of the DText editor button enclosing a section block.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get editorSection;

  /// Tooltip of the DText editor button enclosing a quote block.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get editorQuote;

  /// Tooltip of the DText editor button enclosing a code block.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get editorCode;

  /// Tooltip of the DText editor button enclosing a spoiler block.
  ///
  /// In en, this message translates to:
  /// **'Spoiler'**
  String get editorSpoiler;

  /// Tooltip of the DText editor button enclosing bold text.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get editorBold;

  /// Tooltip of the DText editor button enclosing italic text.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get editorItalic;

  /// Tooltip of the DText editor button enclosing underlined text.
  ///
  /// In en, this message translates to:
  /// **'Underlined'**
  String get editorUnderlined;

  /// Tooltip of the DText editor button enclosing struck-through text.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get editorStrikethrough;

  /// Placeholder shown in the preview pane of the DText editor.
  ///
  /// In en, this message translates to:
  /// **'your text here'**
  String get editorPreviewPlaceholder;

  /// Tab label of the editing pane of the text editor.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get editorWrite;

  /// Tab label of the preview pane of the text editor.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get editorPreview;

  /// Hint text of the text editor input field.
  ///
  /// In en, this message translates to:
  /// **'type here...'**
  String get editorTypeHere;

  /// Placeholder shown when the tag counter drawer found no tags.
  ///
  /// In en, this message translates to:
  /// **'no tags'**
  String get tagNoTags;

  /// Error state of the tag counter drawer.
  ///
  /// In en, this message translates to:
  /// **'failed to load tags'**
  String get tagFailedToLoadTags;

  /// Error shown when the wiki entry of a tag failed to load.
  ///
  /// In en, this message translates to:
  /// **'unable to retrieve wiki entry'**
  String get tagUnableToRetrieveWiki;

  /// Placeholder shown when a tag has no wiki entry.
  ///
  /// In en, this message translates to:
  /// **'no wiki entry'**
  String get tagNoWikiEntry;

  /// Name of the general tag category.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get tagCategoryGeneral;

  /// Name of the species tag category.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get tagCategorySpecies;

  /// Name of the character tag category.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get tagCategoryCharacter;

  /// Name of the copyright tag category.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get tagCategoryCopyright;

  /// Name of the meta tag category.
  ///
  /// In en, this message translates to:
  /// **'Meta'**
  String get tagCategoryMeta;

  /// Name of the lore tag category.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get tagCategoryLore;

  /// Name of the artist tag category.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get tagCategoryArtist;

  /// Name of the contributor tag category.
  ///
  /// In en, this message translates to:
  /// **'Contributor'**
  String get tagCategoryContributor;

  /// Name of the invalid tag category.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get tagCategoryInvalid;

  /// Title of the post description editor page.
  ///
  /// In en, this message translates to:
  /// **'#{postId} description'**
  String editDescriptionTitle(num postId);

  /// Hint text of the post description input field.
  ///
  /// In en, this message translates to:
  /// **'Enter post description...'**
  String get editDescriptionHint;

  /// Error text shown when the parent id input is not a number.
  ///
  /// In en, this message translates to:
  /// **'Invalid number format'**
  String get editInvalidNumber;

  /// Error text shown when a parent post does not exist.
  ///
  /// In en, this message translates to:
  /// **'Invalid parent post'**
  String get editInvalidParent;

  /// Label of the parent id input field of the post edit form.
  ///
  /// In en, this message translates to:
  /// **'Parent ID (optional)'**
  String get editParentIdLabel;

  /// Hint text of the parent id input field of the post edit form.
  ///
  /// In en, this message translates to:
  /// **'Parent post ID'**
  String get editParentIdHint;

  /// Label of the edit reason input field of the post edit form.
  ///
  /// In en, this message translates to:
  /// **'Edit reason (optional)'**
  String get editReasonLabel;

  /// Hint text of the edit reason input field of the post edit form.
  ///
  /// In en, this message translates to:
  /// **'Why are you editing this post?'**
  String get editReasonHint;

  /// Title of the post sources editor page.
  ///
  /// In en, this message translates to:
  /// **'#{postId} sources'**
  String editSourcesTitle(num postId);

  /// Hint text of the tags input field of the post edit form.
  ///
  /// In en, this message translates to:
  /// **'space separated tags'**
  String get editTagsHint;

  /// Error shown when the tag preview failed to load.
  ///
  /// In en, this message translates to:
  /// **'Error loading tag preview: {error}'**
  String editTagPreviewFailed(String error);

  /// Status label of a tag that does not exist yet.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get editTagStatusNew;

  /// Status label of a tag in the invalid category.
  ///
  /// In en, this message translates to:
  /// **'invalid'**
  String get editTagStatusInvalid;

  /// Status label of a tag without any posts.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get editTagStatusEmpty;

  /// Status label of a rarely used general tag.
  ///
  /// In en, this message translates to:
  /// **'underused'**
  String get editTagStatusUnderused;

  /// Success message after reporting a comment.
  ///
  /// In en, this message translates to:
  /// **'Reported comment #{id}'**
  String reportCommentSuccess(num id);

  /// Error message after failing to report a comment.
  ///
  /// In en, this message translates to:
  /// **'Failed to report comment #{id}'**
  String reportCommentFailed(num id);

  /// Success message after reporting a reply.
  ///
  /// In en, this message translates to:
  /// **'Reported reply #{id}'**
  String reportReplySuccess(num id);

  /// Error message after failing to report a reply.
  ///
  /// In en, this message translates to:
  /// **'Failed to report reply #{id}'**
  String reportReplyFailed(num id);

  /// Success message after reporting a user.
  ///
  /// In en, this message translates to:
  /// **'Reported user #{id}'**
  String reportUserSuccess(num id);

  /// Error message after failing to report a user.
  ///
  /// In en, this message translates to:
  /// **'Failed to report user #{id}'**
  String reportUserFailed(num id);

  /// Success message after reporting a post.
  ///
  /// In en, this message translates to:
  /// **'Reported post #{id}'**
  String reportPostSuccess(num id);

  /// Error message after failing to report a post.
  ///
  /// In en, this message translates to:
  /// **'Failed to report post #{id}'**
  String reportPostFailed(num id);

  /// Error text shown when no report type was selected.
  ///
  /// In en, this message translates to:
  /// **'Type cannot be empty'**
  String get reportTypeRequired;

  /// Label of the report reason input field.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReason;

  /// Error text shown when the report reason is empty.
  ///
  /// In en, this message translates to:
  /// **'Reason cannot be empty'**
  String get reportReasonRequired;

  /// Success message after submitting a report.
  ///
  /// In en, this message translates to:
  /// **'Submitted report'**
  String get reportSubmitted;

  /// Error message after failing to submit a report.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit report'**
  String get reportSubmitFailed;

  /// Name of the rating abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'Rating Abuse'**
  String get reportTypeRating;

  /// Name of the malicious file post report type.
  ///
  /// In en, this message translates to:
  /// **'Malicious File'**
  String get reportTypeFile;

  /// Name of the malicious source post report type.
  ///
  /// In en, this message translates to:
  /// **'Malicious Source'**
  String get reportTypeSource;

  /// Name of the description abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'Description Abuse'**
  String get reportTypeDescription;

  /// Name of the note abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'Note Abuse'**
  String get reportTypeNote;

  /// Name of the tagging abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'Tagging Abuse'**
  String get reportTypeTagging;

  /// Description of the rating abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'The rating of the submission has been set to something incorrect.'**
  String get reportTypeRatingBody;

  /// Description of the malicious file post report type.
  ///
  /// In en, this message translates to:
  /// **'The file contains either malicious code or contains a hidden file archive. This is not for imagery depicted in the image itself.'**
  String get reportTypeFileBody;

  /// Description of the malicious source post report type.
  ///
  /// In en, this message translates to:
  /// **'One or more of the listed sources link to malicious pages or pay content.'**
  String get reportTypeSourceBody;

  /// Description of the description abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'The description contains malicious content, or has been edited to contain abusive material.'**
  String get reportTypeDescriptionBody;

  /// Description of the note abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'The notes on this post are wrong, harassive, or otherwise abusive.'**
  String get reportTypeNoteBody;

  /// Description of the tagging abuse post report type.
  ///
  /// In en, this message translates to:
  /// **'One or more tags on this post aren\'t valid or one or more valid tags have been removed from this post.'**
  String get reportTypeTaggingBody;

  /// Success message after flagging a post.
  ///
  /// In en, this message translates to:
  /// **'Flagged post #{id}'**
  String flagPostSuccess(num id);

  /// Error message after failing to flag a post.
  ///
  /// In en, this message translates to:
  /// **'Failed to flag post #{id}'**
  String flagPostFailed(num id);

  /// Label of the parent id input field of the post flag form.
  ///
  /// In en, this message translates to:
  /// **'Parent ID'**
  String get flagParentId;

  /// Error text shown when the parent id of a flag is empty.
  ///
  /// In en, this message translates to:
  /// **'Parent ID cannot be empty'**
  String get flagParentIdRequired;

  /// Error text shown when the parent id of a flag is not a number.
  ///
  /// In en, this message translates to:
  /// **'Parent ID must be a number'**
  String get flagParentIdInvalid;

  /// Name of the uploading guidelines post flag.
  ///
  /// In en, this message translates to:
  /// **'Does not meet the uploading guidelines'**
  String get flagTypeUploadingGuidelines;

  /// Name of the young human post flag.
  ///
  /// In en, this message translates to:
  /// **'Young human-like character in an explicit situation'**
  String get flagTypeYoungHuman;

  /// Name of the do not post artist post flag.
  ///
  /// In en, this message translates to:
  /// **'The artist of this post is on the avoid posting list'**
  String get flagTypeDnpArtist;

  /// Name of the pay content post flag.
  ///
  /// In en, this message translates to:
  /// **'Paysite, commercial, or subscription content'**
  String get flagTypePayContent;

  /// Name of the trace post flag.
  ///
  /// In en, this message translates to:
  /// **'Trace of another artist\'s work'**
  String get flagTypeTrace;

  /// Name of the previously deleted post flag.
  ///
  /// In en, this message translates to:
  /// **'Previously deleted'**
  String get flagTypePreviouslyDeleted;

  /// Name of the real porn post flag.
  ///
  /// In en, this message translates to:
  /// **'Real-life pornography'**
  String get flagTypeRealPorn;

  /// Name of the corrupt file post flag.
  ///
  /// In en, this message translates to:
  /// **'File is either corrupted, broken, or otherwise does not work'**
  String get flagTypeCorrupt;

  /// Name of the inferior post flag.
  ///
  /// In en, this message translates to:
  /// **'Duplicate or inferior version of another post'**
  String get flagTypeInferior;

  /// Description of the uploading guidelines post flag.
  ///
  /// In en, this message translates to:
  /// **'This post fails to meet the site\'s standards, be it for artistic worth, image quality, relevancy, or something else.\nKeep in mind that your personal preferences have no bearing on this. If you find the content of a post objectionable, simply [[e621:blacklist|blacklist]] it.'**
  String get flagTypeUploadingGuidelinesBody;

  /// Description of the young human post flag.
  ///
  /// In en, this message translates to:
  /// **'Posts featuring human and human-like characters depicted in a sexual or explicit nude way, are not acceptable on this site.'**
  String get flagTypeYoungHumanBody;

  /// Description of the do not post artist post flag.
  ///
  /// In en, this message translates to:
  /// **'Certain artists have requested that their work is not to be published on this site, and were granted [[avoid_posting|Do Not Post]] status.\nSometimes, that status comes with conditions; see [[conditional_dnp]] for more information'**
  String get flagTypeDnpArtistBody;

  /// Description of the pay content post flag.
  ///
  /// In en, this message translates to:
  /// **'We do not host paysite or commercial content of any kind. This includes Patreon leaks, reposts from piracy websites, and so on.'**
  String get flagTypePayContentBody;

  /// Description of the trace post flag.
  ///
  /// In en, this message translates to:
  /// **'Images traced from other artists\' artwork are not accepted on this site. Referencing from something is fine, but outright copying someone else\'s work is not.\nPlease, leave more information in the comments, or simply add the original artwork as the posts\'s parent if it\'s hosted on this site.'**
  String get flagTypeTraceBody;

  /// Description of the previously deleted post flag.
  ///
  /// In en, this message translates to:
  /// **'Posts usually get removed for a good reason, and reuploading of deleted content is not acceptable.\nPlease, leave more information in the comments, or simply add the original post as this post\'s parent.'**
  String get flagTypePreviouslyDeletedBody;

  /// Description of the real porn post flag.
  ///
  /// In en, this message translates to:
  /// **'Posts featuring real-life pornography are not acceptable on this site. No exceptions.\nNote that images featuring non-erotic photographs are acceptable.'**
  String get flagTypeRealPornBody;

  /// Description of the corrupt file post flag.
  ///
  /// In en, this message translates to:
  /// **'Something about this post does not work quite right. This may be a broken video, or a corrupted image.\nEither way, in order to avoid confusion, please explain the situation in the comments.'**
  String get flagTypeCorruptBody;

  /// Description of the inferior post flag.
  ///
  /// In en, this message translates to:
  /// **'A superior version of this post already exists on the site.\nThis may include images with better visual quality (larger, less compressed), but may also feature \"fixed\" versions, with visual mistakes accounted for by the artist.\nNote that edits and alternate versions do not fall under this category.'**
  String get flagTypeInferiorBody;

  /// Tooltip of the button which cancels all tasks.
  ///
  /// In en, this message translates to:
  /// **'Cancel all'**
  String get taskCancelAll;

  /// Tooltip of the button which clears all finished tasks.
  ///
  /// In en, this message translates to:
  /// **'Clear done'**
  String get taskClearDone;

  /// Tooltip of the button which clears the task selection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get taskClearSelection;

  /// Tooltip of the button which cancels a task.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get taskCancel;

  /// Tooltip of the button which dismisses a task.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get taskDismiss;

  /// Placeholder shown when there are no tasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get taskNoTasks;

  /// Error message shown when tasks failed to load.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tasks'**
  String get taskFailedToLoadTasks;

  /// Selection counter on the tasks page.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String taskSelectionCount(num count);

  /// The tab title for tasks that are still downloading or failed.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get taskTabDownloading;

  /// The tab title for the local cache of finished downloads.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get taskTabLocal;

  /// The group header for tasks the user canceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get taskGroupCanceled;

  /// The empty state of the local cache tab.
  ///
  /// In en, this message translates to:
  /// **'Finished downloads keep a copy here for quick sharing'**
  String get taskLocalEmpty;

  /// Shown when the system has cleared the cached file.
  ///
  /// In en, this message translates to:
  /// **'The cached file is no longer on disk'**
  String get taskLocalMissing;

  /// The tooltip for clearing the local cache.
  ///
  /// In en, this message translates to:
  /// **'Clear local cache'**
  String get taskClearLocal;

  /// The menu action to share the cached file.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get taskShareCache;

  /// The menu action to delete the cached file with its task.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get taskDeleteCache;

  /// Header of the active tasks group.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get taskGroupActive;

  /// Header of the failed tasks group.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get taskGroupFailed;

  /// Name of the download task action.
  ///
  /// In en, this message translates to:
  /// **'download'**
  String get taskActionDownload;

  /// Name of the favorite task action.
  ///
  /// In en, this message translates to:
  /// **'favorite'**
  String get taskActionFavorite;

  /// Name of the unfavorite task action.
  ///
  /// In en, this message translates to:
  /// **'unfavorite'**
  String get taskActionUnfavorite;

  /// Label of a running download task.
  ///
  /// In en, this message translates to:
  /// **'downloading'**
  String get taskDownloadRunning;

  /// Label of a running favorite task.
  ///
  /// In en, this message translates to:
  /// **'favoriting'**
  String get taskFavoriteRunning;

  /// Label of a running unfavorite task.
  ///
  /// In en, this message translates to:
  /// **'unfavoriting'**
  String get taskUnfavoriteRunning;

  /// Label of a completed download task.
  ///
  /// In en, this message translates to:
  /// **'downloaded'**
  String get taskDownloadCompleted;

  /// Label of a completed favorite task.
  ///
  /// In en, this message translates to:
  /// **'favorited'**
  String get taskFavoriteCompleted;

  /// Label of a completed unfavorite task.
  ///
  /// In en, this message translates to:
  /// **'unfavorited'**
  String get taskUnfavoriteCompleted;

  /// Label of a queued task.
  ///
  /// In en, this message translates to:
  /// **'queued to {action}'**
  String taskQueuedTo(String action);

  /// Label of a failed task.
  ///
  /// In en, this message translates to:
  /// **'failed to {action}'**
  String taskFailedTo(String action);

  /// Label of a canceled task.
  ///
  /// In en, this message translates to:
  /// **'canceled {action}'**
  String taskCanceledAction(String action);

  /// Title of a task tile.
  ///
  /// In en, this message translates to:
  /// **'{label} post #{id}'**
  String taskTileTitle(String label, num id);

  /// Body of a follow notification, shown under the follow's title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{has a new post!} other{has {count} new posts!}}'**
  String followNotificationBody(num count);

  /// Title of the summary notification for multiple follows.
  ///
  /// In en, this message translates to:
  /// **'New posts!'**
  String get followNotificationSummary;

  /// Body of a follow notification when its content is hidden.
  ///
  /// In en, this message translates to:
  /// **'Your followed tags have new posts.'**
  String get followNotificationHiddenBody;

  /// Title of the switch that hides notification content.
  ///
  /// In en, this message translates to:
  /// **'Hide notification content'**
  String get followHideNotificationContent;

  /// Subtitle of the switch that hides notification content.
  ///
  /// In en, this message translates to:
  /// **'Notification titles, previews and thumbnails are hidden'**
  String get followHideNotificationContentHint;

  /// Message shown when a notification's account no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This notification belongs to an account that is no longer on this device.'**
  String get notificationStaleIdentity;

  /// Name of the follow notification channel shown in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Followed Tags'**
  String get followChannelName;

  /// Description of the follow notification channel shown in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications for tags you are following'**
  String get followChannelDescription;

  /// Title of the host unavailable page.
  ///
  /// In en, this message translates to:
  /// **'Host unavailable'**
  String get hostUnavailableTitle;

  /// Body of the host unavailable page.
  ///
  /// In en, this message translates to:
  /// **'It appears that {host} is not available!'**
  String hostUnavailableBody(String host);

  /// Hint about resolving the host unavailability in a browser.
  ///
  /// In en, this message translates to:
  /// **'Please resolve the issue in the following browser window.\n\nCloudflare captcha cookies will be saved.'**
  String get hostUnavailableResolveHint;

  /// Button opening the browser window resolving the host unavailability.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get hostUnavailableResolve;

  /// Body of the host unavailable page when the issue cannot be resolved by the user.
  ///
  /// In en, this message translates to:
  /// **'\nPlease wait for {host} to resolve the situation on their end.'**
  String hostUnavailableWaitBody(String host);

  /// Title of the folder picker dialog on desktop.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get downloadChooseFolder;

  /// Error shown when a file in a format the photo library cannot store fails to save to the iOS gallery.
  ///
  /// In en, this message translates to:
  /// **'The photo library cannot store {format} files; this file cannot be saved'**
  String downloadGalleryUnsupportedFormat(String format);

  /// Title of the posts search filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilterTitle;

  /// Label of the query preview of the posts search filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Current query:'**
  String get searchFilterQueryLabel;

  /// Header of the sorting section of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Sorting'**
  String get filterSectionSort;

  /// Header of the content section of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get filterSectionContent;

  /// Header of the time and status section of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Time & status'**
  String get filterSectionTime;

  /// Header of the media section of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get filterSectionMedia;

  /// Header of the remaining filters of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get filterSectionOther;

  /// Button that clears every filter of the posts filter prompt.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get searchFilterReset;

  /// No description provided for @dtextParsingFailed.
  ///
  /// In en, this message translates to:
  /// **'DText parsing has failed'**
  String get dtextParsingFailed;

  /// No description provided for @filteredShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get filteredShow;

  /// No description provided for @filteredHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get filteredHide;

  /// No description provided for @selectOptions.
  ///
  /// In en, this message translates to:
  /// **'Select options...'**
  String get selectOptions;

  /// No description provided for @databaseNotE1547.
  ///
  /// In en, this message translates to:
  /// **'This file is not an e1547 database.'**
  String get databaseNotE1547;

  /// Title of the 18+ confirmation dialog shown before a new identity is created.
  ///
  /// In en, this message translates to:
  /// **'Quick reality check'**
  String get adultGateTitle;

  /// Body of the 18+ confirmation dialog shown before a new identity is created.
  ///
  /// In en, this message translates to:
  /// **'This app leads straight into e621, an art community strictly for adults, and e926, its all-ages mirror. Please confirm that you are of legal age where you live — we trust you, our lawyers just don\'t.'**
  String get adultGateBody;

  /// Confirmation action of the 18+ dialog; deliberately conversational.
  ///
  /// In en, this message translates to:
  /// **'Of course — I’m 18 or older'**
  String get adultGateConfirm;

  /// Denial action of the 18+ dialog; deliberately conversational.
  ///
  /// In en, this message translates to:
  /// **'Take me back'**
  String get adultGateDeny;

  /// Label of the optional password field in the database export dialog.
  ///
  /// In en, this message translates to:
  /// **'Password (optional)'**
  String get databaseExportPasswordLabel;

  /// Helper text under the optional export password field.
  ///
  /// In en, this message translates to:
  /// **'Encrypts the exported file. Leave empty for a plain, unencrypted file.'**
  String get databaseExportPasswordHint;

  /// Title of the password prompt for encrypted database imports.
  ///
  /// In en, this message translates to:
  /// **'Encrypted database'**
  String get databaseImportEncryptedTitle;

  /// Label of the password field in the encrypted import prompt.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get databaseImportPasswordLabel;

  /// Shown when decryption fails, i.e. the password was wrong or the file is corrupted.
  ///
  /// In en, this message translates to:
  /// **'Wrong password or corrupted file.'**
  String get databaseImportWrongPassword;

  /// Confirmation action of the encrypted import password prompt.
  ///
  /// In en, this message translates to:
  /// **'UNLOCK'**
  String get actionUnlock;

  /// Title of the dialog confirming that unsaved editor changes are discarded.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get editorDiscardTitle;

  /// Body of the dialog confirming that unsaved editor changes are discarded.
  ///
  /// In en, this message translates to:
  /// **'Your changes have not been submitted.'**
  String get editorDiscardBody;

  /// Confirms discarding unsaved editor changes.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get editorDiscardConfirm;

  /// Declines discarding unsaved editor changes and returns to the editor.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get editorContinueEditing;

  /// Replaces the page summary of a posts list while a page jump waits for the search's current request to settle.
  ///
  /// In en, this message translates to:
  /// **'Going to page {page}'**
  String postListGoingToPage(num page);

  /// Snackbar action which repeats a failed action.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Snackbar message when queueing downloads for the post selection failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to queue downloads'**
  String get selectionQueueDownloadsFailed;

  /// Snackbar message when queueing favorites for the post selection failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to queue favorites'**
  String get selectionQueueFavoritesFailed;

  /// Live region label for a task batch that finished without failures.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskBubbleDone;

  /// Live region label for a task batch that was canceled entirely.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get taskBubbleCanceled;

  /// Live region label for a task batch that finished with failures.
  ///
  /// In en, this message translates to:
  /// **'{completed} completed, {failed} failed'**
  String taskBubbleFailures(int completed, int failed);

  /// Live region label for the phase in which finished downloads are exported.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get taskBubbleSaving;

  /// Live region label for a running task batch, replacing the byte-level progress readout.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get taskBubbleWorking;

  /// How long failed tasks stay before they are cleaned up.
  ///
  /// In en, this message translates to:
  /// **'Failed tasks are kept for {days} days before they are cleaned up.'**
  String taskFailureRetention(int days);

  /// The save folder is missing or read-only.
  ///
  /// In en, this message translates to:
  /// **'The save folder is missing or read-only. Pick the download folder again.'**
  String get taskErrorHintDirectory;

  /// The server rejected this account.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this account. Check your login, then retry.'**
  String get taskErrorHintAuth;

  /// The transfer failed.
  ///
  /// In en, this message translates to:
  /// **'The transfer failed. Retry once the network is back.'**
  String get taskErrorHintNetwork;

  /// Saving to the gallery failed.
  ///
  /// In en, this message translates to:
  /// **'Saving to the gallery failed. Check free space, then retry.'**
  String get taskErrorHintSaving;

  /// A task failed for an unrecognized reason.
  ///
  /// In en, this message translates to:
  /// **'This task failed. Retry it, or open its details.'**
  String get taskErrorHintUnknown;

  /// The body of the age gate after a denial: the requirement is restated and only the confirmation remains.
  ///
  /// In en, this message translates to:
  /// **'This app opens only for adults. Nothing here continues without confirming you are of legal age.'**
  String get adultGateDeniedBody;

  /// No description provided for @refreshCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get refreshCompleted;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed'**
  String get refreshFailed;

  /// No description provided for @settingsSwipeToClose.
  ///
  /// In en, this message translates to:
  /// **'Swipe to close'**
  String get settingsSwipeToClose;

  /// No description provided for @swipeToCloseOn.
  ///
  /// In en, this message translates to:
  /// **'drag down to close'**
  String get swipeToCloseOn;

  /// No description provided for @swipeToCloseOff.
  ///
  /// In en, this message translates to:
  /// **'buttons and back gesture'**
  String get swipeToCloseOff;

  /// No description provided for @postDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post was deleted'**
  String get postDeleted;

  /// No description provided for @postUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Post is unavailable'**
  String get postUnavailable;

  /// No description provided for @postUnsupportedFiles.
  ///
  /// In en, this message translates to:
  /// **'{ext} files are not supported'**
  String postUnsupportedFiles(Object ext);

  /// No description provided for @postUnsupportedOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get postUnsupportedOpen;

  /// No description provided for @thumbnailSize.
  ///
  /// In en, this message translates to:
  /// **'Card size'**
  String get thumbnailSize;

  /// No description provided for @tileSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get tileSmall;

  /// No description provided for @tileMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tileMedium;

  /// No description provided for @tileLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get tileLarge;

  /// Switch label inside the handedness dialog
  ///
  /// In en, this message translates to:
  /// **'Mirror layout'**
  String get settingsLayoutMirror;

  /// Helper under the mirror switch
  ///
  /// In en, this message translates to:
  /// **'Flips the whole layout to the side of your preferred hand. Text keeps reading in its own direction.'**
  String get settingsLayoutMirrorHint;

  /// Picker title for the grid density preference
  ///
  /// In en, this message translates to:
  /// **'Grid density'**
  String get gridDensity;

  /// Auto density option
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get gridDensityAuto;

  /// Dense density option
  ///
  /// In en, this message translates to:
  /// **'Dense'**
  String get gridDensityDense;

  /// Loose density option
  ///
  /// In en, this message translates to:
  /// **'Loose'**
  String get gridDensityLoose;

  /// Title of the dialog that asks before downloading a work again.
  ///
  /// In en, this message translates to:
  /// **'Already downloaded'**
  String get duplicateDownloadTitle;

  /// Body of the duplicate download dialog. {count} is how many of the selected works were downloaded before.
  ///
  /// In en, this message translates to:
  /// **'{count} of the selected works have been downloaded before. Download {count, plural, =1{it} other{them}} again?'**
  String duplicateDownloadBody(num count);

  /// The bottom-left option that silences the duplicate download dialog for good.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get duplicateDownloadDontAsk;

  /// No description provided for @databaseExportBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what the backup carries. Logins travel only inside an encrypted file.'**
  String get databaseExportBody;

  /// No description provided for @databaseExportKeepLogins.
  ///
  /// In en, this message translates to:
  /// **'Logins and API keys'**
  String get databaseExportKeepLogins;

  /// No description provided for @databaseExportKeepLoginsHint.
  ///
  /// In en, this message translates to:
  /// **'Only carried inside an encrypted file'**
  String get databaseExportKeepLoginsHint;

  /// No description provided for @databaseExportKeepHistory.
  ///
  /// In en, this message translates to:
  /// **'Browsing history'**
  String get databaseExportKeepHistory;

  /// No description provided for @databaseExportKeepFollows.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get databaseExportKeepFollows;

  /// No description provided for @databaseExportLoginsNeedPassword.
  ///
  /// In en, this message translates to:
  /// **'Logins need an encryption password'**
  String get databaseExportLoginsNeedPassword;

  /// No description provided for @databaseExportPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 4 characters'**
  String get databaseExportPasswordTooShort;

  /// No description provided for @poolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pools'**
  String get poolsTitle;

  /// No description provided for @translationTranslating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translationTranslating;

  /// No description provided for @updaterInstalling.
  ///
  /// In en, this message translates to:
  /// **'Starting the installer…'**
  String get updaterInstalling;

  /// No description provided for @updaterDownloadRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get updaterDownloadRetry;

  /// No description provided for @updaterDownloadConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get updaterDownloadConnecting;

  /// No description provided for @updaterDownloadCount.
  ///
  /// In en, this message translates to:
  /// **'{received} of {total} ({percent})'**
  String updaterDownloadCount(String received, String total, String percent);

  /// No description provided for @updaterDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'Download size: {size}'**
  String updaterDownloadSize(String size);

  /// No description provided for @updaterInstallHandedOver.
  ///
  /// In en, this message translates to:
  /// **'The system installer has taken over — finish the update there.'**
  String get updaterInstallHandedOver;

  /// No description provided for @updaterErrorDigest.
  ///
  /// In en, this message translates to:
  /// **'The download did not match the checksum. It may have been corrupted on the way — try again.'**
  String get updaterErrorDigest;

  /// No description provided for @updaterErrorDownload.
  ///
  /// In en, this message translates to:
  /// **'The download failed.'**
  String get updaterErrorDownload;

  /// No description provided for @updaterErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'The network failed.'**
  String get updaterErrorNetwork;

  /// No description provided for @updaterErrorSignature.
  ///
  /// In en, this message translates to:
  /// **'The downloaded package is signed by a different key and cannot be installed over this app.'**
  String get updaterErrorSignature;

  /// No description provided for @updaterErrorNoInstaller.
  ///
  /// In en, this message translates to:
  /// **'No package installer is available on this device.'**
  String get updaterErrorNoInstaller;

  /// No description provided for @updaterErrorFileMissing.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is gone. Download it again.'**
  String get updaterErrorFileMissing;

  /// No description provided for @updaterErrorInstall.
  ///
  /// In en, this message translates to:
  /// **'The install failed.'**
  String get updaterErrorInstall;

  /// No description provided for @sectionRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get sectionRecommendations;

  /// No description provided for @sectionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display & Language'**
  String get sectionDisplay;

  /// No description provided for @sectionMedia.
  ///
  /// In en, this message translates to:
  /// **'Grid & Media'**
  String get sectionMedia;

  /// No description provided for @sectionInteractionsDownloads.
  ///
  /// In en, this message translates to:
  /// **'Interactions & Downloads'**
  String get sectionInteractionsDownloads;

  /// No description provided for @userUploads.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get userUploads;

  /// No description provided for @loginRequiredReportUser.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to report users!'**
  String get loginRequiredReportUser;

  /// No description provided for @userFavoritesPrivate.
  ///
  /// In en, this message translates to:
  /// **'{user} keeps their favorites private'**
  String userFavoritesPrivate(String user);

  /// No description provided for @userSectionFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get userSectionFavorites;

  /// No description provided for @settingsClipboardLinkDetection.
  ///
  /// In en, this message translates to:
  /// **'Clipboard link detection'**
  String get settingsClipboardLinkDetection;

  /// No description provided for @settingsClipboardLinkDetectionOn.
  ///
  /// In en, this message translates to:
  /// **'Detect e621 links in clipboard on resume and offer to open'**
  String get settingsClipboardLinkDetectionOn;

  /// No description provided for @settingsClipboardLinkDetectionOff.
  ///
  /// In en, this message translates to:
  /// **'Clipboard link detection disabled'**
  String get settingsClipboardLinkDetectionOff;

  /// No description provided for @clipboardLinkDetected.
  ///
  /// In en, this message translates to:
  /// **'Link detected: {link}'**
  String clipboardLinkDetected(String link);

  /// No description provided for @blockSinglePost.
  ///
  /// In en, this message translates to:
  /// **'Block this post ({entry})'**
  String blockSinglePost(String entry);

  /// No description provided for @blockSelectedPostsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block {count} selected post(s)?'**
  String blockSelectedPostsConfirm(int count);

  /// No description provided for @blockedPostsCount.
  ///
  /// In en, this message translates to:
  /// **'Blocked {count} post(s)'**
  String blockedPostsCount(int count);

  /// No description provided for @blockSelectedPostsFailed.
  ///
  /// In en, this message translates to:
  /// **'Blocking the selected posts failed'**
  String get blockSelectedPostsFailed;

  /// No description provided for @artistTagBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-block artists by tag'**
  String get artistTagBlockTitle;

  /// No description provided for @artistTagBlockEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable auto-blocking artists by tag'**
  String get artistTagBlockEnableTitle;

  /// No description provided for @artistTagBlockEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically block all posts from an artist who has posted any trigger tag'**
  String get artistTagBlockEnableSubtitle;

  /// No description provided for @artistTagBlockTriggersTitle.
  ///
  /// In en, this message translates to:
  /// **'Trigger tags'**
  String get artistTagBlockTriggersTitle;

  /// No description provided for @artistTagBlockTriggersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'e.g. ai_generated, ai_assisted'**
  String get artistTagBlockTriggersSubtitle;

  /// No description provided for @artistTagBlockAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Add trigger tag'**
  String get artistTagBlockAddLabel;

  /// No description provided for @artistTagBlockAddHint.
  ///
  /// In en, this message translates to:
  /// **'Enter tag, e.g. ai_generated'**
  String get artistTagBlockAddHint;

  /// No description provided for @artistTagBlockArtistsHeader.
  ///
  /// In en, this message translates to:
  /// **'Auto-blocked artists ({count})'**
  String artistTagBlockArtistsHeader(int count);

  /// No description provided for @cleanupInvalidFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean invalid favorites'**
  String get cleanupInvalidFavoritesTitle;

  /// No description provided for @cleanupInvalidFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan and remove deleted or invalid favorites'**
  String get cleanupInvalidFavoritesSubtitle;

  /// No description provided for @cleanupScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed'**
  String get cleanupScanFailed;

  /// No description provided for @cleanupScanningTitle.
  ///
  /// In en, this message translates to:
  /// **'Scanning favorites'**
  String get cleanupScanningTitle;

  /// No description provided for @cleanupScanProgress.
  ///
  /// In en, this message translates to:
  /// **'Scanned {pages} page(s), found {found} invalid post(s)...'**
  String cleanupScanProgress(int pages, int found);

  /// No description provided for @cleanupDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan complete'**
  String get cleanupDoneTitle;

  /// No description provided for @cleanupNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No deleted or invalid favorites found.'**
  String get cleanupNoneFound;

  /// No description provided for @cleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid favorites found'**
  String get cleanupConfirmTitle;

  /// No description provided for @cleanupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Found {count} deleted or invalid favorite(s). Remove them now?'**
  String cleanupConfirmBody(int count);

  /// No description provided for @cleanupActionButton.
  ///
  /// In en, this message translates to:
  /// **'Remove ({count})'**
  String cleanupActionButton(int count);

  /// No description provided for @cleanupRemovedSnack.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} invalid favorite(s)'**
  String cleanupRemovedSnack(int count);

  /// No description provided for @cleanupDeletedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} of them are deleted and cannot be re-favorited.'**
  String cleanupDeletedNote(int count);

  /// No description provided for @cleanupScanPartial.
  ///
  /// In en, this message translates to:
  /// **'Only the most recent {pages} page(s) were checked.'**
  String cleanupScanPartial(int pages);

  /// No description provided for @settingsEyeCareCountdown.
  ///
  /// In en, this message translates to:
  /// **'Eye care countdown'**
  String get settingsEyeCareCountdown;

  /// No description provided for @settingsEyeCareCountdownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show remaining time until the next eye care reminder'**
  String get settingsEyeCareCountdownSubtitle;

  /// No description provided for @settingsEyeCareInterval.
  ///
  /// In en, this message translates to:
  /// **'Reminder interval'**
  String get settingsEyeCareInterval;

  /// No description provided for @settingsEyeCareIntervalValue.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**
  String settingsEyeCareIntervalValue(int minutes);

  /// No description provided for @eyeCareCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to rest your eyes'**
  String get eyeCareCardTitle;

  /// No description provided for @eyeCareCardBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been browsing for {minutes} min. Look 20 feet away for 20 seconds and blink gently.'**
  String eyeCareCardBody(int minutes);

  /// No description provided for @eyeCareCardSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 5 min'**
  String get eyeCareCardSnooze;

  /// No description provided for @eyeCareCardDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get eyeCareCardDone;

  /// No description provided for @postNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Post note'**
  String get postNoteTitle;

  /// No description provided for @postNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder, bug verification note, or comment...'**
  String get postNoteHint;

  /// No description provided for @postNoteSave.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get postNoteSave;

  /// No description provided for @postNoteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get postNoteDelete;

  /// No description provided for @postNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get postNoteSaved;

  /// No description provided for @postNoteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get postNoteDeleted;

  /// No description provided for @collectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collectionsTitle;

  /// No description provided for @collectionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize posts into local groups'**
  String get collectionsSubtitle;

  /// No description provided for @collectionsCreate.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get collectionsCreate;

  /// No description provided for @collectionsRename.
  ///
  /// In en, this message translates to:
  /// **'Rename collection'**
  String get collectionsRename;

  /// No description provided for @collectionsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete collection'**
  String get collectionsDelete;

  /// No description provided for @collectionsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete collection \"{name}\"? Your site favorites stay intact.'**
  String collectionsDeleteConfirm(String name);

  /// No description provided for @collectionsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bug checks, Favorites'**
  String get collectionsNameHint;

  /// No description provided for @collectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No collections yet'**
  String get collectionsEmpty;

  /// No description provided for @collectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} post(s)'**
  String collectionsCount(int count);

  /// No description provided for @collectionsAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to collection'**
  String get collectionsAddTo;

  /// No description provided for @collectionsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Collections updated'**
  String get collectionsUpdated;

  /// No description provided for @collectionsRemoveFrom.
  ///
  /// In en, this message translates to:
  /// **'Remove from collection'**
  String get collectionsRemoveFrom;

  /// No description provided for @collectionsEmptyPosts.
  ///
  /// In en, this message translates to:
  /// **'This collection is empty'**
  String get collectionsEmptyPosts;

  /// No description provided for @settingsSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchTooltip;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings...'**
  String get settingsSearchHint;

  /// No description provided for @settingsSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get settingsSearchEmpty;

  /// No description provided for @settingsRecommendationMode.
  ///
  /// In en, this message translates to:
  /// **'Recommendation mode'**
  String get settingsRecommendationMode;

  /// No description provided for @recommendationModeFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get recommendationModeFocused;

  /// No description provided for @recommendationModeFocusedDesc.
  ///
  /// In en, this message translates to:
  /// **'~70% familiar taste & followed artists (up to 4 per artist/page)'**
  String get recommendationModeFocusedDesc;

  /// No description provided for @recommendationModeBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get recommendationModeBalanced;

  /// No description provided for @recommendationModeBalancedDesc.
  ///
  /// In en, this message translates to:
  /// **'~50% personal taste + 50% discovery (up to 2 per artist/page)'**
  String get recommendationModeBalancedDesc;

  /// No description provided for @recommendationModeExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get recommendationModeExplore;

  /// No description provided for @recommendationModeExploreDesc.
  ///
  /// In en, this message translates to:
  /// **'~70% unfollowed discovery (up to 1 per artist/page)'**
  String get recommendationModeExploreDesc;

  /// No description provided for @settingsRecommendationFilterSeen.
  ///
  /// In en, this message translates to:
  /// **'Hide viewed posts'**
  String get settingsRecommendationFilterSeen;

  /// No description provided for @settingsRecommendationFilterSeenOn.
  ///
  /// In en, this message translates to:
  /// **'Hide posts already present in local browsing history'**
  String get settingsRecommendationFilterSeenOn;

  /// No description provided for @settingsRecommendationFilterSeenOff.
  ///
  /// In en, this message translates to:
  /// **'Previously viewed posts may reappear in recommendations'**
  String get settingsRecommendationFilterSeenOff;

  /// No description provided for @translationTempSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch engine temporarily'**
  String get translationTempSwitchTitle;

  /// No description provided for @translationTempSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to this session only without changing global settings'**
  String get translationTempSwitchHint;

  /// No description provided for @translationDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get translationDefaultBadge;

  /// No description provided for @translationTempActive.
  ///
  /// In en, this message translates to:
  /// **'temp'**
  String get translationTempActive;

  /// No description provided for @translationRestoreDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get translationRestoreDefault;

  /// No description provided for @diagTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagTitle;

  /// No description provided for @diagCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all diagnostics'**
  String get diagCopyAll;

  /// No description provided for @diagSectionApp.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get diagSectionApp;

  /// No description provided for @diagSectionSystem.
  ///
  /// In en, this message translates to:
  /// **'System & Runtime'**
  String get diagSectionSystem;

  /// No description provided for @diagSectionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get diagSectionDisplay;

  /// No description provided for @diagSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get diagSectionPreferences;

  /// No description provided for @diagAppName.
  ///
  /// In en, this message translates to:
  /// **'App name'**
  String get diagAppName;

  /// No description provided for @diagVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get diagVersion;

  /// No description provided for @diagPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get diagPackageName;

  /// No description provided for @diagBuildMode.
  ///
  /// In en, this message translates to:
  /// **'Build mode'**
  String get diagBuildMode;

  /// No description provided for @diagInstallSource.
  ///
  /// In en, this message translates to:
  /// **'Install source'**
  String get diagInstallSource;

  /// No description provided for @diagDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get diagDeveloper;

  /// No description provided for @diagOS.
  ///
  /// In en, this message translates to:
  /// **'OS'**
  String get diagOS;

  /// No description provided for @diagOSVersion.
  ///
  /// In en, this message translates to:
  /// **'OS version'**
  String get diagOSVersion;

  /// No description provided for @diagLocale.
  ///
  /// In en, this message translates to:
  /// **'System locale'**
  String get diagLocale;

  /// No description provided for @diagProcessors.
  ///
  /// In en, this message translates to:
  /// **'CPU cores'**
  String get diagProcessors;

  /// No description provided for @diagDartVersion.
  ///
  /// In en, this message translates to:
  /// **'Dart runtime'**
  String get diagDartVersion;

  /// No description provided for @diagScreenSize.
  ///
  /// In en, this message translates to:
  /// **'Screen size'**
  String get diagScreenSize;

  /// No description provided for @diagPixelRatio.
  ///
  /// In en, this message translates to:
  /// **'Pixel ratio'**
  String get diagPixelRatio;

  /// No description provided for @diagTextScale.
  ///
  /// In en, this message translates to:
  /// **'Text scale'**
  String get diagTextScale;

  /// No description provided for @diagBrightness.
  ///
  /// In en, this message translates to:
  /// **'Platform brightness'**
  String get diagBrightness;

  /// No description provided for @diagPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'This report excludes account tokens, PIN hashes, and translation API keys.'**
  String get diagPrivacyNote;

  /// No description provided for @translationServiceEdge.
  ///
  /// In en, this message translates to:
  /// **'Microsoft Edge (Free, no key)'**
  String get translationServiceEdge;

  /// No description provided for @translationDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation Disclaimer'**
  String get translationDisclaimerTitle;

  /// No description provided for @translationDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'When enabled, text on the current page is sent to your selected third-party translation service. Machine translations are for reference only and may contain inaccuracies. Please avoid translating sensitive personal information.'**
  String get translationDisclaimerBody;

  /// No description provided for @translationDisclaimerDontShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get translationDisclaimerDontShowAgain;

  /// No description provided for @translationDisclaimerAccept.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get translationDisclaimerAccept;

  /// No description provided for @topicCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get topicCreateTitle;

  /// No description provided for @topicCreateFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get topicCreateFieldTitle;

  /// No description provided for @topicCreateFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get topicCreateFieldCategory;

  /// No description provided for @topicCreateFieldBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get topicCreateFieldBody;

  /// No description provided for @topicCreateTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get topicCreateTitleRequired;

  /// No description provided for @topicCreateBodyRequired.
  ///
  /// In en, this message translates to:
  /// **'Body is required'**
  String get topicCreateBodyRequired;

  /// No description provided for @topicCreateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Topic created'**
  String get topicCreateSuccess;

  /// No description provided for @topicCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create topic'**
  String get topicCreateFailed;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'(edited)'**
  String get edited;

  /// No description provided for @userUploadsOf.
  ///
  /// In en, this message translates to:
  /// **'{user}\'s Uploads'**
  String userUploadsOf(String user);

  /// No description provided for @translationEndpointInsecureTitle.
  ///
  /// In en, this message translates to:
  /// **'Plain HTTP endpoint'**
  String get translationEndpointInsecureTitle;

  /// No description provided for @translationEndpointInsecureBody.
  ///
  /// In en, this message translates to:
  /// **'This endpoint is neither https nor on this device. Your API key and every text you translate travel the network unencrypted.'**
  String get translationEndpointInsecureBody;

  /// No description provided for @voteUp.
  ///
  /// In en, this message translates to:
  /// **'Upvote'**
  String get voteUp;

  /// No description provided for @voteDown.
  ///
  /// In en, this message translates to:
  /// **'Downvote'**
  String get voteDown;

  /// No description provided for @actionBackspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get actionBackspace;

  /// No description provided for @onboardingDots.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String onboardingDots(int page, int count);

  /// No description provided for @settingsNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off'**
  String get settingsNotificationsDenied;

  /// No description provided for @settingsNotificationsDeniedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow notifications were denied and stay silent until they are allowed in the system settings.'**
  String get settingsNotificationsDeniedSubtitle;

  /// No description provided for @settingsOpenSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get settingsOpenSystemSettings;

  /// No description provided for @machineTranslatedLanguage.
  ///
  /// In en, this message translates to:
  /// **'machine translated'**
  String get machineTranslatedLanguage;

  /// No description provided for @settingsIncognitoKeyboardStrict.
  ///
  /// In en, this message translates to:
  /// **'Old-keyboard strict mode'**
  String get settingsIncognitoKeyboardStrict;

  /// No description provided for @settingsIncognitoKeyboardStrictHint.
  ///
  /// In en, this message translates to:
  /// **'Force a password-style keyboard on single-line fields; some old keyboards ignore the incognito flag'**
  String get settingsIncognitoKeyboardStrictHint;

  /// No description provided for @navUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get navUpload;

  /// No description provided for @uploadPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Post'**
  String get uploadPageTitle;

  /// No description provided for @uploadSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an API key account to upload posts'**
  String get uploadSignInRequired;

  /// No description provided for @uploadSelectFile.
  ///
  /// In en, this message translates to:
  /// **'Select image or video'**
  String get uploadSelectFile;

  /// No description provided for @uploadClearFile.
  ///
  /// In en, this message translates to:
  /// **'Clear file'**
  String get uploadClearFile;

  /// No description provided for @uploadRatingSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe (s)'**
  String get uploadRatingSafe;

  /// No description provided for @uploadRatingQuestionable.
  ///
  /// In en, this message translates to:
  /// **'Questionable (q)'**
  String get uploadRatingQuestionable;

  /// No description provided for @uploadRatingExplicit.
  ///
  /// In en, this message translates to:
  /// **'Explicit (e)'**
  String get uploadRatingExplicit;

  /// No description provided for @uploadTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags (space separated)'**
  String get uploadTagsLabel;

  /// No description provided for @uploadSourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources (one per line)'**
  String get uploadSourcesLabel;

  /// No description provided for @uploadParentIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Parent post ID (optional)'**
  String get uploadParentIdLabel;

  /// No description provided for @uploadDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get uploadDescriptionLabel;

  /// No description provided for @uploadAsPending.
  ///
  /// In en, this message translates to:
  /// **'Submit as pending'**
  String get uploadAsPending;

  /// No description provided for @uploadCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get uploadCancelAction;

  /// No description provided for @uploadSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadSubmitAction;

  /// No description provided for @uploadCanceled.
  ///
  /// In en, this message translates to:
  /// **'Upload canceled'**
  String get uploadCanceled;

  /// No description provided for @uploadErrorNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get uploadErrorNoFile;

  /// No description provided for @uploadErrorFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Selected file does not exist'**
  String get uploadErrorFileMissing;

  /// No description provided for @uploadErrorFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'Selected file is empty'**
  String get uploadErrorFileEmpty;

  /// No description provided for @uploadErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Selected file exceeds size limit'**
  String get uploadErrorFileTooLarge;

  /// No description provided for @uploadErrorBadExtension.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file extension: .{extension}'**
  String uploadErrorBadExtension(String extension);

  /// No description provided for @uploadErrorNoTags.
  ///
  /// In en, this message translates to:
  /// **'At least one tag is required'**
  String get uploadErrorNoTags;

  /// No description provided for @uploadErrorBadRating.
  ///
  /// In en, this message translates to:
  /// **'Invalid rating: {rating}'**
  String uploadErrorBadRating(String rating);

  /// No description provided for @uploadErrorBadParentId.
  ///
  /// In en, this message translates to:
  /// **'Parent post ID must be positive'**
  String get uploadErrorBadParentId;

  /// No description provided for @uploadProcessing.
  ///
  /// In en, this message translates to:
  /// **'Upload submitted — it keeps processing on the server. Check the uploads page for its status.'**
  String get uploadProcessing;

  /// No description provided for @taskUnhideAction.
  ///
  /// In en, this message translates to:
  /// **'Unhide (export to gallery)'**
  String get taskUnhideAction;

  /// No description provided for @taskUnhideExported.
  ///
  /// In en, this message translates to:
  /// **'Unhidden and exported to gallery'**
  String get taskUnhideExported;

  /// No description provided for @taskUnhideMissing.
  ///
  /// In en, this message translates to:
  /// **'Local cached file not found'**
  String get taskUnhideMissing;

  /// No description provided for @taskUnhideFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed, please retry'**
  String get taskUnhideFailed;

  /// No description provided for @taskSelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get taskSelectAction;

  /// No description provided for @settingsHideDownloads.
  ///
  /// In en, this message translates to:
  /// **'Hide downloads from the gallery'**
  String get settingsHideDownloads;

  /// No description provided for @settingsHideDownloadsOn.
  ///
  /// In en, this message translates to:
  /// **'Downloads stay in private app storage'**
  String get settingsHideDownloadsOn;

  /// No description provided for @settingsHideDownloadsOff.
  ///
  /// In en, this message translates to:
  /// **'Downloads are exported to the system gallery'**
  String get settingsHideDownloadsOff;

  /// No description provided for @taskDeleteCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get taskDeleteCacheTitle;

  /// No description provided for @taskDeleteLocalFile.
  ///
  /// In en, this message translates to:
  /// **'Also delete local file'**
  String get taskDeleteLocalFile;

  /// No description provided for @taskUnhideExport.
  ///
  /// In en, this message translates to:
  /// **'Unhide (export to gallery)'**
  String get taskUnhideExport;

  /// No description provided for @followCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get followCategoryAll;

  /// No description provided for @followCategoryPool.
  ///
  /// In en, this message translates to:
  /// **'Pools'**
  String get followCategoryPool;

  /// No description provided for @followCategorySingle.
  ///
  /// In en, this message translates to:
  /// **'Artists / Single'**
  String get followCategorySingle;

  /// No description provided for @followCategoryQuery.
  ///
  /// In en, this message translates to:
  /// **'Tag queries'**
  String get followCategoryQuery;

  /// No description provided for @downloadNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadNotificationChannel;

  /// No description provided for @downloadNotificationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get downloadNotificationCompleted;

  /// No description provided for @downloadNotificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadNotificationFailed;

  /// No description provided for @settingsDisableFullscreenVideoSwipe.
  ///
  /// In en, this message translates to:
  /// **'Disable swipe in fullscreen video'**
  String get settingsDisableFullscreenVideoSwipe;

  /// No description provided for @settingsDisableFullscreenVideoSwipeOn.
  ///
  /// In en, this message translates to:
  /// **'Prevents accidental swiping to other posts'**
  String get settingsDisableFullscreenVideoSwipeOn;

  /// No description provided for @settingsDisableFullscreenVideoSwipeOff.
  ///
  /// In en, this message translates to:
  /// **'Swipe left or right to switch posts'**
  String get settingsDisableFullscreenVideoSwipeOff;

  /// No description provided for @videoLockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Lock video controls'**
  String get videoLockTooltip;

  /// No description provided for @videoUnlockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unlock video controls'**
  String get videoUnlockTooltip;

  /// Snackbar text shown after upload tags were sanitized. {tags} is the comma-separated list of removed tags.
  ///
  /// In en, this message translates to:
  /// **'Removed invalid or duplicate tags: {tags}'**
  String uploadTagsSanitized(String tags);

  /// {max} is the maximum number of drafts that are kept.
  ///
  /// In en, this message translates to:
  /// **'Drafts (up to {max})'**
  String editorDraftsTooltip(int max);

  /// {count} is the number of saved drafts, {max} is the maximum number of drafts that are kept.
  ///
  /// In en, this message translates to:
  /// **'Drafts ({count}/{max})'**
  String editorDraftsTitle(int count, int max);

  /// No description provided for @editorDraftsSaveCurrent.
  ///
  /// In en, this message translates to:
  /// **'Save current'**
  String get editorDraftsSaveCurrent;

  /// No description provided for @editorDraftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved drafts'**
  String get editorDraftsEmpty;

  /// No description provided for @feedbackPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying the app?'**
  String get feedbackPromptTitle;

  /// {appName} is the localized app name.
  ///
  /// In en, this message translates to:
  /// **'You have been using {appName} for a while. If you find it helpful, consider giving it a Star on GitHub.'**
  String feedbackPromptBody(String appName);

  /// No description provided for @feedbackPromptSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'You can always send feedback from the About page in the side menu.'**
  String get feedbackPromptSettingsHint;

  /// No description provided for @feedbackPromptNever.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show again'**
  String get feedbackPromptNever;

  /// No description provided for @feedbackPromptReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report bug'**
  String get feedbackPromptReportBug;

  /// No description provided for @feedbackPromptStar.
  ///
  /// In en, this message translates to:
  /// **'Star on GitHub'**
  String get feedbackPromptStar;

  /// Shown when editing a follow fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to update follows'**
  String get followEditFailed;

  /// No description provided for @uploadDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Drafts'**
  String get uploadDraftsTitle;

  /// No description provided for @uploadDraftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved upload drafts'**
  String get uploadDraftsEmpty;

  /// No description provided for @uploadDraftsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max} drafts saved'**
  String uploadDraftsCount(int count, int max);

  /// No description provided for @uploadDraftReasonManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get uploadDraftReasonManual;

  /// No description provided for @uploadDraftReasonPrecheck.
  ///
  /// In en, this message translates to:
  /// **'Pre-check'**
  String get uploadDraftReasonPrecheck;

  /// No description provided for @uploadDraftReasonQuota.
  ///
  /// In en, this message translates to:
  /// **'Limit hit'**
  String get uploadDraftReasonQuota;

  /// No description provided for @uploadDraftSavedNotice.
  ///
  /// In en, this message translates to:
  /// **'Saved to upload drafts'**
  String get uploadDraftSavedNotice;

  /// No description provided for @uploadSaveDraftAction.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get uploadSaveDraftAction;

  /// No description provided for @uploadSimulateAction.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get uploadSimulateAction;

  /// No description provided for @uploadSimulateTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-check & preview'**
  String get uploadSimulateTitle;

  /// No description provided for @uploadSimulateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated publish — nothing is sent to the server yet.'**
  String get uploadSimulateSubtitle;

  /// No description provided for @uploadBackToEditAction.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get uploadBackToEditAction;

  /// No description provided for @uploadPrecheckPassed.
  ///
  /// In en, this message translates to:
  /// **'All local pre-checks passed.'**
  String get uploadPrecheckPassed;

  /// No description provided for @uploadPrecheckWarningCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warning} other{{count} warnings}}'**
  String uploadPrecheckWarningCount(int count);

  /// No description provided for @uploadWarningLowTags.
  ///
  /// In en, this message translates to:
  /// **'Only {count} tags (at least {min} recommended).'**
  String uploadWarningLowTags(int count, int min);

  /// No description provided for @uploadWarningMissingSource.
  ///
  /// In en, this message translates to:
  /// **'No source URL provided (recommended by upload guidelines).'**
  String get uploadWarningMissingSource;

  /// No description provided for @uploadWarningDnpTag.
  ///
  /// In en, this message translates to:
  /// **'Avoid Posting (DNP) hint tag detected: {tags}'**
  String uploadWarningDnpTag(String tags);

  /// No description provided for @uploadPendingShortcutTitle.
  ///
  /// In en, this message translates to:
  /// **'My pending uploads'**
  String get uploadPendingShortcutTitle;

  /// No description provided for @uploadPendingShortcutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search user:me status:pending'**
  String get uploadPendingShortcutSubtitle;

  /// No description provided for @uploadPendingViewAction.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get uploadPendingViewAction;

  /// No description provided for @uploadQuotaStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending: {pending} / Limit: {limit}'**
  String uploadQuotaStatus(int pending, int limit);

  /// No description provided for @uploadQuotaUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Upload limit: exempt'**
  String get uploadQuotaUnlimited;

  /// No description provided for @uploadQuotaAutoDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Upload limit reached — saved to drafts automatically.'**
  String get uploadQuotaAutoDraftNotice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pl',
    'pt',
    'ru',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
