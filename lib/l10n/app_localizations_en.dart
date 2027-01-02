// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'Failed to load';

  @override
  String get malformedLink => 'This link is malformed and cannot be opened.';

  @override
  String get blockedLink => 'This link is not a web link and cannot be opened.';

  @override
  String get nothingToSeeHere => 'Nothing to see here';

  @override
  String get loading => 'Loading...';

  @override
  String get actionCancel => 'CANCEL';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionOk => 'OK';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get actionDownload => 'DOWNLOAD';

  @override
  String get actionImport => 'IMPORT';

  @override
  String get actionExport => 'EXPORT';

  @override
  String get actionClear => 'CLEAR';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionRestartNow => 'RESTART NOW';

  @override
  String get failedToLoadSuggestions => 'Failed to load suggestions';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Abort';

  @override
  String get actionSelectAll => 'Select all';

  @override
  String fileSavedAs(String name) {
    return 'File saved as $name';
  }

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get saveFile => 'Save file';

  @override
  String get filterTooltip => 'Filter';

  @override
  String get rangeInvalidFormat => 'Invalid format';

  @override
  String get failedToInitialize => 'Failed to initialize';

  @override
  String get navHome => 'Home';

  @override
  String get navHot => 'Hot';

  @override
  String get navRecommended => 'Recommended';

  @override
  String get navSearch => 'Search';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navTimeline => 'Timeline';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navBookmarks => 'Bookmarks';

  @override
  String get navPools => 'Pools';

  @override
  String get navForum => 'Forum';

  @override
  String get navHistory => 'History';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navSettings => 'Settings';

  @override
  String get navAbout => 'About';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAccount => 'Account';

  @override
  String get sectionUser => 'User';

  @override
  String get sectionSecurity => 'Security';

  @override
  String get sectionStorage => 'Storage';

  @override
  String get sectionDevelopment => 'Development';

  @override
  String get settingsBlacklist => 'Blacklist';

  @override
  String get blacklistEnable => 'Enable blacklist';

  @override
  String get blacklistEnableHint =>
      'When off, nothing is hidden by the blacklist';

  @override
  String get updaterPendingTitle =>
      'The downloaded update was not installed yet';

  @override
  String get updaterPendingAction => 'Install';

  @override
  String get translationQuotaExhausted =>
      'The translation engine\'s daily allowance is used up. Another engine skips the cap entirely; the allowance resets on its own.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags blocked',
      one: '1 tag blocked',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Follows';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count searches followed',
      one: '1 search followed',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'History';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages visited',
      one: '1 page visited',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeDark => 'dark';

  @override
  String get themeAmoled => 'amoled';

  @override
  String get themeLight => 'light';

  @override
  String get themeBlue => 'blue';

  @override
  String get themeSystem => 'system';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get settingsHandedness => 'Preferred hand';

  @override
  String get handRight => 'Right hand';

  @override
  String get handLeft => 'Left hand';

  @override
  String get settingsHandednessHint =>
      'Buttons and quick actions move within reach of this hand.';

  @override
  String get thumbnailQuality => 'Thumbnail quality';

  @override
  String get settingsQuilt => 'Quilt';

  @override
  String get gridTitle => 'Grid';

  @override
  String get quiltSquare => 'tiles are quadratic';

  @override
  String get quiltVertical => 'tiles expand vertically';

  @override
  String get settingsPostInfo => 'Post info';

  @override
  String get settingsEyeCare => 'Eye care reminder';

  @override
  String get settingsEyeCareSubtitle => 'Blinks a dark mask every 20 minutes';

  @override
  String get settingsRotateVideos => 'Rotate videos to their shape';

  @override
  String get settingsRotateVideosOnHint =>
      'A landscape video turns the screen sideways while it plays fullscreen';

  @override
  String get settingsRotateVideosOffHint =>
      'Videos play at whatever the device is held at';

  @override
  String get postInfoShown => 'info on post tiles';

  @override
  String get postInfoHidden => 'image tiles only';

  @override
  String get settingsDownloadLocation => 'Download location';

  @override
  String get settingsTranslation => 'Translation (Beta)';

  @override
  String get translationEnabled => 'Translate posts and comments';

  @override
  String get translationDisclaimer =>
      'Translations are machine-generated and may be inaccurate or awkward. They are not a substitute for the original text.';

  @override
  String get translationEnabledHint =>
      'Show the description and comments in the app\'s language';

  @override
  String get settingsTranslationService => 'Engine';

  @override
  String get translationServiceGoogle => 'Built-in engine';

  @override
  String get translationServiceCustom => 'Own engine (OpenAI compatible)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (free)';

  @override
  String get translationContactEmail => 'Contact email (optional)';

  @override
  String get translationMymemoryQuotaHint =>
      'Anonymous use is capped at 5,000 characters a day; an email lifts it to 50,000';

  @override
  String get translationServiceGlm => 'GLM (free)';

  @override
  String get translationTranslatePost => 'Translate this post';

  @override
  String get translationShowOriginal => 'Show original';

  @override
  String get translationEndpoint => 'Endpoint';

  @override
  String get translationModel => 'Model';

  @override
  String get translationApiKey => 'API key';

  @override
  String get translationCategoryDescription => 'Descriptions';

  @override
  String get translationCategoryComment => 'Comments';

  @override
  String get translationCategoryLabel => 'Tag labels';

  @override
  String get translationGlmKeyHint =>
      'A free Zhipu account key — register at open.bigmodel.cn';

  @override
  String get menuSeeAll => 'See all';

  @override
  String get translationApiKeyOptional => 'API key (optional)';

  @override
  String get translationRegion => 'Region';

  @override
  String get translationFailed => 'Translation failed';

  @override
  String get translationImportTitle => 'Import tag descriptions';

  @override
  String get translationImportDescription =>
      'Pick a JSON file of tag names and descriptions.';

  @override
  String get translationImportButton => 'Import';

  @override
  String get translationImportEmpty =>
      'The file held no readable descriptions.';

  @override
  String get translationImportTooLarge => 'The file is too large to import';

  @override
  String translationImportDone(int count) {
    return '$count descriptions imported.';
  }

  @override
  String get settingsCacheSize => 'Cache size';

  @override
  String get cacheSizeSmall => '128 MiB';

  @override
  String get cacheSizeMedium => '256 MiB';

  @override
  String get cacheSizeHuge => '512 MiB';

  @override
  String get cacheSizeLarge => '1 GiB';

  @override
  String get cacheSizeNote =>
      'Default: 256 MiB on phones and tablets, and 1 GiB on desktops. Choose a size below to adjust it manually; reducing the budget frees excess entries immediately.';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get clearCacheBody =>
      'All cached images and files are deleted and re-download as you browse.';

  @override
  String cacheCleared(String size) {
    return 'Cleared $size';
  }

  @override
  String get settingsUpvoteFavorites => 'Upvote favorites';

  @override
  String get upvoteFavoritesOn => 'upvote and favorite';

  @override
  String get upvoteFavoritesOff => 'favorite only';

  @override
  String get settingsVideoVolume => 'Video volume';

  @override
  String get videoMuted => 'muted';

  @override
  String get videoWithSound => 'with sound';

  @override
  String get videoSilent => 'no audio';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds seconds';
  }

  @override
  String get videoResSource => 'Source';

  @override
  String get videoResNote =>
      'Videos are not always available in standard sizes; the size closest to the selection is used.';

  @override
  String get qualityLow => 'Low';

  @override
  String get qualityMedium => 'Medium';

  @override
  String get qualityHigh => 'High';

  @override
  String get settingsAutoLoadVideos => 'Preload neighbouring videos';

  @override
  String get autoLoadVideosOn =>
      'the videos next to the one you open load ahead of time';

  @override
  String get autoLoadVideosOff => 'videos load only when you open one';

  @override
  String get autoLoadVideosDialogTitle => 'Preload neighbouring videos?';

  @override
  String get autoLoadVideosDialogBody =>
      'Opening a video also downloads the videos next to it in full. This can consume a lot of data on metered connections.';

  @override
  String get videoQuality => 'Video quality';

  @override
  String get videoSpeed => 'Playback speed';

  @override
  String get videoPlayback => 'Playback speed & quality';

  @override
  String get settingsSecureDisplay => 'Secure display';

  @override
  String get secureDisplayOn => 'screen protected';

  @override
  String get secureDisplayOff => 'screen visible';

  @override
  String get settingsIncognitoKeyboard => 'Incognito keyboard';

  @override
  String get enabled => 'enabled';

  @override
  String get disabled => 'disabled';

  @override
  String get settingsPinLock => 'PIN lock';

  @override
  String get pinEnabled => 'PIN enabled';

  @override
  String get pinDisabled => 'PIN disabled';

  @override
  String get settingsBiometricLock => 'Biometric lock';

  @override
  String get biometricsEnabled => 'biometrics enabled';

  @override
  String get biometricsDisabled => 'biometrics disabled';

  @override
  String get biometricsUnavailable =>
      'no biometric hardware found on this device';

  @override
  String get biometricsNotEnrolled =>
      'biometric hardware found, but no fingerprints are enrolled yet';

  @override
  String get biometricsRequiresPin =>
      'set a pin first: the biometric lock falls back to it when the sensor fails';

  @override
  String get settingsUpdaterBeta => 'Latest updates';

  @override
  String get updaterBetaOn => 'Stable and pre-release versions';

  @override
  String get updaterBetaOff => 'Stable versions only';

  @override
  String get settingsDeveloperMode => 'Developer mode';

  @override
  String get devOptionsShown => 'options shown';

  @override
  String get devOptionsHidden => 'options hidden';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors logged',
      one: '1 error logged',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'Database';

  @override
  String get databaseExporting => 'Exporting database...';

  @override
  String get databaseExported => 'Database exported successfully';

  @override
  String get databaseExportFailed => 'Export failed';

  @override
  String get databaseExport => 'Export';

  @override
  String get databaseImporting => 'Importing database...';

  @override
  String databaseInvalidFile(String error) {
    return 'Invalid database file: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get databaseImportTooLarge => 'This file is too large to import.';

  @override
  String get databaseImportTitle => 'Import Database';

  @override
  String get databaseRestartTitle => 'Restart Required';

  @override
  String get databaseRestartBody =>
      'The app needs to restart to apply changes.';

  @override
  String get databaseImport => 'Import';

  @override
  String get lockEnterPin => 'Enter PIN';

  @override
  String get lockEnterNewPin => 'Enter new PIN';

  @override
  String get lockConfirmNewPin => 'Confirm new PIN';

  @override
  String get lockFailedAuth => 'Failed to authenticate';

  @override
  String get lockPleaseAuth => 'Please authenticate';

  @override
  String get lockRetry => 'Retry';

  @override
  String get lockBiometricReason => 'Authenticate to unlock.';

  @override
  String get lockBiometricFailure =>
      'Severe failure in biometric authentication';

  @override
  String get lockWrongPin => 'Wrong PIN';

  @override
  String get lockPinMismatch => 'PINs do not match';

  @override
  String lockPinCooldown(int seconds) {
    return 'Too many attempts, try again in ${seconds}s';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get updaterFetching => 'Fetching updates...';

  @override
  String get updaterCheckFailed => 'Failed to check for updates';

  @override
  String get updaterNewest => 'You have the newest version';

  @override
  String updaterNewer(String version) {
    return 'A newer version is available: $version';
  }

  @override
  String get updaterNewerHeader => 'A newer version is available: ';

  @override
  String get updaterInstallAction => 'Install';

  @override
  String get updaterInstallRetry => 'Retry installation';

  @override
  String get updaterDownloadDone => 'Download verified. Install it now?';

  @override
  String get updaterDownloading => 'Downloading the new version…';

  @override
  String get updaterDownloadTitle => 'Downloading update';

  @override
  String get aboutExperimentalPlatform => 'Experimental platform';

  @override
  String get aboutExperimentalBody =>
      'This platform is not supported. Expect bugs and missing features.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Report an issue';

  @override
  String get aboutUpstream => 'Upstream';

  @override
  String get aboutUpstreamBody => 'This app is a fork of clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Forum';

  @override
  String aboutForumTopic(num id) {
    return 'e621 thread #$id';
  }

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'Email';

  @override
  String get aboutPlaystore => 'Playstore';

  @override
  String get aboutDonors => 'Donors';

  @override
  String get aboutDonorsThanks => 'Thanks for helping me keep up development!';

  @override
  String get aboutDonorsFailed => 'Failed to fetch donors';

  @override
  String get aboutDonorsNotListed => 'Not on the list? Contact us!';

  @override
  String get developerUnlocked => 'You are now a developer!';

  @override
  String get databaseErrorLoading => 'Error loading database';

  @override
  String get databaseUnknownSize => 'Unknown';

  @override
  String get databaseExportTitle => 'Export Database';

  @override
  String get databaseExportSubtitle => 'Save a backup copy of your database';

  @override
  String get databaseImportSubtitle =>
      'Replace current database with imported one';

  @override
  String get databaseImportWarning =>
      'This will replace your current database. \nAll data will be lost. This cannot be undone!';

  @override
  String get databaseImportNewerFile =>
      'This file was created by a newer app version and cannot be imported.';

  @override
  String get databaseImportSanitized =>
      'For safety, saved logins were removed from the imported file.';

  @override
  String get databaseImportKeepLoginsTitle => 'Restore saved logins?';

  @override
  String get databaseImportKeepLoginsBody =>
      'This file was unlocked with its password, so it may carry the saved logins of the account that exported it. Restore them on this device? Without them, every account in the file stays signed out.';

  @override
  String get databaseImportLoginsRestored =>
      'The saved logins from the encrypted file were restored.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Warning: the imported file contains accounts on other sites: $hosts';
  }

  @override
  String get databaseImportCancelled => 'Import cancelled';

  @override
  String get postsTitle => 'Posts';

  @override
  String favoritesOf(String user) {
    return '$user\'s Favorites';
  }

  @override
  String get favoritesUnavailable =>
      'Favorites are unavailable for anonymous users';

  @override
  String get favoriteOrder => 'Favorite order';

  @override
  String get orderAdded => 'added order';

  @override
  String get orderId => 'id order';

  @override
  String get menuShare => 'Share';

  @override
  String get menuDownload => 'Download';

  @override
  String get menuBrowse => 'Browse';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuComment => 'Comment';

  @override
  String get menuReport => 'Report';

  @override
  String get menuFlag => 'Flag';

  @override
  String get actionOpen => 'Open';

  @override
  String get actionFollow => 'Follow';

  @override
  String get actionUnfollow => 'Unfollow';

  @override
  String get actionMute => 'Mute';

  @override
  String get actionNotify => 'Notify';

  @override
  String get actionBookmark => 'Bookmark';

  @override
  String get actionUnbookmark => 'Unbookmark';

  @override
  String get actionBlock => 'Block';

  @override
  String get actionUnblock => 'Unblock';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSubtract => 'Subtract';

  @override
  String get upvoted => 'you upvoted this post';

  @override
  String get favorited => 'you favorited this post';

  @override
  String get tileFollowedArtist => 'Followed artist';

  @override
  String selectionPost(num id) {
    return 'post #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'No posts';

  @override
  String get failedToLoadPosts => 'Failed to load posts';

  @override
  String get offlineBanner => 'You are offline. Showing cached data.';

  @override
  String get offlineNoData => 'You are offline';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '$count post',
    );
    return 'Page $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'You have reached the server\'s page limit. Please narrow your search terms.';

  @override
  String get postListJumpToPage => 'Jump to page';

  @override
  String get postListJumpPageLabel => 'Page number';

  @override
  String postListJumpPageRange(Object max) {
    return 'Enter a page number between 1 and $max';
  }

  @override
  String get loginRequiredVote => 'You must be logged in to vote!';

  @override
  String get loginRequiredFavorite => 'You must be logged in to favorite!';

  @override
  String get loginRequiredEdit => 'You must be logged in to edit posts!';

  @override
  String get loginRequiredComment => 'You must be logged in to comment!';

  @override
  String get loginRequiredReport => 'You must be logged in to report posts!';

  @override
  String get loginRequiredFlag => 'You must be logged in to flag posts!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'blocked $count posts',
      one: 'blocked 1 post',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed => 'Failed to update blacklist!';

  @override
  String get blacklistAddTag => 'Add tag';

  @override
  String get blacklistEditTag => 'Edit tag';

  @override
  String get denylistEntryDeleted => 'Blacklist entry removed';

  @override
  String get denylistPresetAi => 'Block AI content';

  @override
  String get denylistPresetAiAdded => 'Blocked AI-generated content';

  @override
  String get denylistPresetAiExisting =>
      'The blacklist already covers AI content';

  @override
  String get blacklistEmpty => 'Your blacklist is empty';

  @override
  String get blacklistFilterHint => 'Filter blacklist';

  @override
  String get blacklistNoMatch => 'No entries match the filter';

  @override
  String get menuDelete => 'Delete';

  @override
  String get filterScore => 'Score';

  @override
  String get filterFavoriteCount => 'Favorite count';

  @override
  String get filterSortBy => 'Sort by';

  @override
  String get filterNew => 'New';

  @override
  String get filterRank => 'Rank';

  @override
  String get filterRandom => 'Random';

  @override
  String get filterDefault => 'Default';

  @override
  String get filterRating => 'Rating';

  @override
  String get filterSafe => 'Safe';

  @override
  String get filterQuestionable => 'Questionable';

  @override
  String get filterExplicit => 'Explicit';

  @override
  String get filterAll => 'All';

  @override
  String get filterPool => 'Pool';

  @override
  String get filterHasPool => 'Has pool';

  @override
  String get filterChild => 'Child';

  @override
  String get filterIsChildPost => 'Is child post';

  @override
  String get filterParent => 'Parent';

  @override
  String get filterIsParentPost => 'Is parent post';

  @override
  String get filterUploadDate => 'Upload date';

  @override
  String get filterLastDay => 'Last day';

  @override
  String get filterLastWeek => 'Last week';

  @override
  String get filterLastMonth => 'Last Month';

  @override
  String get filterLastYear => 'Last Year';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterActive => 'Active';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterDeleted => 'Deleted';

  @override
  String get filterFlagged => 'Flagged';

  @override
  String get filterAny => 'Any';

  @override
  String get filterFileType => 'File type';

  @override
  String get filterUploader => 'Uploader';

  @override
  String get filterWidth => 'Width';

  @override
  String get filterHeight => 'Height';

  @override
  String get filterTagCount => 'Tag count';

  @override
  String get filterTrue => 'True';

  @override
  String get filterFalse => 'False';

  @override
  String get filterImages => 'Images';

  @override
  String get filterVideos => 'Videos';

  @override
  String get filterTitleContains => 'Title contains';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterGeneral => 'General';

  @override
  String get filterSiteBugReports => 'Site Bug Reports & Feature Requests';

  @override
  String get filterTagWikiProjects => 'Tag/Wiki Projects and Questions';

  @override
  String get filterTagAliasSuggestions =>
      'Tag Alias and Implication Suggestions';

  @override
  String get filterArtTalk => 'Art Talk';

  @override
  String get filterOffTopic => 'Off Topic';

  @override
  String get filterE621Tools => 'e621 Tools and Applications';

  @override
  String get filterNewestFirst => 'Newest first';

  @override
  String get filterOldestFirst => 'Oldest first';

  @override
  String get filterSticky => 'Sticky';

  @override
  String get filterIsSticky => 'Is sticky';

  @override
  String get filterLocked => 'Locked';

  @override
  String get filterIsLocked => 'Is locked';

  @override
  String get filterDescription => 'Description';

  @override
  String get filterCreator => 'Creator';

  @override
  String get filterIsActive => 'Is active';

  @override
  String get filterSeries => 'Series';

  @override
  String get filterCollection => 'Collection';

  @override
  String get filterName => 'Name';

  @override
  String get filterCreated => 'Created';

  @override
  String get filterUpdated => 'Updated';

  @override
  String get filterPostCount => 'Post count';

  @override
  String postUpdateFailed(num id) {
    return 'Failed to update post #$id';
  }

  @override
  String postUpdated(num id) {
    return 'Updated post #$id';
  }

  @override
  String get failedToLoadPost => 'Failed to load post';

  @override
  String get postNotFound => 'Post not found';

  @override
  String get commentsTitle => 'Comments';

  @override
  String commentsOfPost(num postId) {
    return '#$postId comments';
  }

  @override
  String get commentOrder => 'Comment order';

  @override
  String get noComments => 'No comments';

  @override
  String get failedToLoadComments => 'Failed to load comments';

  @override
  String commentTitle(num id) {
    return 'Comment #$id';
  }

  @override
  String get failedToLoadComment => 'Failed to load comment';

  @override
  String get commentNotFound => 'Comment not found';

  @override
  String commentEditorTitle(num postId) {
    return '#$postId comment';
  }

  @override
  String get commentSendFailed => 'Failed to send comment!';

  @override
  String get commentSent => 'Comment sent!';

  @override
  String get commentHidden => 'This comment is hidden';

  @override
  String commentUpvoteFailed(num id) {
    return 'Failed to upvote comment #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'Failed to downvote comment #$id';
  }

  @override
  String get commentLoginRequiredEdit =>
      'You must be logged in to edit comments!';

  @override
  String get commentLoginRequiredReply =>
      'You must be logged in to reply to comments!';

  @override
  String get commentLoginRequiredReport =>
      'You must be logged in to report comments!';

  @override
  String commentCopiedId(num id) {
    return 'Copied comment id #$id';
  }

  @override
  String get warningUserWarned => 'User received a warning for this message';

  @override
  String get warningUserRecorded => 'User received a record for this message';

  @override
  String get warningUserBanned => 'User was banned for this message';

  @override
  String get repliesTitle => 'Replies';

  @override
  String get replyOrder => 'Reply order';

  @override
  String replyTitle(num id) {
    return 'Reply #$id';
  }

  @override
  String get failedToLoadReply => 'Failed to load reply';

  @override
  String get replyNotFound => 'Reply not found';

  @override
  String replyEditorTitle(num topicId) {
    return '#$topicId reply';
  }

  @override
  String get replySendFailed => 'Failed to send reply!';

  @override
  String get replySent => 'Reply sent!';

  @override
  String get replyHidden => 'This reply is hidden';

  @override
  String get replyLoginRequiredEdit => 'You must be logged in to edit replies!';

  @override
  String get replyLoginRequiredReply => 'You must be logged in to reply!';

  @override
  String get replyLoginRequiredReport =>
      'You must be logged in to report replies!';

  @override
  String replyCopiedId(num id) {
    return 'Copied reply id #$id';
  }

  @override
  String get menuReply => 'Reply';

  @override
  String get menuCopyId => 'Copy ID';

  @override
  String get menuRefresh => 'Refresh';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionSave => 'Save';

  @override
  String get actionShow => 'Show';

  @override
  String get actionHide => 'Hide';

  @override
  String get actionCannotBeUndone => 'This action cannot be undone.';

  @override
  String get info => 'Info';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Wiki $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'Failed to load wiki';

  @override
  String get wikiNotFound => 'Wiki not found';

  @override
  String wikiCopiedId(num id) {
    return 'Copied wiki id #$id';
  }

  @override
  String get wikiInfoId => 'id';

  @override
  String get wikiInfoAlias => 'alias';

  @override
  String get wikiInfoCreated => 'created';

  @override
  String get wikiInfoUpdated => 'updated';

  @override
  String get wikiInfoLocked => 'locked';

  @override
  String get wikiInfoYes => 'yes';

  @override
  String get wikiInfoNo => 'no';

  @override
  String get userSectionAbout => 'About';

  @override
  String get userSectionInfo => 'Info';

  @override
  String userTitle(String idOrName) {
    return 'User $idOrName';
  }

  @override
  String get failedToLoadUser => 'Failed to load user';

  @override
  String get userNotFound => 'User not found';

  @override
  String get userComission => 'Commission';

  @override
  String get userId => 'id';

  @override
  String get userJoined => 'joined';

  @override
  String get userRank => 'rank';

  @override
  String get userPosts => 'posts';

  @override
  String get userEdits => 'edits';

  @override
  String get userStatus => 'status';

  @override
  String get userPermissions => 'permissions';

  @override
  String get userFeedback => 'feedback';

  @override
  String get userUploadSlots => 'upload slots';

  @override
  String get userUploadKarma => 'upload karma';

  @override
  String get userNoteEdits => 'note edits';

  @override
  String get userWikiEdits => 'wiki edits';

  @override
  String get userArtistEdits => 'artist edits';

  @override
  String get userPoolEdits => 'pool edits';

  @override
  String get userFavorites => 'favorites';

  @override
  String get userComments => 'comments';

  @override
  String get userForum => 'forum';

  @override
  String userCopiedId(num id) {
    return 'Copied user id #$id';
  }

  @override
  String get logsTitle => 'Logs';

  @override
  String logsTitleDate(String date) {
    return 'Logs - $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logs',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count log files',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Levels';

  @override
  String get logsRecording => 'Recording';

  @override
  String get logsVerbose => 'Verbose';

  @override
  String get logsVerboseAll => 'all levels recorded';

  @override
  String logsVerboseMinimum(String level) {
    return '$level and above';
  }

  @override
  String get logFilesTitle => 'Log Files';

  @override
  String get failedToLoadLogFiles => 'Failed to load log files!';

  @override
  String get noLogFiles => 'No log files available!';

  @override
  String get logsLive => 'Live';

  @override
  String get noLogs => 'No logs';

  @override
  String get failedToReadLog => 'Failed to read the log';

  @override
  String get noErrorsLogged => 'No errors logged';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'All logs';

  @override
  String get logsDismissAll => 'Dismiss all';

  @override
  String logsDeleteTitle(num count) {
    return 'Delete $count log files?';
  }

  @override
  String get identityAccounts => 'Accounts';

  @override
  String get identityAdd => 'Add account';

  @override
  String get identityEdit => 'Edit account';

  @override
  String get identityRemoveTitle => 'Remove account?';

  @override
  String get identityRemoveBody =>
      'All its data will be permanently removed, including history and follows.';

  @override
  String get identityAnonymous => 'Anonymous';

  @override
  String get identityCredentialsRejected =>
      'The site rejected these credentials. Check your username and API key.';

  @override
  String get identityVerifyUnreachable =>
      'Could not reach the site to verify these credentials.';

  @override
  String get identityDuplicate =>
      'You already have an identity under this host and username.';

  @override
  String identityLoginFailed(String reason) {
    return 'Failed to log in. \n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Check your network connection and login details';

  @override
  String get identitySite => 'Site';

  @override
  String get identityHostRequired => 'You must provide a host URL.';

  @override
  String get identityHostInvalid => 'Invalid host URL';

  @override
  String get identityHostReadOnly =>
      'Site can\'t be changed. Add a new account to use a different one.';

  @override
  String get identityUsernameLabel => 'Username';

  @override
  String get identityUsernameRequired => 'You must provide a username.';

  @override
  String get identityApikeyLabel => 'API key';

  @override
  String get identityApikeyHelp => 'Where do I find my API key?';

  @override
  String get identityApikeyRequired =>
      'You must provide an API key.\ne.g. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'the API key is a sequence of 24 or 32 latin letters and digits\nfor example 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => 'Don\'t have an account? Sign up here';

  @override
  String get identityHostHint => 'The site that hosts your account and posts.';

  @override
  String get identityInsecureHostBody =>
      'This address uses http://, so your username and API key travel the network unencrypted. Anyone on the same network could read them. Continue only on networks you trust.';

  @override
  String get identityInsecureHostTitle => 'Continue with an insecure site?';

  @override
  String get identitySignIn => 'Sign in';

  @override
  String get identityGuest => 'Guest';

  @override
  String get identityLogin => 'Log in';

  @override
  String get identityBrowseAnonymously => 'Browse anonymously';

  @override
  String identityConnecting(String host, String username) {
    return 'Connecting to $host as $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'Failed to activate identity: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'Failed to activate traits: $error';
  }

  @override
  String get failedToLoadIdentities => 'Failed to load identities';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Welcome to $app';
  }

  @override
  String get onboardingWelcomeBody => 'A sophisticated booru browser.';

  @override
  String get onboardingThemeTitle => 'Pick a look';

  @override
  String get onboardingThemeBody =>
      'Try one on. You can always change your mind later.';

  @override
  String get onboardingQualityTitle => 'Tune your media';

  @override
  String get onboardingQualityBody =>
      'Pick how heavy videos and thumbnails load. You can change this later in the settings.';

  @override
  String get onboardingLoginTitle => 'Connect an account';

  @override
  String get onboardingLanguageTitle => 'Choose a language';

  @override
  String get followAddToSubscriptions => 'Add to subscriptions';

  @override
  String get followNoSubscriptions => 'No subscriptions';

  @override
  String get followFailedToLoadSubscriptions => 'Failed to load subscriptions';

  @override
  String get followAddToBookmarks => 'Add to bookmarks';

  @override
  String get followNoBookmarks => 'No bookmarks';

  @override
  String get followFailedToLoadBookmarks => 'Failed to load bookmarks';

  @override
  String get followUnseenPosts => 'unseen posts';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mark $count posts as seen',
      one: 'mark 1 post as seen',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'no unseen posts';

  @override
  String get followShowUnseenFirst => 'show unseen first';

  @override
  String get followFilteringUnseen => 'filtering for unseen';

  @override
  String get followAllPostsShown => 'all posts shown';

  @override
  String get followForceSync => 'Force sync';

  @override
  String get followSyncAllFollows => 'sync all follows';

  @override
  String followSyncingFollows(String progress) {
    return 'syncing follows... $progress';
  }

  @override
  String get followEditorTitle => 'Edit follows';

  @override
  String get followSubscribe => 'Subscribe';

  @override
  String get followEditPrompt => 'Edit follow';

  @override
  String get followTitlePrompt => 'Follow title';

  @override
  String get followMarkAsRead => 'Mark as read';

  @override
  String get followDisableNotifications => 'Disable notifications';

  @override
  String get followEnableNotifications => 'Enable notifications';

  @override
  String get followRename => 'Rename';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label new posts',
      one: '1 new post',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count follows',
      one: '1 follow',
    );
    return '$_temp0';
  }

  @override
  String followAlias(String? alias) {
    return 'alias $alias';
  }

  @override
  String historySelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count history entries',
      one: 'Deleted 1 history entry',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Clear history';

  @override
  String get historyClearSubtitle => 'Delete all entries';

  @override
  String get historyClearConfirm => 'Clear history?';

  @override
  String get historyClearConfirmBody =>
      'All history entries will be permanently deleted. This action cannot be undone.';

  @override
  String get historyClearAction => 'Clear';

  @override
  String get historyLimit => 'History limit';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'Enabling history limit means all history entries beyond $amount and all entries older than $months months are automatically deleted.';
  }

  @override
  String get historyLimitTitle => 'Limit history';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Limited to newer than $months months or less than $amount entries.';
  }

  @override
  String get historyLimitOff => 'history is infinite';

  @override
  String get historyEntries => 'Entries';

  @override
  String get historyType => 'Type';

  @override
  String get historyItems => 'Items';

  @override
  String get historySearches => 'Searches';

  @override
  String get historyWikis => 'Wikis';

  @override
  String get historyUsers => 'Users';

  @override
  String get historyEmpty => 'Your history is empty';

  @override
  String get historyFailedToLoad => 'Failed to load history';

  @override
  String get historyNoDescription => 'no description';

  @override
  String get historyHotPosts => 'Hot posts';

  @override
  String historyLinkPost(num id) {
    return 'Post #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'User #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Wiki #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return '$id - User';
  }

  @override
  String historyLinkWikiByName(String id) {
    return '$id - Wiki';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type - $query';
  }

  @override
  String get historyWiki => 'Wiki';

  @override
  String get poolEmpty => 'No pools';

  @override
  String get poolFailedToLoadPools => 'Failed to load pools';

  @override
  String get poolTitle => 'Pool title';

  @override
  String get poolInfoPosts => 'posts';

  @override
  String get poolInfoId => 'id';

  @override
  String get poolInfoActivity => 'activity';

  @override
  String get poolInfoActive => 'active';

  @override
  String get poolInfoInactive => 'inactive';

  @override
  String get poolInfoCreated => 'created';

  @override
  String get poolInfoUpdated => 'updated';

  @override
  String poolCopiedId(num id) {
    return 'Copied pool id #$id';
  }

  @override
  String poolLink(num id) {
    return 'Pool #$id';
  }

  @override
  String get poolFailedToLoadPool => 'Failed to load pool';

  @override
  String get poolNotFound => 'Pool not found';

  @override
  String get poolOrder => 'Pool order';

  @override
  String get poolOldestFirst => 'Oldest first';

  @override
  String get poolNewestFirst => 'Newest first';

  @override
  String get poolReaderMode => 'Pool reader mode';

  @override
  String get poolReaderLargeImages => 'large images';

  @override
  String get poolReaderNormalGrid => 'normal grid';

  @override
  String get topicsTitle => 'Topics';

  @override
  String get topicHideTagEdits => 'Hide tags edits';

  @override
  String get topicTagEditsHidden => 'hidden';

  @override
  String get topicTagEditsVisible => 'visible';

  @override
  String topicLink(num id) {
    return 'Topic #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'Failed to load topic';

  @override
  String get topicNotFound => 'Topic not found';

  @override
  String get topicEmpty => 'No topics';

  @override
  String get topicFailedToLoadTopics => 'Failed to load topics';

  @override
  String get topicInfoReplies => 'replies';

  @override
  String get topicInfoId => 'id';

  @override
  String topicCopiedId(num id) {
    return 'Copied topic id #$id';
  }

  @override
  String get topicInfoLocked => 'locked';

  @override
  String get topicInfoYes => 'yes';

  @override
  String get topicInfoNo => 'no';

  @override
  String get topicInfoCreated => 'created';

  @override
  String get topicInfoUpdated => 'updated';

  @override
  String get filterTags => 'Tags';

  @override
  String get loginRequired => 'You must be logged in to perform this action.';

  @override
  String get actionChooseIdentity => 'Choose identity';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String detailCommentsButton(num count) {
    return 'COMMENTS ($count)';
  }

  @override
  String get detailFile => 'File';

  @override
  String get detailSources => 'Sources';

  @override
  String get detailNoSources => 'no sources';

  @override
  String get detailChildren => 'Children';

  @override
  String get detailDeletion => 'Deletion';

  @override
  String get detailBlacklisted => 'Blacklisted';

  @override
  String get detailNoArtist => 'no artist';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return 'Copied post id #$id';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'Failed to upvote Post #$id';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'Failed to downvote Post #$id';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'Failed to add Post #$id to favorites';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'Failed to remove Post #$id from favorites';
  }

  @override
  String get editorSection => 'Section';

  @override
  String get editorQuote => 'Quote';

  @override
  String get editorCode => 'Code';

  @override
  String get editorSpoiler => 'Spoiler';

  @override
  String get editorBold => 'Bold';

  @override
  String get editorItalic => 'Italic';

  @override
  String get editorUnderlined => 'Underlined';

  @override
  String get editorStrikethrough => 'Strikethrough';

  @override
  String get editorPreviewPlaceholder => 'your text here';

  @override
  String get editorWrite => 'Write';

  @override
  String get editorPreview => 'Preview';

  @override
  String get editorTypeHere => 'type here...';

  @override
  String get tagNoTags => 'no tags';

  @override
  String get tagFailedToLoadTags => 'failed to load tags';

  @override
  String get tagUnableToRetrieveWiki => 'unable to retrieve wiki entry';

  @override
  String get tagNoWikiEntry => 'no wiki entry';

  @override
  String get tagCategoryGeneral => 'General';

  @override
  String get tagCategorySpecies => 'Species';

  @override
  String get tagCategoryCharacter => 'Character';

  @override
  String get tagCategoryCopyright => 'Copyright';

  @override
  String get tagCategoryMeta => 'Meta';

  @override
  String get tagCategoryLore => 'Lore';

  @override
  String get tagCategoryArtist => 'Artist';

  @override
  String get tagCategoryContributor => 'Contributor';

  @override
  String get tagCategoryInvalid => 'Invalid';

  @override
  String editDescriptionTitle(num postId) {
    return '#$postId description';
  }

  @override
  String get editDescriptionHint => 'Enter post description...';

  @override
  String get editInvalidNumber => 'Invalid number format';

  @override
  String get editInvalidParent => 'Invalid parent post';

  @override
  String get editParentIdLabel => 'Parent ID (optional)';

  @override
  String get editParentIdHint => 'Parent post ID';

  @override
  String get editReasonLabel => 'Edit reason (optional)';

  @override
  String get editReasonHint => 'Why are you editing this post?';

  @override
  String editSourcesTitle(num postId) {
    return '#$postId sources';
  }

  @override
  String get editTagsHint => 'space separated tags';

  @override
  String editTagPreviewFailed(String error) {
    return 'Error loading tag preview: $error';
  }

  @override
  String get editTagStatusNew => 'new';

  @override
  String get editTagStatusInvalid => 'invalid';

  @override
  String get editTagStatusEmpty => 'empty';

  @override
  String get editTagStatusUnderused => 'underused';

  @override
  String reportCommentSuccess(num id) {
    return 'Reported comment #$id';
  }

  @override
  String reportCommentFailed(num id) {
    return 'Failed to report comment #$id';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Reported reply #$id';
  }

  @override
  String reportReplyFailed(num id) {
    return 'Failed to report reply #$id';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Reported user #$id';
  }

  @override
  String reportUserFailed(num id) {
    return 'Failed to report user #$id';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Reported post #$id';
  }

  @override
  String reportPostFailed(num id) {
    return 'Failed to report post #$id';
  }

  @override
  String get reportTypeRequired => 'Type cannot be empty';

  @override
  String get reportReason => 'Reason';

  @override
  String get reportReasonRequired => 'Reason cannot be empty';

  @override
  String get reportSubmitted => 'Submitted report';

  @override
  String get reportSubmitFailed => 'Failed to submit report';

  @override
  String get reportTypeRating => 'Rating Abuse';

  @override
  String get reportTypeFile => 'Malicious File';

  @override
  String get reportTypeSource => 'Malicious Source';

  @override
  String get reportTypeDescription => 'Description Abuse';

  @override
  String get reportTypeNote => 'Note Abuse';

  @override
  String get reportTypeTagging => 'Tagging Abuse';

  @override
  String get reportTypeRatingBody =>
      'The rating of the submission has been set to something incorrect.';

  @override
  String get reportTypeFileBody =>
      'The file contains either malicious code or contains a hidden file archive. This is not for imagery depicted in the image itself.';

  @override
  String get reportTypeSourceBody =>
      'One or more of the listed sources link to malicious pages or pay content.';

  @override
  String get reportTypeDescriptionBody =>
      'The description contains malicious content, or has been edited to contain abusive material.';

  @override
  String get reportTypeNoteBody =>
      'The notes on this post are wrong, harassive, or otherwise abusive.';

  @override
  String get reportTypeTaggingBody =>
      'One or more tags on this post aren\'t valid or one or more valid tags have been removed from this post.';

  @override
  String flagPostSuccess(num id) {
    return 'Flagged post #$id';
  }

  @override
  String flagPostFailed(num id) {
    return 'Failed to flag post #$id';
  }

  @override
  String get flagParentId => 'Parent ID';

  @override
  String get flagParentIdRequired => 'Parent ID cannot be empty';

  @override
  String get flagParentIdInvalid => 'Parent ID must be a number';

  @override
  String get flagTypeUploadingGuidelines =>
      'Does not meet the uploading guidelines';

  @override
  String get flagTypeYoungHuman =>
      'Young human-like character in an explicit situation';

  @override
  String get flagTypeDnpArtist =>
      'The artist of this post is on the avoid posting list';

  @override
  String get flagTypePayContent =>
      'Paysite, commercial, or subscription content';

  @override
  String get flagTypeTrace => 'Trace of another artist\'s work';

  @override
  String get flagTypePreviouslyDeleted => 'Previously deleted';

  @override
  String get flagTypeRealPorn => 'Real-life pornography';

  @override
  String get flagTypeCorrupt =>
      'File is either corrupted, broken, or otherwise does not work';

  @override
  String get flagTypeInferior =>
      'Duplicate or inferior version of another post';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'This post fails to meet the site\'s standards, be it for artistic worth, image quality, relevancy, or something else.\nKeep in mind that your personal preferences have no bearing on this. If you find the content of a post objectionable, simply [[e621:blacklist|blacklist]] it.';

  @override
  String get flagTypeYoungHumanBody =>
      'Posts featuring human and human-like characters depicted in a sexual or explicit nude way, are not acceptable on this site.';

  @override
  String get flagTypeDnpArtistBody =>
      'Certain artists have requested that their work is not to be published on this site, and were granted [[avoid_posting|Do Not Post]] status.\nSometimes, that status comes with conditions; see [[conditional_dnp]] for more information';

  @override
  String get flagTypePayContentBody =>
      'We do not host paysite or commercial content of any kind. This includes Patreon leaks, reposts from piracy websites, and so on.';

  @override
  String get flagTypeTraceBody =>
      'Images traced from other artists\' artwork are not accepted on this site. Referencing from something is fine, but outright copying someone else\'s work is not.\nPlease, leave more information in the comments, or simply add the original artwork as the posts\'s parent if it\'s hosted on this site.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Posts usually get removed for a good reason, and reuploading of deleted content is not acceptable.\nPlease, leave more information in the comments, or simply add the original post as this post\'s parent.';

  @override
  String get flagTypeRealPornBody =>
      'Posts featuring real-life pornography are not acceptable on this site. No exceptions.\nNote that images featuring non-erotic photographs are acceptable.';

  @override
  String get flagTypeCorruptBody =>
      'Something about this post does not work quite right. This may be a broken video, or a corrupted image.\nEither way, in order to avoid confusion, please explain the situation in the comments.';

  @override
  String get flagTypeInferiorBody =>
      'A superior version of this post already exists on the site.\nThis may include images with better visual quality (larger, less compressed), but may also feature \"fixed\" versions, with visual mistakes accounted for by the artist.\nNote that edits and alternate versions do not fall under this category.';

  @override
  String get taskCancelAll => 'Cancel all';

  @override
  String get taskClearDone => 'Clear done';

  @override
  String get taskClearSelection => 'Clear selection';

  @override
  String get taskCancel => 'Cancel';

  @override
  String get taskDismiss => 'Dismiss';

  @override
  String get taskNoTasks => 'No tasks';

  @override
  String get taskFailedToLoadTasks => 'Failed to load tasks';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Downloading';

  @override
  String get taskTabLocal => 'Local';

  @override
  String get taskGroupCanceled => 'Canceled';

  @override
  String get taskLocalEmpty =>
      'Finished downloads keep a copy here for quick sharing';

  @override
  String get taskLocalMissing => 'The cached file is no longer on disk';

  @override
  String get taskClearLocal => 'Clear local cache';

  @override
  String get taskShareCache => 'Share';

  @override
  String get taskDeleteCache => 'Delete';

  @override
  String get taskGroupActive => 'Active';

  @override
  String get taskGroupFailed => 'Failed';

  @override
  String get taskActionDownload => 'download';

  @override
  String get taskActionFavorite => 'favorite';

  @override
  String get taskActionUnfavorite => 'unfavorite';

  @override
  String get taskDownloadRunning => 'downloading';

  @override
  String get taskFavoriteRunning => 'favoriting';

  @override
  String get taskUnfavoriteRunning => 'unfavoriting';

  @override
  String get taskDownloadCompleted => 'downloaded';

  @override
  String get taskFavoriteCompleted => 'favorited';

  @override
  String get taskUnfavoriteCompleted => 'unfavorited';

  @override
  String taskQueuedTo(String action) {
    return 'queued to $action';
  }

  @override
  String taskFailedTo(String action) {
    return 'failed to $action';
  }

  @override
  String taskCanceledAction(String action) {
    return 'canceled $action';
  }

  @override
  String taskTileTitle(String label, num id) {
    return '$label post #$id';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'has $count new posts!',
      one: 'has a new post!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => 'New posts!';

  @override
  String get followNotificationHiddenBody =>
      'Your followed tags have new posts.';

  @override
  String get followHideNotificationContent => 'Hide notification content';

  @override
  String get followHideNotificationContentHint =>
      'Notification titles, previews and thumbnails are hidden';

  @override
  String get notificationStaleIdentity =>
      'This notification belongs to an account that is no longer on this device.';

  @override
  String get followChannelName => 'Followed Tags';

  @override
  String get followChannelDescription =>
      'Notifications for tags you are following';

  @override
  String get hostUnavailableTitle => 'Host unavailable';

  @override
  String hostUnavailableBody(String host) {
    return 'It appears that $host is not available!';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Please resolve the issue in the following browser window.\n\nCloudflare captcha cookies will be saved.';

  @override
  String get hostUnavailableResolve => 'Resolve';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nPlease wait for $host to resolve the situation on their end.';
  }

  @override
  String get downloadChooseFolder => 'Choose a folder';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'The photo library cannot store $format files; this file cannot be saved';
  }

  @override
  String get searchFilterTitle => 'Filters';

  @override
  String get searchFilterQueryLabel => 'Current query:';

  @override
  String get filterSectionSort => 'Sorting';

  @override
  String get filterSectionContent => 'Content';

  @override
  String get filterSectionTime => 'Time & status';

  @override
  String get filterSectionMedia => 'Media';

  @override
  String get filterSectionOther => 'Other';

  @override
  String get searchFilterReset => 'Reset filters';

  @override
  String get dtextParsingFailed => 'DText parsing has failed';

  @override
  String get filteredShow => 'Show';

  @override
  String get filteredHide => 'Hide';

  @override
  String get selectOptions => 'Select options...';

  @override
  String get databaseNotE1547 => 'This file is not an e1547 database.';

  @override
  String get adultGateTitle => 'Quick reality check';

  @override
  String get adultGateBody =>
      'This app leads straight into e621, an art community strictly for adults, and e926, its all-ages mirror. Please confirm that you are of legal age where you live — we trust you, our lawyers just don\'t.';

  @override
  String get adultGateConfirm => 'Of course — I’m 18 or older';

  @override
  String get adultGateDeny => 'Take me back';

  @override
  String get databaseExportPasswordLabel => 'Password (optional)';

  @override
  String get databaseExportPasswordHint =>
      'Encrypts the exported file. Leave empty for a plain, unencrypted file.';

  @override
  String get databaseImportEncryptedTitle => 'Encrypted database';

  @override
  String get databaseImportPasswordLabel => 'Password';

  @override
  String get databaseImportWrongPassword => 'Wrong password or corrupted file.';

  @override
  String get actionUnlock => 'UNLOCK';

  @override
  String get editorDiscardTitle => 'Discard changes?';

  @override
  String get editorDiscardBody => 'Your changes have not been submitted.';

  @override
  String get editorDiscardConfirm => 'Discard';

  @override
  String get editorContinueEditing => 'Continue editing';

  @override
  String postListGoingToPage(num page) {
    return 'Going to page $page';
  }

  @override
  String get actionRetry => 'Retry';

  @override
  String get selectionQueueDownloadsFailed => 'Failed to queue downloads';

  @override
  String get selectionQueueFavoritesFailed => 'Failed to queue favorites';

  @override
  String get taskBubbleDone => 'Done';

  @override
  String get taskBubbleCanceled => 'Canceled';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed completed, $failed failed';
  }

  @override
  String get taskBubbleSaving => 'Saving';

  @override
  String get taskBubbleWorking => 'Working';

  @override
  String taskFailureRetention(int days) {
    return 'Failed tasks are kept for $days days before they are cleaned up.';
  }

  @override
  String get taskErrorHintDirectory =>
      'The save folder is missing or read-only. Pick the download folder again.';

  @override
  String get taskErrorHintAuth =>
      'The server rejected this account. Check your login, then retry.';

  @override
  String get taskErrorHintNetwork =>
      'The transfer failed. Retry once the network is back.';

  @override
  String get taskErrorHintSaving =>
      'Saving to the gallery failed. Check free space, then retry.';

  @override
  String get taskErrorHintUnknown =>
      'This task failed. Retry it, or open its details.';

  @override
  String get adultGateDeniedBody =>
      'This app opens only for adults. Nothing here continues without confirming you are of legal age.';

  @override
  String get refreshCompleted => 'Completed';

  @override
  String get refreshFailed => 'Refresh failed';

  @override
  String get settingsSwipeToClose => 'Swipe to close';

  @override
  String get swipeToCloseOn => 'drag down to close';

  @override
  String get swipeToCloseOff => 'buttons and back gesture';

  @override
  String get postDeleted => 'Post was deleted';

  @override
  String get postUnavailable => 'Post is unavailable';

  @override
  String postUnsupportedFiles(Object ext) {
    return '$ext files are not supported';
  }

  @override
  String get postUnsupportedOpen => 'Open';

  @override
  String get thumbnailSize => 'Card size';

  @override
  String get tileSmall => 'Small';

  @override
  String get tileMedium => 'Medium';

  @override
  String get tileLarge => 'Large';

  @override
  String get settingsLayoutMirror => 'Mirror layout';

  @override
  String get settingsLayoutMirrorHint =>
      'Flips the whole layout to the side of your preferred hand. Text keeps reading in its own direction.';

  @override
  String get gridDensity => 'Grid density';

  @override
  String get gridDensityAuto => 'Auto';

  @override
  String get gridDensityDense => 'Dense';

  @override
  String get gridDensityLoose => 'Loose';

  @override
  String get duplicateDownloadTitle => 'Already downloaded';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'them',
      one: 'it',
    );
    return '$count of the selected works have been downloaded before. Download $_temp0 again?';
  }

  @override
  String get duplicateDownloadDontAsk => 'Don\'t ask again';

  @override
  String get databaseExportBody =>
      'Choose what the backup carries. Logins travel only inside an encrypted file.';

  @override
  String get databaseExportKeepLogins => 'Logins and API keys';

  @override
  String get databaseExportKeepLoginsHint =>
      'Only carried inside an encrypted file';

  @override
  String get databaseExportKeepHistory => 'Browsing history';

  @override
  String get databaseExportKeepFollows => 'Subscriptions';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Logins need an encryption password';

  @override
  String get databaseExportPasswordTooShort =>
      'Password must be at least 4 characters';

  @override
  String get poolsTitle => 'Pools';

  @override
  String get translationTranslating => 'Translating…';

  @override
  String get updaterInstalling => 'Starting the installer…';

  @override
  String get updaterDownloadRetry => 'Retry';

  @override
  String get updaterDownloadConnecting => 'Connecting…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received of $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Download size: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'The system installer has taken over — finish the update there.';

  @override
  String get updaterErrorDigest =>
      'The download did not match the checksum. It may have been corrupted on the way — try again.';

  @override
  String get updaterErrorDownload => 'The download failed.';

  @override
  String get updaterErrorNetwork => 'The network failed.';

  @override
  String get updaterErrorSignature =>
      'The downloaded package is signed by a different key and cannot be installed over this app.';

  @override
  String get updaterErrorNoInstaller =>
      'No package installer is available on this device.';

  @override
  String get updaterErrorFileMissing =>
      'The downloaded file is gone. Download it again.';

  @override
  String get updaterErrorInstall => 'The install failed.';

  @override
  String get sectionRecommendations => 'Recommendations';

  @override
  String get sectionDisplay => 'Display & Language';

  @override
  String get sectionMedia => 'Grid & Media';

  @override
  String get sectionInteractionsDownloads => 'Interactions & Downloads';

  @override
  String get userUploads => 'Uploads';

  @override
  String get loginRequiredReportUser =>
      'You must be logged in to report users!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user keeps their favorites private';
  }

  @override
  String get userSectionFavorites => 'Favorites';

  @override
  String get settingsClipboardLinkDetection => 'Clipboard link detection';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'Detect e621 links in clipboard on resume and offer to open';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Clipboard link detection disabled';

  @override
  String clipboardLinkDetected(String link) {
    return 'Link detected: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Block this post ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return 'Block $count selected post(s)?';
  }

  @override
  String blockedPostsCount(int count) {
    return 'Blocked $count post(s)';
  }

  @override
  String get blockSelectedPostsFailed => 'Blocking the selected posts failed';

  @override
  String get artistTagBlockTitle => 'Auto-block artists by tag';

  @override
  String get artistTagBlockEnableTitle => 'Enable auto-blocking artists by tag';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Automatically block all posts from an artist who has posted any trigger tag';

  @override
  String get artistTagBlockTriggersTitle => 'Trigger tags';

  @override
  String get artistTagBlockTriggersSubtitle => 'e.g. ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Add trigger tag';

  @override
  String get artistTagBlockAddHint => 'Enter tag, e.g. ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Auto-blocked artists ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Clean invalid favorites';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Scan and remove deleted or invalid favorites';

  @override
  String get cleanupScanFailed => 'Scan failed';

  @override
  String get cleanupScanningTitle => 'Scanning favorites';

  @override
  String cleanupScanProgress(int pages, int found) {
    return 'Scanned $pages page(s), found $found invalid post(s)...';
  }

  @override
  String get cleanupDoneTitle => 'Scan complete';

  @override
  String get cleanupNoneFound => 'No deleted or invalid favorites found.';

  @override
  String get cleanupConfirmTitle => 'Invalid favorites found';

  @override
  String cleanupConfirmBody(int count) {
    return 'Found $count deleted or invalid favorite(s). Remove them now?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Remove ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return 'Removed $count invalid favorite(s)';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count of them are deleted and cannot be re-favorited.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Only the most recent $pages page(s) were checked.';
  }

  @override
  String get settingsEyeCareCountdown => 'Eye care countdown';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Show remaining time until the next eye care reminder';

  @override
  String get settingsEyeCareInterval => 'Reminder interval';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String get eyeCareCardTitle => 'Time to rest your eyes';

  @override
  String eyeCareCardBody(int minutes) {
    return 'You\'ve been browsing for $minutes min. Look 20 feet away for 20 seconds and blink gently.';
  }

  @override
  String get eyeCareCardSnooze => 'Snooze 5 min';

  @override
  String get eyeCareCardDone => 'Got it';

  @override
  String get postNoteTitle => 'Post note';

  @override
  String get postNoteHint =>
      'Add a reminder, bug verification note, or comment...';

  @override
  String get postNoteSave => 'Save note';

  @override
  String get postNoteDelete => 'Delete note';

  @override
  String get postNoteSaved => 'Note saved';

  @override
  String get postNoteDeleted => 'Note deleted';

  @override
  String get collectionsTitle => 'Collections';

  @override
  String get collectionsSubtitle => 'Organize posts into local groups';

  @override
  String get collectionsCreate => 'New collection';

  @override
  String get collectionsRename => 'Rename collection';

  @override
  String get collectionsDelete => 'Delete collection';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Delete collection \"$name\"? Your site favorites stay intact.';
  }

  @override
  String get collectionsNameHint => 'e.g. Bug checks, Favorites';

  @override
  String get collectionsEmpty => 'No collections yet';

  @override
  String collectionsCount(int count) {
    return '$count post(s)';
  }

  @override
  String get collectionsAddTo => 'Add to collection';

  @override
  String get collectionsUpdated => 'Collections updated';

  @override
  String get collectionsRemoveFrom => 'Remove from collection';

  @override
  String get collectionsEmptyPosts => 'This collection is empty';

  @override
  String get settingsSearchTooltip => 'Search settings';

  @override
  String get settingsSearchHint => 'Search settings...';

  @override
  String get settingsSearchEmpty => 'No matching settings';

  @override
  String get settingsRecommendationMode => 'Recommendation mode';

  @override
  String get recommendationModeFocused => 'Focused';

  @override
  String get recommendationModeFocusedDesc =>
      '~70% familiar taste & followed artists (up to 4 per artist/page)';

  @override
  String get recommendationModeBalanced => 'Balanced';

  @override
  String get recommendationModeBalancedDesc =>
      '~50% personal taste + 50% discovery (up to 2 per artist/page)';

  @override
  String get recommendationModeExplore => 'Explore';

  @override
  String get recommendationModeExploreDesc =>
      '~70% unfollowed discovery (up to 1 per artist/page)';

  @override
  String get settingsRecommendationFilterSeen => 'Hide viewed posts';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Hide posts already present in local browsing history';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Previously viewed posts may reappear in recommendations';

  @override
  String get translationTempSwitchTitle => 'Switch engine temporarily';

  @override
  String get translationTempSwitchHint =>
      'Applies to this session only without changing global settings';

  @override
  String get translationDefaultBadge => 'Default';

  @override
  String get translationTempActive => 'temp';

  @override
  String get translationRestoreDefault => 'Reset';

  @override
  String get diagTitle => 'Diagnostics';

  @override
  String get diagCopyAll => 'Copy all diagnostics';

  @override
  String get diagSectionApp => 'Application';

  @override
  String get diagSectionSystem => 'System & Runtime';

  @override
  String get diagSectionDisplay => 'Display';

  @override
  String get diagSectionPreferences => 'Preferences';

  @override
  String get diagAppName => 'App name';

  @override
  String get diagVersion => 'Version';

  @override
  String get diagPackageName => 'Package name';

  @override
  String get diagBuildMode => 'Build mode';

  @override
  String get diagInstallSource => 'Install source';

  @override
  String get diagDeveloper => 'Developer';

  @override
  String get diagOS => 'OS';

  @override
  String get diagOSVersion => 'OS version';

  @override
  String get diagLocale => 'System locale';

  @override
  String get diagProcessors => 'CPU cores';

  @override
  String get diagDartVersion => 'Dart runtime';

  @override
  String get diagScreenSize => 'Screen size';

  @override
  String get diagPixelRatio => 'Pixel ratio';

  @override
  String get diagTextScale => 'Text scale';

  @override
  String get diagBrightness => 'Platform brightness';

  @override
  String get diagPrivacyNote =>
      'This report excludes account tokens, PIN hashes, and translation API keys.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (Free, no key)';

  @override
  String get translationDisclaimerTitle => 'Translation Disclaimer';

  @override
  String get translationDisclaimerBody =>
      'When enabled, text on the current page is sent to your selected third-party translation service. Machine translations are for reference only and may contain inaccuracies. Please avoid translating sensitive personal information.';

  @override
  String get translationDisclaimerDontShowAgain => 'Don\'t show again';

  @override
  String get translationDisclaimerAccept => 'Enable';

  @override
  String get topicCreateTitle => 'New topic';

  @override
  String get topicCreateFieldTitle => 'Title';

  @override
  String get topicCreateFieldCategory => 'Category';

  @override
  String get topicCreateFieldBody => 'Body';

  @override
  String get topicCreateTitleRequired => 'Title is required';

  @override
  String get topicCreateBodyRequired => 'Body is required';

  @override
  String get topicCreateSuccess => 'Topic created';

  @override
  String get topicCreateFailed => 'Failed to create topic';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get edited => '(edited)';

  @override
  String userUploadsOf(String user) {
    return '$user\'s Uploads';
  }

  @override
  String get translationEndpointInsecureTitle => 'Plain HTTP endpoint';

  @override
  String get translationEndpointInsecureBody =>
      'This endpoint is neither https nor on this device. Your API key and every text you translate travel the network unencrypted.';

  @override
  String get voteUp => 'Upvote';

  @override
  String get voteDown => 'Downvote';

  @override
  String get actionBackspace => 'Backspace';

  @override
  String onboardingDots(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get settingsNotificationsDenied => 'Notifications are turned off';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Follow notifications were denied and stay silent until they are allowed in the system settings.';

  @override
  String get settingsOpenSystemSettings => 'Open system settings';

  @override
  String get machineTranslatedLanguage => 'machine translated';

  @override
  String get settingsIncognitoKeyboardStrict => 'Old-keyboard strict mode';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Force a password-style keyboard on single-line fields; some old keyboards ignore the incognito flag';

  @override
  String get navUpload => 'Upload';

  @override
  String get uploadPageTitle => 'Upload Post';

  @override
  String get uploadSignInRequired =>
      'Sign in with an API key account to upload posts';

  @override
  String get uploadSelectFile => 'Select image or video';

  @override
  String get uploadClearFile => 'Clear file';

  @override
  String get uploadRatingSafe => 'Safe (s)';

  @override
  String get uploadRatingQuestionable => 'Questionable (q)';

  @override
  String get uploadRatingExplicit => 'Explicit (e)';

  @override
  String get uploadTagsLabel => 'Tags (space separated)';

  @override
  String get uploadSourcesLabel => 'Sources (one per line)';

  @override
  String get uploadParentIdLabel => 'Parent post ID (optional)';

  @override
  String get uploadDescriptionLabel => 'Description (optional)';

  @override
  String get uploadAsPending => 'Submit as pending';

  @override
  String get uploadCancelAction => 'Cancel upload';

  @override
  String get uploadSubmitAction => 'Upload';

  @override
  String get uploadCanceled => 'Upload canceled';

  @override
  String get uploadErrorNoFile => 'No file selected';

  @override
  String get uploadErrorFileMissing => 'Selected file does not exist';

  @override
  String get uploadErrorFileEmpty => 'Selected file is empty';

  @override
  String get uploadErrorFileTooLarge => 'Selected file exceeds size limit';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Unsupported file extension: .$extension';
  }

  @override
  String get uploadErrorNoTags => 'At least one tag is required';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Invalid rating: $rating';
  }

  @override
  String get uploadErrorBadParentId => 'Parent post ID must be positive';

  @override
  String get uploadProcessing =>
      'Upload submitted — it keeps processing on the server. Check the uploads page for its status.';

  @override
  String get taskUnhideAction => 'Unhide (export to gallery)';

  @override
  String get taskUnhideExported => 'Unhidden and exported to gallery';

  @override
  String get taskUnhideMissing => 'Local cached file not found';

  @override
  String get taskUnhideFailed => 'Export failed, please retry';

  @override
  String get taskSelectAction => 'Select';

  @override
  String get settingsHideDownloads => 'Hide downloads from the gallery';

  @override
  String get settingsHideDownloadsOn => 'Downloads stay in private app storage';

  @override
  String get settingsHideDownloadsOff =>
      'Downloads are exported to the system gallery';

  @override
  String get taskDeleteCacheTitle => 'Remove download';

  @override
  String get taskDeleteLocalFile => 'Also delete local file';

  @override
  String get taskUnhideExport => 'Unhide (export to gallery)';

  @override
  String get followCategoryAll => 'All';

  @override
  String get followCategoryPool => 'Pools';

  @override
  String get followCategorySingle => 'Artists / Single';

  @override
  String get followCategoryQuery => 'Tag queries';

  @override
  String get downloadNotificationChannel => 'Downloads';

  @override
  String get downloadNotificationCompleted => 'Completed';

  @override
  String get downloadNotificationFailed => 'Download failed';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Disable swipe in fullscreen video';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Prevents accidental swiping to other posts';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Swipe left or right to switch posts';

  @override
  String get videoLockTooltip => 'Lock video controls';

  @override
  String get videoUnlockTooltip => 'Unlock video controls';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Removed invalid or duplicate tags: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Drafts (up to $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Drafts ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Save current';

  @override
  String get editorDraftsEmpty => 'No saved drafts';

  @override
  String get feedbackPromptTitle => 'Enjoying the app?';

  @override
  String feedbackPromptBody(String appName) {
    return 'You have been using $appName for a while. If you find it helpful, consider giving it a Star on GitHub.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'You can always send feedback from the About page in the side menu.';

  @override
  String get feedbackPromptNever => 'Don\'t show again';

  @override
  String get feedbackPromptReportBug => 'Report bug';

  @override
  String get feedbackPromptStar => 'Star on GitHub';

  @override
  String get followEditFailed => 'Failed to update follows';

  @override
  String get uploadDraftsTitle => 'Upload Drafts';

  @override
  String get uploadDraftsEmpty => 'No saved upload drafts';

  @override
  String uploadDraftsCount(int count, int max) {
    return '$count / $max drafts saved';
  }

  @override
  String get uploadDraftReasonManual => 'Manual';

  @override
  String get uploadDraftReasonPrecheck => 'Pre-check';

  @override
  String get uploadDraftReasonQuota => 'Limit hit';

  @override
  String get uploadDraftSavedNotice => 'Saved to upload drafts';

  @override
  String get uploadSaveDraftAction => 'Save draft';

  @override
  String get uploadSimulateAction => 'Preview';

  @override
  String get uploadSimulateTitle => 'Pre-check & preview';

  @override
  String get uploadSimulateSubtitle =>
      'Simulated publish — nothing is sent to the server yet.';

  @override
  String get uploadBackToEditAction => 'Back to edit';

  @override
  String get uploadPrecheckPassed => 'All local pre-checks passed.';

  @override
  String uploadPrecheckWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Only $count tags (at least $min recommended).';
  }

  @override
  String get uploadWarningMissingSource =>
      'No source URL provided (recommended by upload guidelines).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'Avoid Posting (DNP) hint tag detected: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'My pending uploads';

  @override
  String get uploadPendingShortcutSubtitle => 'Search user:me status:pending';

  @override
  String get uploadPendingViewAction => 'Pending';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'Pending: $pending / Limit: $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Upload limit: exempt';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Upload limit reached — saved to drafts automatically.';
}
