// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'Laden fehlgeschlagen';

  @override
  String get malformedLink =>
      'Dieser Link ist fehlerhaft und kann nicht geöffnet werden.';

  @override
  String get blockedLink =>
      'Dieser Link ist kein Weblink und kann nicht geöffnet werden.';

  @override
  String get nothingToSeeHere => 'Hier gibt es nichts zu sehen';

  @override
  String get loading => 'Lädt…';

  @override
  String get actionCancel => 'ABBRECHEN';

  @override
  String get actionContinue => 'Fortfahren';

  @override
  String get actionOk => 'OK';

  @override
  String get actionTryAgain => 'Erneut versuchen';

  @override
  String get actionDownload => 'HERUNTERLADEN';

  @override
  String get actionImport => 'IMPORTIEREN';

  @override
  String get actionExport => 'EXPORTIEREN';

  @override
  String get actionClear => 'LEEREN';

  @override
  String get actionUndo => 'Rückgängig';

  @override
  String get actionRestartNow => 'JETZT NEUSTARTEN';

  @override
  String get failedToLoadSuggestions =>
      'Vorschläge konnten nicht geladen werden';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Abbrechen';

  @override
  String get actionSelectAll => 'Alle auswählen';

  @override
  String fileSavedAs(String name) {
    return 'Datei gespeichert als $name';
  }

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get saveFile => 'Datei speichern';

  @override
  String get filterTooltip => 'Filter';

  @override
  String get rangeInvalidFormat => 'Ungültiges Format';

  @override
  String get failedToInitialize => 'Initialisierung fehlgeschlagen';

  @override
  String get navHome => 'Start';

  @override
  String get navHot => 'Beliebt';

  @override
  String get navRecommended => 'Empfohlen';

  @override
  String get navSearch => 'Suche';

  @override
  String get navFavorites => 'Favoriten';

  @override
  String get navTimeline => 'Chronik';

  @override
  String get navSubscriptions => 'Abos';

  @override
  String get navBookmarks => 'Lesezeichen';

  @override
  String get navPools => 'Pools';

  @override
  String get navForum => 'Forum';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navTasks => 'Aufgaben';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get navAbout => 'Über';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionAccount => 'Konto';

  @override
  String get sectionUser => 'Benutzer';

  @override
  String get sectionSecurity => 'Sicherheit';

  @override
  String get sectionStorage => 'Speicher';

  @override
  String get sectionDevelopment => 'Entwicklung';

  @override
  String get settingsBlacklist => 'Sperrliste';

  @override
  String get blacklistEnable => 'Sperrliste aktivieren';

  @override
  String get blacklistEnableHint =>
      'Ist sie aus, versteckt die Sperrliste nichts mehr';

  @override
  String get updaterPendingTitle =>
      'Das heruntergeladene Update wurde noch nicht installiert';

  @override
  String get updaterPendingAction => 'Installieren';

  @override
  String get translationQuotaExhausted =>
      'Das Tageskontingent der Übersetzungs-Engine ist aufgebraucht. Es füllt sich von selbst, oder wechsle zu einer anderen Engine.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tags blockiert',
      one: '1 Tag blockiert',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Abos';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Suchen abonniert',
      one: '1 Suche abonniert',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'Verlauf';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten besucht',
      one: '1 Seite besucht',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeBlue => 'Blau';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get settingsHandedness => 'Bevorzugte Hand';

  @override
  String get handRight => 'Rechte Hand';

  @override
  String get handLeft => 'Linke Hand';

  @override
  String get settingsHandednessHint =>
      'Schaltflächen und Schnellaktionen rücken in Reichweite dieser Hand.';

  @override
  String get thumbnailQuality => 'Miniaturbild-Qualität';

  @override
  String get settingsQuilt => 'Rasterform';

  @override
  String get gridTitle => 'Raster';

  @override
  String get quiltSquare => 'quadratische Kacheln';

  @override
  String get quiltVertical => 'hochkantige Kacheln';

  @override
  String get settingsPostInfo => 'Beitragsinfos';

  @override
  String get settingsEyeCare => 'Augenschonung';

  @override
  String get settingsEyeCareSubtitle =>
      'Blendet alle 20 Minuten eine dunkle Maske ein';

  @override
  String get settingsRotateVideos => 'Videos nach ihrem Format drehen';

  @override
  String get settingsRotateVideosOnHint =>
      'Ein Querformat-Video dreht den Bildschirm quer, während es fullscreen läuft';

  @override
  String get settingsRotateVideosOffHint =>
      'Videos laufen in der Richtung, in der das Gerät gehalten wird';

  @override
  String get postInfoShown => 'Infos auf Kacheln';

  @override
  String get postInfoHidden => 'nur Bilder';

  @override
  String get settingsDownloadLocation => 'Download-Ordner';

  @override
  String get settingsTranslation => 'Übersetzung (Beta)';

  @override
  String get translationEnabled => 'Beiträge und Kommentare übersetzen';

  @override
  String get translationDisclaimer =>
      'Übersetzungen sind maschinell erstellt und können ungenau oder holprig sein. Sie ersetzen nicht den Originaltext.';

  @override
  String get translationEnabledHint =>
      'Beschreibung und Kommentare in der App-Sprache anzeigen';

  @override
  String get settingsTranslationService => 'Engine';

  @override
  String get translationServiceGoogle => 'Eingebaute Engine';

  @override
  String get translationServiceCustom => 'Eigene Engine (OpenAI-kompatibel)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (kostenlos)';

  @override
  String get translationContactEmail => 'Kontakt-E-Mail (optional)';

  @override
  String get translationMymemoryQuotaHint =>
      'Anonyme Nutzung ist auf 5.000 Zeichen pro Tag begrenzt; eine E-Mail hebt sie auf 50.000';

  @override
  String get translationServiceGlm => 'GLM (kostenlos)';

  @override
  String get translationTranslatePost => 'Diesen Beitrag übersetzen';

  @override
  String get translationShowOriginal => 'Original anzeigen';

  @override
  String get translationEndpoint => 'Endpunkt';

  @override
  String get translationModel => 'Modell';

  @override
  String get translationApiKey => 'API-Schlüssel';

  @override
  String get translationCategoryDescription => 'Beschreibungen';

  @override
  String get translationCategoryComment => 'Kommentare';

  @override
  String get translationCategoryLabel => 'Tag-Bezeichnungen';

  @override
  String get translationGlmKeyHint =>
      'Ein kostenloser Zhipu-Kontoschlüssel — unter open.bigmodel.cn registrieren';

  @override
  String get menuSeeAll => 'Alle ansehen';

  @override
  String get translationApiKeyOptional => 'API-Schlüssel (optional)';

  @override
  String get translationRegion => 'Region';

  @override
  String get translationFailed => 'Übersetzung fehlgeschlagen';

  @override
  String get translationImportTitle => 'Tag-Beschreibungen importieren';

  @override
  String get translationImportDescription =>
      'Wähle eine JSON-Datei mit Tag-Namen und Beschreibungen.';

  @override
  String get translationImportButton => 'Importieren';

  @override
  String get translationImportEmpty =>
      'Die Datei enthielt keine lesbaren Beschreibungen.';

  @override
  String get translationImportTooLarge =>
      'Die Datei ist zu groß zum Importieren';

  @override
  String translationImportDone(int count) {
    return '$count Beschreibungen importiert.';
  }

  @override
  String get settingsCacheSize => 'Cache-Größe';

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
      'Standard: 256 MiB auf Smartphones und Tablets sowie 1 GiB auf Desktop-Geräten. Unten lässt sich der Wert manuell anpassen; ein kleineres Limit gibt überschüssige Einträge sofort frei.';

  @override
  String get settingsClearCache => 'Cache leeren';

  @override
  String get clearCacheBody =>
      'Alle zwischengespeicherten Bilder und Dateien werden gelöscht und beim Surfen erneut heruntergeladen.';

  @override
  String cacheCleared(String size) {
    return '$size freigegeben';
  }

  @override
  String get settingsUpvoteFavorites => 'Favoriten bewerten';

  @override
  String get upvoteFavoritesOn => 'positiv bewerten und favorisieren';

  @override
  String get upvoteFavoritesOff => 'nur favorisieren';

  @override
  String get settingsVideoVolume => 'Video-Lautstärke';

  @override
  String get videoMuted => 'stumm';

  @override
  String get videoWithSound => 'mit Ton';

  @override
  String get videoSilent => 'kein Ton';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds Sekunden';
  }

  @override
  String get videoResSource => 'Original';

  @override
  String get videoResNote =>
      'Videos sind nicht immer in Standardgrößen verfügbar; die Größe, die der Auswahl am nächsten kommt, wird verwendet.';

  @override
  String get qualityLow => 'Niedrig';

  @override
  String get qualityMedium => 'Mittel';

  @override
  String get qualityHigh => 'Hoch';

  @override
  String get settingsAutoLoadVideos => 'Benachbarte Videos vorladen';

  @override
  String get autoLoadVideosOn =>
      'die Videos neben dem geöffneten werden vorzeitig geladen';

  @override
  String get autoLoadVideosOff => 'Videos laden erst beim Öffnen';

  @override
  String get autoLoadVideosDialogTitle => 'Benachbarte Videos vorladen?';

  @override
  String get autoLoadVideosDialogBody =>
      'Beim Öffnen eines Videos werden auch die benachbarten vollständig geladen. Das kann bei getakteten Verbindungen viel Datenverbrauch bedeuten.';

  @override
  String get videoQuality => 'Videoqualität';

  @override
  String get videoSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get videoPlayback => 'Wiedergabegeschwindigkeit und Qualität';

  @override
  String get settingsSecureDisplay => 'Displayschutz';

  @override
  String get secureDisplayOn => 'Bildschirm geschützt';

  @override
  String get secureDisplayOff => 'Bildschirm sichtbar';

  @override
  String get settingsIncognitoKeyboard => 'Inkognito-Tastatur';

  @override
  String get enabled => 'aktiviert';

  @override
  String get disabled => 'deaktiviert';

  @override
  String get settingsPinLock => 'PIN-Sperre';

  @override
  String get pinEnabled => 'PIN aktiv';

  @override
  String get pinDisabled => 'PIN inaktiv';

  @override
  String get settingsBiometricLock => 'Biometrische Sperre';

  @override
  String get biometricsEnabled => 'Biometrie aktiv';

  @override
  String get biometricsDisabled => 'Biometrie inaktiv';

  @override
  String get biometricsUnavailable => 'keine Biometrie-Hardware gefunden';

  @override
  String get biometricsNotEnrolled =>
      'Fingerprintsensor gefunden, aber noch keine Fingerabdrücke hinterlegt';

  @override
  String get biometricsRequiresPin =>
      'lege zuerst eine PIN fest: die biometrische Sperre greift darauf zurück, wenn der Sensor versagt';

  @override
  String get settingsUpdaterBeta => 'Neueste Updates';

  @override
  String get updaterBetaOn => 'Stabile und Vorabversionen';

  @override
  String get updaterBetaOff => 'Nur stabile Versionen';

  @override
  String get settingsDeveloperMode => 'Entwicklermodus';

  @override
  String get devOptionsShown => 'Optionen sichtbar';

  @override
  String get devOptionsHidden => 'Optionen verborgen';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler protokolliert',
      one: '1 Fehler protokolliert',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'Datenbank';

  @override
  String get databaseExporting => 'Datenbank wird exportiert…';

  @override
  String get databaseExported => 'Datenbank exportiert';

  @override
  String get databaseExportFailed => 'Export fehlgeschlagen';

  @override
  String get databaseExport => 'Exportieren';

  @override
  String get databaseImporting => 'Datenbank wird importiert…';

  @override
  String databaseInvalidFile(String error) {
    return 'Ungültige Datenbankdatei: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get databaseImportTooLarge =>
      'Diese Datei ist zu groß zum Importieren.';

  @override
  String get databaseImportTitle => 'Datenbank importieren';

  @override
  String get databaseRestartTitle => 'Neustart erforderlich';

  @override
  String get databaseRestartBody =>
      'Die App muss neu gestartet werden, um die Änderungen zu übernehmen.';

  @override
  String get databaseImport => 'Importieren';

  @override
  String get lockEnterPin => 'PIN eingeben';

  @override
  String get lockEnterNewPin => 'Neue PIN eingeben';

  @override
  String get lockConfirmNewPin => 'Neue PIN bestätigen';

  @override
  String get lockFailedAuth => 'Authentifizierung fehlgeschlagen';

  @override
  String get lockPleaseAuth => 'Bitte authentifizieren';

  @override
  String get lockRetry => 'Erneut versuchen';

  @override
  String get lockBiometricReason => 'Zum Entsperren authentifizieren.';

  @override
  String get lockBiometricFailure =>
      'Kritischer Fehler der biometrischen Authentifizierung';

  @override
  String get lockWrongPin => 'Falsche PIN';

  @override
  String get lockPinMismatch => 'PINs stimmen nicht überein';

  @override
  String lockPinCooldown(int seconds) {
    return 'Zu viele Versuche, bitte in $seconds s erneut versuchen';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get updaterFetching => 'Suche nach Updates…';

  @override
  String get updaterCheckFailed => 'Update-Prüfung fehlgeschlagen';

  @override
  String get updaterNewest => 'Du hast die neueste Version';

  @override
  String updaterNewer(String version) {
    return 'Eine neue Version ist verfügbar: $version';
  }

  @override
  String get updaterNewerHeader => 'Eine neue Version ist verfügbar: ';

  @override
  String get updaterInstallAction => 'Installieren';

  @override
  String get updaterInstallRetry => 'Installation wiederholen';

  @override
  String get updaterDownloadDone => 'Download geprüft. Jetzt installieren?';

  @override
  String get updaterDownloading => 'Die neue Version wird geladen…';

  @override
  String get updaterDownloadTitle => 'Update wird geladen';

  @override
  String get aboutExperimentalPlatform => 'Experimentelle Plattform';

  @override
  String get aboutExperimentalBody =>
      'Diese Plattform wird nicht unterstützt. Fehler und fehlende Funktionen sind möglich.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Problem melden';

  @override
  String get aboutUpstream => 'Upstream';

  @override
  String get aboutUpstreamBody => 'Dies ist ein Fork von clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Forum';

  @override
  String aboutForumTopic(num id) {
    return 'e621-Thema #$id';
  }

  @override
  String get aboutWebsite => 'Webseite';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'E-Mail';

  @override
  String get aboutPlaystore => 'Play Store';

  @override
  String get aboutDonors => 'Unterstützer';

  @override
  String get aboutDonorsThanks =>
      'Danke an alle, die die Entwicklung möglich machen!';

  @override
  String get aboutDonorsFailed => 'Unterstützer konnten nicht geladen werden';

  @override
  String get aboutDonorsNotListed => 'Nicht auf der Liste? Melde dich!';

  @override
  String get developerUnlocked => 'Du bist jetzt ein Entwickler!';

  @override
  String get databaseErrorLoading => 'Fehler beim Laden der Datenbank';

  @override
  String get databaseUnknownSize => 'Unbekannt';

  @override
  String get databaseExportTitle => 'Datenbank exportieren';

  @override
  String get databaseExportSubtitle => 'Ein Backup der Datenbank speichern';

  @override
  String get databaseImportSubtitle =>
      'Ersetzt die aktuelle Datenbank durch den Import';

  @override
  String get databaseImportWarning =>
      'Die aktuelle Datenbank wird ersetzt.\nAlle Daten gehen verloren und können nicht wiederhergestellt werden!';

  @override
  String get databaseImportNewerFile =>
      'Diese Datei wurde mit einer neueren Version der App erstellt und kann nicht importiert werden.';

  @override
  String get databaseImportSanitized =>
      'Aus Sicherheitsgründen wurden gespeicherte Zugangsdaten aus der importierten Datei entfernt.';

  @override
  String get databaseImportKeepLoginsTitle =>
      'Gespeicherte Logins wiederherstellen?';

  @override
  String get databaseImportKeepLoginsBody =>
      'Diese Datei wurde mit ihrem Passwort entsperrt und kann daher die gespeicherten Logins des exportierenden Kontos enthalten. Auf diesem Gerät wiederherstellen? Ohne sie bleiben alle Konten der Datei abgemeldet.';

  @override
  String get databaseImportLoginsRestored =>
      'Die gespeicherten Logins aus der verschlüsselten Datei wurden wiederhergestellt.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Warnung: Die importierte Datei enthält Konten anderer Seiten: $hosts';
  }

  @override
  String get databaseImportCancelled => 'Import abgebrochen';

  @override
  String get postsTitle => 'Beiträge';

  @override
  String favoritesOf(String user) {
    return 'Favoriten von $user';
  }

  @override
  String get favoritesUnavailable =>
      'Favoriten sind nur mit Anmeldung verfügbar';

  @override
  String get favoriteOrder => 'Favoriten-Sortierung';

  @override
  String get orderAdded => 'nach Hinzufügung';

  @override
  String get orderId => 'nach ID';

  @override
  String get menuShare => 'Teilen';

  @override
  String get menuDownload => 'Herunterladen';

  @override
  String get menuBrowse => 'Im Browser öffnen';

  @override
  String get menuEdit => 'Bearbeiten';

  @override
  String get menuComment => 'Kommentieren';

  @override
  String get menuReport => 'Melden';

  @override
  String get menuFlag => 'Markieren';

  @override
  String get actionOpen => 'Öffnen';

  @override
  String get actionFollow => 'Folgen';

  @override
  String get actionUnfollow => 'Entfolgen';

  @override
  String get actionMute => 'Stummschalten';

  @override
  String get actionNotify => 'Benachrichtigen';

  @override
  String get actionBookmark => 'Zu Lesezeichen';

  @override
  String get actionUnbookmark => 'Aus Lesezeichen';

  @override
  String get actionBlock => 'Blockieren';

  @override
  String get actionUnblock => 'Entblocken';

  @override
  String get actionRemove => 'Entfernen';

  @override
  String get actionAdd => 'Hinzufügen';

  @override
  String get actionSubtract => 'Ausschließen';

  @override
  String get upvoted => 'du hast diesen Beitrag hochgewählt';

  @override
  String get favorited => 'du hast diesen Beitrag favorisiert';

  @override
  String get tileFollowedArtist => 'Verfolgter Künstler';

  @override
  String selectionPost(num id) {
    return 'Beitrag #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'Keine Beiträge';

  @override
  String get failedToLoadPosts => 'Beiträge konnten nicht geladen werden';

  @override
  String get offlineBanner =>
      'Keine Verbindung. Zwischengespeicherte Daten werden angezeigt.';

  @override
  String get offlineNoData => 'Offline';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return 'Seite $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'Das Seitenlimit des Servers ist erreicht. Passe die Suche an.';

  @override
  String get postListJumpToPage => 'Zu Seite springen';

  @override
  String get postListJumpPageLabel => 'Seitennummer';

  @override
  String postListJumpPageRange(Object max) {
    return 'Seitennummer zwischen 1 und $max eingeben';
  }

  @override
  String get loginRequiredVote => 'Du musst angemeldet sein, um zu bewerten!';

  @override
  String get loginRequiredFavorite =>
      'Du musst angemeldet sein, um zu favorisieren!';

  @override
  String get loginRequiredEdit =>
      'Zum Bearbeiten von Beiträgen musst du angemeldet sein!';

  @override
  String get loginRequiredComment =>
      'Zum Kommentieren musst du angemeldet sein!';

  @override
  String get loginRequiredReport =>
      'Zum Melden von Beiträgen musst du angemeldet sein!';

  @override
  String get loginRequiredFlag =>
      'Zum Markieren von Beiträgen musst du angemeldet sein!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge blockiert',
      one: '1 Beitrag blockiert',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed =>
      'Blacklist konnte nicht aktualisiert werden!';

  @override
  String get blacklistAddTag => 'Tag hinzufügen';

  @override
  String get blacklistEditTag => 'Tag bearbeiten';

  @override
  String get denylistEntryDeleted => 'Blacklist-Eintrag gelöscht';

  @override
  String get denylistPresetAi => 'KI-Inhalte blockieren';

  @override
  String get denylistPresetAiAdded => 'KI-generierte Inhalte blockiert';

  @override
  String get denylistPresetAiExisting =>
      'Die Blacklist deckt KI-Inhalte bereits ab';

  @override
  String get blacklistEmpty => 'Deine Blacklist ist leer';

  @override
  String get blacklistFilterHint => 'Blacklist filtern';

  @override
  String get blacklistNoMatch => 'Keine Einträge entsprechen dem Filter';

  @override
  String get menuDelete => 'Löschen';

  @override
  String get filterScore => 'Bewertung';

  @override
  String get filterFavoriteCount => 'Favoritenanzahl';

  @override
  String get filterSortBy => 'Sortierung';

  @override
  String get filterNew => 'Neu';

  @override
  String get filterRank => 'Rang';

  @override
  String get filterRandom => 'Zufällig';

  @override
  String get filterDefault => 'Standard';

  @override
  String get filterRating => 'Einstufung';

  @override
  String get filterSafe => 'Sicher';

  @override
  String get filterQuestionable => 'Fragwürdig';

  @override
  String get filterExplicit => 'Explizit';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterPool => 'Pool';

  @override
  String get filterHasPool => 'Hat Pool';

  @override
  String get filterChild => 'Untergeordnet';

  @override
  String get filterIsChildPost => 'Untergeordneter Beitrag';

  @override
  String get filterParent => 'Übergeordnet';

  @override
  String get filterIsParentPost => 'Übergeordneter Beitrag';

  @override
  String get filterUploadDate => 'Upload-Datum';

  @override
  String get filterLastDay => 'Letzter Tag';

  @override
  String get filterLastWeek => 'Letzte Woche';

  @override
  String get filterLastMonth => 'Letzter Monat';

  @override
  String get filterLastYear => 'Letztes Jahr';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterActive => 'Aktiv';

  @override
  String get filterPending => 'Ausstehend';

  @override
  String get filterDeleted => 'Gelöscht';

  @override
  String get filterFlagged => 'Markiert';

  @override
  String get filterAny => 'Beliebig';

  @override
  String get filterFileType => 'Dateityp';

  @override
  String get filterUploader => 'Uploader';

  @override
  String get filterWidth => 'Breite';

  @override
  String get filterHeight => 'Höhe';

  @override
  String get filterTagCount => 'Tag-Anzahl';

  @override
  String get filterTrue => 'Ja';

  @override
  String get filterFalse => 'Nein';

  @override
  String get filterImages => 'Bilder';

  @override
  String get filterVideos => 'Videos';

  @override
  String get filterTitleContains => 'Titel enthält';

  @override
  String get filterCategory => 'Kategorie';

  @override
  String get filterGeneral => 'Allgemein';

  @override
  String get filterSiteBugReports => 'Seiten-Bugberichte und Funktionswünsche';

  @override
  String get filterTagWikiProjects => 'Tag-/Wiki-Projekte und Fragen';

  @override
  String get filterTagAliasSuggestions => 'Tag-Alias- und Beziehungsvorschläge';

  @override
  String get filterArtTalk => 'Kunst-Diskussionen';

  @override
  String get filterOffTopic => 'Off-Topic';

  @override
  String get filterE621Tools => 'e621-Werkzeuge und Apps';

  @override
  String get filterNewestFirst => 'Neueste zuerst';

  @override
  String get filterOldestFirst => 'Älteste zuerst';

  @override
  String get filterSticky => 'Angepinnt';

  @override
  String get filterIsSticky => 'ist angepinnt';

  @override
  String get filterLocked => 'Gesperrt';

  @override
  String get filterIsLocked => 'ist gesperrt';

  @override
  String get filterDescription => 'Beschreibung';

  @override
  String get filterCreator => 'Ersteller';

  @override
  String get filterIsActive => 'ist aktiv';

  @override
  String get filterSeries => 'Serie';

  @override
  String get filterCollection => 'Sammlung';

  @override
  String get filterName => 'Name';

  @override
  String get filterCreated => 'Erstellt';

  @override
  String get filterUpdated => 'Aktualisiert';

  @override
  String get filterPostCount => 'Beitragsanzahl';

  @override
  String postUpdateFailed(num id) {
    return 'Beitrag #$id konnte nicht aktualisiert werden';
  }

  @override
  String postUpdated(num id) {
    return 'Beitrag #$id aktualisiert';
  }

  @override
  String get failedToLoadPost => 'Beitrag konnte nicht geladen werden';

  @override
  String get postNotFound => 'Beitrag nicht gefunden';

  @override
  String get commentsTitle => 'Kommentare';

  @override
  String commentsOfPost(num postId) {
    return 'Kommentare zu Beitrag #$postId';
  }

  @override
  String get commentOrder => 'Kommentar-Sortierung';

  @override
  String get noComments => 'Keine Kommentare';

  @override
  String get failedToLoadComments => 'Kommentare konnten nicht geladen werden';

  @override
  String commentTitle(num id) {
    return 'Kommentar #$id';
  }

  @override
  String get failedToLoadComment => 'Kommentar konnte nicht geladen werden';

  @override
  String get commentNotFound => 'Kommentar nicht gefunden';

  @override
  String commentEditorTitle(num postId) {
    return 'Kommentar zu Beitrag #$postId';
  }

  @override
  String get commentSendFailed => 'Kommentar konnte nicht gesendet werden!';

  @override
  String get commentSent => 'Kommentar gesendet!';

  @override
  String get commentHidden => 'Dieser Kommentar ist verborgen';

  @override
  String commentUpvoteFailed(num id) {
    return 'Kommentar #$id konnte nicht positiv bewertet werden';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'Kommentar #$id konnte nicht negativ bewertet werden';
  }

  @override
  String get commentLoginRequiredEdit =>
      'Zum Bearbeiten von Kommentaren musst du angemeldet sein!';

  @override
  String get commentLoginRequiredReply =>
      'Zum Antworten auf Kommentare musst du angemeldet sein!';

  @override
  String get commentLoginRequiredReport =>
      'Zum Melden von Kommentaren musst du angemeldet sein!';

  @override
  String commentCopiedId(num id) {
    return 'Kommentar-ID #$id kopiert';
  }

  @override
  String get warningUserWarned =>
      'Der Benutzer wurde für diese Nachricht verwarnt';

  @override
  String get warningUserRecorded =>
      'Für diese Nachricht wurde ein Vermerk beim Benutzer hinzugefügt';

  @override
  String get warningUserBanned =>
      'Der Benutzer wurde für diese Nachricht gesperrt';

  @override
  String get repliesTitle => 'Antworten';

  @override
  String get replyOrder => 'Antwort-Sortierung';

  @override
  String replyTitle(num id) {
    return 'Antwort #$id';
  }

  @override
  String get failedToLoadReply => 'Antwort konnte nicht geladen werden';

  @override
  String get replyNotFound => 'Antwort nicht gefunden';

  @override
  String replyEditorTitle(num topicId) {
    return 'Antwort in Thema #$topicId';
  }

  @override
  String get replySendFailed => 'Antwort konnte nicht gesendet werden!';

  @override
  String get replySent => 'Antwort gesendet!';

  @override
  String get replyHidden => 'Diese Antwort ist verborgen';

  @override
  String get replyLoginRequiredEdit =>
      'Zum Bearbeiten von Antworten musst du angemeldet sein!';

  @override
  String get replyLoginRequiredReply =>
      'Zum Antworten musst du angemeldet sein!';

  @override
  String get replyLoginRequiredReport =>
      'Zum Melden von Antworten musst du angemeldet sein!';

  @override
  String replyCopiedId(num id) {
    return 'Antwort-ID #$id kopiert';
  }

  @override
  String get menuReply => 'Antworten';

  @override
  String get menuCopyId => 'ID kopieren';

  @override
  String get menuRefresh => 'Aktualisieren';

  @override
  String get actionCopy => 'Kopieren';

  @override
  String get actionSave => 'Speichern';

  @override
  String get actionShow => 'Anzeigen';

  @override
  String get actionHide => 'Verbergen';

  @override
  String get actionCannotBeUndone =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get info => 'Info';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Wiki $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'Wiki konnte nicht geladen werden';

  @override
  String get wikiNotFound => 'Wiki nicht gefunden';

  @override
  String wikiCopiedId(num id) {
    return 'Wiki-ID #$id kopiert';
  }

  @override
  String get wikiInfoId => 'ID';

  @override
  String get wikiInfoAlias => 'Alias';

  @override
  String get wikiInfoCreated => 'erstellt';

  @override
  String get wikiInfoUpdated => 'aktualisiert';

  @override
  String get wikiInfoLocked => 'gesperrt';

  @override
  String get wikiInfoYes => 'ja';

  @override
  String get wikiInfoNo => 'nein';

  @override
  String get userSectionAbout => 'Über';

  @override
  String get userSectionInfo => 'Info';

  @override
  String userTitle(String idOrName) {
    return 'Benutzer $idOrName';
  }

  @override
  String get failedToLoadUser => 'Benutzer konnte nicht geladen werden';

  @override
  String get userNotFound => 'Benutzer nicht gefunden';

  @override
  String get userComission => 'Commission';

  @override
  String get userId => 'ID';

  @override
  String get userJoined => 'Beigetreten';

  @override
  String get userRank => 'Rang';

  @override
  String get userPosts => 'Beiträge';

  @override
  String get userEdits => 'Bearbeitungen';

  @override
  String get userStatus => 'Status';

  @override
  String get userPermissions => 'Berechtigungen';

  @override
  String get userFeedback => 'Feedback';

  @override
  String get userUploadSlots => 'Upload-Slots';

  @override
  String get userUploadKarma => 'Upload-Karma';

  @override
  String get userNoteEdits => 'Notiz-Bearbeitungen';

  @override
  String get userWikiEdits => 'Wiki-Bearbeitungen';

  @override
  String get userArtistEdits => 'Künstler-Bearbeitungen';

  @override
  String get userPoolEdits => 'Pool-Bearbeitungen';

  @override
  String get userFavorites => 'Favoriten';

  @override
  String get userComments => 'Kommentare';

  @override
  String get userForum => 'Forum';

  @override
  String userCopiedId(num id) {
    return 'Benutzer-ID #$id kopiert';
  }

  @override
  String get logsTitle => 'Protokolle';

  @override
  String logsTitleDate(String date) {
    return 'Protokolle – $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Protokolleinträge',
      one: '1 Protokolleintrag',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Protokolldateien',
      one: '1 Protokolldatei',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Stufen';

  @override
  String get logsRecording => 'Aufzeichnung';

  @override
  String get logsVerbose => 'Detailgrad';

  @override
  String get logsVerboseAll => 'alle Stufen aufzeichnen';

  @override
  String logsVerboseMinimum(String level) {
    return '$level und höher';
  }

  @override
  String get logFilesTitle => 'Protokolldateien';

  @override
  String get failedToLoadLogFiles =>
      'Protokolldateien konnten nicht geladen werden!';

  @override
  String get noLogFiles => 'Keine Protokolldateien verfügbar!';

  @override
  String get logsLive => 'Live';

  @override
  String get noLogs => 'Keine Protokolle';

  @override
  String get failedToReadLog => 'Protokoll konnte nicht gelesen werden';

  @override
  String get noErrorsLogged => 'Keine Fehler protokolliert';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'Alle Protokolle';

  @override
  String get logsDismissAll => 'Alle verbergen';

  @override
  String logsDeleteTitle(num count) {
    return '$count Protokolldateien löschen?';
  }

  @override
  String get identityAccounts => 'Konten';

  @override
  String get identityAdd => 'Konto hinzufügen';

  @override
  String get identityEdit => 'Konto bearbeiten';

  @override
  String get identityRemoveTitle => 'Konto entfernen?';

  @override
  String get identityRemoveBody =>
      'Alle Daten dieses Kontos werden dauerhaft gelöscht, einschließlich Verlauf und Abos.';

  @override
  String get identityAnonymous => 'Anonym';

  @override
  String get identityCredentialsRejected =>
      'Die Seite hat diese Zugangsdaten abgelehnt. Prüfe Benutzernamen und API-Schlüssel.';

  @override
  String get identityVerifyUnreachable =>
      'Die Seite konnte nicht erreicht werden, um die Zugangsdaten zu prüfen.';

  @override
  String get identityDuplicate =>
      'Du hast bereits ein Konto mit dieser Seite und diesem Benutzernamen.';

  @override
  String identityLoginFailed(String reason) {
    return 'Anmeldung fehlgeschlagen.\n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Prüfe deine Netzwerkverbindung und Zugangsdaten';

  @override
  String get identitySite => 'Seite';

  @override
  String get identityHostRequired => 'Gib die URL der Seite ein.';

  @override
  String get identityHostInvalid => 'Ungültige Seiten-URL';

  @override
  String get identityHostReadOnly =>
      'Die Seite kann nicht geändert werden. Füge für eine andere Seite ein neues Konto hinzu.';

  @override
  String get identityUsernameLabel => 'Benutzername';

  @override
  String get identityUsernameRequired => 'Gib einen Benutzernamen ein.';

  @override
  String get identityApikeyLabel => 'API-Schlüssel';

  @override
  String get identityApikeyHelp => 'Wo finde ich meinen API-Schlüssel?';

  @override
  String get identityApikeyRequired =>
      'Gib den API-Schlüssel ein.\nz. B. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'Ein API-Schlüssel ist eine Folge aus 24 oder 32 Zeichen aus lateinischen Buchstaben und Ziffern\nz. B. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => 'Noch kein Konto? Hier registrieren';

  @override
  String get identityHostHint =>
      'Die Seite, auf der sich dein Konto und deine Beiträge befinden.';

  @override
  String get identityInsecureHostBody =>
      'Diese Adresse verwendet http://, sodass Benutzername und API-Schlüssel unverschlüsselt über das Netzwerk gehen. Jeder im selben Netzwerk könnte sie lesen. Fahre nur in vertrauenswürdigen Netzwerken fort.';

  @override
  String get identityInsecureHostTitle => 'Mit unsicherer Seite fortfahren?';

  @override
  String get identitySignIn => 'Anmelden';

  @override
  String get identityGuest => 'Gast';

  @override
  String get identityLogin => 'Anmelden';

  @override
  String get identityBrowseAnonymously => 'Anonym browsen';

  @override
  String identityConnecting(String host, String username) {
    return 'Verbinde mit $host als $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'Konto konnte nicht aktiviert werden: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'Einstellungen konnten nicht aktiviert werden: $error';
  }

  @override
  String get failedToLoadIdentities => 'Konten konnten nicht geladen werden';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Willkommen bei $app';
  }

  @override
  String get onboardingWelcomeBody => 'Ein ausgereifter Booru-Browser.';

  @override
  String get onboardingThemeTitle => 'Wähle dein Design';

  @override
  String get onboardingThemeBody =>
      'Probiere es einfach aus. Du kannst es später jederzeit ändern.';

  @override
  String get onboardingQualityTitle => 'Medien anpassen';

  @override
  String get onboardingQualityBody =>
      'Wähle, wie groß Videos und Vorschaubilder geladen werden. Später in den Einstellungen änderbar.';

  @override
  String get onboardingLoginTitle => 'Konto verbinden';

  @override
  String get onboardingLanguageTitle => 'Sprache wählen';

  @override
  String get followAddToSubscriptions => 'Zu Abos hinzufügen';

  @override
  String get followNoSubscriptions => 'Keine Abos';

  @override
  String get followFailedToLoadSubscriptions =>
      'Abos konnten nicht geladen werden';

  @override
  String get followAddToBookmarks => 'Zu Lesezeichen hinzufügen';

  @override
  String get followNoBookmarks => 'Keine Lesezeichen';

  @override
  String get followFailedToLoadBookmarks =>
      'Lesezeichen konnten nicht geladen werden';

  @override
  String get followUnseenPosts => 'ungelesene Beiträge';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge als gelesen markieren',
      one: '1 Beitrag als gelesen markieren',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'keine ungelesenen Beiträge';

  @override
  String get followShowUnseenFirst => 'ungelesene zuerst';

  @override
  String get followFilteringUnseen => 'zeige nur ungelesene';

  @override
  String get followAllPostsShown => 'alle Beiträge werden angezeigt';

  @override
  String get followForceSync => 'Synchronisierung erzwingen';

  @override
  String get followSyncAllFollows => 'alle Abos synchronisieren';

  @override
  String followSyncingFollows(String progress) {
    return 'Abos werden synchronisiert… $progress';
  }

  @override
  String get followEditorTitle => 'Abo bearbeiten';

  @override
  String get followSubscribe => 'Abonnieren';

  @override
  String get followEditPrompt => 'Abo bearbeiten';

  @override
  String get followTitlePrompt => 'Abo-Name';

  @override
  String get followMarkAsRead => 'Als gelesen markieren';

  @override
  String get followDisableNotifications => 'Benachrichtigungen deaktivieren';

  @override
  String get followEnableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get followRename => 'Umbenennen';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label: $count neue Beiträge',
      one: '1 neuer Beitrag',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abos',
      one: '1 Abo',
    );
    return '$_temp0';
  }

  @override
  String followAlias(String? alias) {
    return 'Alias $alias';
  }

  @override
  String historySelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Verlaufseinträge gelöscht',
      one: 'Verlaufseintrag gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Verlauf löschen';

  @override
  String get historyClearSubtitle => 'Alle Einträge entfernen';

  @override
  String get historyClearConfirm => 'Verlauf löschen?';

  @override
  String get historyClearConfirmBody =>
      'Alle Verlaufseinträge werden dauerhaft gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get historyClearAction => 'Löschen';

  @override
  String get historyLimit => 'Verlaufsbegrenzung';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'Bei aktivierter Begrenzung werden automatisch Einträge über $amount und älter als $months Monate gelöscht.';
  }

  @override
  String get historyLimitTitle => 'Verlauf begrenzen';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Es werden Einträge der letzten $months Monate und maximal $amount Einträge gespeichert.';
  }

  @override
  String get historyLimitOff => 'Verlauf unbegrenzt';

  @override
  String get historyEntries => 'Einträge';

  @override
  String get historyType => 'Typ';

  @override
  String get historyItems => 'Objekte';

  @override
  String get historySearches => 'Suchen';

  @override
  String get historyWikis => 'Wikis';

  @override
  String get historyUsers => 'Benutzer';

  @override
  String get historyEmpty => 'Verlauf ist leer';

  @override
  String get historyFailedToLoad => 'Verlauf konnte nicht geladen werden';

  @override
  String get historyNoDescription => 'keine Beschreibung';

  @override
  String get historyHotPosts => 'Beliebte Beiträge';

  @override
  String historyLinkPost(num id) {
    return 'Beitrag #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'Benutzer #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Wiki #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return 'Benutzer $id';
  }

  @override
  String historyLinkWikiByName(String id) {
    return 'Wiki $id';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type – $query';
  }

  @override
  String get historyWiki => 'Wiki';

  @override
  String get poolEmpty => 'Keine Pools';

  @override
  String get poolFailedToLoadPools => 'Pools konnten nicht geladen werden';

  @override
  String get poolTitle => 'Pool-Name';

  @override
  String get poolInfoPosts => 'Beiträge';

  @override
  String get poolInfoId => 'ID';

  @override
  String get poolInfoActivity => 'Aktivität';

  @override
  String get poolInfoActive => 'aktiv';

  @override
  String get poolInfoInactive => 'inaktiv';

  @override
  String get poolInfoCreated => 'erstellt';

  @override
  String get poolInfoUpdated => 'aktualisiert';

  @override
  String poolCopiedId(num id) {
    return 'Pool-ID #$id kopiert';
  }

  @override
  String poolLink(num id) {
    return 'Pool #$id';
  }

  @override
  String get poolFailedToLoadPool => 'Pool konnte nicht geladen werden';

  @override
  String get poolNotFound => 'Pool nicht gefunden';

  @override
  String get poolOrder => 'Pool-Sortierung';

  @override
  String get poolOldestFirst => 'Älteste zuerst';

  @override
  String get poolNewestFirst => 'Neueste zuerst';

  @override
  String get poolReaderMode => 'Pool-Lesemodus';

  @override
  String get poolReaderLargeImages => 'große Bilder';

  @override
  String get poolReaderNormalGrid => 'normales Raster';

  @override
  String get topicsTitle => 'Themen';

  @override
  String get topicHideTagEdits => 'Tag-Bearbeitungen verbergen';

  @override
  String get topicTagEditsHidden => 'verborgen';

  @override
  String get topicTagEditsVisible => 'sichtbar';

  @override
  String topicLink(num id) {
    return 'Thema #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'Thema konnte nicht geladen werden';

  @override
  String get topicNotFound => 'Thema nicht gefunden';

  @override
  String get topicEmpty => 'Keine Themen';

  @override
  String get topicFailedToLoadTopics => 'Themen konnten nicht geladen werden';

  @override
  String get topicInfoReplies => 'Antworten';

  @override
  String get topicInfoId => 'ID';

  @override
  String topicCopiedId(num id) {
    return 'Thema-ID #$id kopiert';
  }

  @override
  String get topicInfoLocked => 'gesperrt';

  @override
  String get topicInfoYes => 'ja';

  @override
  String get topicInfoNo => 'nein';

  @override
  String get topicInfoCreated => 'erstellt';

  @override
  String get topicInfoUpdated => 'aktualisiert';

  @override
  String get filterTags => 'Tags';

  @override
  String get loginRequired => 'Für diese Aktion musst du angemeldet sein.';

  @override
  String get actionChooseIdentity => 'Konto wählen';

  @override
  String get dateToday => 'Heute';

  @override
  String get dateYesterday => 'Gestern';

  @override
  String detailCommentsButton(num count) {
    return 'Kommentare ($count)';
  }

  @override
  String get detailFile => 'Datei';

  @override
  String get detailSources => 'Quellen';

  @override
  String get detailNoSources => 'keine Quellen';

  @override
  String get detailChildren => 'Untergeordnete';

  @override
  String get detailDeletion => 'Löschgrund';

  @override
  String get detailBlacklisted => 'Auf der Blacklist';

  @override
  String get detailNoArtist => 'ohne Künstler';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beiträge',
      one: '1 Beitrag',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return 'Beitrags-ID #$id kopiert';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'Beitrag #$id konnte nicht positiv bewertet werden';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'Beitrag #$id konnte nicht negativ bewertet werden';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'Beitrag #$id konnte nicht zu Favoriten hinzugefügt werden';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'Beitrag #$id konnte nicht aus Favoriten entfernt werden';
  }

  @override
  String get editorSection => 'Abschnitt';

  @override
  String get editorQuote => 'Zitat';

  @override
  String get editorCode => 'Code';

  @override
  String get editorSpoiler => 'Spoiler';

  @override
  String get editorBold => 'Fett';

  @override
  String get editorItalic => 'Kursiv';

  @override
  String get editorUnderlined => 'Unterstrichen';

  @override
  String get editorStrikethrough => 'Durchgestrichen';

  @override
  String get editorPreviewPlaceholder => 'Hier erscheint dein Text';

  @override
  String get editorWrite => 'Schreiben';

  @override
  String get editorPreview => 'Vorschau';

  @override
  String get editorTypeHere => 'Hier tippen…';

  @override
  String get tagNoTags => 'keine Tags';

  @override
  String get tagFailedToLoadTags => 'Tags konnten nicht geladen werden';

  @override
  String get tagUnableToRetrieveWiki => 'Wiki konnte nicht abgerufen werden';

  @override
  String get tagNoWikiEntry => 'kein Wiki-Eintrag';

  @override
  String get tagCategoryGeneral => 'Allgemein';

  @override
  String get tagCategorySpecies => 'Spezies';

  @override
  String get tagCategoryCharacter => 'Charakter';

  @override
  String get tagCategoryCopyright => 'Copyright';

  @override
  String get tagCategoryMeta => 'Meta';

  @override
  String get tagCategoryLore => 'Lore';

  @override
  String get tagCategoryArtist => 'Künstler';

  @override
  String get tagCategoryContributor => 'Beitragende';

  @override
  String get tagCategoryInvalid => 'Ungültig';

  @override
  String editDescriptionTitle(num postId) {
    return 'Beschreibung zu Beitrag #$postId';
  }

  @override
  String get editDescriptionHint => 'Beschreibung des Beitrags eingeben…';

  @override
  String get editInvalidNumber => 'Ungültiges Zahlenformat';

  @override
  String get editInvalidParent => 'Ungültiger übergeordneter Beitrag';

  @override
  String get editParentIdLabel => 'ID des übergeordneten Beitrags (optional)';

  @override
  String get editParentIdHint => 'ID des übergeordneten Beitrags';

  @override
  String get editReasonLabel => 'Grund der Bearbeitung (optional)';

  @override
  String get editReasonHint => 'Warum bearbeitest du diesen Beitrag?';

  @override
  String editSourcesTitle(num postId) {
    return 'Quellen zu Beitrag #$postId';
  }

  @override
  String get editTagsHint => 'Tags durch Leerzeichen getrennt';

  @override
  String editTagPreviewFailed(String error) {
    return 'Fehler beim Laden der Tag-Vorschau: $error';
  }

  @override
  String get editTagStatusNew => 'neu';

  @override
  String get editTagStatusInvalid => 'ungültig';

  @override
  String get editTagStatusEmpty => 'leer';

  @override
  String get editTagStatusUnderused => 'selten verwendet';

  @override
  String reportCommentSuccess(num id) {
    return 'Kommentar #$id gemeldet';
  }

  @override
  String reportCommentFailed(num id) {
    return 'Kommentar #$id konnte nicht gemeldet werden';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Antwort #$id gemeldet';
  }

  @override
  String reportReplyFailed(num id) {
    return 'Antwort #$id konnte nicht gemeldet werden';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Benutzer #$id gemeldet';
  }

  @override
  String reportUserFailed(num id) {
    return 'Benutzer #$id konnte nicht gemeldet werden';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Beitrag #$id gemeldet';
  }

  @override
  String reportPostFailed(num id) {
    return 'Beitrag #$id konnte nicht gemeldet werden';
  }

  @override
  String get reportTypeRequired => 'Typ ist erforderlich';

  @override
  String get reportReason => 'Grund';

  @override
  String get reportReasonRequired => 'Grund ist erforderlich';

  @override
  String get reportSubmitted => 'Meldung gesendet';

  @override
  String get reportSubmitFailed => 'Meldung konnte nicht gesendet werden';

  @override
  String get reportTypeRating => 'Bewertungsmissbrauch';

  @override
  String get reportTypeFile => 'Bösartige Datei';

  @override
  String get reportTypeSource => 'Bösartige Quelle';

  @override
  String get reportTypeDescription => 'Beschreibungsmissbrauch';

  @override
  String get reportTypeNote => 'Anmerkungsmissbrauch';

  @override
  String get reportTypeTagging => 'Tag-Missbrauch';

  @override
  String get reportTypeRatingBody =>
      'Die Einstufung dieses Werks ist falsch angegeben.';

  @override
  String get reportTypeFileBody =>
      'Die Datei enthält bösartigen Code oder ein verstecktes Archiv. Es geht nicht um den Inhalt des Bildes selbst.';

  @override
  String get reportTypeSourceBody =>
      'Eine oder mehrere der angegebenen Quellen führen zu bösartigen Seiten oder kostenpflichtigen Inhalten.';

  @override
  String get reportTypeDescriptionBody =>
      'Die Beschreibung enthält bösartige Inhalte oder wurde mit beleidigenden Inhalten verändert.';

  @override
  String get reportTypeNoteBody =>
      'Die Anmerkungen zu diesem Beitrag sind falsch, beleidigend oder auf andere Weise unzulässig.';

  @override
  String get reportTypeTaggingBody =>
      'Ein oder mehrere Tags dieses Beitrags sind ungültig, oder gültige Tags wurden entfernt.';

  @override
  String flagPostSuccess(num id) {
    return 'Beitrag #$id markiert';
  }

  @override
  String flagPostFailed(num id) {
    return 'Beitrag #$id konnte nicht markiert werden';
  }

  @override
  String get flagParentId => 'ID des übergeordneten Beitrags';

  @override
  String get flagParentIdRequired =>
      'ID des übergeordneten Beitrags ist erforderlich';

  @override
  String get flagParentIdInvalid =>
      'Die ID des übergeordneten Beitrags muss eine Zahl sein';

  @override
  String get flagTypeUploadingGuidelines =>
      'Entspricht nicht den Upload-Richtlinien';

  @override
  String get flagTypeYoungHuman =>
      'Junge menschenähnliche Charaktere in expliziten Situationen';

  @override
  String get flagTypeDnpArtist =>
      'Der Künstler dieses Beitrags steht auf der Do-Not-Post-Liste';

  @override
  String get flagTypePayContent =>
      'Inhalte von Bezahlsites, kommerzielle oder Abo-Inhalte';

  @override
  String get flagTypeTrace =>
      'Nachzeichnung der Arbeit eines anderen Künstlers';

  @override
  String get flagTypePreviouslyDeleted => 'Zuvor gelöscht';

  @override
  String get flagTypeRealPorn => 'Pornografie mit echten Menschen';

  @override
  String get flagTypeCorrupt =>
      'Datei ist beschädigt, defekt oder funktioniert nicht';

  @override
  String get flagTypeInferior =>
      'Duplikat oder schlechtere Version eines anderen Beitrags';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'Dieser Beitrag erfüllt die Standards der Seite nicht, sei es künstlerischer Wert, Bildqualität, Relevanz oder anderes.\nPersönliche Vorlieben spielen hier keine Rolle. Wenn dir der Inhalt nicht gefällt, nutze die [[e621:blacklist|Blacklist]].';

  @override
  String get flagTypeYoungHumanBody =>
      'Beiträge mit menschlichen oder menschenähnlichen Charakteren in sexueller oder explizit nackter Darstellung sind auf dieser Seite nicht zulässig.';

  @override
  String get flagTypeDnpArtistBody =>
      'Manche Künstler haben untersagt, ihre Arbeiten hier zu veröffentlichen, und den Status [[avoid_posting|Do Not Post]] erhalten.\nDieser Status kann mit Bedingungen verbunden sein; mehr dazu unter [[conditional_dnp]]';

  @override
  String get flagTypePayContentBody =>
      'Wir hosten keinerlei Inhalte von Bezahlsites oder kommerzielle Inhalte. Das schließt Patreon-Leaks und Reposts von Piratenseiten ein.';

  @override
  String get flagTypeTraceBody =>
      'Nachzeichnungen der Arbeiten anderer Künstler sind hier nicht zulässig. Sich von etwas inspirieren zu lassen ist in Ordnung, das direkte Kopieren einer fremden Arbeit jedoch nicht.\nHinterlasse bitte weitere Informationen in den Kommentaren oder setze das Original als übergeordneten Beitrag, falls es auf dieser Seite existiert.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Beiträge werden normalerweise aus gutem Grund gelöscht, und das erneute Hochladen gelöschter Inhalte ist unzulässig.\nHinterlasse bitte weitere Informationen in den Kommentaren oder setze den Originalbeitrag als übergeordneten für diesen.';

  @override
  String get flagTypeRealPornBody =>
      'Beiträge mit Pornografie echter Menschen sind auf dieser Seite grundsätzlich nicht zulässig. Keine Ausnahmen.\nBeachte, dass Bilder mit nicht-erotischen echten Fotografien zulässig sind.';

  @override
  String get flagTypeCorruptBody =>
      'Mit diesem Beitrag stimmt etwas nicht. Es kann ein kaputtes Video oder ein beschädigtes Bild sein.\nBeschreibe die Situation bitte in den Kommentaren, um Verwirrung zu vermeiden.';

  @override
  String get flagTypeInferiorBody =>
      'Eine bessere Version dieses Beitrags existiert bereits auf der Seite.\nDas umfasst Bilder höherer Qualität (größer, weniger Kompression), aber auch „korrigierte“ Versionen, in denen der Künstler visuelle Fehler behoben hat.\nBeachte, dass Bearbeitungen und alternative Versionen nicht in diese Kategorie fallen.';

  @override
  String get taskCancelAll => 'Alle abbrechen';

  @override
  String get taskClearDone => 'Fertige entfernen';

  @override
  String get taskClearSelection => 'Auswahl aufheben';

  @override
  String get taskCancel => 'Abbrechen';

  @override
  String get taskDismiss => 'Ausblenden';

  @override
  String get taskNoTasks => 'Keine Aufgaben';

  @override
  String get taskFailedToLoadTasks => 'Aufgaben konnten nicht geladen werden';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Läuft';

  @override
  String get taskTabLocal => 'Lokal';

  @override
  String get taskGroupCanceled => 'Abgebrochen';

  @override
  String get taskLocalEmpty =>
      'Fertige Downloads behalten hier eine Kopie zum schnellen Teilen';

  @override
  String get taskLocalMissing =>
      'Die zwischengespeicherte Datei ist nicht mehr vorhanden';

  @override
  String get taskClearLocal => 'Lokalen Cache leeren';

  @override
  String get taskShareCache => 'Teilen';

  @override
  String get taskDeleteCache => 'Löschen';

  @override
  String get taskGroupActive => 'Aktiv';

  @override
  String get taskGroupFailed => 'Fehlgeschlagen';

  @override
  String get taskActionDownload => 'Herunterladen';

  @override
  String get taskActionFavorite => 'Favorisieren';

  @override
  String get taskActionUnfavorite => 'Entfavorisieren';

  @override
  String get taskDownloadRunning => 'wird heruntergeladen';

  @override
  String get taskFavoriteRunning => 'wird favorisiert';

  @override
  String get taskUnfavoriteRunning => 'wird aus Favoriten entfernt';

  @override
  String get taskDownloadCompleted => 'heruntergeladen';

  @override
  String get taskFavoriteCompleted => 'favorisiert';

  @override
  String get taskUnfavoriteCompleted => 'aus Favoriten entfernt';

  @override
  String taskQueuedTo(String action) {
    return 'wartet auf $action';
  }

  @override
  String taskFailedTo(String action) {
    return '$action fehlgeschlagen';
  }

  @override
  String taskCanceledAction(String action) {
    return '$action abgebrochen';
  }

  @override
  String taskTileTitle(String label, num id) {
    return 'Beitrag #$id: $label';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Beiträge!',
      one: '1 neuer Beitrag!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => 'Neue Beiträge!';

  @override
  String get followNotificationHiddenBody =>
      'Deine abonnierten Tags haben neue Beiträge.';

  @override
  String get followHideNotificationContent =>
      'Benachrichtigungsinhalt ausblenden';

  @override
  String get followHideNotificationContentHint =>
      'Titel, Vorschauen und Miniaturbilder von Benachrichtigungen werden ausgeblendet';

  @override
  String get notificationStaleIdentity =>
      'Diese Benachrichtigung gehört zu einem Konto, das auf diesem Gerät nicht mehr vorhanden ist.';

  @override
  String get followChannelName => 'Tag-Abos';

  @override
  String get followChannelDescription =>
      'Benachrichtigungen über abonnierte Tags';

  @override
  String get hostUnavailableTitle => 'Seite nicht erreichbar';

  @override
  String hostUnavailableBody(String host) {
    return '$host scheint nicht erreichbar zu sein!';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Löse das Problem im sich öffnenden Browserfenster.\n\nDas CAPTCHA-Cookie von Cloudflare wird gespeichert.';

  @override
  String get hostUnavailableResolve => 'Lösen';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nBitte warte, bis $host das Problem auf seiner Seite löst.';
  }

  @override
  String get downloadChooseFolder => 'Ordner wählen';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'Die Fotomediathek kann $format-Dateien nicht speichern; diese Datei konnte nicht gespeichert werden';
  }

  @override
  String get searchFilterTitle => 'Filter';

  @override
  String get searchFilterQueryLabel => 'Aktuelle Suche:';

  @override
  String get filterSectionSort => 'Sortierung';

  @override
  String get filterSectionContent => 'Inhalt';

  @override
  String get filterSectionTime => 'Zeit & Status';

  @override
  String get filterSectionMedia => 'Medien';

  @override
  String get filterSectionOther => 'Sonstiges';

  @override
  String get searchFilterReset => 'Filter zurücksetzen';

  @override
  String get dtextParsingFailed => 'DText konnte nicht geparst werden';

  @override
  String get filteredShow => 'Anzeigen';

  @override
  String get filteredHide => 'Ausblenden';

  @override
  String get selectOptions => 'Optionen auswählen...';

  @override
  String get databaseNotE1547 => 'Diese Datei ist keine e1547-Datenbank.';

  @override
  String get adultGateTitle => 'Kurz nachgefragt';

  @override
  String get adultGateBody =>
      'Diese App führt dich direkt zu e621 und seinem jugendfreien Spiegel e926 — einer Kunst-Community ausschließlich für Erwachsene. Bitte bestätige, dass du volljährig bist, wo du wohnst. Wir vertrauen dir — unsere Anwälte nur so halb.';

  @override
  String get adultGateConfirm => 'Aber sicher — ich bin 18 oder älter';

  @override
  String get adultGateDeny => 'Zurück, bitte';

  @override
  String get databaseExportPasswordLabel => 'Passwort (optional)';

  @override
  String get databaseExportPasswordHint =>
      'Verschlüsselt die exportierte Datei. Leer lassen für eine unverschlüsselte Datei.';

  @override
  String get databaseImportEncryptedTitle => 'Verschlüsselte Datenbank';

  @override
  String get databaseImportPasswordLabel => 'Passwort';

  @override
  String get databaseImportWrongPassword =>
      'Falsches Passwort oder beschädigte Datei.';

  @override
  String get actionUnlock => 'ENTSPERRN';

  @override
  String get editorDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get editorDiscardBody => 'Deine Änderungen wurden nicht übermittelt.';

  @override
  String get editorDiscardConfirm => 'Verwerfen';

  @override
  String get editorContinueEditing => 'Weiter bearbeiten';

  @override
  String postListGoingToPage(num page) {
    return 'Gehe zu Seite $page';
  }

  @override
  String get actionRetry => 'Wiederholen';

  @override
  String get selectionQueueDownloadsFailed =>
      'Fehler beim Einreihen der Downloads';

  @override
  String get selectionQueueFavoritesFailed =>
      'Fehler beim Einreihen der Favoriten';

  @override
  String get taskBubbleDone => 'Fertig';

  @override
  String get taskBubbleCanceled => 'Abgebrochen';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed abgeschlossen, $failed fehlgeschlagen';
  }

  @override
  String get taskBubbleSaving => 'Speichern';

  @override
  String get taskBubbleWorking => 'Wird ausgeführt';

  @override
  String taskFailureRetention(int days) {
    return 'Fehlgeschlagene Aufgaben bleiben $days Tage erhalten und werden danach entfernt.';
  }

  @override
  String get taskErrorHintDirectory =>
      'Der Speicherordner fehlt oder ist schreibgeschützt. Wähle den Download-Ordner erneut.';

  @override
  String get taskErrorHintAuth =>
      'Der Server hat dieses Konto abgelehnt. Prüfe deine Anmeldung und versuche es erneut.';

  @override
  String get taskErrorHintNetwork =>
      'Die Übertragung ist fehlgeschlagen. Versuche es erneut, sobald das Netz wieder da ist.';

  @override
  String get taskErrorHintSaving =>
      'Das Speichern in die Galerie ist fehlgeschlagen. Prüfe den freien Speicher und versuche es erneut.';

  @override
  String get taskErrorHintUnknown =>
      'Diese Aufgabe ist fehlgeschlagen. Versuche es erneut oder öffne die Details.';

  @override
  String get adultGateDeniedBody =>
      'Diese App öffnet sich nur für Erwachsene. Ohne die Bestätigung der Volljährigkeit geht es nicht weiter.';

  @override
  String get refreshCompleted => 'Abgeschlossen';

  @override
  String get refreshFailed => 'Aktualisierung fehlgeschlagen';

  @override
  String get settingsSwipeToClose => 'Wischen zum Schließen';

  @override
  String get swipeToCloseOn => 'zum Schließen nach unten ziehen';

  @override
  String get swipeToCloseOff => 'Schaltflächen und Zurück-Geste';

  @override
  String get postDeleted => 'Beitrag wurde gelöscht';

  @override
  String get postUnavailable => 'Beitrag ist nicht verfügbar';

  @override
  String postUnsupportedFiles(Object ext) {
    return '$ext-Dateien werden nicht unterstützt';
  }

  @override
  String get postUnsupportedOpen => 'Öffnen';

  @override
  String get thumbnailSize => 'Kartengröße';

  @override
  String get tileSmall => 'Klein';

  @override
  String get tileMedium => 'Mittel';

  @override
  String get tileLarge => 'Groß';

  @override
  String get settingsLayoutMirror => 'Layout spiegeln';

  @override
  String get settingsLayoutMirrorHint =>
      'Spiegelt das gesamte Layout auf die Seite deiner bevorzugten Hand. Texte lesen sich weiter in ihrer eigenen Richtung.';

  @override
  String get gridDensity => 'Rasterdichte';

  @override
  String get gridDensityAuto => 'Automatisch';

  @override
  String get gridDensityDense => 'Dicht';

  @override
  String get gridDensityLoose => 'Locker';

  @override
  String get duplicateDownloadTitle => 'Bereits heruntergeladen';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sie',
      one: 'Es',
    );
    return '$count der ausgewählten Werke wurden bereits heruntergeladen. $_temp0 erneut herunterladen?';
  }

  @override
  String get duplicateDownloadDontAsk => 'Nicht mehr fragen';

  @override
  String get databaseExportBody =>
      'Wähle aus, was das Backup enthält. Anmeldedaten werden nur in einer verschlüsselten Datei übertragen.';

  @override
  String get databaseExportKeepLogins => 'Anmeldungen und API-Schlüssel';

  @override
  String get databaseExportKeepLoginsHint =>
      'Nur in einer verschlüsselten Datei enthalten';

  @override
  String get databaseExportKeepHistory => 'Verlauf';

  @override
  String get databaseExportKeepFollows => 'Abos';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Anmeldungen benötigen ein Verschlüsselungspasswort';

  @override
  String get databaseExportPasswordTooShort =>
      'Das Passwort muss mindestens 4 Zeichen lang sein';

  @override
  String get poolsTitle => 'Pools';

  @override
  String get translationTranslating => 'Übersetze…';

  @override
  String get updaterInstalling => 'Installer wird gestartet…';

  @override
  String get updaterDownloadRetry => 'Erneut versuchen';

  @override
  String get updaterDownloadConnecting => 'Verbinde…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received von $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Downloadgröße: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'Das System-Installationsprogramm hat übernommen — schließe das Update dort ab.';

  @override
  String get updaterErrorDigest =>
      'Der Download stimmt nicht mit der Prüfsumme überein. Er wurde vielleicht auf dem Weg beschädigt — versuche es erneut.';

  @override
  String get updaterErrorDownload => 'Der Download ist fehlgeschlagen.';

  @override
  String get updaterErrorNetwork => 'Das Netzwerk ist fehlgeschlagen.';

  @override
  String get updaterErrorSignature =>
      'Das geladene Paket ist mit einem anderen Schlüssel signiert und kann diese App nicht ersetzen.';

  @override
  String get updaterErrorNoInstaller =>
      'Auf diesem Gerät ist kein Paket-Installationsprogramm verfügbar.';

  @override
  String get updaterErrorFileMissing =>
      'Die geladene Datei ist verschwunden. Lade sie erneut.';

  @override
  String get updaterErrorInstall => 'Die Installation ist fehlgeschlagen.';

  @override
  String get sectionRecommendations => 'Empfehlungen';

  @override
  String get sectionDisplay => 'Anzeige & Sprache';

  @override
  String get sectionMedia => 'Raster & Medien';

  @override
  String get sectionInteractionsDownloads => 'Interaktionen & Downloads';

  @override
  String get userUploads => 'Uploads';

  @override
  String get loginRequiredReportUser =>
      'Zum Melden von Nutzern musst du angemeldet sein!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user hält die Favoriten privat';
  }

  @override
  String get userSectionFavorites => 'Favoriten';

  @override
  String get settingsClipboardLinkDetection =>
      'Link-Erkennung in der Zwischenablage';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'Bei Rückkehr zur App e621-Links in der Zwischenablage erkennen und zum Öffnen anbieten';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Link-Erkennung in der Zwischenablage deaktiviert';

  @override
  String clipboardLinkDetected(String link) {
    return 'Link erkannt: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Nur diesen Beitrag sperren ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return '$count ausgewählte Beiträge sperren?';
  }

  @override
  String blockedPostsCount(int count) {
    return '$count Beitrag/Beiträge gesperrt';
  }

  @override
  String get blockSelectedPostsFailed =>
      'Sperren der ausgewählten Beiträge fehlgeschlagen';

  @override
  String get artistTagBlockTitle => 'Künstler automatisch nach Tag sperren';

  @override
  String get artistTagBlockEnableTitle =>
      'Automatisches Sperren von Künstlern nach Tag aktivieren';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Alle Beiträge eines Künstlers automatisch sperren, sobald einer davon einen Trigger-Tag trägt';

  @override
  String get artistTagBlockTriggersTitle => 'Trigger-Tags';

  @override
  String get artistTagBlockTriggersSubtitle =>
      'z. B. ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Trigger-Tag hinzufügen';

  @override
  String get artistTagBlockAddHint => 'Tag eingeben, z. B. ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Automatisch gesperrte Künstler ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Ungültige Favoriten aufräumen';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Gelöschte oder ungültige Favoriten suchen und entfernen';

  @override
  String get cleanupScanFailed => 'Suche fehlgeschlagen';

  @override
  String get cleanupScanningTitle => 'Favoriten werden durchsucht';

  @override
  String cleanupScanProgress(int pages, int found) {
    return '$pages Seite(n) durchsucht, $found ungültige(r) Beitrag gefunden...';
  }

  @override
  String get cleanupDoneTitle => 'Suche abgeschlossen';

  @override
  String get cleanupNoneFound =>
      'Keine gelöschten oder ungültigen Favoriten gefunden.';

  @override
  String get cleanupConfirmTitle => 'Ungültige Favoriten gefunden';

  @override
  String cleanupConfirmBody(int count) {
    return '$count gelöschte oder ungültige Favoriten gefunden. Jetzt entfernen?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Entfernen ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return '$count ungültige(r) Favorit(en) entfernt';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count davon sind gelöscht und können nicht erneut favorisiert werden.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Nur die letzten $pages Seite(n) wurden geprüft.';
  }

  @override
  String get settingsEyeCareCountdown => 'Augenschutz-Countdown';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Verbleibende Zeit bis zur nächsten Augenschutz-Erinnerung anzeigen';

  @override
  String get settingsEyeCareInterval => 'Erinnerungsintervall';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Alle $minutes Min.';
  }

  @override
  String get eyeCareCardTitle => 'Zeit, deine Augen ausruhen zu lassen';

  @override
  String eyeCareCardBody(int minutes) {
    return 'Du bist seit $minutes Min. am Lesen. Schau 20 Sekunden in die Ferne und blinzel sanft.';
  }

  @override
  String get eyeCareCardSnooze => 'In 5 Min. erinnern';

  @override
  String get eyeCareCardDone => 'Verstanden';

  @override
  String get postNoteTitle => 'Notiz';

  @override
  String get postNoteHint =>
      'Erinnerung, zu prüfenden Bug oder Kommentar hinzufügen...';

  @override
  String get postNoteSave => 'Notiz speichern';

  @override
  String get postNoteDelete => 'Notiz löschen';

  @override
  String get postNoteSaved => 'Notiz gespeichert';

  @override
  String get postNoteDeleted => 'Notiz gelöscht';

  @override
  String get collectionsTitle => 'Sammlungen';

  @override
  String get collectionsSubtitle => 'Beiträge in lokale Gruppen ordnen';

  @override
  String get collectionsCreate => 'Neue Sammlung';

  @override
  String get collectionsRename => 'Sammlung umbenennen';

  @override
  String get collectionsDelete => 'Sammlung löschen';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Sammlung „$name“ löschen? Deine Favoriten auf der Seite bleiben erhalten.';
  }

  @override
  String get collectionsNameHint => 'z. B. Bug-Checks, Favoriten';

  @override
  String get collectionsEmpty => 'Noch keine Sammlungen';

  @override
  String collectionsCount(int count) {
    return '$count Beitrag/Beiträge';
  }

  @override
  String get collectionsAddTo => 'Zur Sammlung hinzufügen';

  @override
  String get collectionsUpdated => 'Sammlungen aktualisiert';

  @override
  String get collectionsRemoveFrom => 'Aus der Sammlung entfernen';

  @override
  String get collectionsEmptyPosts => 'Diese Sammlung ist leer';

  @override
  String get settingsSearchTooltip => 'Einstellungen durchsuchen';

  @override
  String get settingsSearchHint => 'Einstellungen durchsuchen...';

  @override
  String get settingsSearchEmpty => 'Keine passenden Einstellungen';

  @override
  String get settingsRecommendationMode => 'Empfehlungsmodus';

  @override
  String get recommendationModeFocused => 'Fokussiert';

  @override
  String get recommendationModeFocusedDesc =>
      '~70 % vertrauter Geschmack und verfolgte Künstler (bis zu 4 pro Künstler/Seite)';

  @override
  String get recommendationModeBalanced => 'Ausgeglichen';

  @override
  String get recommendationModeBalancedDesc =>
      '~50 % persönlicher Geschmack + 50 % Entdeckungen (bis zu 2 pro Künstler/Seite)';

  @override
  String get recommendationModeExplore => 'Entdecken';

  @override
  String get recommendationModeExploreDesc =>
      '~70 % unverfolgte Entdeckungen (bis zu 1 pro Künstler/Seite)';

  @override
  String get settingsRecommendationFilterSeen => 'Gesehene Beiträge ausblenden';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Beiträge ausblenden, die bereits im lokaren Verlauf liegen';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Bereits gesehene Beiträge können wieder auftauchen';

  @override
  String get translationTempSwitchTitle => 'Engine vorübergehend wechseln';

  @override
  String get translationTempSwitchHint =>
      'Gilt nur für diese Sitzung, ohne die globalen Einstellungen zu ändern';

  @override
  String get translationDefaultBadge => 'Standard';

  @override
  String get translationTempActive => 'temporär';

  @override
  String get translationRestoreDefault => 'Zurücksetzen';

  @override
  String get diagTitle => 'Diagnose';

  @override
  String get diagCopyAll => 'Alle Diagnosedaten kopieren';

  @override
  String get diagSectionApp => 'Anwendung';

  @override
  String get diagSectionSystem => 'System & Laufzeit';

  @override
  String get diagSectionDisplay => 'Anzeige';

  @override
  String get diagSectionPreferences => 'Wichtige Einstellungen';

  @override
  String get diagAppName => 'App-Name';

  @override
  String get diagVersion => 'Version';

  @override
  String get diagPackageName => 'Paketname';

  @override
  String get diagBuildMode => 'Build-Modus';

  @override
  String get diagInstallSource => 'Installationsquelle';

  @override
  String get diagDeveloper => 'Entwickler';

  @override
  String get diagOS => 'Betriebssystem';

  @override
  String get diagOSVersion => 'Systemversion';

  @override
  String get diagLocale => 'Systemgebietsschema';

  @override
  String get diagProcessors => 'CPU-Kerne';

  @override
  String get diagDartVersion => 'Dart-Laufzeit';

  @override
  String get diagScreenSize => 'Logische Auflösung';

  @override
  String get diagPixelRatio => 'Pixeldichte';

  @override
  String get diagTextScale => 'Textskalierung';

  @override
  String get diagBrightness => 'Helligkeitsmodus der Plattform';

  @override
  String get diagPrivacyNote =>
      'Dieser Bericht enthält keine Konto-Tokens, PIN-Hashes oder Übersetzungs-API-Schlüssel.';

  @override
  String get translationServiceEdge =>
      'Microsoft Edge (kostenlos, ohne Schlüssel)';

  @override
  String get translationDisclaimerTitle => 'Hinweis zur Übersetzungsfunktion';

  @override
  String get translationDisclaimerBody =>
      'Wenn aktiviert, wird der Text der aktuellen Seite an den gewählten Übersetzungsdienst eines Drittanbieters gesendet. Maschinelle Übersetzungen dienen nur zur Orientierung und können Fehler enthalten. Bitte keine sensiblen persönlichen Informationen übersetzen.';

  @override
  String get translationDisclaimerDontShowAgain => 'Nicht erneut anzeigen';

  @override
  String get translationDisclaimerAccept => 'Aktivieren';

  @override
  String get topicCreateTitle => 'Neues Thema';

  @override
  String get topicCreateFieldTitle => 'Titel';

  @override
  String get topicCreateFieldCategory => 'Kategorie';

  @override
  String get topicCreateFieldBody => 'Text';

  @override
  String get topicCreateTitleRequired => 'Ein Titel ist erforderlich';

  @override
  String get topicCreateBodyRequired => 'Ein Text ist erforderlich';

  @override
  String get topicCreateSuccess => 'Thema erstellt';

  @override
  String get topicCreateFailed => 'Thema konnte nicht erstellt werden';

  @override
  String get showMore => 'Mehr anzeigen';

  @override
  String get showLess => 'Weniger anzeigen';

  @override
  String get edited => '(bearbeitet)';

  @override
  String userUploadsOf(String user) {
    return 'Uploads von $user';
  }

  @override
  String get translationEndpointInsecureTitle => 'Klartext-HTTP-Endpunkt';

  @override
  String get translationEndpointInsecureBody =>
      'Dieser Endpunkt ist weder https noch auf diesem Gerät. Dein API-Schlüssel und jeder übersetzte Text reisen unverschlüsselt durchs Netz.';

  @override
  String get voteUp => 'Hochstimmen';

  @override
  String get voteDown => 'Herunterstimmen';

  @override
  String get actionBackspace => 'Löschtaste';

  @override
  String onboardingDots(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get settingsNotificationsDenied => 'Mitteilungen sind aus';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Mitteilungen zu Follows wurden abgelehnt und bleiben stumm, bis sie in den Systemeinstellungen erlaubt werden.';

  @override
  String get settingsOpenSystemSettings => 'Systemeinstellungen öffnen';

  @override
  String get machineTranslatedLanguage => 'maschinell übersetzt';

  @override
  String get settingsIncognitoKeyboardStrict =>
      'Strenger Modus für alte Tastaturen';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Erzwingt eine Passwort-Tastatur für einzeilige Felder; manche alten Tastaturen ignorieren den Inkognito-Schalter';

  @override
  String get navUpload => 'Hochladen';

  @override
  String get uploadPageTitle => 'Beitrag hochladen';

  @override
  String get uploadSignInRequired =>
      'Zum Hochladen musst du dich mit einem Konto mit API-Key anmelden';

  @override
  String get uploadSelectFile => 'Bild oder Video auswählen';

  @override
  String get uploadClearFile => 'Datei entfernen';

  @override
  String get uploadRatingSafe => 'Sicher (s)';

  @override
  String get uploadRatingQuestionable => 'Fraglich (q)';

  @override
  String get uploadRatingExplicit => 'Explizit (e)';

  @override
  String get uploadTagsLabel => 'Tags (durch Leerzeichen getrennt)';

  @override
  String get uploadSourcesLabel => 'Quellen (eine pro Zeile)';

  @override
  String get uploadParentIdLabel => 'Übergeordnete Beitrags-ID (optional)';

  @override
  String get uploadDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get uploadAsPending => 'Als ausstehend einreichen';

  @override
  String get uploadCancelAction => 'Upload abbrechen';

  @override
  String get uploadSubmitAction => 'Hochladen';

  @override
  String get uploadCanceled => 'Upload abgebrochen';

  @override
  String get uploadErrorNoFile => 'Keine Datei ausgewählt';

  @override
  String get uploadErrorFileMissing => 'Ausgewählte Datei existiert nicht';

  @override
  String get uploadErrorFileEmpty => 'Ausgewählte Datei ist leer';

  @override
  String get uploadErrorFileTooLarge =>
      'Ausgewählte Datei überschreitet die Größenbeschränkung';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Nicht unterstützte Dateiendung: .$extension';
  }

  @override
  String get uploadErrorNoTags => 'Mindestens ein Tag ist erforderlich';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Ungültige Einstufung: $rating';
  }

  @override
  String get uploadErrorBadParentId =>
      'Die übergeordnete Beitrags-ID muss positiv sein';

  @override
  String get uploadProcessing =>
      'Upload übermittelt — er wird auf dem Server weiterverarbeitet. Den Status findest du auf der Uploads-Seite.';

  @override
  String get taskUnhideAction => 'Sichtbar machen (in Galerie exportieren)';

  @override
  String get taskUnhideExported => 'Eingeblendet und in Galerie exportiert';

  @override
  String get taskUnhideMissing => 'Lokale Cache-Datei nicht gefunden';

  @override
  String get taskUnhideFailed =>
      'Export fehlgeschlagen, bitte erneut versuchen';

  @override
  String get taskSelectAction => 'Auswählen';

  @override
  String get settingsHideDownloads => 'Downloads vor der Galerie verbergen';

  @override
  String get settingsHideDownloadsOn =>
      'Downloads bleiben im privaten App-Speicher';

  @override
  String get settingsHideDownloadsOff =>
      'Downloads werden in die Systemgalerie exportiert';

  @override
  String get taskDeleteCacheTitle => 'Download entfernen';

  @override
  String get taskDeleteLocalFile => 'Lokale Datei ebenfalls löschen';

  @override
  String get taskUnhideExport => 'Einblenden (in Galerie exportieren)';

  @override
  String get followCategoryAll => 'Alle';

  @override
  String get followCategoryPool => 'Pools';

  @override
  String get followCategorySingle => 'Künstler / Einzeln';

  @override
  String get followCategoryQuery => 'Tag-Abfragen';

  @override
  String get downloadNotificationChannel => 'Downloads';

  @override
  String get downloadNotificationCompleted => 'Abgeschlossen';

  @override
  String get downloadNotificationFailed => 'Download fehlgeschlagen';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Wischen im Vollbildvideo deaktivieren';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Verhindert versehentliches Wechseln zu anderen Beiträgen';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Nach links oder rechts wischen, um Beiträge zu wechseln';

  @override
  String get videoLockTooltip => 'Videosteuerung sperren';

  @override
  String get videoUnlockTooltip => 'Videosteuerung entsperren';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Ungültige oder doppelte Tags entfernt: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Entwürfe (bis zu $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Entwürfe ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Aktuellen Entwurf speichern';

  @override
  String get editorDraftsEmpty => 'Keine gespeicherten Entwürfe';

  @override
  String get feedbackPromptTitle => 'Gefällt dir die App?';

  @override
  String feedbackPromptBody(String appName) {
    return 'Du nutzt $appName schon eine Weile. Wenn sie dir hilft, lass gerne einen Star auf GitHub da.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'Feedback kannst du jederzeit über die Seite „Über“ im Seitenmenü senden.';

  @override
  String get feedbackPromptNever => 'Nicht mehr anzeigen';

  @override
  String get feedbackPromptReportBug => 'Fehler melden';

  @override
  String get feedbackPromptStar => 'Auf GitHub einen Star geben';

  @override
  String get followEditFailed => 'Abos konnten nicht aktualisiert werden!';

  @override
  String get uploadDraftsTitle => 'Upload-Entwürfe';

  @override
  String get uploadDraftsEmpty => 'Keine gespeicherten Upload-Entwürfe';

  @override
  String uploadDraftsCount(int count, int max) {
    return '$count / $max Entwürfe gespeichert';
  }

  @override
  String get uploadDraftReasonManual => 'Manuell';

  @override
  String get uploadDraftReasonPrecheck => 'Vorabprüfung';

  @override
  String get uploadDraftReasonQuota => 'Limit erreicht';

  @override
  String get uploadDraftSavedNotice => 'In Upload-Entwürfen gespeichert';

  @override
  String get uploadSaveDraftAction => 'Entwurf speichern';

  @override
  String get uploadSimulateAction => 'Vorschau';

  @override
  String get uploadSimulateTitle => 'Vorabprüfung & Vorschau';

  @override
  String get uploadSimulateSubtitle =>
      'Simulierte Veröffentlichung — es wird noch nichts gesendet.';

  @override
  String get uploadBackToEditAction => 'Zurück';

  @override
  String get uploadPrecheckPassed => 'Alle lokalen Prüfungen bestanden.';

  @override
  String uploadPrecheckWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise',
      one: '1 Hinweis',
    );
    return '$_temp0';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Nur $count Tags (mindestens $min empfohlen).';
  }

  @override
  String get uploadWarningMissingSource =>
      'Keine Quellen-URL angegeben (empfohlen).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'DNP-Hinweis-Tag erkannt: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'Meine ausstehenden Uploads';

  @override
  String get uploadPendingShortcutSubtitle => 'Suche user:me status:pending';

  @override
  String get uploadPendingViewAction => 'Ausstehend';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'Ausstehend: $pending / Limit: $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Upload-Limit: unbegrenzt';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Upload-Limit erreicht — automatisch als Entwurf gespeichert.';
}
