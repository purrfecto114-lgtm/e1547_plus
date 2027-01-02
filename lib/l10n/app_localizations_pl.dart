// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'Nie udało się załadować';

  @override
  String get malformedLink =>
      'Ten link jest nieprawidłowo zbudowany i nie można go otworzyć.';

  @override
  String get blockedLink =>
      'Ten link nie jest linkiem webowym i nie można go otworzyć.';

  @override
  String get nothingToSeeHere => 'Tu nic nie ma';

  @override
  String get loading => 'Ładowanie...';

  @override
  String get actionCancel => 'ANULUJ';

  @override
  String get actionContinue => 'Kontynuuj';

  @override
  String get actionOk => 'OK';

  @override
  String get actionTryAgain => 'Spróbuj ponownie';

  @override
  String get actionDownload => 'POBIERZ';

  @override
  String get actionImport => 'IMPORTUJ';

  @override
  String get actionExport => 'EKSPORTUJ';

  @override
  String get actionClear => 'WYCZYŚĆ';

  @override
  String get actionUndo => 'Cofnij';

  @override
  String get actionRestartNow => 'URUCHOM PONOWNIE';

  @override
  String get failedToLoadSuggestions => 'Nie udało się załadować sugestii';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementów',
      many: '$count elementów',
      few: '$count elementy',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Przerwij';

  @override
  String get actionSelectAll => 'Zaznacz wszystko';

  @override
  String fileSavedAs(String name) {
    return 'Plik zapisany jako $name';
  }

  @override
  String get copiedToClipboard => 'Skopiowano do schowka';

  @override
  String get saveFile => 'Zapisz plik';

  @override
  String get filterTooltip => 'Filtr';

  @override
  String get rangeInvalidFormat => 'Nieprawidłowy format';

  @override
  String get failedToInitialize => 'Nie udało się zainicjować';

  @override
  String get navHome => 'Strona główna';

  @override
  String get navHot => 'Popularne';

  @override
  String get navRecommended => 'Polecane';

  @override
  String get navSearch => 'Szukaj';

  @override
  String get navFavorites => 'Ulubione';

  @override
  String get navTimeline => 'Ostatnie';

  @override
  String get navSubscriptions => 'Subskrypcje';

  @override
  String get navBookmarks => 'Zakładki';

  @override
  String get navPools => 'Pule';

  @override
  String get navForum => 'Forum';

  @override
  String get navHistory => 'Historia';

  @override
  String get navTasks => 'Zadania';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get navAbout => 'O aplikacji';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get sectionAccount => 'Konto';

  @override
  String get sectionUser => 'Użytkownik';

  @override
  String get sectionSecurity => 'Bezpieczeństwo';

  @override
  String get sectionStorage => 'Pamięć';

  @override
  String get sectionDevelopment => 'Rozwój';

  @override
  String get settingsBlacklist => 'Czarna lista';

  @override
  String get blacklistEnable => 'Włącz czarną listę';

  @override
  String get blacklistEnableHint =>
      'Gdy jest wyłączona, czarna lista nic nie ukrywa';

  @override
  String get updaterPendingTitle =>
      'Pobrana aktualizacja nie została jeszcze zainstalowana';

  @override
  String get updaterPendingAction => 'Zainstaluj';

  @override
  String get translationQuotaExhausted =>
      'Dzienny limit silnika tłumaczeń jest wyczerpany. Zresetuje się sam, albo wybierz innego silnika.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tagów zablokowanych',
      many: '$count tagów zablokowanych',
      few: '$count tagi zablokowane',
      one: '1 tag zablokowany',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Obserwowane';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wyszukiwań obserwowanych',
      many: '$count wyszukiwań obserwowanych',
      few: '$count wyszukiwania obserwowane',
      one: '1 wyszukiwanie obserwowane',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'Historia';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stron odwiedzonych',
      many: '$count stron odwiedzonych',
      few: '$count strony odwiedzone',
      one: '1 strona odwiedzona',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeDark => 'ciemny';

  @override
  String get themeAmoled => 'amoled';

  @override
  String get themeLight => 'jasny';

  @override
  String get themeBlue => 'niebieski';

  @override
  String get themeSystem => 'systemowy';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystemDefault => 'Domyślny systemu';

  @override
  String get settingsHandedness => 'Preferowana ręka';

  @override
  String get handRight => 'Prawa';

  @override
  String get handLeft => 'Lewa';

  @override
  String get settingsHandednessHint =>
      'Przyciski i szybkie akcje przesuwane są w zasięg tej ręki.';

  @override
  String get thumbnailQuality => 'Jakość miniatur';

  @override
  String get settingsQuilt => 'Kafelki';

  @override
  String get gridTitle => 'Siatka';

  @override
  String get quiltSquare => 'kwadratowe kafelki';

  @override
  String get quiltVertical => 'kafelki rozciągane pionowo';

  @override
  String get settingsPostInfo => 'Informacje o poście';

  @override
  String get settingsEyeCare => 'Przypomnienie o odpoczynku oczu';

  @override
  String get settingsEyeCareSubtitle => 'Mruga ciemną maską co 20 minut';

  @override
  String get settingsRotateVideos => 'Obracaj wideo według ich formatu';

  @override
  String get settingsRotateVideosOnHint =>
      'Poziomy film obraca ekran przy odtwarzaniu pełnoekranowym';

  @override
  String get settingsRotateVideosOffHint =>
      'Filmy odtwarzają się w orientacji urządzenia';

  @override
  String get postInfoShown => 'informacje na kafelkach';

  @override
  String get postInfoHidden => 'tylko obrazki';

  @override
  String get settingsDownloadLocation => 'Lokalizacja pobierania';

  @override
  String get settingsTranslation => 'Tłumaczenie (Beta)';

  @override
  String get translationEnabled => 'Tłumacz posty i komentarze';

  @override
  String get translationDisclaimer =>
      'Tłumaczenia są generowane maszynowo i mogą być niedokładne lub niezgrabne. Nie zastępują oryginalnego tekstu.';

  @override
  String get translationEnabledHint =>
      'Pokazuj opis i komentarze w języku aplikacji';

  @override
  String get settingsTranslationService => 'Silnik';

  @override
  String get translationServiceGoogle => 'Silnik wbudowany';

  @override
  String get translationServiceCustom => 'Własny silnik (zgodny z OpenAI)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (darmowy)';

  @override
  String get translationContactEmail =>
      'Adres e-mail do kontaktu (opcjonalnie)';

  @override
  String get translationMymemoryQuotaHint =>
      'Użycie anonimowe jest ograniczone do 5000 znaków dziennie; e-mail podnosi limit do 50000';

  @override
  String get translationServiceGlm => 'GLM (bezpłatny)';

  @override
  String get translationTranslatePost => 'Przetłumacz ten post';

  @override
  String get translationShowOriginal => 'Pokaż oryginał';

  @override
  String get translationEndpoint => 'Punkt końcowy';

  @override
  String get translationModel => 'Model';

  @override
  String get translationApiKey => 'Klucz API';

  @override
  String get translationCategoryDescription => 'Opisy';

  @override
  String get translationCategoryComment => 'Komentarze';

  @override
  String get translationCategoryLabel => 'Etykiety tagów';

  @override
  String get translationGlmKeyHint =>
      'Darmowy klucz konta Zhipu — zarejestruj się na open.bigmodel.cn';

  @override
  String get menuSeeAll => 'Zobacz wszystkie';

  @override
  String get translationApiKeyOptional => 'Klucz API (opcjonalnie)';

  @override
  String get translationRegion => 'Region';

  @override
  String get translationFailed => 'Tłumaczenie nie powiodło się';

  @override
  String get translationImportTitle => 'Importuj opisy tagów';

  @override
  String get translationImportDescription =>
      'Wybierz plik JSON z nazwami i opisami tagów.';

  @override
  String get translationImportButton => 'Importuj';

  @override
  String get translationImportEmpty => 'Plik nie zawierał czytelnych opisów.';

  @override
  String get translationImportTooLarge =>
      'Plik jest zbyt duży, aby go zaimportować';

  @override
  String translationImportDone(int count) {
    return 'Zaimportowano $count opisów.';
  }

  @override
  String get settingsCacheSize => 'Rozmiar pamięci podręcznej';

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
      'Domyślnie: 256 MiB na telefonach i tabletach oraz 1 GiB na komputerach. Wybierz rozmiar poniżej, aby zmienić go ręcznie; zmniejszenie limitu natychmiast zwalnia nadmiarowe wpisy.';

  @override
  String get settingsClearCache => 'Wyczyść pamięć podręczną';

  @override
  String get clearCacheBody =>
      'Wszystkie zapisane obrazy i pliki zostaną usunięte i pobrane ponownie podczas przeglądania.';

  @override
  String cacheCleared(String size) {
    return 'Zwolniono $size';
  }

  @override
  String get settingsUpvoteFavorites => 'Ocena ulubionych';

  @override
  String get upvoteFavoritesOn => 'ocenianie i dodawanie do ulubionych';

  @override
  String get upvoteFavoritesOff => 'tylko dodawanie do ulubionych';

  @override
  String get settingsVideoVolume => 'Głośność wideo';

  @override
  String get videoMuted => 'wyciszone';

  @override
  String get videoWithSound => 'z dźwiękiem';

  @override
  String get videoSilent => 'bez dźwięku';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds sekund';
  }

  @override
  String get videoResSource => 'Źródłowa';

  @override
  String get videoResNote =>
      'Wideo nie zawsze są dostępne w standardowych rozmiarach; używany jest najbliższy wybranemu.';

  @override
  String get qualityLow => 'Niska';

  @override
  String get qualityMedium => 'Średnia';

  @override
  String get qualityHigh => 'Wysoka';

  @override
  String get settingsAutoLoadVideos => 'Wczytuj sąsiednie filmy';

  @override
  String get autoLoadVideosOn => 'filmy obok otwartego wczytują się wcześniej';

  @override
  String get autoLoadVideosOff => 'filmy wczytują się dopiero po otwarciu';

  @override
  String get autoLoadVideosDialogTitle => 'Wczytywać sąsiednie filmy?';

  @override
  String get autoLoadVideosDialogBody =>
      'Otwarcie filmu pobiera też w całości sąsiednie. To może zużywać dużo danych na połączeniach limitowanych.';

  @override
  String get videoQuality => 'Jakość wideo';

  @override
  String get videoSpeed => 'Prędkość odtwarzania';

  @override
  String get videoPlayback => 'Prędkość i jakość odtwarzania';

  @override
  String get settingsSecureDisplay => 'Bezpieczny ekran';

  @override
  String get secureDisplayOn => 'ekran chroniony';

  @override
  String get secureDisplayOff => 'ekran widoczny';

  @override
  String get settingsIncognitoKeyboard => 'Klawiatura incognito';

  @override
  String get enabled => 'włączone';

  @override
  String get disabled => 'wyłączone';

  @override
  String get settingsPinLock => 'Blokada PIN';

  @override
  String get pinEnabled => 'PIN włączony';

  @override
  String get pinDisabled => 'PIN wyłączony';

  @override
  String get settingsBiometricLock => 'Blokada biometryczna';

  @override
  String get biometricsEnabled => 'biometria włączona';

  @override
  String get biometricsDisabled => 'biometria wyłączona';

  @override
  String get biometricsUnavailable => 'nie znaleziono sprzętu biometrycznego';

  @override
  String get biometricsNotEnrolled =>
      'czytnik odcisków palców znaleziony, ale brak zapisanych odcisków';

  @override
  String get biometricsRequiresPin =>
      'najpierw ustaw PIN: blokada biometryczna używa go jako zapasowej metody, gdy czujnik zawiedzie';

  @override
  String get settingsUpdaterBeta => 'Najnowsze aktualizacje';

  @override
  String get updaterBetaOn => 'Wersje stabilne i przedpremierowe';

  @override
  String get updaterBetaOff => 'Tylko wersje stabilne';

  @override
  String get settingsDeveloperMode => 'Tryb deweloperski';

  @override
  String get devOptionsShown => 'opcje widoczne';

  @override
  String get devOptionsHidden => 'opcje ukryte';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count błędów zapisanych',
      many: '$count błędów zapisanych',
      few: '$count błędy zapisane',
      one: '1 błąd zapisany',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'Baza danych';

  @override
  String get databaseExporting => 'Eksportowanie bazy danych...';

  @override
  String get databaseExported => 'Baza danych wyeksportowana pomyślnie';

  @override
  String get databaseExportFailed => 'Eksport nieudany';

  @override
  String get databaseExport => 'Eksportuj';

  @override
  String get databaseImporting => 'Importowanie bazy danych...';

  @override
  String databaseInvalidFile(String error) {
    return 'Nieprawidłowy plik bazy danych: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'Import nieudany: $error';
  }

  @override
  String get databaseImportTooLarge =>
      'Ten plik jest zbyt duży, aby go zaimportować.';

  @override
  String get databaseImportTitle => 'Importuj bazę danych';

  @override
  String get databaseRestartTitle => 'Wymagane ponowne uruchomienie';

  @override
  String get databaseRestartBody =>
      'Aplikacja musi zostać uruchomiona ponownie, aby zastosować zmiany.';

  @override
  String get databaseImport => 'Importuj';

  @override
  String get lockEnterPin => 'Wprowadź PIN';

  @override
  String get lockEnterNewPin => 'Wprowadź nowy PIN';

  @override
  String get lockConfirmNewPin => 'Potwierdź nowy PIN';

  @override
  String get lockFailedAuth => 'Uwierzytelnienie nieudane';

  @override
  String get lockPleaseAuth => 'Proszę uwierzytelnić się';

  @override
  String get lockRetry => 'Spróbuj ponownie';

  @override
  String get lockBiometricReason => 'Uwierzytelnij się, aby odblokować.';

  @override
  String get lockBiometricFailure =>
      'Poważny błąd uwierzytelniania biometrycznego';

  @override
  String get lockWrongPin => 'Nieprawidłowy PIN';

  @override
  String get lockPinMismatch => 'Kody PIN nie są zgodne';

  @override
  String lockPinCooldown(int seconds) {
    return 'Zbyt wiele prób, spróbuj ponownie za $seconds s';
  }

  @override
  String get aboutVersion => 'Wersja';

  @override
  String get updaterFetching => 'Sprawdzanie aktualizacji...';

  @override
  String get updaterCheckFailed => 'Nie udało się sprawdzić aktualizacji';

  @override
  String get updaterNewest => 'Masz najnowszą wersję';

  @override
  String updaterNewer(String version) {
    return 'Dostępna jest nowsza wersja: $version';
  }

  @override
  String get updaterNewerHeader => 'Dostępna jest nowsza wersja: ';

  @override
  String get updaterInstallAction => 'Zainstaluj';

  @override
  String get updaterInstallRetry => 'Ponów instalację';

  @override
  String get updaterDownloadDone => 'Pobrano i sprawdzono. Zainstalować teraz?';

  @override
  String get updaterDownloading => 'Pobieranie nowej wersji…';

  @override
  String get updaterDownloadTitle => 'Pobieranie aktualizacji';

  @override
  String get aboutExperimentalPlatform => 'Platforma eksperymentalna';

  @override
  String get aboutExperimentalBody =>
      'Ta platforma nie jest wspierana. Spodziewaj się błędów i brakujących funkcji.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Zgłoś problem';

  @override
  String get aboutUpstream => 'Główny projekt';

  @override
  String get aboutUpstreamBody => 'Ta aplikacja to fork clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Forum';

  @override
  String aboutForumTopic(num id) {
    return 'wątek e621 #$id';
  }

  @override
  String get aboutWebsite => 'Strona internetowa';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'Email';

  @override
  String get aboutPlaystore => 'Playstore';

  @override
  String get aboutDonors => 'Darczyńcy';

  @override
  String get aboutDonorsThanks => 'Dzięki za pomoc w dalszym rozwoju!';

  @override
  String get aboutDonorsFailed => 'Nie udało się pobrać listy darczyńców';

  @override
  String get aboutDonorsNotListed => 'Nie na liście? Skontaktuj się z nami!';

  @override
  String get developerUnlocked => 'Jesteś teraz deweloperem!';

  @override
  String get databaseErrorLoading => 'Błąd ładowania bazy danych';

  @override
  String get databaseUnknownSize => 'Nieznany';

  @override
  String get databaseExportTitle => 'Eksportuj bazę danych';

  @override
  String get databaseExportSubtitle => 'Zapisz kopię zapasową bazy danych';

  @override
  String get databaseImportSubtitle =>
      'Zastąp obecną bazę danych zaimportowaną';

  @override
  String get databaseImportWarning =>
      'To zastąpi Twoją obecną bazę danych. \nWszystkie dane zostaną utracone. Nie można tego cofnąć!';

  @override
  String get databaseImportNewerFile =>
      'Ten plik został utworzony przez nowszą wersję aplikacji i nie może zostać zaimportowany.';

  @override
  String get databaseImportSanitized =>
      'Dla bezpieczeństwa, zapisane logowania zostały usunięte z zaimportowanego pliku.';

  @override
  String get databaseImportKeepLoginsTitle =>
      'Przywrócić zapisane dane logowania?';

  @override
  String get databaseImportKeepLoginsBody =>
      'Ten plik został odblokowany hasłem, więc może zawierać zapisane dane logowania konta, które go wyeksportowało. Przywrócić je na tym urządzeniu? Bez nich wszystkie konta z pliku pozostaną wylogowane.';

  @override
  String get databaseImportLoginsRestored =>
      'Przywrócono zapisane dane logowania z zaszyfrowanego pliku.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Ostrzeżenie: zaimportowany plik zawiera konta na innych stronach: $hosts';
  }

  @override
  String get databaseImportCancelled => 'Import anulowany';

  @override
  String get postsTitle => 'Posty';

  @override
  String favoritesOf(String user) {
    return 'Ulubione $user';
  }

  @override
  String get favoritesUnavailable =>
      'Ulubione są niedostępne dla użytkowników anonimowych';

  @override
  String get favoriteOrder => 'Ulubiona kolejność';

  @override
  String get orderAdded => 'dodana kolejność';

  @override
  String get orderId => 'id kolejności';

  @override
  String get menuShare => 'Udostępnij';

  @override
  String get menuDownload => 'Pobierz';

  @override
  String get menuBrowse => 'Przeglądaj';

  @override
  String get menuEdit => 'Edytuj';

  @override
  String get menuComment => 'Komentarz';

  @override
  String get menuReport => 'Zgłoś';

  @override
  String get menuFlag => 'Oznacz';

  @override
  String get actionOpen => 'Otwórz';

  @override
  String get actionFollow => 'Obserwuj';

  @override
  String get actionUnfollow => 'Przestań obserwować';

  @override
  String get actionMute => 'Wycisz';

  @override
  String get actionNotify => 'Powiadom';

  @override
  String get actionBookmark => 'Zakładka';

  @override
  String get actionUnbookmark => 'Usuń zakładkę';

  @override
  String get actionBlock => 'Zablokuj';

  @override
  String get actionUnblock => 'Odblokuj';

  @override
  String get actionRemove => 'Usuń';

  @override
  String get actionAdd => 'Dodaj';

  @override
  String get actionSubtract => 'Odejmij';

  @override
  String get upvoted => 'zagłosowałeś(-aś) na ten post';

  @override
  String get favorited => 'dodałeś(-aś) ten post do ulubionych';

  @override
  String get tileFollowedArtist => 'Obserwowany artysta';

  @override
  String selectionPost(num id) {
    return 'post #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postów',
      many: '$count postów',
      few: '$count posty',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'Brak postów';

  @override
  String get failedToLoadPosts => 'Nie udało się załadować postów';

  @override
  String get offlineBanner =>
      'Jesteś offline. Wyświetlanie danych z pamięci podręcznej.';

  @override
  String get offlineNoData => 'Jesteś offline';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postów',
      many: '$count postów',
      few: '$count posty',
      one: '$count post',
    );
    return 'Strona $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'Osiągnięto limit stron serwera. Proszę zawęź wyszukiwanie.';

  @override
  String get postListJumpToPage => 'Przejdź do strony';

  @override
  String get postListJumpPageLabel => 'Numer strony';

  @override
  String postListJumpPageRange(Object max) {
    return 'Wpisz numer strony między 1 a $max';
  }

  @override
  String get loginRequiredVote => 'Musisz być zalogowany, aby głosować!';

  @override
  String get loginRequiredFavorite =>
      'Musisz być zalogowany, aby dodawać do ulubionych!';

  @override
  String get loginRequiredEdit => 'Musisz być zalogowany, aby edytować posty!';

  @override
  String get loginRequiredComment => 'Musisz być zalogowany, aby komentować!';

  @override
  String get loginRequiredReport =>
      'Musisz być zalogowany, aby zgłaszać posty!';

  @override
  String get loginRequiredFlag => 'Musisz być zalogowany, aby oznaczać posty!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zablokowano $count postów',
      many: 'Zablokowano $count postów',
      few: 'Zablokowano $count posty',
      one: 'Zablokowany 1 post',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed =>
      'Nie udało się zaktualizować czarnej listy!';

  @override
  String get blacklistAddTag => 'Dodaj tag';

  @override
  String get blacklistEditTag => 'Edytuj tag';

  @override
  String get denylistEntryDeleted => 'Usunięto wpis z czarnej listy';

  @override
  String get denylistPresetAi => 'Zablokuj treści AI';

  @override
  String get denylistPresetAiAdded => 'Zablokowano treści generowane przez AI';

  @override
  String get denylistPresetAiExisting => 'Czarna lista już obejmuje treści AI';

  @override
  String get blacklistEmpty => 'Twoja czarna lista jest pusta';

  @override
  String get blacklistFilterHint => 'Filtruj czarną listę';

  @override
  String get blacklistNoMatch => 'Brak wpisów pasujących do filtra';

  @override
  String get menuDelete => 'Usuń';

  @override
  String get filterScore => 'Ocena';

  @override
  String get filterFavoriteCount => 'Liczba ulubionych';

  @override
  String get filterSortBy => 'Sortuj według';

  @override
  String get filterNew => 'Nowe';

  @override
  String get filterRank => 'Ranking';

  @override
  String get filterRandom => 'Losowe';

  @override
  String get filterDefault => 'Domyślne';

  @override
  String get filterRating => 'Ocena';

  @override
  String get filterSafe => 'Bezpieczne';

  @override
  String get filterQuestionable => 'Wątpliwe';

  @override
  String get filterExplicit => 'Jawne';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get filterPool => 'Pula';

  @override
  String get filterHasPool => 'Ma pulę';

  @override
  String get filterChild => 'Dziecko';

  @override
  String get filterIsChildPost => 'Jest postem-dzieckiem';

  @override
  String get filterParent => 'Rodzic';

  @override
  String get filterIsParentPost => 'Jest postem-rodzicem';

  @override
  String get filterUploadDate => 'Data przesłania';

  @override
  String get filterLastDay => 'Ostatni dzień';

  @override
  String get filterLastWeek => 'Ostatni tydzień';

  @override
  String get filterLastMonth => 'Ostatni miesiąc';

  @override
  String get filterLastYear => 'Ostatni rok';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterActive => 'Aktywne';

  @override
  String get filterPending => 'Oczekujące';

  @override
  String get filterDeleted => 'Usunięte';

  @override
  String get filterFlagged => 'Oznaczone';

  @override
  String get filterAny => 'Dowolne';

  @override
  String get filterFileType => 'Typ pliku';

  @override
  String get filterUploader => 'Przesyłający';

  @override
  String get filterWidth => 'Szerokość';

  @override
  String get filterHeight => 'Wysokość';

  @override
  String get filterTagCount => 'Liczba tagów';

  @override
  String get filterTrue => 'Prawda';

  @override
  String get filterFalse => 'Fałsz';

  @override
  String get filterImages => 'Obrazy';

  @override
  String get filterVideos => 'Wideo';

  @override
  String get filterTitleContains => 'Tytuł zawiera';

  @override
  String get filterCategory => 'Kategoria';

  @override
  String get filterGeneral => 'Ogólne';

  @override
  String get filterSiteBugReports => 'Zgłoszenia błędów i propozycje funkcji';

  @override
  String get filterTagWikiProjects => 'Projekty tagów/wiki i pytania';

  @override
  String get filterTagAliasSuggestions =>
      'Propozycje aliasów i implikacji tagów';

  @override
  String get filterArtTalk => 'Rozmowy o sztuce';

  @override
  String get filterOffTopic => 'Pozaspecjalistyczne';

  @override
  String get filterE621Tools => 'Narzędzia i aplikacje e621';

  @override
  String get filterNewestFirst => 'Najpierw najnowsze';

  @override
  String get filterOldestFirst => 'Najpierw najstarsze';

  @override
  String get filterSticky => 'Przyklejone';

  @override
  String get filterIsSticky => 'Jest przyklejone';

  @override
  String get filterLocked => 'Zablokowane';

  @override
  String get filterIsLocked => 'Jest zablokowane';

  @override
  String get filterDescription => 'Opis';

  @override
  String get filterCreator => 'Twórca';

  @override
  String get filterIsActive => 'Jest aktywne';

  @override
  String get filterSeries => 'Seria';

  @override
  String get filterCollection => 'Kolekcja';

  @override
  String get filterName => 'Nazwa';

  @override
  String get filterCreated => 'Utworzone';

  @override
  String get filterUpdated => 'Zaktualizowane';

  @override
  String get filterPostCount => 'Liczba wpisów';

  @override
  String postUpdateFailed(num id) {
    return 'Nie udało się zaktualizować wpisu #$id';
  }

  @override
  String postUpdated(num id) {
    return 'Zaktualizowano wpis #$id';
  }

  @override
  String get failedToLoadPost => 'Nie udało się załadować wpisu';

  @override
  String get postNotFound => 'Nie znaleziono wpisu';

  @override
  String get commentsTitle => 'Komentarze';

  @override
  String commentsOfPost(num postId) {
    return 'Komentarze do #$postId';
  }

  @override
  String get commentOrder => 'Kolejność komentarzy';

  @override
  String get noComments => 'Brak komentarzy';

  @override
  String get failedToLoadComments => 'Nie udało się załadować komentarzy';

  @override
  String commentTitle(num id) {
    return 'Komentarz #$id';
  }

  @override
  String get failedToLoadComment => 'Nie udało się załadować komentarza';

  @override
  String get commentNotFound => 'Nie znaleziono komentarza';

  @override
  String commentEditorTitle(num postId) {
    return 'Komentarz #$postId';
  }

  @override
  String get commentSendFailed => 'Nie udało się wysłać komentarza!';

  @override
  String get commentSent => 'Komentarz wysłany!';

  @override
  String get commentHidden => 'Ten komentarz jest ukryty';

  @override
  String commentUpvoteFailed(num id) {
    return 'Nie udało się zagłosować na komentarz #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'Nie udało się zagłosować na komentarz #$id';
  }

  @override
  String get commentLoginRequiredEdit =>
      'Musisz być zalogowany, aby edytować komentarze!';

  @override
  String get commentLoginRequiredReply =>
      'Musisz być zalogowany, aby odpowiadać na komentarze!';

  @override
  String get commentLoginRequiredReport =>
      'Musisz być zalogowany, aby zgłaszać komentarze!';

  @override
  String commentCopiedId(num id) {
    return 'Skopiowano ID komentarza #$id';
  }

  @override
  String get warningUserWarned =>
      'Użytkownik otrzymał ostrzeżenie za tę wiadomość';

  @override
  String get warningUserRecorded =>
      'Użytkownik otrzymał notatkę za tę wiadomość';

  @override
  String get warningUserBanned => 'Użytkownik został zbanowany za tę wiadomość';

  @override
  String get repliesTitle => 'Odpowiedzi';

  @override
  String get replyOrder => 'Kolejność odpowiedzi';

  @override
  String replyTitle(num id) {
    return 'Odpowiedź #$id';
  }

  @override
  String get failedToLoadReply => 'Nie udało się załadować odpowiedzi';

  @override
  String get replyNotFound => 'Nie znaleziono odpowiedzi';

  @override
  String replyEditorTitle(num topicId) {
    return 'Odpowiedź #$topicId';
  }

  @override
  String get replySendFailed => 'Nie udało się wysłać odpowiedzi!';

  @override
  String get replySent => 'Odpowiedź wysłana!';

  @override
  String get replyHidden => 'Ta odpowiedź jest ukryta';

  @override
  String get replyLoginRequiredEdit =>
      'Musisz być zalogowany, aby edytować odpowiedzi!';

  @override
  String get replyLoginRequiredReply =>
      'Musisz być zalogowany, aby odpowiadać!';

  @override
  String get replyLoginRequiredReport =>
      'Musisz być zalogowany, aby zgłaszać odpowiedzi!';

  @override
  String replyCopiedId(num id) {
    return 'Skopiowano ID odpowiedzi #$id';
  }

  @override
  String get menuReply => 'Odpowiedz';

  @override
  String get menuCopyId => 'Kopiuj ID';

  @override
  String get menuRefresh => 'Odśwież';

  @override
  String get actionCopy => 'Kopiuj';

  @override
  String get actionSave => 'Zapisz';

  @override
  String get actionShow => 'Pokaż';

  @override
  String get actionHide => 'Ukryj';

  @override
  String get actionCannotBeUndone => 'Tej akcji nie można cofnąć.';

  @override
  String get info => 'Informacje';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Wiki $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'Nie udało się załadować wiki';

  @override
  String get wikiNotFound => 'Nie znaleziono wiki';

  @override
  String wikiCopiedId(num id) {
    return 'Skopiowano ID wiki #$id';
  }

  @override
  String get wikiInfoId => 'id';

  @override
  String get wikiInfoAlias => 'alias';

  @override
  String get wikiInfoCreated => 'utworzone';

  @override
  String get wikiInfoUpdated => 'zaktualizowane';

  @override
  String get wikiInfoLocked => 'zablokowane';

  @override
  String get wikiInfoYes => 'tak';

  @override
  String get wikiInfoNo => 'nie';

  @override
  String get userSectionAbout => 'O użytkowniku';

  @override
  String get userSectionInfo => 'Informacje';

  @override
  String userTitle(String idOrName) {
    return 'Użytkownik $idOrName';
  }

  @override
  String get failedToLoadUser => 'Nie udało się załadować użytkownika';

  @override
  String get userNotFound => 'Użytkownik nie znaleziony';

  @override
  String get userComission => 'Zlecenie';

  @override
  String get userId => 'id';

  @override
  String get userJoined => 'dołączył';

  @override
  String get userRank => 'poziom';

  @override
  String get userPosts => 'wpisy';

  @override
  String get userEdits => 'edycje';

  @override
  String get userStatus => 'status';

  @override
  String get userPermissions => 'uprawnienia';

  @override
  String get userFeedback => 'opinie';

  @override
  String get userUploadSlots => 'sloty przesyłania';

  @override
  String get userUploadKarma => 'karma przesłań';

  @override
  String get userNoteEdits => 'edycje notatek';

  @override
  String get userWikiEdits => 'edycje wiki';

  @override
  String get userArtistEdits => 'edycje artystów';

  @override
  String get userPoolEdits => 'edycje pul';

  @override
  String get userFavorites => 'ulubione';

  @override
  String get userComments => 'komentarze';

  @override
  String get userForum => 'forum';

  @override
  String userCopiedId(num id) {
    return 'Skopiowano id użytkownika #$id';
  }

  @override
  String get logsTitle => 'Logi';

  @override
  String logsTitleDate(String date) {
    return 'Logi - $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logów',
      many: '$count logów',
      few: '$count logi',
      one: '1 log',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plików logów',
      many: '$count plików logów',
      few: '$count pliki logów',
      one: '1 plik logu',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Poziomy';

  @override
  String get logsRecording => 'Nagrywanie';

  @override
  String get logsVerbose => 'Szczegółowość';

  @override
  String get logsVerboseAll => 'zapisywane wszystkie poziomy';

  @override
  String logsVerboseMinimum(String level) {
    return 'poziom $level i wyższe';
  }

  @override
  String get logFilesTitle => 'Pliki logów';

  @override
  String get failedToLoadLogFiles => 'Nie udało się załadować plików logów!';

  @override
  String get noLogFiles => 'Brak dostępnych plików logów!';

  @override
  String get logsLive => 'Na żywo';

  @override
  String get noLogs => 'Brak logów';

  @override
  String get failedToReadLog => 'Nie udało się odczytać logu';

  @override
  String get noErrorsLogged => 'Brak zapisanych błędów';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count błędów',
      many: '$count błędów',
      few: '$count błędy',
      one: '1 błąd',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'Wszystkie logi';

  @override
  String get logsDismissAll => 'Odrzuć wszystkie';

  @override
  String logsDeleteTitle(num count) {
    return 'Usunąć $count plików logów?';
  }

  @override
  String get identityAccounts => 'Konta';

  @override
  String get identityAdd => 'Dodaj konto';

  @override
  String get identityEdit => 'Edytuj konto';

  @override
  String get identityRemoveTitle => 'Usunąć konto?';

  @override
  String get identityRemoveBody =>
      'Wszystkie jego dane zostaną trwale usunięte, w tym historia i obserwowani.';

  @override
  String get identityAnonymous => 'Anonimowy';

  @override
  String get identityCredentialsRejected =>
      'Strona odrzuciła te dane logowania. Sprawdź nazwę użytkownika i klucz API.';

  @override
  String get identityVerifyUnreachable =>
      'Nie udało się połączyć ze stroną, aby zweryfikować dane logowania.';

  @override
  String get identityDuplicate =>
      'Masz już tożsamość dla tej domeny i nazwy użytkownika.';

  @override
  String identityLoginFailed(String reason) {
    return 'Nie udało się zalogować. \n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Sprawdź połączenie z siecią i dane logowania';

  @override
  String get identitySite => 'Strona';

  @override
  String get identityHostRequired => 'Musisz podać adres URL strony.';

  @override
  String get identityHostInvalid => 'Nieprawidłowy adres URL';

  @override
  String get identityHostReadOnly =>
      'Strona nie może być zmieniona. Dodaj nowe konto, aby użyć innej.';

  @override
  String get identityUsernameLabel => 'Nazwa użytkownika';

  @override
  String get identityUsernameRequired => 'Musisz podać nazwę użytkownika.';

  @override
  String get identityApikeyLabel => 'Klucz API';

  @override
  String get identityApikeyHelp => 'Gdzie mogę znaleźć swój klucz API?';

  @override
  String get identityApikeyRequired =>
      'Musisz podać klucz API.\nnp. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'Klucz API to ciąg 24 lub 32 znaków a-z i 0-9\nnp. 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => 'Nie masz konta? Zarejestruj się tutaj';

  @override
  String get identityHostHint =>
      'Strona, na której znajduje się Twoje konto i wpisy.';

  @override
  String get identityInsecureHostBody =>
      'Ten adres używa http://, więc nazwa użytkownika i klucz API przechodzą przez sieć bez szyfrowania. Każdy w tej samej sieci może je odczytać. Kontynuuj tylko w zaufanych sieciach.';

  @override
  String get identityInsecureHostTitle =>
      'Kontynuować z niezabezpieczoną stroną?';

  @override
  String get identitySignIn => 'Zaloguj się';

  @override
  String get identityGuest => 'Gość';

  @override
  String get identityLogin => 'Logowanie';

  @override
  String get identityBrowseAnonymously => 'Przeglądaj anonimowo';

  @override
  String identityConnecting(String host, String username) {
    return 'Łączenie z $host jako $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'Nie udało się aktywować tożsamości: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'Nie udało się aktywować cech: $error';
  }

  @override
  String get failedToLoadIdentities => 'Nie udało się załadować tożsamości';

  @override
  String get onboardingBack => 'Wstecz';

  @override
  String get onboardingNext => 'Dalej';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Witaj w $app';
  }

  @override
  String get onboardingWelcomeBody => 'Zaawansowana przeglądarka booru.';

  @override
  String get onboardingThemeTitle => 'Wybierz wygląd';

  @override
  String get onboardingThemeBody =>
      'Wybierz motyw. Zawsze możesz to zmienić później.';

  @override
  String get onboardingQualityTitle => 'Dostosuj media';

  @override
  String get onboardingQualityBody =>
      'Wybierz, jak ciężkie mają być wideo i miniatury. Możesz to zmienić później w ustawieniach.';

  @override
  String get onboardingLoginTitle => 'Połącz konto';

  @override
  String get onboardingLanguageTitle => 'Wybierz język';

  @override
  String get followAddToSubscriptions => 'Dodaj do subskrypcji';

  @override
  String get followNoSubscriptions => 'Brak subskrypcji';

  @override
  String get followFailedToLoadSubscriptions =>
      'Nie udało się załadować subskrypcji';

  @override
  String get followAddToBookmarks => 'Dodaj do zakładek';

  @override
  String get followNoBookmarks => 'Brak zakładek';

  @override
  String get followFailedToLoadBookmarks => 'Nie udało się załadować zakładek';

  @override
  String get followUnseenPosts => 'nieprzeczytane wpisy';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'oznacz $count postów jako przeczytane',
      many: 'oznacz $count postów jako przeczytane',
      few: 'oznacz $count posty jako przeczytane',
      one: 'oznacz 1 post jako przeczytany',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'brak nieprzeczytanych postów';

  @override
  String get followShowUnseenFirst => 'pokaż nieprzeczytane jako pierwsze';

  @override
  String get followFilteringUnseen => 'filtrowanie nieprzeczytanych';

  @override
  String get followAllPostsShown => 'wszystkie posty wyświetlone';

  @override
  String get followForceSync => 'Wymuś synchronizację';

  @override
  String get followSyncAllFollows => 'synchronizuj wszystkie obserwowane';

  @override
  String followSyncingFollows(String progress) {
    return 'synchronizowanie obserwowanych... $progress';
  }

  @override
  String get followEditorTitle => 'Edytuj obserwowane';

  @override
  String get followSubscribe => 'Obserwuj';

  @override
  String get followEditPrompt => 'Edytuj obserwowane';

  @override
  String get followTitlePrompt => 'Tytuł obserwowanego';

  @override
  String get followMarkAsRead => 'Oznacz jako przeczytane';

  @override
  String get followDisableNotifications => 'Wyłącz powiadomienia';

  @override
  String get followEnableNotifications => 'Włącz powiadomienia';

  @override
  String get followRename => 'Zmień nazwę';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label nowych postów',
      many: 'nowych postów',
      few: 'nowe posty',
      one: '1 nowy post',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obserwowanych',
      many: '$count obserwowanych',
      few: '$count obserwowane',
      one: '1 obserwowane',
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
      other: '$count wpisów',
      many: '$count wpisów',
      few: '$count wpisy',
      one: '1 wpis',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count wpisów',
      many: 'Usunięto $count wpisów',
      few: 'Usunięto $count wpisy',
      one: 'Usunięto 1 wpis',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Wyczyść historię';

  @override
  String get historyClearSubtitle => 'Usuń wszystkie wpisy';

  @override
  String get historyClearConfirm => 'Wyczyścić historię?';

  @override
  String get historyClearConfirmBody =>
      'Wszystkie wpisy w historii zostaną trwale usunięte. Tej operacji nie można cofnąć.';

  @override
  String get historyClearAction => 'Wyczyść';

  @override
  String get historyLimit => 'Limit historii';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'Włączenie limitu historii oznacza, że wszystkie wpisy starsze niż $months miesięcy oraz wszystkie wpisy poza $amount najnowszymi są automatycznie usuwane.';
  }

  @override
  String get historyLimitTitle => 'Ogranicz historię';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Ograniczone do nowszych niż $months miesięcy lub mniej niż $amount wpisów.';
  }

  @override
  String get historyLimitOff => 'historia jest nieskończona';

  @override
  String get historyEntries => 'Wpisy';

  @override
  String get historyType => 'Typ';

  @override
  String get historyItems => 'Elementy';

  @override
  String get historySearches => 'Wyszukiwania';

  @override
  String get historyWikis => 'Wiki';

  @override
  String get historyUsers => 'Użytkownicy';

  @override
  String get historyEmpty => 'Twoja historia jest pusta';

  @override
  String get historyFailedToLoad => 'Nie udało się załadować historii';

  @override
  String get historyNoDescription => 'brak opisu';

  @override
  String get historyHotPosts => 'Popularne posty';

  @override
  String historyLinkPost(num id) {
    return 'Post #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'Użytkownik #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Wiki #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return '$id - Użytkownik';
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
  String get poolEmpty => 'Brak pul';

  @override
  String get poolFailedToLoadPools => 'Nie udało się załadować pul';

  @override
  String get poolTitle => 'Tytuł puli';

  @override
  String get poolInfoPosts => 'posty';

  @override
  String get poolInfoId => 'id';

  @override
  String get poolInfoActivity => 'aktywność';

  @override
  String get poolInfoActive => 'aktywna';

  @override
  String get poolInfoInactive => 'nieaktywna';

  @override
  String get poolInfoCreated => 'utworzona';

  @override
  String get poolInfoUpdated => 'zaktualizowana';

  @override
  String poolCopiedId(num id) {
    return 'Skopiowano id puli #$id';
  }

  @override
  String poolLink(num id) {
    return 'Pula #$id';
  }

  @override
  String get poolFailedToLoadPool => 'Nie udało się załadować puli';

  @override
  String get poolNotFound => 'Pula nie znaleziona';

  @override
  String get poolOrder => 'Kolejność puli';

  @override
  String get poolOldestFirst => 'Od najstarszych';

  @override
  String get poolNewestFirst => 'Od najnowszych';

  @override
  String get poolReaderMode => 'Tryt czytania puli';

  @override
  String get poolReaderLargeImages => 'duże obrazy';

  @override
  String get poolReaderNormalGrid => 'normalna siatka';

  @override
  String get topicsTitle => 'Tematy';

  @override
  String get topicHideTagEdits => 'Ukryj edycje tagów';

  @override
  String get topicTagEditsHidden => 'ukryte';

  @override
  String get topicTagEditsVisible => 'widoczne';

  @override
  String topicLink(num id) {
    return 'Temat #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'Nie udało się załadować tematu';

  @override
  String get topicNotFound => 'Temat nie znaleziony';

  @override
  String get topicEmpty => 'Brak tematów';

  @override
  String get topicFailedToLoadTopics => 'Nie udało się załadować tematów';

  @override
  String get topicInfoReplies => 'odpowiedzi';

  @override
  String get topicInfoId => 'id';

  @override
  String topicCopiedId(num id) {
    return 'Skopiowano id tematu #$id';
  }

  @override
  String get topicInfoLocked => 'zablokowany';

  @override
  String get topicInfoYes => 'tak';

  @override
  String get topicInfoNo => 'nie';

  @override
  String get topicInfoCreated => 'utworzony';

  @override
  String get topicInfoUpdated => 'zaktualizowany';

  @override
  String get filterTags => 'Tagi';

  @override
  String get loginRequired => 'Musisz być zalogowany, aby wykonać tę akcję.';

  @override
  String get actionChooseIdentity => 'Wybierz tożsamość';

  @override
  String get dateToday => 'Dzisiaj';

  @override
  String get dateYesterday => 'Wczoraj';

  @override
  String detailCommentsButton(num count) {
    return 'KOMENTARZE ($count)';
  }

  @override
  String get detailFile => 'Plik';

  @override
  String get detailSources => 'Źródła';

  @override
  String get detailNoSources => 'brak źródeł';

  @override
  String get detailChildren => 'Dzieci';

  @override
  String get detailDeletion => 'Usunięcie';

  @override
  String get detailBlacklisted => 'Na czarnej liście';

  @override
  String get detailNoArtist => 'brak artysty';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postów',
      many: '$count postów',
      few: '$count posty',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return 'Skopiowano ID posta #$id';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'Nie udało się zagłosować na post #$id';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'Nie udało się zagłosować na post #$id';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'Nie udało się dodać posta #$id do ulubionych';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'Nie udało się usunąć posta #$id z ulubionych';
  }

  @override
  String get editorSection => 'Sekcja';

  @override
  String get editorQuote => 'Cytat';

  @override
  String get editorCode => 'Kod';

  @override
  String get editorSpoiler => 'Spoiler';

  @override
  String get editorBold => 'Pogrubienie';

  @override
  String get editorItalic => 'Kursywa';

  @override
  String get editorUnderlined => 'Podkreślenie';

  @override
  String get editorStrikethrough => 'Przekreślenie';

  @override
  String get editorPreviewPlaceholder => 'tutaj twój tekst';

  @override
  String get editorWrite => 'Pisanie';

  @override
  String get editorPreview => 'Podgląd';

  @override
  String get editorTypeHere => 'pisz tutaj...';

  @override
  String get tagNoTags => 'brak tagów';

  @override
  String get tagFailedToLoadTags => 'nie udało się załadować tagów';

  @override
  String get tagUnableToRetrieveWiki => 'nie udało się pobrać wpisu wiki';

  @override
  String get tagNoWikiEntry => 'brak wpisu wiki';

  @override
  String get tagCategoryGeneral => 'Ogólne';

  @override
  String get tagCategorySpecies => 'Gatunki';

  @override
  String get tagCategoryCharacter => 'Postacie';

  @override
  String get tagCategoryCopyright => 'Prawa autorskie';

  @override
  String get tagCategoryMeta => 'Meta';

  @override
  String get tagCategoryLore => 'Lore';

  @override
  String get tagCategoryArtist => 'Artysta';

  @override
  String get tagCategoryContributor => 'Współtwórca';

  @override
  String get tagCategoryInvalid => 'Nieprawidłowe';

  @override
  String editDescriptionTitle(num postId) {
    return 'Opis posta #$postId';
  }

  @override
  String get editDescriptionHint => 'Wprowadź opis posta...';

  @override
  String get editInvalidNumber => 'Nieprawidłowy format liczby';

  @override
  String get editInvalidParent => 'Nieprawidłowy nadrzędny post';

  @override
  String get editParentIdLabel => 'ID nadrzędnego (opcjonalnie)';

  @override
  String get editParentIdHint => 'ID nadrzędnego posta';

  @override
  String get editReasonLabel => 'Powód edycji (opcjonalnie)';

  @override
  String get editReasonHint => 'Dlaczego edytujesz ten post?';

  @override
  String editSourcesTitle(num postId) {
    return 'Źródła posta #$postId';
  }

  @override
  String get editTagsHint => 'tagi oddzielone spacjami';

  @override
  String editTagPreviewFailed(String error) {
    return 'Błąd podczas ładowania podglądu tagów: $error';
  }

  @override
  String get editTagStatusNew => 'nowy';

  @override
  String get editTagStatusInvalid => 'nieprawidłowy';

  @override
  String get editTagStatusEmpty => 'pusty';

  @override
  String get editTagStatusUnderused => 'rzadko używany';

  @override
  String reportCommentSuccess(num id) {
    return 'Zgłoszono komentarz #$id';
  }

  @override
  String reportCommentFailed(num id) {
    return 'Nie udało się zgłosić komentarza #$id';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Zgłoszono odpowiedź #$id';
  }

  @override
  String reportReplyFailed(num id) {
    return 'Nie udało się zgłosić odpowiedzi #$id';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Zgłoszono użytkownika #$id';
  }

  @override
  String reportUserFailed(num id) {
    return 'Nie udało się zgłosić użytkownika #$id';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Zgłoszono post #$id';
  }

  @override
  String reportPostFailed(num id) {
    return 'Nie udało się zgłosić posta #$id';
  }

  @override
  String get reportTypeRequired => 'Typ nie może być pusty';

  @override
  String get reportReason => 'Powód';

  @override
  String get reportReasonRequired => 'Powód nie może być pusty';

  @override
  String get reportSubmitted => 'Zgłoszenie przesłane';

  @override
  String get reportSubmitFailed => 'Nie udało się przesłać zgłoszenia';

  @override
  String get reportTypeRating => 'Nadużywanie ocen';

  @override
  String get reportTypeFile => 'Złośliwy plik';

  @override
  String get reportTypeSource => 'Złośliwe źródła';

  @override
  String get reportTypeDescription => 'Nadużywanie opisu';

  @override
  String get reportTypeNote => 'Nadużywanie notatek';

  @override
  String get reportTypeTagging => 'Nadużywanie tagów';

  @override
  String get reportTypeRatingBody =>
      'Ocena przesłania została ustawiona na nieprawidłową.';

  @override
  String get reportTypeFileBody =>
      'Plik zawiera złośliwy kod lub ukryty archiwum. Nie dotyczy to obrazów przedstawionych na obrazie.';

  @override
  String get reportTypeSourceBody =>
      'Jedno lub więcej z podanych źródeł prowadzi do złośliwych stron lub treści premium.';

  @override
  String get reportTypeDescriptionBody =>
      'Opis zawiera złośliwą treść lub został edytowany tak, by zawierał obraźliwy materiał.';

  @override
  String get reportTypeNoteBody =>
      'Notatki do tego postu są nieprawidłowe, nękające lub w inny sposób obraźliwe.';

  @override
  String get reportTypeTaggingBody =>
      'Jeden lub więcej tagów w tym poście jest nieprawidłowych lub jeden lub więcej prawidłowych tagów zostało usuniętych z tego posta.';

  @override
  String flagPostSuccess(num id) {
    return 'Oznaczono post #$id';
  }

  @override
  String flagPostFailed(num id) {
    return 'Nie udało się zgłosić posta #$id';
  }

  @override
  String get flagParentId => 'ID rodzica';

  @override
  String get flagParentIdRequired => 'ID rodzica nie może być puste';

  @override
  String get flagParentIdInvalid => 'ID rodzica musi być liczbą';

  @override
  String get flagTypeUploadingGuidelines =>
      'Nie spełnia wytycznych dotyczących przesyłania';

  @override
  String get flagTypeYoungHuman =>
      'Młodo-ludzka postać w sytuacji o charakterze erotycznym';

  @override
  String get flagTypeDnpArtist =>
      'Twórca tego posta znajduje się na liście unikania';

  @override
  String get flagTypePayContent =>
      'Treść z płatnych stron, komercyjna lub subskrypcyjna';

  @override
  String get flagTypeTrace => 'Ślad pracy innego artysty';

  @override
  String get flagTypePreviouslyDeleted => 'Wcześniej usunięty';

  @override
  String get flagTypeRealPorn => 'Prawdziwa pornografia';

  @override
  String get flagTypeCorrupt =>
      'Plik jest uszkodzony, uszkodzony lub w inny sposób nie działa';

  @override
  String get flagTypeInferior => 'Duplikat lub gorsza wersja innego posta';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'Ten post nie spełnia standardów strony, dotyczy to wartości artystycznej, jakości obrazu, istotności lub czegoś innego.\nPamiętaj, że Twoje osobiste preferencje nie mają na to wpływu. Jeśli treść posta jest dla Ciebie nieodpowiednia, po prostu [[e621:blacklist|dodaj do czarnej listy]].';

  @override
  String get flagTypeYoungHumanBody =>
      'Posty przedstawiające ludzi i podobne postacie w sposób seksualny lub nagi nie są akceptowalne na tej stronie.';

  @override
  String get flagTypeDnpArtistBody =>
      'Niektórzy artyści zażądali, aby ich prace nie były publikowane na tej stronie, i otrzymali status [[avoid_posting|Nie Publikuj]].\nCzasem ten status wiąże się z warunkami; zobacz [[conditional_dnp]] aby dowiedzieć się więcej.';

  @override
  String get flagTypePayContentBody =>
      'Nie hostujemy treści z płatnych stron ani treści komercyjnych w żadnej formie. Obejmuje to wycieki z Patreona, ponowne publikacje z pirackich stron i tym podobne.';

  @override
  String get flagTypeTraceBody =>
      'Obrazy śledzone z prac innych artystów nie są akceptowalne na tej stronie. Nawiązywanie do czegoś jest w porządku, ale kopiowanie czyjejś pracy wprost nie jest.\nProszę, dodaj więcej informacji w komentarzach lub po prostu dodaj oryginalną pracę jako rodzica posta, jeśli jest hostowana na tej stronie.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Posty są zazwyczaj usuwane z dobrych powodów, a ponowne przesyłanie usuniętej treści nie jest akceptowalne.\nProszę, dodaj więcej informacji w komentarzach lub po prostu dodaj oryginalny post jako rodzica tego posta.';

  @override
  String get flagTypeRealPornBody =>
      'Posty przedstawiające prawdziwą pornografię nie są akceptowalne na tej stronie. Bez wyjątków.\nZauważ, że obrazy przedstawiające nie-erotyczne zdjęcia są akceptowalne.';

  @override
  String get flagTypeCorruptBody =>
      'Coś jest nie tak z tym postem. Może to być uszkodzony film lub uszkodzony obraz.\nW każdym przypadku, aby uniknąć nieporozumień, wyjaśnij sytuację w komentarzach.';

  @override
  String get flagTypeInferiorBody =>
      'Lepsza wersja tego posta już istnieje na stronie.\nMoże to obejmować obrazy z lepszą jakością wizualną (większe, mniej skompresowane), ale także wersje \"naprawione\", z uwzględnieniem błędów artystycznych.\nZauważ, że edycje i alternatywne wersje nie należą do tej kategorii.';

  @override
  String get taskCancelAll => 'Anuluj wszystkie';

  @override
  String get taskClearDone => 'Wyczyń zakończone';

  @override
  String get taskClearSelection => 'Wyczyń wybór';

  @override
  String get taskCancel => 'Anuluj';

  @override
  String get taskDismiss => 'Odrzuć';

  @override
  String get taskNoTasks => 'Brak zadań';

  @override
  String get taskFailedToLoadTasks => 'Nie udało się załadować zadań';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zadań',
      many: '$count zadań',
      few: '$count zadania',
      one: '1 zadanie',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Pobieranie';

  @override
  String get taskTabLocal => 'Lokalne';

  @override
  String get taskGroupCanceled => 'Anulowano';

  @override
  String get taskLocalEmpty =>
      'Ukończone pobrania zachowują tutaj kopię gotową do udostępnienia';

  @override
  String get taskLocalMissing => 'Plik w pamięci podręcznej już nie istnieje';

  @override
  String get taskClearLocal => 'Wyczyść pamięć podręczną';

  @override
  String get taskShareCache => 'Udostępnij';

  @override
  String get taskDeleteCache => 'Usuń';

  @override
  String get taskGroupActive => 'Aktywne';

  @override
  String get taskGroupFailed => 'Nieudane';

  @override
  String get taskActionDownload => 'pobierz';

  @override
  String get taskActionFavorite => 'ulubione';

  @override
  String get taskActionUnfavorite => 'usuń z ulubionych';

  @override
  String get taskDownloadRunning => 'pobieranie';

  @override
  String get taskFavoriteRunning => 'dodawanie do ulubionych';

  @override
  String get taskUnfavoriteRunning => 'usuwanie z ulubionych';

  @override
  String get taskDownloadCompleted => 'pobrano';

  @override
  String get taskFavoriteCompleted => 'dodano do ulubionych';

  @override
  String get taskUnfavoriteCompleted => 'usunięto z ulubionych';

  @override
  String taskQueuedTo(String action) {
    return 'kolejkowane do $action';
  }

  @override
  String taskFailedTo(String action) {
    return 'nie udało się $action';
  }

  @override
  String taskCanceledAction(String action) {
    return 'anulowano $action';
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
      other: 'ma $count nowych postów!',
      many: 'ma $count nowych postów!',
      few: 'ma $count nowe posty!',
      one: 'ma nowy post!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => 'Nowe posty!';

  @override
  String get followNotificationHiddenBody =>
      'Twoje obserwowane tagi mają nowe posty.';

  @override
  String get followHideNotificationContent => 'Ukryj treść powiadomień';

  @override
  String get followHideNotificationContentHint =>
      'Tytuły, podglądy i miniatury powiadomień są ukryte';

  @override
  String get notificationStaleIdentity =>
      'To powiadomienie należy do konta, którego już nie ma na tym urządzeniu.';

  @override
  String get followChannelName => 'Obserwowane tagi';

  @override
  String get followChannelDescription =>
      'Powiadomienia o tagach, które obserwujesz';

  @override
  String get hostUnavailableTitle => 'Host niedostępny';

  @override
  String hostUnavailableBody(String host) {
    return 'Wygląda na to, że $host jest niedostępny!';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Proszę rozwiąż problem w poniższym oknie przeglądarki.\n\nCiasteczka Cloudflare captcha zostaną zapisane.';

  @override
  String get hostUnavailableResolve => 'Rozwiąż';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nProszę poczekaj aż $host rozwiąże sytuację po swojej stronie.';
  }

  @override
  String get downloadChooseFolder => 'Wybierz folder';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'Biblioteka zdjęć nie obsługuje plików $format; nie można zapisać tego pliku';
  }

  @override
  String get searchFilterTitle => 'Filtry';

  @override
  String get searchFilterQueryLabel => 'Aktualne zapytanie:';

  @override
  String get filterSectionSort => 'Sortowanie';

  @override
  String get filterSectionContent => 'Treść';

  @override
  String get filterSectionTime => 'Czas i status';

  @override
  String get filterSectionMedia => 'Media';

  @override
  String get filterSectionOther => 'Inne';

  @override
  String get searchFilterReset => 'Resetuj filtry';

  @override
  String get dtextParsingFailed => 'Przetwarzanie DText nie powiodło się';

  @override
  String get filteredShow => 'Pokaż';

  @override
  String get filteredHide => 'Ukryj';

  @override
  String get selectOptions => 'Wybierz opcje...';

  @override
  String get databaseNotE1547 => 'Ten plik nie jest bazą danych e1547.';

  @override
  String get adultGateTitle => 'Szybka kontrola rzeczywistości';

  @override
  String get adultGateBody =>
      'Ta aplikacja prowadzi prosto do e621 oraz jego ogólnodostępnego serwera lustrzanego e926 — społeczności sztuki tylko dla dorosłych. Potwierdź, że jesteś pełnoletni tam, gdzie mieszkasz — ufamy Ci, nasi prawnicy już nie.';

  @override
  String get adultGateConfirm => 'Oczywiście — mam 18 lub więcej lat';

  @override
  String get adultGateDeny => 'Cofnij mnie';

  @override
  String get databaseExportPasswordLabel => 'Hasło (opcjonalne)';

  @override
  String get databaseExportPasswordHint =>
      'Szyfruje eksportowany plik. Pozostaw puste, aby uzyskać zwykły, nieszyfrowany plik.';

  @override
  String get databaseImportEncryptedTitle => 'Szyfrowana baza danych';

  @override
  String get databaseImportPasswordLabel => 'Hasło';

  @override
  String get databaseImportWrongPassword =>
      'Nieprawidłowe hasło lub uszkodzony plik.';

  @override
  String get actionUnlock => 'ODBLOKUJ';

  @override
  String get editorDiscardTitle => 'Odrzucić zmiany?';

  @override
  String get editorDiscardBody => 'Twoje zmiany nie zostały wysłane.';

  @override
  String get editorDiscardConfirm => 'Odrzuć';

  @override
  String get editorContinueEditing => 'Kontynuuj edycję';

  @override
  String postListGoingToPage(num page) {
    return 'Przechodzenie do strony $page';
  }

  @override
  String get actionRetry => 'Ponów';

  @override
  String get selectionQueueDownloadsFailed =>
      'Nie udało się dodać zadań pobierania';

  @override
  String get selectionQueueFavoritesFailed =>
      'Nie udało się dodać zadań ulubionych';

  @override
  String get taskBubbleDone => 'Gotowe';

  @override
  String get taskBubbleCanceled => 'Anulowano';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed ukończono, $failed nieudanych';
  }

  @override
  String get taskBubbleSaving => 'Zapisywanie';

  @override
  String get taskBubbleWorking => 'W toku';

  @override
  String taskFailureRetention(int days) {
    return 'Nieudane zadania są przechowywane przez $days dni, po czym zostają usunięte.';
  }

  @override
  String get taskErrorHintDirectory =>
      'Folder zapisu jest nieosiągalny lub tylko do odczytu. Wybierz ponownie folder pobierania.';

  @override
  String get taskErrorHintAuth =>
      'Serwer odrzucił to konto. Sprawdź logowanie i spróbuj ponownie.';

  @override
  String get taskErrorHintNetwork =>
      'Przesyłanie nie powiodło się. Spróbuj ponownie, gdy sieć wróci.';

  @override
  String get taskErrorHintSaving =>
      'Zapis do galerii nie powiódł się. Sprawdź wolne miejsce i spróbuj ponownie.';

  @override
  String get taskErrorHintUnknown =>
      'To zadanie nie powiodło się. Spróbuj ponownie lub otwórz szczegóły.';

  @override
  String get adultGateDeniedBody =>
      'Ta aplikacja otwiera się tylko dla dorosłych. Bez potwierdzenia pełnoletności nic dalej nie pójdzie.';

  @override
  String get refreshCompleted => 'Zakończono';

  @override
  String get refreshFailed => 'Odświeżanie nie powiodło się';

  @override
  String get settingsSwipeToClose => 'Przesuń, aby zamknąć';

  @override
  String get swipeToCloseOn => 'przeciągnij w dół, aby zamknąć';

  @override
  String get swipeToCloseOff => 'przyciski i gest powrotu';

  @override
  String get postDeleted => 'Post został usunięty';

  @override
  String get postUnavailable => 'Post jest niedostępny';

  @override
  String postUnsupportedFiles(Object ext) {
    return 'Pliki $ext nie są obsługiwane';
  }

  @override
  String get postUnsupportedOpen => 'Otwórz';

  @override
  String get thumbnailSize => 'Rozmiar karty';

  @override
  String get tileSmall => 'Mała';

  @override
  String get tileMedium => 'Średnia';

  @override
  String get tileLarge => 'Duża';

  @override
  String get settingsLayoutMirror => 'Odbicie układu';

  @override
  String get settingsLayoutMirrorHint =>
      'Odbija cały układ na stronę preferowanej ręki. Tekst nadal czyta się we własnym kierunku.';

  @override
  String get gridDensity => 'Gęstość siatki';

  @override
  String get gridDensityAuto => 'Automatycznie';

  @override
  String get gridDensityDense => 'Gęsto';

  @override
  String get gridDensityLoose => 'Luźno';

  @override
  String get duplicateDownloadTitle => 'Już pobrano';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'je',
      one: 'je',
    );
    return '$count z wybranych dzieł zostało już pobranych. Pobrać $_temp0 ponownie?';
  }

  @override
  String get duplicateDownloadDontAsk => 'Nie pytaj ponownie';

  @override
  String get databaseExportBody =>
      'Wybierz, co zawiera kopia zapasowa. Dane logowania podróżują tylko w zaszyfrowanym pliku.';

  @override
  String get databaseExportKeepLogins => 'Dane logowania i klucze API';

  @override
  String get databaseExportKeepLoginsHint => 'Tylko w zaszyfrowanym pliku';

  @override
  String get databaseExportKeepHistory => 'Historia';

  @override
  String get databaseExportKeepFollows => 'Subskrypcje';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Dane logowania wymagają hasła szyfrowania';

  @override
  String get databaseExportPasswordTooShort =>
      'Hasło musi mieć co najmniej 4 znaki';

  @override
  String get poolsTitle => 'Pule';

  @override
  String get translationTranslating => 'Tłumaczenie…';

  @override
  String get updaterInstalling => 'Uruchamianie instalatora…';

  @override
  String get updaterDownloadRetry => 'Ponów';

  @override
  String get updaterDownloadConnecting => 'Łączenie…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received z $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Rozmiar pobierania: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'Instalator systemu przejął stery — dokończ aktualizację tam.';

  @override
  String get updaterErrorDigest =>
      'Pobrany plik nie zgadza się z sumą kontrolną. Mógł zostać uszkodzony w drodze — spróbuj ponownie.';

  @override
  String get updaterErrorDownload => 'Pobieranie nie powiodło się.';

  @override
  String get updaterErrorNetwork => 'Sieć zawiodła.';

  @override
  String get updaterErrorSignature =>
      'Pobrana paczka jest podpisana innym kluczem i nie może zastąpić tej aplikacji.';

  @override
  String get updaterErrorNoInstaller =>
      'Na tym urządzeniu nie ma instalatora pakietów.';

  @override
  String get updaterErrorFileMissing =>
      'Pobrany plik zniknął. Pobierz go ponownie.';

  @override
  String get updaterErrorInstall => 'Instalacja nie powiodła się.';

  @override
  String get sectionRecommendations => 'Rekomendacje';

  @override
  String get sectionDisplay => 'Wyświetlanie i język';

  @override
  String get sectionMedia => 'Siatka i multimedia';

  @override
  String get sectionInteractionsDownloads => 'Interakcje i pobieranie';

  @override
  String get userUploads => 'Przesłane';

  @override
  String get loginRequiredReportUser =>
      'Musisz być zalogowany, aby zgłaszać użytkowników!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user utrzymuje ulubione w prywatności';
  }

  @override
  String get userSectionFavorites => 'Ulubione';

  @override
  String get settingsClipboardLinkDetection => 'Wykrywanie linków w schowku';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'Wykrywaj linki e621 w schowku po powrocie do aplikacji i proponuj ich otwarcie';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Wykrywanie linków w schowku wyłączone';

  @override
  String clipboardLinkDetected(String link) {
    return 'Wykryto link: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Zablokuj tylko ten post ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return 'Zablokować $count wybrane posty?';
  }

  @override
  String blockedPostsCount(int count) {
    return 'Zablokowano posty: $count';
  }

  @override
  String get blockSelectedPostsFailed =>
      'Blokowanie wybranych postów nie powiodło się';

  @override
  String get artistTagBlockTitle => 'Automatycznie blokuj artystów według tagu';

  @override
  String get artistTagBlockEnableTitle =>
      'Włącz automatyczne blokowanie artystów według tagu';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Automatycznie blokuj wszystkie posty artysty, który opublikował post z którymś z tagów wyzwalających';

  @override
  String get artistTagBlockTriggersTitle => 'Tagi wyzwalające';

  @override
  String get artistTagBlockTriggersSubtitle => 'np. ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Dodaj tag wyzwalający';

  @override
  String get artistTagBlockAddHint => 'Wpisz tag, np. ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Automatycznie zablokowani artyści ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Wyczyść nieprawidłowe ulubione';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Znajdź i usuń usunięte lub nieprawidłowe ulubione';

  @override
  String get cleanupScanFailed => 'Skanowanie nie powiodło się';

  @override
  String get cleanupScanningTitle => 'Skanowanie ulubionych';

  @override
  String cleanupScanProgress(int pages, int found) {
    return 'Przeskanowano $pages stron, znaleziono $found nieprawidłowych postów...';
  }

  @override
  String get cleanupDoneTitle => 'Skanowanie zakończone';

  @override
  String get cleanupNoneFound =>
      'Nie znaleziono usuniętych ani nieprawidłowych ulubionych.';

  @override
  String get cleanupConfirmTitle => 'Znaleziono nieprawidłowe ulubione';

  @override
  String cleanupConfirmBody(int count) {
    return 'Znaleziono $count usuniętych lub nieprawidłowych ulubionych. Usunąć je teraz?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Usuń ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return 'Usunięto $count nieprawidłowych ulubionych';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count z nich jest usuniętych i nie można ich ponownie dodać do ulubionych.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Sprawdzono tylko ostatnie $pages strony.';
  }

  @override
  String get settingsEyeCareCountdown => 'Odliczanie przerwy dla oczu';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Pokazuj czas do następnej przerwy dla oczu';

  @override
  String get settingsEyeCareInterval => 'Interwał przypomnień';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Co $minutes min';
  }

  @override
  String get eyeCareCardTitle => 'Czas na odpoczynek dla oczu';

  @override
  String eyeCareCardBody(int minutes) {
    return 'Czytasz od $minutes min. Spójrz w dal przez 20 sekund i powoli zamrugaj oczami.';
  }

  @override
  String get eyeCareCardSnooze => 'Przypomnij za 5 min';

  @override
  String get eyeCareCardDone => 'Rozumiem';

  @override
  String get postNoteTitle => 'Notatka';

  @override
  String get postNoteHint =>
      'Dodaj przypomnienie, notatkę weryfikacyjną lub komentarz...';

  @override
  String get postNoteSave => 'Zapisz notatkę';

  @override
  String get postNoteDelete => 'Usuń notatkę';

  @override
  String get postNoteSaved => 'Notatka zapisana';

  @override
  String get postNoteDeleted => 'Notatka usunięta';

  @override
  String get collectionsTitle => 'Kolekcje';

  @override
  String get collectionsSubtitle => 'Porządkuj posty w lokalnych grupach';

  @override
  String get collectionsCreate => 'Nowa kolekcja';

  @override
  String get collectionsRename => 'Zmień nazwę kolekcji';

  @override
  String get collectionsDelete => 'Usuń kolekcję';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Usunąć kolekcję „$name”? Ulubione na stronie pozostaną nietknięte.';
  }

  @override
  String get collectionsNameHint => 'np. sprawdzenie bugów, ulubione';

  @override
  String get collectionsEmpty => 'Nie ma jeszcze kolekcji';

  @override
  String collectionsCount(int count) {
    return '$count postów';
  }

  @override
  String get collectionsAddTo => 'Dodaj do kolekcji';

  @override
  String get collectionsUpdated => 'Kolekcje zaktualizowane';

  @override
  String get collectionsRemoveFrom => 'Usuń z kolekcji';

  @override
  String get collectionsEmptyPosts => 'Ta kolekcja jest pusta';

  @override
  String get settingsSearchTooltip => 'Szukaj w ustawieniach';

  @override
  String get settingsSearchHint => 'Szukaj w ustawieniach...';

  @override
  String get settingsSearchEmpty => 'Brak pasujących ustawień';

  @override
  String get settingsRecommendationMode => 'Tryb rekomendacji';

  @override
  String get recommendationModeFocused => 'Skupiony';

  @override
  String get recommendationModeFocusedDesc =>
      '~70% znajomych gustów i obserwowanych artystów (do 4 na artystę/stronę)';

  @override
  String get recommendationModeBalanced => 'Zrównoważony';

  @override
  String get recommendationModeBalancedDesc =>
      '~50% osobistych gustów + 50% odkryć (do 2 na artystę/stronę)';

  @override
  String get recommendationModeExplore => 'Eksploruj';

  @override
  String get recommendationModeExploreDesc =>
      '~70% odkryć spoza obserwowanych (do 1 na artystę/stronę)';

  @override
  String get settingsRecommendationFilterSeen => 'Ukrywaj obejrzane posty';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Ukrywaj posty obecne w lokalnej historii';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Obejrzane posty mogą pojawiać się ponownie';

  @override
  String get translationTempSwitchTitle => 'Tymczasowo zmień silnik';

  @override
  String get translationTempSwitchHint =>
      'Dotyczy tylko tej sesji, bez zmiany ustawień globalnych';

  @override
  String get translationDefaultBadge => 'Domyślny';

  @override
  String get translationTempActive => 'tymcz.';

  @override
  String get translationRestoreDefault => 'Przywróć';

  @override
  String get diagTitle => 'Diagnostyka';

  @override
  String get diagCopyAll => 'Skopiuj całą diagnostykę';

  @override
  String get diagSectionApp => 'Aplikacja';

  @override
  String get diagSectionSystem => 'System i środowisko';

  @override
  String get diagSectionDisplay => 'Ekran';

  @override
  String get diagSectionPreferences => 'Kluczowe ustawienia';

  @override
  String get diagAppName => 'Nazwa aplikacji';

  @override
  String get diagVersion => 'Wersja';

  @override
  String get diagPackageName => 'Nazwa pakietu';

  @override
  String get diagBuildMode => 'Tryb kompilacji';

  @override
  String get diagInstallSource => 'Źródło instalacji';

  @override
  String get diagDeveloper => 'Deweloper';

  @override
  String get diagOS => 'System operacyjny';

  @override
  String get diagOSVersion => 'Wersja systemu';

  @override
  String get diagLocale => 'Ustawienia regionalne';

  @override
  String get diagProcessors => 'Rdzenie CPU';

  @override
  String get diagDartVersion => 'Środowisko Dart';

  @override
  String get diagScreenSize => 'Rozdzielczość logiczna';

  @override
  String get diagPixelRatio => 'Gęstość pikseli';

  @override
  String get diagTextScale => 'Skala tekstu';

  @override
  String get diagBrightness => 'Jasność platformy';

  @override
  String get diagPrivacyNote =>
      'Ten raport nie zawiera tokenów kont, hashy PIN ani kluczy API tłumaczenia.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (darmowy, bez klucza)';

  @override
  String get translationDisclaimerTitle => 'Zastrzeżenie o tłumaczeniu';

  @override
  String get translationDisclaimerBody =>
      'Po włączeniu tekst bieżącej strony trafia do wybranego zewnętrznego serwisu tłumaczeń. Tłumaczenia maszynowe są orientacyjne i mogą zawierać błędy. Nie tłumacz wrażliwych danych osobowych.';

  @override
  String get translationDisclaimerDontShowAgain => 'Nie pokazuj ponownie';

  @override
  String get translationDisclaimerAccept => 'Włącz';

  @override
  String get topicCreateTitle => 'Nowy temat';

  @override
  String get topicCreateFieldTitle => 'Tytuł';

  @override
  String get topicCreateFieldCategory => 'Kategoria';

  @override
  String get topicCreateFieldBody => 'Treść';

  @override
  String get topicCreateTitleRequired => 'Tytuł jest wymagany';

  @override
  String get topicCreateBodyRequired => 'Treść jest wymagana';

  @override
  String get topicCreateSuccess => 'Utworzono temat';

  @override
  String get topicCreateFailed => 'Nie udało się utworzyć tematu';

  @override
  String get showMore => 'Pokaż więcej';

  @override
  String get showLess => 'Pokaż mniej';

  @override
  String get edited => '(edytowano)';

  @override
  String userUploadsOf(String user) {
    return 'Przesłane użytkownika $user';
  }

  @override
  String get translationEndpointInsecureTitle => 'Zwykły endpoint HTTP';

  @override
  String get translationEndpointInsecureBody =>
      'Ten endpoint nie jest ani https, ani na tym urządzeniu. Twój klucz API i każdy tłumaczony tekst podróżują po sieci bez szyfrowania.';

  @override
  String get voteUp => 'Głosuj za';

  @override
  String get voteDown => 'Głosuj przeciw';

  @override
  String get actionBackspace => 'Backspace';

  @override
  String onboardingDots(int page, int count) {
    return 'Strona $page z $count';
  }

  @override
  String get settingsNotificationsDenied => 'Powiadomienia są wyłączone';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Powiadomienia o followach zostały odrzucone i milczą, dopóki nie zostaną zezwolone w ustawieniach systemowych.';

  @override
  String get settingsOpenSystemSettings => 'Otwórz ustawienia systemowe';

  @override
  String get machineTranslatedLanguage => 'tłumaczenie maszynowe';

  @override
  String get settingsIncognitoKeyboardStrict =>
      'Tryb ścisły dla starych klawiatur';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Wymusza klawiaturę haseł w polach jednolinijkowych; niektóre stare klawiatury ignorują przełącznik incognito';

  @override
  String get navUpload => 'Prześlij';

  @override
  String get uploadPageTitle => 'Prześlij publikację';

  @override
  String get uploadSignInRequired =>
      'Aby przesyłać publikacje, zaloguj się kontem z kluczem API';

  @override
  String get uploadSelectFile => 'Wybierz obraz lub wideo';

  @override
  String get uploadClearFile => 'Wyczyść plik';

  @override
  String get uploadRatingSafe => 'Bezpieczne (s)';

  @override
  String get uploadRatingQuestionable => 'Wątpliwe (q)';

  @override
  String get uploadRatingExplicit => 'Jawne (e)';

  @override
  String get uploadTagsLabel => 'Tagi (oddzielone spacjami)';

  @override
  String get uploadSourcesLabel => 'Źródła (po jednym w wierszu)';

  @override
  String get uploadParentIdLabel => 'ID posta nadrzędnego (opcjonalnie)';

  @override
  String get uploadDescriptionLabel => 'Opis (opcjonalnie)';

  @override
  String get uploadAsPending => 'Prześlij jako oczekujące';

  @override
  String get uploadCancelAction => 'Anuluj przesyłanie';

  @override
  String get uploadSubmitAction => 'Prześlij';

  @override
  String get uploadCanceled => 'Przesyłanie anulowano';

  @override
  String get uploadErrorNoFile => 'Nie wybrano pliku';

  @override
  String get uploadErrorFileMissing => 'Wybrany plik nie istnieje';

  @override
  String get uploadErrorFileEmpty => 'Wybrany plik jest pusty';

  @override
  String get uploadErrorFileTooLarge =>
      'Wybrany plik przekracza limit rozmiaru';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Nieobsługiwane rozszerzenie pliku: .$extension';
  }

  @override
  String get uploadErrorNoTags => 'Wymagany jest co najmniej jeden tag';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Nieprawidłowa klasyfikacja: $rating';
  }

  @override
  String get uploadErrorBadParentId => 'ID posta nadrzędnego musi być dodatnie';

  @override
  String get uploadProcessing =>
      'Przesłano — przetwarzanie będzie kontynuowane na serwerze. Stan sprawdzisz na stronie przesyłania.';

  @override
  String get taskUnhideAction => 'Pokaż (eksportuj do galerii)';

  @override
  String get taskUnhideExported => 'Pokazano i wyeksportowano do galerii';

  @override
  String get taskUnhideMissing => 'Nie znaleziono pliku w pamięci lokalnej';

  @override
  String get taskUnhideFailed => 'Eksport nie powiódł się, spróbuj ponownie';

  @override
  String get taskSelectAction => 'Zaznacz';

  @override
  String get settingsHideDownloads => 'Ukrywaj pobrane pliki przed galerią';

  @override
  String get settingsHideDownloadsOn =>
      'Pobrane pliki pozostają w prywatnej pamięci aplikacji';

  @override
  String get settingsHideDownloadsOff =>
      'Pobrane pliki są eksportowane do galerii systemowej';

  @override
  String get taskDeleteCacheTitle => 'Usuń pobieranie';

  @override
  String get taskDeleteLocalFile => 'Usuń także plik lokalny';

  @override
  String get taskUnhideExport => 'Pokaż (eksportuj do galerii)';

  @override
  String get followCategoryAll => 'Wszystkie';

  @override
  String get followCategoryPool => 'Poole';

  @override
  String get followCategorySingle => 'Artyści / Pojedyncze';

  @override
  String get followCategoryQuery => 'Zapytania tagów';

  @override
  String get downloadNotificationChannel => 'Pobieranie';

  @override
  String get downloadNotificationCompleted => 'Zakończono';

  @override
  String get downloadNotificationFailed => 'Pobieranie nie powiodło się';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Wyłącz przesuwanie w pełnoekranowym wideo';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Zapobiega przypadkowemu przełączaniu postów';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Przesuń, aby przełączyć posty';

  @override
  String get videoLockTooltip => 'Zablokuj sterowanie wideo';

  @override
  String get videoUnlockTooltip => 'Odblokuj sterowanie wideo';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Usunięto nieprawidłowe lub zduplikowane tagi: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Szkice (do $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Szkice ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Zapisz bieżący szkic';

  @override
  String get editorDraftsEmpty => 'Brak zapisanych szkiców';

  @override
  String get feedbackPromptTitle => 'Podoba Ci się aplikacja?';

  @override
  String feedbackPromptBody(String appName) {
    return 'Korzystasz z $appName już od jakiegoś czasu. Jeśli jest pomocna, rozważ dodanie gwiazdki na GitHubie.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'Opinię możesz zawsze wysłać ze strony „O aplikacji” w menu bocznym.';

  @override
  String get feedbackPromptNever => 'Nie pokazuj ponownie';

  @override
  String get feedbackPromptReportBug => 'Zgłoś błąd';

  @override
  String get feedbackPromptStar => 'Gwiazdka na GitHubie';

  @override
  String get followEditFailed => 'Nie udało się zaktualizować obserwowanych!';

  @override
  String get uploadDraftsTitle => 'Szkice przesyłania';

  @override
  String get uploadDraftsEmpty => 'Brak zapisanych szkiców';

  @override
  String uploadDraftsCount(int count, int max) {
    return 'Zapisano $count / $max szkiców';
  }

  @override
  String get uploadDraftReasonManual => 'Ręcznie';

  @override
  String get uploadDraftReasonPrecheck => 'Kontrola';

  @override
  String get uploadDraftReasonQuota => 'Limit osiągnięty';

  @override
  String get uploadDraftSavedNotice => 'Zapisano w szkicach';

  @override
  String get uploadSaveDraftAction => 'Zapisz szkic';

  @override
  String get uploadSimulateAction => 'Podgląd';

  @override
  String get uploadSimulateTitle => 'Kontrola i podgląd';

  @override
  String get uploadSimulateSubtitle =>
      'Symulacja publikacji — nic nie jest wysyłane.';

  @override
  String get uploadBackToEditAction => 'Wróć';

  @override
  String get uploadPrecheckPassed => 'Wszystkie lokalne testy zaliczone.';

  @override
  String uploadPrecheckWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ostrzeżeń',
      many: '$count ostrzeżeń',
      few: '$count ostrzeżenia',
      one: '1 ostrzeżenie',
    );
    return '$_temp0';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Tylko $count tagów (zalecane co najmniej $min).';
  }

  @override
  String get uploadWarningMissingSource => 'Brak źródła (zalecane).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'Wykryto tag DNP: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'Moje oczekujące posty';

  @override
  String get uploadPendingShortcutSubtitle => 'Szukaj user:me status:pending';

  @override
  String get uploadPendingViewAction => 'Oczekujące';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'Oczekujące: $pending / Limit: $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Limit przesyłania: brak';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Osiągnięto limit — zapisano automatycznie jako szkic.';
}
