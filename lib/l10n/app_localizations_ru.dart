// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => 'Не удалось загрузить';

  @override
  String get malformedLink =>
      'Эта ссылка сформирована неправильно и не может быть открыта.';

  @override
  String get blockedLink =>
      'Эта ссылка не является веб-ссылкой и не может быть открыта.';

  @override
  String get nothingToSeeHere => 'Здесь ничего нет';

  @override
  String get loading => 'Загрузка…';

  @override
  String get actionCancel => 'ОТМЕНА';

  @override
  String get actionContinue => 'Продолжить';

  @override
  String get actionOk => 'ОК';

  @override
  String get actionTryAgain => 'Повторить';

  @override
  String get actionDownload => 'СКАЧАТЬ';

  @override
  String get actionImport => 'ИМПОРТ';

  @override
  String get actionExport => 'ЭКСПОРТ';

  @override
  String get actionClear => 'ОЧИСТИТЬ';

  @override
  String get actionUndo => 'Вернуть';

  @override
  String get actionRestartNow => 'ПЕРЕЗАПУСТИТЬ СЕЙЧАС';

  @override
  String get failedToLoadSuggestions => 'Не удалось загрузить предложения';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => 'Прервать';

  @override
  String get actionSelectAll => 'Выбрать всё';

  @override
  String fileSavedAs(String name) {
    return 'Файл сохранён как $name';
  }

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get saveFile => 'Сохранить файл';

  @override
  String get filterTooltip => 'Фильтр';

  @override
  String get rangeInvalidFormat => 'Неверный формат';

  @override
  String get failedToInitialize => 'Не удалось инициализировать';

  @override
  String get navHome => 'Главная';

  @override
  String get navHot => 'Популярное';

  @override
  String get navRecommended => 'Рекомендации';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navFavorites => 'Избранное';

  @override
  String get navTimeline => 'Лента';

  @override
  String get navSubscriptions => 'Подписки';

  @override
  String get navBookmarks => 'Закладки';

  @override
  String get navPools => 'Пулы';

  @override
  String get navForum => 'Форум';

  @override
  String get navHistory => 'История';

  @override
  String get navTasks => 'Задачи';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navAbout => 'О приложении';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get sectionAccount => 'Аккаунт';

  @override
  String get sectionUser => 'Пользователь';

  @override
  String get sectionSecurity => 'Безопасность';

  @override
  String get sectionStorage => 'Хранилище';

  @override
  String get sectionDevelopment => 'Разработка';

  @override
  String get settingsBlacklist => 'Чёрный список';

  @override
  String get blacklistEnable => 'Включить чёрный список';

  @override
  String get blacklistEnableHint =>
      'Когда выключено, чёрный список не скрывает ничего';

  @override
  String get updaterPendingTitle => 'Загруженное обновление ещё не установлено';

  @override
  String get updaterPendingAction => 'Установить';

  @override
  String get translationQuotaExhausted =>
      'Дневная квота движка перевода исчерпана. Она восстановится сама, или выберите другой движок.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'заблокировано $count тега',
      many: 'заблокировано $count тегов',
      few: 'заблокировано $count тега',
      one: 'заблокирован $count тег',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => 'Подписки';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подписки на поиск',
      many: '$count подписок на поиск',
      few: '$count подписки на поиск',
      one: '$count подписка на поиск',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => 'История';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'посещено $count страницы',
      many: 'посещено $count страниц',
      few: 'посещено $count страницы',
      one: 'посещена $count страница',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeBlue => 'Синяя';

  @override
  String get themeSystem => 'Системная';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystemDefault => 'Как в системе';

  @override
  String get settingsHandedness => 'Рабочая рука';

  @override
  String get handRight => 'Правая рука';

  @override
  String get handLeft => 'Левая рука';

  @override
  String get settingsHandednessHint =>
      'Кнопки и быстрые действия перемещаются в зону досягаемости этой руки.';

  @override
  String get thumbnailQuality => 'Качество миниатюр';

  @override
  String get settingsQuilt => 'Вид сетки';

  @override
  String get gridTitle => 'Сетка';

  @override
  String get quiltSquare => 'квадратные плитки';

  @override
  String get quiltVertical => 'вертикально растянутые плитки';

  @override
  String get settingsPostInfo => 'Информация о постах';

  @override
  String get settingsEyeCare => 'Напоминание об отдыхе для глаз';

  @override
  String get settingsEyeCareSubtitle => 'Раз в 20 минут мигает тёмной маской';

  @override
  String get settingsRotateVideos => 'Поворачивать видео по их формату';

  @override
  String get settingsRotateVideosOnHint =>
      'Горизонтальное видео поворачивает экран при полноэкранном воспроизведении';

  @override
  String get settingsRotateVideosOffHint =>
      'Видео воспроизводится в ориентации устройства';

  @override
  String get postInfoShown => 'информация на плитках';

  @override
  String get postInfoHidden => 'только изображения';

  @override
  String get settingsDownloadLocation => 'Папка для загрузок';

  @override
  String get settingsTranslation => 'Перевод (Beta)';

  @override
  String get translationEnabled => 'Переводить посты и комментарии';

  @override
  String get translationDisclaimer =>
      'Переводы созданы машиной и могут быть неточными или неестественными. Они не заменяют оригинальный текст.';

  @override
  String get translationEnabledHint =>
      'Показывать описание и комментарии на языке приложения';

  @override
  String get settingsTranslationService => 'Движок';

  @override
  String get translationServiceGoogle => 'Встроенный движок';

  @override
  String get translationServiceCustom => 'Свой движок (совместим с OpenAI)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (бесплатно)';

  @override
  String get translationContactEmail => 'Контактный e-mail (необязательно)';

  @override
  String get translationMymemoryQuotaHint =>
      'Анонимное использование ограничено 5000 символами в день; e-mail поднимает лимит до 50000';

  @override
  String get translationServiceGlm => 'GLM (бесплатно)';

  @override
  String get translationTranslatePost => 'Перевести этот пост';

  @override
  String get translationShowOriginal => 'Показать оригинал';

  @override
  String get translationEndpoint => 'Эндпоинт';

  @override
  String get translationModel => 'Модель';

  @override
  String get translationApiKey => 'Ключ API';

  @override
  String get translationCategoryDescription => 'Описания';

  @override
  String get translationCategoryComment => 'Комментарии';

  @override
  String get translationCategoryLabel => 'Метки тегов';

  @override
  String get translationGlmKeyHint =>
      'Бесплатный ключ аккаунта Zhipu — регистрация на open.bigmodel.cn';

  @override
  String get menuSeeAll => 'Показать все';

  @override
  String get translationApiKeyOptional => 'API-ключ (необязательно)';

  @override
  String get translationRegion => 'Регион';

  @override
  String get translationFailed => 'Не удалось перевести';

  @override
  String get translationImportTitle => 'Импорт описаний тегов';

  @override
  String get translationImportDescription =>
      'Выберите JSON-файл с названиями и описаниями тегов.';

  @override
  String get translationImportButton => 'Импортировать';

  @override
  String get translationImportEmpty => 'В файле не было читаемых описаний.';

  @override
  String get translationImportTooLarge => 'Файл слишком большой для импорта';

  @override
  String translationImportDone(int count) {
    return 'Импортировано описаний: $count.';
  }

  @override
  String get settingsCacheSize => 'Размер кэша';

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
      'По умолчанию: 256 MiB на телефонах и планшетах, 1 GiB на компьютерах. Выберите размер ниже, чтобы настроить его вручную; уменьшение лимита сразу освобождает лишние записи.';

  @override
  String get settingsClearCache => 'Очистить кэш';

  @override
  String get clearCacheBody =>
      'Все кэшированные изображения и файлы будут удалены и загрузятся заново при просмотре.';

  @override
  String cacheCleared(String size) {
    return 'Освобождено $size';
  }

  @override
  String get settingsUpvoteFavorites => 'Оценивать избранное';

  @override
  String get upvoteFavoritesOn => 'плюс и в избранное';

  @override
  String get upvoteFavoritesOff => 'только в избранное';

  @override
  String get settingsVideoVolume => 'Громкость видео';

  @override
  String get videoMuted => 'без звука';

  @override
  String get videoWithSound => 'со звуком';

  @override
  String get videoSilent => 'без звука';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds с';
  }

  @override
  String get videoResSource => 'Оригинал';

  @override
  String get videoResNote =>
      'Видео доступны не во всех стандартных разрешениях; используется ближайшее к выбранному.';

  @override
  String get qualityLow => 'Низкое';

  @override
  String get qualityMedium => 'Среднее';

  @override
  String get qualityHigh => 'Высокое';

  @override
  String get settingsAutoLoadVideos => 'Предзагрузка соседних видео';

  @override
  String get autoLoadVideosOn => 'видео рядом с открытым загружаются заранее';

  @override
  String get autoLoadVideosOff => 'видео загружаются только при открытии';

  @override
  String get autoLoadVideosDialogTitle => 'Предзагружать соседние видео?';

  @override
  String get autoLoadVideosDialogBody =>
      'Открытие видео также полностью скачивает соседние. На лимитных соединениях это может расходовать много трафика.';

  @override
  String get videoQuality => 'Качество видео';

  @override
  String get videoSpeed => 'Скорость воспроизведения';

  @override
  String get videoPlayback => 'Скорость и качество воспроизведения';

  @override
  String get settingsSecureDisplay => 'Защита экрана';

  @override
  String get secureDisplayOn => 'экран защищён';

  @override
  String get secureDisplayOff => 'экран виден';

  @override
  String get settingsIncognitoKeyboard => 'Клавиатура инкогнито';

  @override
  String get enabled => 'включено';

  @override
  String get disabled => 'отключено';

  @override
  String get settingsPinLock => 'Блокировка PIN-кодом';

  @override
  String get pinEnabled => 'PIN включён';

  @override
  String get pinDisabled => 'PIN отключён';

  @override
  String get settingsBiometricLock => 'Биометрическая блокировка';

  @override
  String get biometricsEnabled => 'биометрия включена';

  @override
  String get biometricsDisabled => 'биометрия отключена';

  @override
  String get biometricsUnavailable => 'биометрическое оборудование не найдено';

  @override
  String get biometricsNotEnrolled =>
      'сканер отпечатков найден, но отпечатки ещё не добавлены';

  @override
  String get biometricsRequiresPin =>
      'сначала задайте PIN-код: биометрический замок использует его как запасной способ, если сканер откажет';

  @override
  String get settingsUpdaterBeta => 'Последние обновления';

  @override
  String get updaterBetaOn => 'Стабильные и предрелизные версии';

  @override
  String get updaterBetaOff => 'Только стабильные версии';

  @override
  String get settingsDeveloperMode => 'Режим разработчика';

  @override
  String get devOptionsShown => 'опции показаны';

  @override
  String get devOptionsHidden => 'опции скрыты';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'записано $count ошибки',
      many: 'записано $count ошибок',
      few: 'записано $count ошибки',
      one: 'записана $count ошибка',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => 'База данных';

  @override
  String get databaseExporting => 'Экспорт базы данных…';

  @override
  String get databaseExported => 'База данных успешно экспортирована';

  @override
  String get databaseExportFailed => 'Не удалось экспортировать';

  @override
  String get databaseExport => 'Экспорт';

  @override
  String get databaseImporting => 'Импорт базы данных…';

  @override
  String databaseInvalidFile(String error) {
    return 'Недопустимый файл базы данных: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return 'Не удалось импортировать: $error';
  }

  @override
  String get databaseImportTooLarge => 'Этот файл слишком велик для импорта.';

  @override
  String get databaseImportTitle => 'Импорт базы данных';

  @override
  String get databaseRestartTitle => 'Требуется перезапуск';

  @override
  String get databaseRestartBody =>
      'Чтобы применить изменения, необходимо перезапустить приложение.';

  @override
  String get databaseImport => 'Импорт';

  @override
  String get lockEnterPin => 'Введите PIN';

  @override
  String get lockEnterNewPin => 'Введите новый PIN';

  @override
  String get lockConfirmNewPin => 'Подтвердите новый PIN';

  @override
  String get lockFailedAuth => 'Не удалось пройти аутентификацию';

  @override
  String get lockPleaseAuth => 'Пройдите аутентификацию';

  @override
  String get lockRetry => 'Повторить';

  @override
  String get lockBiometricReason => 'Разблокируйте с помощью аутентификации.';

  @override
  String get lockBiometricFailure =>
      'Критический сбой биометрической аутентификации';

  @override
  String get lockWrongPin => 'Неверный PIN-код';

  @override
  String get lockPinMismatch => 'PIN-коды не совпадают';

  @override
  String lockPinCooldown(int seconds) {
    return 'Слишком много попыток, повторите через $seconds с';
  }

  @override
  String get aboutVersion => 'Версия';

  @override
  String get updaterFetching => 'Проверка обновлений…';

  @override
  String get updaterCheckFailed => 'Не удалось проверить обновления';

  @override
  String get updaterNewest => 'У вас последняя версия';

  @override
  String updaterNewer(String version) {
    return 'Доступна новая версия: $version';
  }

  @override
  String get updaterNewerHeader => 'Доступна новая версия: ';

  @override
  String get updaterInstallAction => 'Установить';

  @override
  String get updaterInstallRetry => 'Повторить установку';

  @override
  String get updaterDownloadDone => 'Загрузка проверена. Установить сейчас?';

  @override
  String get updaterDownloading => 'Загрузка новой версии…';

  @override
  String get updaterDownloadTitle => 'Загрузка обновления';

  @override
  String get aboutExperimentalPlatform => 'Экспериментальная платформа';

  @override
  String get aboutExperimentalBody =>
      'Эта платформа не поддерживается. Возможны ошибки и отсутствие некоторых функций.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => 'Сообщить о проблеме';

  @override
  String get aboutUpstream => 'Исходный проект';

  @override
  String get aboutUpstreamBody => 'Это форк приложения clragon/e1547';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => 'Форум';

  @override
  String aboutForumTopic(num id) {
    return 'Тема на e621 #$id';
  }

  @override
  String get aboutWebsite => 'Веб-сайт';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => 'Эл. почта';

  @override
  String get aboutPlaystore => 'Play Маркет';

  @override
  String get aboutDonors => 'Донатеры';

  @override
  String get aboutDonorsThanks =>
      'Спасибо, что помогаете мне продолжать разработку!';

  @override
  String get aboutDonorsFailed => 'Не удалось загрузить список донатеров';

  @override
  String get aboutDonorsNotListed => 'Нет в списке? Свяжитесь с нами!';

  @override
  String get developerUnlocked => 'Теперь вы разработчик!';

  @override
  String get databaseErrorLoading => 'Ошибка загрузки базы данных';

  @override
  String get databaseUnknownSize => 'Неизвестно';

  @override
  String get databaseExportTitle => 'Экспорт базы данных';

  @override
  String get databaseExportSubtitle => 'Сохранить резервную копию базы данных';

  @override
  String get databaseImportSubtitle =>
      'Заменить текущую базу данных импортированной';

  @override
  String get databaseImportWarning =>
      'Текущая база данных будет заменена.\nВсе данные будут потеряны. Это действие нельзя отменить!';

  @override
  String get databaseImportNewerFile =>
      'Этот файл создан более новой версией приложения и не может быть импортирован.';

  @override
  String get databaseImportSanitized =>
      'В целях безопасности сохранённые логины были удалены из импортированного файла.';

  @override
  String get databaseImportKeepLoginsTitle => 'Восстановить сохранённые входы?';

  @override
  String get databaseImportKeepLoginsBody =>
      'Этот файл был разблокирован паролем, поэтому может содержать сохранённые данные входа аккаунта, который его экспортировал. Восстановить их на этом устройстве? Без них все аккаунты из файла останутся вышедшими из системы.';

  @override
  String get databaseImportLoginsRestored =>
      'Сохранённые данные входа из зашифрованного файла были восстановлены.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return 'Внимание: в импортированном файле есть аккаунты других сайтов: $hosts';
  }

  @override
  String get databaseImportCancelled => 'Импорт отменён';

  @override
  String get postsTitle => 'Посты';

  @override
  String favoritesOf(String user) {
    return 'Избранное пользователя $user';
  }

  @override
  String get favoritesUnavailable =>
      'Избранное недоступно для анонимных пользователей';

  @override
  String get favoriteOrder => 'Порядок избранного';

  @override
  String get orderAdded => 'по порядку добавления';

  @override
  String get orderId => 'по порядку ID';

  @override
  String get menuShare => 'Поделиться';

  @override
  String get menuDownload => 'Скачать';

  @override
  String get menuBrowse => 'Открыть в браузере';

  @override
  String get menuEdit => 'Редактировать';

  @override
  String get menuComment => 'Комментировать';

  @override
  String get menuReport => 'Пожаловаться';

  @override
  String get menuFlag => 'Отметить';

  @override
  String get actionOpen => 'Открыть';

  @override
  String get actionFollow => 'Подписаться';

  @override
  String get actionUnfollow => 'Отписаться';

  @override
  String get actionMute => 'Отключить уведомления';

  @override
  String get actionNotify => 'Уведомления';

  @override
  String get actionBookmark => 'В закладки';

  @override
  String get actionUnbookmark => 'Убрать из закладок';

  @override
  String get actionBlock => 'Заблокировать';

  @override
  String get actionUnblock => 'Разблокировать';

  @override
  String get actionRemove => 'Удалить';

  @override
  String get actionAdd => 'Добавить';

  @override
  String get actionSubtract => 'Исключить';

  @override
  String get upvoted => 'вы проголосовали за этот пост';

  @override
  String get favorited => 'вы добавили этот пост в избранное';

  @override
  String get tileFollowedArtist => 'Отслеживаемый художник';

  @override
  String selectionPost(num id) {
    return 'пост #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поста',
      many: '$count постов',
      few: '$count поста',
      one: '$count пост',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => 'Нет постов';

  @override
  String get failedToLoadPosts => 'Не удалось загрузить посты';

  @override
  String get offlineBanner => 'Нет подключения. Показаны сохранённые данные.';

  @override
  String get offlineNoData => 'Нет подключения';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поста',
      many: '$count постов',
      few: '$count поста',
      one: '$count пост',
    );
    return 'Страница $page · $_temp0';
  }

  @override
  String get postListPageLimit =>
      'Достигнут лимит страниц сервера. Сузьте условия поиска.';

  @override
  String get postListJumpToPage => 'Перейти на страницу';

  @override
  String get postListJumpPageLabel => 'Номер страницы';

  @override
  String postListJumpPageRange(Object max) {
    return 'Введите номер страницы от 1 до $max';
  }

  @override
  String get loginRequiredVote => 'Вы должны войти, чтобы голосовать!';

  @override
  String get loginRequiredFavorite =>
      'Вы должны войти, чтобы добавлять в избранное!';

  @override
  String get loginRequiredEdit =>
      'Чтобы редактировать посты, необходимо войти!';

  @override
  String get loginRequiredComment =>
      'Чтобы оставлять комментарии, необходимо войти!';

  @override
  String get loginRequiredReport =>
      'Чтобы жаловаться на посты, необходимо войти!';

  @override
  String get loginRequiredFlag => 'Чтобы помечать посты, необходимо войти!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'заблокировано $count поста',
      many: 'заблокировано $count постов',
      few: 'заблокировано $count поста',
      one: 'заблокирован $count пост',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed => 'Не удалось обновить чёрный список!';

  @override
  String get blacklistAddTag => 'Добавить тег';

  @override
  String get blacklistEditTag => 'Изменить тег';

  @override
  String get denylistEntryDeleted => 'Запись чёрного списка удалена';

  @override
  String get denylistPresetAi => 'Заблокировать ИИ-контент';

  @override
  String get denylistPresetAiAdded => 'ИИ-контент заблокирован';

  @override
  String get denylistPresetAiExisting => 'В чёрном списке уже есть ИИ-теги';

  @override
  String get blacklistEmpty => 'Ваш чёрный список пуст';

  @override
  String get blacklistFilterHint => 'Фильтр чёрного списка';

  @override
  String get blacklistNoMatch => 'Нет записей, соответствующих фильтру';

  @override
  String get menuDelete => 'Удалить';

  @override
  String get filterScore => 'Оценка';

  @override
  String get filterFavoriteCount => 'Число избранных';

  @override
  String get filterSortBy => 'Сортировка';

  @override
  String get filterNew => 'Новые';

  @override
  String get filterRank => 'Ранг';

  @override
  String get filterRandom => 'Случайно';

  @override
  String get filterDefault => 'По умолчанию';

  @override
  String get filterRating => 'Рейтинг';

  @override
  String get filterSafe => 'Безопасный';

  @override
  String get filterQuestionable => 'Спорный';

  @override
  String get filterExplicit => 'Откровенный';

  @override
  String get filterAll => 'Все';

  @override
  String get filterPool => 'Пул';

  @override
  String get filterHasPool => 'Есть пул';

  @override
  String get filterChild => 'Дочерний';

  @override
  String get filterIsChildPost => 'Дочерний пост';

  @override
  String get filterParent => 'Родительский';

  @override
  String get filterIsParentPost => 'Родительский пост';

  @override
  String get filterUploadDate => 'Дата загрузки';

  @override
  String get filterLastDay => 'За сутки';

  @override
  String get filterLastWeek => 'За неделю';

  @override
  String get filterLastMonth => 'За месяц';

  @override
  String get filterLastYear => 'За год';

  @override
  String get filterStatus => 'Статус';

  @override
  String get filterActive => 'Активные';

  @override
  String get filterPending => 'На проверке';

  @override
  String get filterDeleted => 'Удалённые';

  @override
  String get filterFlagged => 'Помеченные';

  @override
  String get filterAny => 'Любой';

  @override
  String get filterFileType => 'Тип файла';

  @override
  String get filterUploader => 'Автор загрузки';

  @override
  String get filterWidth => 'Ширина';

  @override
  String get filterHeight => 'Высота';

  @override
  String get filterTagCount => 'Количество тегов';

  @override
  String get filterTrue => 'Да';

  @override
  String get filterFalse => 'Нет';

  @override
  String get filterImages => 'Изображения';

  @override
  String get filterVideos => 'Видео';

  @override
  String get filterTitleContains => 'Заголовок содержит';

  @override
  String get filterCategory => 'Категория';

  @override
  String get filterGeneral => 'Общие';

  @override
  String get filterSiteBugReports => 'Баг-репорты и запросы функций';

  @override
  String get filterTagWikiProjects => 'Проекты и вопросы по тегам/вики';

  @override
  String get filterTagAliasSuggestions =>
      'Предложения по алиасам и связям тегов';

  @override
  String get filterArtTalk => 'Обсуждение артов';

  @override
  String get filterOffTopic => 'Оффтоп';

  @override
  String get filterE621Tools => 'Инструменты и приложения e621';

  @override
  String get filterNewestFirst => 'Сначала новые';

  @override
  String get filterOldestFirst => 'Сначала старые';

  @override
  String get filterSticky => 'Закреплено';

  @override
  String get filterIsSticky => 'Закреплено';

  @override
  String get filterLocked => 'Закрыто';

  @override
  String get filterIsLocked => 'Закрыто';

  @override
  String get filterDescription => 'Описание';

  @override
  String get filterCreator => 'Создатель';

  @override
  String get filterIsActive => 'Активные';

  @override
  String get filterSeries => 'Серия';

  @override
  String get filterCollection => 'Коллекция';

  @override
  String get filterName => 'Название';

  @override
  String get filterCreated => 'Дата создания';

  @override
  String get filterUpdated => 'Дата обновления';

  @override
  String get filterPostCount => 'Количество постов';

  @override
  String postUpdateFailed(num id) {
    return 'Не удалось обновить пост #$id';
  }

  @override
  String postUpdated(num id) {
    return 'Пост #$id обновлён';
  }

  @override
  String get failedToLoadPost => 'Не удалось загрузить пост';

  @override
  String get postNotFound => 'Пост не найден';

  @override
  String get commentsTitle => 'Комментарии';

  @override
  String commentsOfPost(num postId) {
    return 'Комментарии к посту #$postId';
  }

  @override
  String get commentOrder => 'Порядок комментариев';

  @override
  String get noComments => 'Нет комментариев';

  @override
  String get failedToLoadComments => 'Не удалось загрузить комментарии';

  @override
  String commentTitle(num id) {
    return 'Комментарий #$id';
  }

  @override
  String get failedToLoadComment => 'Не удалось загрузить комментарий';

  @override
  String get commentNotFound => 'Комментарий не найден';

  @override
  String commentEditorTitle(num postId) {
    return 'Комментарий к посту #$postId';
  }

  @override
  String get commentSendFailed => 'Не удалось отправить комментарий!';

  @override
  String get commentSent => 'Комментарий отправлен!';

  @override
  String get commentHidden => 'Этот комментарий скрыт';

  @override
  String commentUpvoteFailed(num id) {
    return 'Не удалось повысить оценку комментария #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return 'Не удалось понизить оценку комментария #$id';
  }

  @override
  String get commentLoginRequiredEdit =>
      'Чтобы редактировать комментарии, необходимо войти!';

  @override
  String get commentLoginRequiredReply =>
      'Чтобы отвечать на комментарии, необходимо войти!';

  @override
  String get commentLoginRequiredReport =>
      'Чтобы жаловаться на комментарии, необходимо войти!';

  @override
  String commentCopiedId(num id) {
    return 'Скопирован ID комментария #$id';
  }

  @override
  String get warningUserWarned =>
      'Пользователь получил предупреждение за это сообщение';

  @override
  String get warningUserRecorded =>
      'Пользователь получил запись за это сообщение';

  @override
  String get warningUserBanned => 'Пользователь забанен за это сообщение';

  @override
  String get repliesTitle => 'Ответы';

  @override
  String get replyOrder => 'Порядок ответов';

  @override
  String replyTitle(num id) {
    return 'Ответ #$id';
  }

  @override
  String get failedToLoadReply => 'Не удалось загрузить ответ';

  @override
  String get replyNotFound => 'Ответ не найден';

  @override
  String replyEditorTitle(num topicId) {
    return 'Ответ в теме #$topicId';
  }

  @override
  String get replySendFailed => 'Не удалось отправить ответ!';

  @override
  String get replySent => 'Ответ отправлен!';

  @override
  String get replyHidden => 'Этот ответ скрыт';

  @override
  String get replyLoginRequiredEdit =>
      'Чтобы редактировать ответы, необходимо войти!';

  @override
  String get replyLoginRequiredReply => 'Чтобы отвечать, необходимо войти!';

  @override
  String get replyLoginRequiredReport =>
      'Чтобы жаловаться на ответы, необходимо войти!';

  @override
  String replyCopiedId(num id) {
    return 'Скопирован ID ответа #$id';
  }

  @override
  String get menuReply => 'Ответить';

  @override
  String get menuCopyId => 'Копировать ID';

  @override
  String get menuRefresh => 'Обновить';

  @override
  String get actionCopy => 'Копировать';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionShow => 'Показать';

  @override
  String get actionHide => 'Скрыть';

  @override
  String get actionCannotBeUndone => 'Это действие нельзя отменить.';

  @override
  String get info => 'Информация';

  @override
  String wikiTitle(String idOrTitle) {
    return 'Вики $idOrTitle';
  }

  @override
  String get failedToLoadWiki => 'Не удалось загрузить вики';

  @override
  String get wikiNotFound => 'Вики не найдено';

  @override
  String wikiCopiedId(num id) {
    return 'Скопирован ID вики #$id';
  }

  @override
  String get wikiInfoId => 'ID';

  @override
  String get wikiInfoAlias => 'алиас';

  @override
  String get wikiInfoCreated => 'создано';

  @override
  String get wikiInfoUpdated => 'обновлено';

  @override
  String get wikiInfoLocked => 'заблокировано';

  @override
  String get wikiInfoYes => 'да';

  @override
  String get wikiInfoNo => 'нет';

  @override
  String get userSectionAbout => 'Обзор';

  @override
  String get userSectionInfo => 'Информация';

  @override
  String userTitle(String idOrName) {
    return 'Пользователь $idOrName';
  }

  @override
  String get failedToLoadUser => 'Не удалось загрузить пользователя';

  @override
  String get userNotFound => 'Пользователь не найден';

  @override
  String get userComission => 'Коммишены';

  @override
  String get userId => 'ID';

  @override
  String get userJoined => 'дата регистрации';

  @override
  String get userRank => 'ранг';

  @override
  String get userPosts => 'посты';

  @override
  String get userEdits => 'правки';

  @override
  String get userStatus => 'статус';

  @override
  String get userPermissions => 'права';

  @override
  String get userFeedback => 'отзывы';

  @override
  String get userUploadSlots => 'слоты загрузки';

  @override
  String get userUploadKarma => 'карма загрузок';

  @override
  String get userNoteEdits => 'правки заметок';

  @override
  String get userWikiEdits => 'правки вики';

  @override
  String get userArtistEdits => 'правки артистов';

  @override
  String get userPoolEdits => 'правки пулов';

  @override
  String get userFavorites => 'избранное';

  @override
  String get userComments => 'комментарии';

  @override
  String get userForum => 'форум';

  @override
  String userCopiedId(num id) {
    return 'Скопирован ID пользователя #$id';
  }

  @override
  String get logsTitle => 'Логи';

  @override
  String logsTitleDate(String date) {
    return 'Логи — $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лога',
      many: '$count логов',
      few: '$count лога',
      one: '$count лог',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла логов',
      many: '$count файлов логов',
      few: '$count файла логов',
      one: '$count файл логов',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => 'Уровни';

  @override
  String get logsRecording => 'Запись';

  @override
  String get logsVerbose => 'Детализация';

  @override
  String get logsVerboseAll => 'записываются все уровни';

  @override
  String logsVerboseMinimum(String level) {
    return '$level и выше';
  }

  @override
  String get logFilesTitle => 'Файлы логов';

  @override
  String get failedToLoadLogFiles => 'Не удалось загрузить файлы логов!';

  @override
  String get noLogFiles => 'Нет доступных файлов логов!';

  @override
  String get logsLive => 'В реальном времени';

  @override
  String get noLogs => 'Нет логов';

  @override
  String get failedToReadLog => 'Не удалось прочитать лог';

  @override
  String get noErrorsLogged => 'Ошибок не записано';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ошибки',
      many: '$count ошибок',
      few: '$count ошибки',
      one: '$count ошибка',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => 'Все логи';

  @override
  String get logsDismissAll => 'Скрыть все';

  @override
  String logsDeleteTitle(num count) {
    return 'Удалить файлы логов ($count)?';
  }

  @override
  String get identityAccounts => 'Аккаунты';

  @override
  String get identityAdd => 'Добавить аккаунт';

  @override
  String get identityEdit => 'Изменить аккаунт';

  @override
  String get identityRemoveTitle => 'Удалить аккаунт?';

  @override
  String get identityRemoveBody =>
      'Все его данные будут удалены безвозвратно, включая историю и подписки.';

  @override
  String get identityAnonymous => 'Аноним';

  @override
  String get identityCredentialsRejected =>
      'Сайт отклонил эти учётные данные. Проверьте имя пользователя и API-ключ.';

  @override
  String get identityVerifyUnreachable =>
      'Не удалось связаться с сайтом для проверки учётных данных.';

  @override
  String get identityDuplicate =>
      'У вас уже есть аккаунт с этим сайтом и именем пользователя.';

  @override
  String identityLoginFailed(String reason) {
    return 'Не удалось войти.\n$reason';
  }

  @override
  String get identityLoginCheckDetails =>
      'Проверьте сетевое подключение и данные для входа';

  @override
  String get identitySite => 'Сайт';

  @override
  String get identityHostRequired => 'Укажите URL сайта.';

  @override
  String get identityHostInvalid => 'Недопустимый URL сайта';

  @override
  String get identityHostReadOnly =>
      'Сайт нельзя изменить. Чтобы использовать другой, добавьте новый аккаунт.';

  @override
  String get identityUsernameLabel => 'Имя пользователя';

  @override
  String get identityUsernameRequired => 'Укажите имя пользователя.';

  @override
  String get identityApikeyLabel => 'API-ключ';

  @override
  String get identityApikeyHelp => 'Где найти мой API-ключ?';

  @override
  String get identityApikeyRequired =>
      'Необходимо указать API-ключ.\nнапример 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'API-ключ — это последовательность из 24 или 32 символов латинских букв и цифр\nнапример 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => 'Нет аккаунта? Зарегистрируйтесь здесь';

  @override
  String get identityHostHint =>
      'Сайт, на котором находятся ваш аккаунт и посты.';

  @override
  String get identityInsecureHostBody =>
      'Этот адрес использует http://, поэтому имя пользователя и ключ API идут по сети без шифрования. Любой в той же сети сможет их прочитать. Продолжайте только в доверенных сетях.';

  @override
  String get identityInsecureHostTitle => 'Продолжить с незащищённым сайтом?';

  @override
  String get identitySignIn => 'Войти';

  @override
  String get identityGuest => 'Гость';

  @override
  String get identityLogin => 'Войти';

  @override
  String get identityBrowseAnonymously => 'Анонимный просмотр';

  @override
  String identityConnecting(String host, String username) {
    return 'Подключение к $host как $username…';
  }

  @override
  String identityActivateFailed(Object error) {
    return 'Не удалось активировать аккаунт: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return 'Не удалось активировать настройки: $error';
  }

  @override
  String get failedToLoadIdentities => 'Не удалось загрузить аккаунты';

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingNext => 'Далее';

  @override
  String onboardingWelcomeTitle(String app) {
    return 'Добро пожаловать в $app';
  }

  @override
  String get onboardingWelcomeBody => 'Продвинутый booru-браузер.';

  @override
  String get onboardingThemeTitle => 'Выберите внешний вид';

  @override
  String get onboardingThemeBody =>
      'Попробуйте разные варианты. Позже их всегда можно изменить.';

  @override
  String get onboardingQualityTitle => 'Настройте медиа';

  @override
  String get onboardingQualityBody =>
      'Выберите, насколько тяжёлыми будут видео и миниатюры. Позже это можно изменить в настройках.';

  @override
  String get onboardingLoginTitle => 'Подключите аккаунт';

  @override
  String get onboardingLanguageTitle => 'Выберите язык';

  @override
  String get followAddToSubscriptions => 'Добавить в подписки';

  @override
  String get followNoSubscriptions => 'Нет подписок';

  @override
  String get followFailedToLoadSubscriptions => 'Не удалось загрузить подписки';

  @override
  String get followAddToBookmarks => 'Добавить в закладки';

  @override
  String get followNoBookmarks => 'Нет закладок';

  @override
  String get followFailedToLoadBookmarks => 'Не удалось загрузить закладки';

  @override
  String get followUnseenPosts => 'непрочитанные посты';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'отметить $count поста как прочитанные',
      many: 'отметить $count постов как прочитанные',
      few: 'отметить $count поста как прочитанные',
      one: 'отметить $count пост как прочитанный',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => 'нет непрочитанных постов';

  @override
  String get followShowUnseenFirst => 'сначала непрочитанные';

  @override
  String get followFilteringUnseen => 'показаны только непрочитанные';

  @override
  String get followAllPostsShown => 'показаны все посты';

  @override
  String get followForceSync => 'Принудительная синхронизация';

  @override
  String get followSyncAllFollows => 'синхронизировать все подписки';

  @override
  String followSyncingFollows(String progress) {
    return 'синхронизация подписок… $progress';
  }

  @override
  String get followEditorTitle => 'Редактировать подписки';

  @override
  String get followSubscribe => 'Подписаться';

  @override
  String get followEditPrompt => 'Редактировать подписку';

  @override
  String get followTitlePrompt => 'Название подписки';

  @override
  String get followMarkAsRead => 'Отметить как прочитанное';

  @override
  String get followDisableNotifications => 'Отключить уведомления';

  @override
  String get followEnableNotifications => 'Включить уведомления';

  @override
  String get followRename => 'Переименовать';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label: $count новых постов',
      many: '$label: $count новых постов',
      few: '$label: $count новых поста',
      one: '$label: $count новый пост',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подписки',
      many: '$count подписок',
      few: '$count подписки',
      one: '$count подписка',
    );
    return '$_temp0';
  }

  @override
  String followAlias(String? alias) {
    return 'алиас $alias';
  }

  @override
  String historySelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи истории удалены',
      many: '$count записей истории удалены',
      few: '$count записи истории удалены',
      one: 'Запись истории удалена',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => 'Очистить историю';

  @override
  String get historyClearSubtitle => 'Удалить все записи';

  @override
  String get historyClearConfirm => 'Очистить историю?';

  @override
  String get historyClearConfirmBody =>
      'Все записи истории будут удалены безвозвратно. Это действие нельзя отменить.';

  @override
  String get historyClearAction => 'Очистить';

  @override
  String get historyLimit => 'Ограничение истории';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return 'При включении ограничения истории все записи сверх $amount и все записи старше $months месяцев удаляются автоматически.';
  }

  @override
  String get historyLimitTitle => 'Ограничить историю';

  @override
  String historyLimitOn(String amount, num months) {
    return 'Сохраняются записи не старше $months месяцев и не более $amount записей.';
  }

  @override
  String get historyLimitOff => 'история не ограничена';

  @override
  String get historyEntries => 'Записи';

  @override
  String get historyType => 'Тип';

  @override
  String get historyItems => 'Просмотры';

  @override
  String get historySearches => 'Поиски';

  @override
  String get historyWikis => 'Вики';

  @override
  String get historyUsers => 'Пользователи';

  @override
  String get historyEmpty => 'История пуста';

  @override
  String get historyFailedToLoad => 'Не удалось загрузить историю';

  @override
  String get historyNoDescription => 'нет описания';

  @override
  String get historyHotPosts => 'Популярные посты';

  @override
  String historyLinkPost(num id) {
    return 'Пост #$id';
  }

  @override
  String historyLinkUser(num id) {
    return 'Пользователь #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return 'Вики #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return 'Пользователь $id';
  }

  @override
  String historyLinkWikiByName(String id) {
    return 'Вики $id';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type - $query';
  }

  @override
  String get historyWiki => 'Вики';

  @override
  String get poolEmpty => 'Нет пулов';

  @override
  String get poolFailedToLoadPools => 'Не удалось загрузить пулы';

  @override
  String get poolTitle => 'Название пула';

  @override
  String get poolInfoPosts => 'посты';

  @override
  String get poolInfoId => 'ID';

  @override
  String get poolInfoActivity => 'активность';

  @override
  String get poolInfoActive => 'активен';

  @override
  String get poolInfoInactive => 'неактивен';

  @override
  String get poolInfoCreated => 'создан';

  @override
  String get poolInfoUpdated => 'обновлён';

  @override
  String poolCopiedId(num id) {
    return 'Скопирован ID пула #$id';
  }

  @override
  String poolLink(num id) {
    return 'Пул #$id';
  }

  @override
  String get poolFailedToLoadPool => 'Не удалось загрузить пул';

  @override
  String get poolNotFound => 'Пул не найден';

  @override
  String get poolOrder => 'Порядок пула';

  @override
  String get poolOldestFirst => 'Сначала старые';

  @override
  String get poolNewestFirst => 'Сначала новые';

  @override
  String get poolReaderMode => 'Режим чтения пула';

  @override
  String get poolReaderLargeImages => 'большие изображения';

  @override
  String get poolReaderNormalGrid => 'обычная сетка';

  @override
  String get topicsTitle => 'Темы';

  @override
  String get topicHideTagEdits => 'Скрыть правки тегов';

  @override
  String get topicTagEditsHidden => 'скрыты';

  @override
  String get topicTagEditsVisible => 'видны';

  @override
  String topicLink(num id) {
    return 'Тема #$id';
  }

  @override
  String get topicFailedToLoadTopic => 'Не удалось загрузить тему';

  @override
  String get topicNotFound => 'Тема не найдена';

  @override
  String get topicEmpty => 'Нет тем';

  @override
  String get topicFailedToLoadTopics => 'Не удалось загрузить темы';

  @override
  String get topicInfoReplies => 'ответы';

  @override
  String get topicInfoId => 'ID';

  @override
  String topicCopiedId(num id) {
    return 'Скопирован ID темы #$id';
  }

  @override
  String get topicInfoLocked => 'закрыта';

  @override
  String get topicInfoYes => 'да';

  @override
  String get topicInfoNo => 'нет';

  @override
  String get topicInfoCreated => 'создана';

  @override
  String get topicInfoUpdated => 'обновлена';

  @override
  String get filterTags => 'Теги';

  @override
  String get loginRequired => 'Для этого действия необходимо войти.';

  @override
  String get actionChooseIdentity => 'Выбрать аккаунт';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String detailCommentsButton(num count) {
    return 'Комментарии ($count)';
  }

  @override
  String get detailFile => 'Файл';

  @override
  String get detailSources => 'Источники';

  @override
  String get detailNoSources => 'нет источников';

  @override
  String get detailChildren => 'Дочерние';

  @override
  String get detailDeletion => 'Причина удаления';

  @override
  String get detailBlacklisted => 'В чёрном списке';

  @override
  String get detailNoArtist => 'без художника';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поста',
      many: '$count постов',
      few: '$count поста',
      one: '$count пост',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return 'Скопирован ID поста #$id';
  }

  @override
  String postUpvoteFailed(num id) {
    return 'Не удалось повысить оценку поста #$id';
  }

  @override
  String postDownvoteFailed(num id) {
    return 'Не удалось понизить оценку поста #$id';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return 'Не удалось добавить пост #$id в избранное';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return 'Не удалось убрать пост #$id из избранного';
  }

  @override
  String get editorSection => 'Раздел';

  @override
  String get editorQuote => 'Цитата';

  @override
  String get editorCode => 'Код';

  @override
  String get editorSpoiler => 'Спойлер';

  @override
  String get editorBold => 'Жирный';

  @override
  String get editorItalic => 'Курсив';

  @override
  String get editorUnderlined => 'Подчёркнутый';

  @override
  String get editorStrikethrough => 'Зачёркнутый';

  @override
  String get editorPreviewPlaceholder => 'Здесь будет ваш текст';

  @override
  String get editorWrite => 'Написать';

  @override
  String get editorPreview => 'Предпросмотр';

  @override
  String get editorTypeHere => 'Введите здесь…';

  @override
  String get tagNoTags => 'нет тегов';

  @override
  String get tagFailedToLoadTags => 'Не удалось загрузить теги';

  @override
  String get tagUnableToRetrieveWiki => 'не удалось получить вики-запись';

  @override
  String get tagNoWikiEntry => 'нет вики-записи';

  @override
  String get tagCategoryGeneral => 'Общие';

  @override
  String get tagCategorySpecies => 'Виды';

  @override
  String get tagCategoryCharacter => 'Персонажи';

  @override
  String get tagCategoryCopyright => 'Копирайт';

  @override
  String get tagCategoryMeta => 'Мета';

  @override
  String get tagCategoryLore => 'Лор';

  @override
  String get tagCategoryArtist => 'Художники';

  @override
  String get tagCategoryContributor => 'Контрибьюторы';

  @override
  String get tagCategoryInvalid => 'Неверные';

  @override
  String editDescriptionTitle(num postId) {
    return 'Описание поста #$postId';
  }

  @override
  String get editDescriptionHint => 'Введите описание поста…';

  @override
  String get editInvalidNumber => 'Неверный формат числа';

  @override
  String get editInvalidParent => 'Неверный родительский пост';

  @override
  String get editParentIdLabel => 'ID родителя (необязательно)';

  @override
  String get editParentIdHint => 'ID родительского поста';

  @override
  String get editReasonLabel => 'Причина правки (необязательно)';

  @override
  String get editReasonHint => 'Зачем вы редактируете этот пост?';

  @override
  String editSourcesTitle(num postId) {
    return 'Источники поста #$postId';
  }

  @override
  String get editTagsHint => 'теги через пробел';

  @override
  String editTagPreviewFailed(String error) {
    return 'Ошибка загрузки предпросмотра тега: $error';
  }

  @override
  String get editTagStatusNew => 'новый';

  @override
  String get editTagStatusInvalid => 'неверный';

  @override
  String get editTagStatusEmpty => 'пустой';

  @override
  String get editTagStatusUnderused => 'редко используемый';

  @override
  String reportCommentSuccess(num id) {
    return 'Отправлена жалоба на комментарий #$id';
  }

  @override
  String reportCommentFailed(num id) {
    return 'Не удалось отправить жалобу на комментарий #$id';
  }

  @override
  String reportReplySuccess(num id) {
    return 'Отправлена жалоба на ответ #$id';
  }

  @override
  String reportReplyFailed(num id) {
    return 'Не удалось отправить жалобу на ответ #$id';
  }

  @override
  String reportUserSuccess(num id) {
    return 'Отправлена жалоба на пользователя #$id';
  }

  @override
  String reportUserFailed(num id) {
    return 'Не удалось отправить жалобу на пользователя #$id';
  }

  @override
  String reportPostSuccess(num id) {
    return 'Отправлена жалоба на пост #$id';
  }

  @override
  String reportPostFailed(num id) {
    return 'Не удалось отправить жалобу на пост #$id';
  }

  @override
  String get reportTypeRequired => 'Тип не может быть пустым';

  @override
  String get reportReason => 'Причина';

  @override
  String get reportReasonRequired => 'Причина не может быть пустой';

  @override
  String get reportSubmitted => 'Жалоба отправлена';

  @override
  String get reportSubmitFailed => 'Не удалось отправить жалобу';

  @override
  String get reportTypeRating => 'Злоупотребление рейтингом';

  @override
  String get reportTypeFile => 'Вредоносный файл';

  @override
  String get reportTypeSource => 'Вредоносный источник';

  @override
  String get reportTypeDescription => 'Злоупотребление описанием';

  @override
  String get reportTypeNote => 'Злоупотребление заметками';

  @override
  String get reportTypeTagging => 'Злоупотребление тегами';

  @override
  String get reportTypeRatingBody => 'Рейтинг этой работы указан неверно.';

  @override
  String get reportTypeFileBody =>
      'Файл содержит вредоносный код или скрытый архив с файлами. Это не о содержании самого изображения.';

  @override
  String get reportTypeSourceBody =>
      'Один или несколько указанных источников ведут на вредоносные страницы или платный контент.';

  @override
  String get reportTypeDescriptionBody =>
      'Описание содержит вредоносный контент или было изменено с добавлением оскорбительных материалов.';

  @override
  String get reportTypeNoteBody =>
      'Заметки на этом посте неверны, носят оскорбительный характер или иным образом недопустимы.';

  @override
  String get reportTypeTaggingBody =>
      'Один или несколько тегов на этом посту недействительны, либо один или несколько действительных тегов были удалены.';

  @override
  String flagPostSuccess(num id) {
    return 'Пост #$id отмечен';
  }

  @override
  String flagPostFailed(num id) {
    return 'Не удалось отметить пост #$id';
  }

  @override
  String get flagParentId => 'ID родителя';

  @override
  String get flagParentIdRequired => 'ID родителя не может быть пустым';

  @override
  String get flagParentIdInvalid => 'ID родителя должен быть числом';

  @override
  String get flagTypeUploadingGuidelines =>
      'Не соответствует правилам загрузки';

  @override
  String get flagTypeYoungHuman =>
      'Молодой человекоподобный персонаж в откровенной ситуации';

  @override
  String get flagTypeDnpArtist =>
      'Художник этого поста внесён в список запрещённых к публикации';

  @override
  String get flagTypePayContent =>
      'Контент с платных сайтов, коммерческий или подписной контент';

  @override
  String get flagTypeTrace => 'Калька работы другого художника';

  @override
  String get flagTypePreviouslyDeleted => 'Ранее удалён';

  @override
  String get flagTypeRealPorn => 'Порнография с реальными людьми';

  @override
  String get flagTypeCorrupt => 'Файл повреждён или не воспроизводится';

  @override
  String get flagTypeInferior => 'Дубликат или худшая версия другого поста';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      'Этот пост не соответствует стандартам сайта — будь то художественная ценность, качество изображения, релевантность или что-то ещё.\nИмейте в виду: личные предпочтения здесь роли не играют. Если вам не нравится содержание поста, просто [[e621:blacklist|занесите его в чёрный список]].';

  @override
  String get flagTypeYoungHumanBody =>
      'Посты с человеческими и человекоподобными персонажами в сексуальном или откровенно обнажённом виде на этом сайте недопустимы.';

  @override
  String get flagTypeDnpArtistBody =>
      'Некоторые художники попросили не публиковать их работы на этом сайте и получили статус [[avoid_posting|Не публиковать]].\nИногда этот статус выдаётся с условиями; подробнее см. [[conditional_dnp]]';

  @override
  String get flagTypePayContentBody =>
      'Мы не размещаем контент платных сайтов или коммерческий контент любого рода. Сюда входят утечки с Patreon, репосты с пиратских сайтов и т.п.';

  @override
  String get flagTypeTraceBody =>
      'Кальки работ других художников на этом сайте не принимаются. Ссылаться на что-то — нормально, но прямое копирование чужой работы — нет.\nПожалуйста, оставьте больше информации в комментариях или просто укажите оригинал родительским постом, если он есть на этом сайте.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      'Посты обычно удаляют не просто так, и повторная загрузка удалённого контента недопустима.\nПожалуйста, оставьте больше информации в комментариях или укажите оригинальный пост родительским для этого.';

  @override
  String get flagTypeRealPornBody =>
      'Посты с порнографией с реальными людьми на этом сайте недопустимы. Без исключений.\nОбратите внимание: изображения с неэротическими фотографиями допустимы.';

  @override
  String get flagTypeCorruptBody =>
      'Что-то в этом посте работает не так. Возможно, это сломанное видео или повреждённое изображение.\nВ любом случае, чтобы избежать путаницы, опишите ситуацию в комментариях.';

  @override
  String get flagTypeInferiorBody =>
      'Более качественная версия этого поста уже есть на сайте.\nЭто может быть изображение лучшего качества (больше, меньше сжатия), но также и «исправленные» версии, где художник учёл визуальные ошибки.\nОбратите внимание: правки и альтернативные версии не относятся к этой категории.';

  @override
  String get taskCancelAll => 'Отменить все';

  @override
  String get taskClearDone => 'Очистить завершённые';

  @override
  String get taskClearSelection => 'Снять выделение';

  @override
  String get taskCancel => 'Отменить';

  @override
  String get taskDismiss => 'Убрать';

  @override
  String get taskNoTasks => 'Нет задач';

  @override
  String get taskFailedToLoadTasks => 'Не удалось загрузить задачи';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи',
      many: '$count задач',
      few: '$count задачи',
      one: '$count задача',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => 'Загрузка';

  @override
  String get taskTabLocal => 'Локально';

  @override
  String get taskGroupCanceled => 'Отменено';

  @override
  String get taskLocalEmpty =>
      'Завершённые загрузки хранят здесь копию для быстрого доступа';

  @override
  String get taskLocalMissing => 'Файл в кэше больше не найден';

  @override
  String get taskClearLocal => 'Очистить локальный кэш';

  @override
  String get taskShareCache => 'Поделиться';

  @override
  String get taskDeleteCache => 'Удалить';

  @override
  String get taskGroupActive => 'Активные';

  @override
  String get taskGroupFailed => 'Неудачные';

  @override
  String get taskActionDownload => 'скачивание';

  @override
  String get taskActionFavorite => 'добавление в избранное';

  @override
  String get taskActionUnfavorite => 'удаление из избранного';

  @override
  String get taskDownloadRunning => 'скачивание';

  @override
  String get taskFavoriteRunning => 'добавление в избранное';

  @override
  String get taskUnfavoriteRunning => 'удаление из избранного';

  @override
  String get taskDownloadCompleted => 'скачано';

  @override
  String get taskFavoriteCompleted => 'добавлено в избранное';

  @override
  String get taskUnfavoriteCompleted => 'убрано из избранного';

  @override
  String taskQueuedTo(String action) {
    return '$action в очереди';
  }

  @override
  String taskFailedTo(String action) {
    return '$action не удалось';
  }

  @override
  String taskCanceledAction(String action) {
    return '$action отменено';
  }

  @override
  String taskTileTitle(String label, num id) {
    return 'Пост #$id: $label';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новых поста!',
      many: '$count новых постов!',
      few: '$count новых поста!',
      one: '$count новый пост!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => 'Новые посты!';

  @override
  String get followNotificationHiddenBody =>
      'В ваших отслеживаемых тегах есть новые посты.';

  @override
  String get followHideNotificationContent => 'Скрывать содержимое уведомлений';

  @override
  String get followHideNotificationContentHint =>
      'Заголовки, превью и миниатюры уведомлений скрыты';

  @override
  String get notificationStaleIdentity =>
      'Это уведомление принадлежит аккаунту, которого больше нет на этом устройстве.';

  @override
  String get followChannelName => 'Подписки на теги';

  @override
  String get followChannelDescription =>
      'Уведомления о тегах, на которые вы подписаны';

  @override
  String get hostUnavailableTitle => 'Сайт недоступен';

  @override
  String hostUnavailableBody(String host) {
    return 'Похоже, $host недоступен!';
  }

  @override
  String get hostUnavailableResolveHint =>
      'Решите проблему в открывшемся окне браузера.\n\nCookie от CAPTCHA Cloudflare будут сохранены.';

  @override
  String get hostUnavailableResolve => 'Решить';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\nПодождите, пока $host решит проблему со своей стороны.';
  }

  @override
  String get downloadChooseFolder => 'Выберите папку';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return 'Медиатека не поддерживает файлы $format; этот файл нельзя сохранить';
  }

  @override
  String get searchFilterTitle => 'Фильтры';

  @override
  String get searchFilterQueryLabel => 'Текущий запрос:';

  @override
  String get filterSectionSort => 'Сортировка';

  @override
  String get filterSectionContent => 'Содержимое';

  @override
  String get filterSectionTime => 'Время и статус';

  @override
  String get filterSectionMedia => 'Медиа';

  @override
  String get filterSectionOther => 'Прочее';

  @override
  String get searchFilterReset => 'Сбросить фильтры';

  @override
  String get dtextParsingFailed => 'Не удалось разобрать DText';

  @override
  String get filteredShow => 'Показать';

  @override
  String get filteredHide => 'Скрыть';

  @override
  String get selectOptions => 'Выберите варианты...';

  @override
  String get databaseNotE1547 => 'Этот файл не является базой данных e1547.';

  @override
  String get adultGateTitle => 'Небольшая проверка';

  @override
  String get adultGateBody =>
      'Это приложение ведёт прямиком в e621 и открытое для всех возрастов зеркало e926 — художественное сообщество строго для взрослых. Подтвердите, что достигли совершеннолетия там, где живёте. Мы вам верим, а вот юристы — не совсем.';

  @override
  String get adultGateConfirm => 'Конечно — мне 18 или больше';

  @override
  String get adultGateDeny => 'Вернуться обратно';

  @override
  String get databaseExportPasswordLabel => 'Пароль (необязательно)';

  @override
  String get databaseExportPasswordHint =>
      'Шифрует файл экспорта. Оставьте пустым, чтобы экспортировать без шифрования.';

  @override
  String get databaseImportEncryptedTitle => 'Зашифрованная база данных';

  @override
  String get databaseImportPasswordLabel => 'Пароль';

  @override
  String get databaseImportWrongPassword =>
      'Неверный пароль или файл повреждён.';

  @override
  String get actionUnlock => 'РАЗБЛОКИРОВАТЬ';

  @override
  String get editorDiscardTitle => 'Отменить изменения?';

  @override
  String get editorDiscardBody => 'Ваши изменения не были отправлены.';

  @override
  String get editorDiscardConfirm => 'Отменить';

  @override
  String get editorContinueEditing => 'Продолжить редактирование';

  @override
  String postListGoingToPage(num page) {
    return 'Переход на страницу $page';
  }

  @override
  String get actionRetry => 'Повторить';

  @override
  String get selectionQueueDownloadsFailed =>
      'Не удалось добавить задачи загрузки';

  @override
  String get selectionQueueFavoritesFailed =>
      'Не удалось добавить задачи в избранное';

  @override
  String get taskBubbleDone => 'Готово';

  @override
  String get taskBubbleCanceled => 'Отменено';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return 'выполнено: $completed, с ошибкой: $failed';
  }

  @override
  String get taskBubbleSaving => 'Сохранение';

  @override
  String get taskBubbleWorking => 'Выполняется';

  @override
  String taskFailureRetention(int days) {
    return 'Неудачные задачи хранятся $days дней, после чего удаляются.';
  }

  @override
  String get taskErrorHintDirectory =>
      'Папка сохранения отсутствует или доступна только для чтения. Выберите папку загрузки заново.';

  @override
  String get taskErrorHintAuth =>
      'Сервер отклонил эту учётную запись. Проверьте вход и повторите попытку.';

  @override
  String get taskErrorHintNetwork =>
      'Передача не удалась. Повторите, когда сеть восстановится.';

  @override
  String get taskErrorHintSaving =>
      'Не удалось сохранить в галерею. Проверьте свободное место и повторите попытку.';

  @override
  String get taskErrorHintUnknown =>
      'Эта задача не удалась. Повторите попытку или откройте подробности.';

  @override
  String get adultGateDeniedBody =>
      'Это приложение открывается только для взрослых. Без подтверждения совершеннолетия дальше пройти нельзя.';

  @override
  String get refreshCompleted => 'Завершено';

  @override
  String get refreshFailed => 'Не удалось обновить';

  @override
  String get settingsSwipeToClose => 'Смахните, чтобы закрыть';

  @override
  String get swipeToCloseOn => 'потяните вниз, чтобы закрыть';

  @override
  String get swipeToCloseOff => 'кнопки и жест назад';

  @override
  String get postDeleted => 'Пост был удалён';

  @override
  String get postUnavailable => 'Пост недоступен';

  @override
  String postUnsupportedFiles(Object ext) {
    return 'Файлы $ext не поддерживаются';
  }

  @override
  String get postUnsupportedOpen => 'Открыть';

  @override
  String get thumbnailSize => 'Размер карточки';

  @override
  String get tileSmall => 'Маленький';

  @override
  String get tileMedium => 'Средний';

  @override
  String get tileLarge => 'Большой';

  @override
  String get settingsLayoutMirror => 'Зеркальная разметка';

  @override
  String get settingsLayoutMirrorHint =>
      'Отражает всю разметку в сторону предпочтительной руки. Текст по-прежнему читается в своём направлении.';

  @override
  String get gridDensity => 'Плотность сетки';

  @override
  String get gridDensityAuto => 'Авто';

  @override
  String get gridDensityDense => 'Плотно';

  @override
  String get gridDensityLoose => 'Свободно';

  @override
  String get duplicateDownloadTitle => 'Уже загружено';

  @override
  String duplicateDownloadBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'их',
      one: 'её',
    );
    return '$count из выбранных работ уже загружались. Загрузить $_temp0 снова?';
  }

  @override
  String get duplicateDownloadDontAsk => 'Больше не спрашивать';

  @override
  String get databaseExportBody =>
      'Выберите, что включить в резервную копию. Данные входа передаются только в зашифрованном файле.';

  @override
  String get databaseExportKeepLogins => 'Данные входа и API-ключи';

  @override
  String get databaseExportKeepLoginsHint =>
      'Только внутри зашифрованного файла';

  @override
  String get databaseExportKeepHistory => 'История';

  @override
  String get databaseExportKeepFollows => 'Подписки';

  @override
  String get databaseExportLoginsNeedPassword =>
      'Для данных входа нужен пароль шифрования';

  @override
  String get databaseExportPasswordTooShort =>
      'Пароль должен содержать минимум 4 символа';

  @override
  String get poolsTitle => 'Пулы';

  @override
  String get translationTranslating => 'Перевод…';

  @override
  String get updaterInstalling => 'Запуск установщика…';

  @override
  String get updaterDownloadRetry => 'Повторить';

  @override
  String get updaterDownloadConnecting => 'Подключение…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received из $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return 'Размер загрузки: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      'Системный установщик принял эстафету — завершите обновление там.';

  @override
  String get updaterErrorDigest =>
      'Загрузка не совпадает с контрольной суммой. Она могла повредиться в пути — попробуйте ещё раз.';

  @override
  String get updaterErrorDownload => 'Не удалось скачать.';

  @override
  String get updaterErrorNetwork => 'Сеть не работает.';

  @override
  String get updaterErrorSignature =>
      'Скачанный пакет подписан другим ключом и не может заменить это приложение.';

  @override
  String get updaterErrorNoInstaller =>
      'На этом устройстве нет установщика пакетов.';

  @override
  String get updaterErrorFileMissing =>
      'Скачанный файл исчез. Скачайте его заново.';

  @override
  String get updaterErrorInstall => 'Не удалось установить.';

  @override
  String get sectionRecommendations => 'Рекомендации';

  @override
  String get sectionDisplay => 'Экран и язык';

  @override
  String get sectionMedia => 'Сетка и медиа';

  @override
  String get sectionInteractionsDownloads => 'Взаимодействия и загрузки';

  @override
  String get userUploads => 'Загрузки';

  @override
  String get loginRequiredReportUser =>
      'Чтобы жаловаться на пользователей, необходимо войти!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user скрывает свои избранные';
  }

  @override
  String get userSectionFavorites => 'Избранное';

  @override
  String get settingsClipboardLinkDetection =>
      'Обнаружение ссылок в буфере обмена';

  @override
  String get settingsClipboardLinkDetectionOn =>
      'При возвращении в приложение находить ссылки e621 в буфере обмена и предлагать их открыть';

  @override
  String get settingsClipboardLinkDetectionOff =>
      'Обнаружение ссылок в буфере обмена отключено';

  @override
  String clipboardLinkDetected(String link) {
    return 'Обнаружена ссылка: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return 'Заблокировать только этот пост ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return 'Заблокировать выбранные посты ($count)?';
  }

  @override
  String blockedPostsCount(int count) {
    return 'Заблокировано постов: $count';
  }

  @override
  String get blockSelectedPostsFailed =>
      'Не удалось заблокировать выбранные посты';

  @override
  String get artistTagBlockTitle => 'Автоблокировка художников по тегу';

  @override
  String get artistTagBlockEnableTitle =>
      'Включить автоблокировку художников по тегу';

  @override
  String get artistTagBlockEnableSubtitle =>
      'Автоматически скрывать все посты художника, опубликовавшего любой из тегов-триггеров';

  @override
  String get artistTagBlockTriggersTitle => 'Теги-триггеры';

  @override
  String get artistTagBlockTriggersSubtitle =>
      'например ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => 'Добавить тег-триггер';

  @override
  String get artistTagBlockAddHint => 'Введите тег, например ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return 'Автоблокированные художники ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => 'Очистить нерабочие избранное';

  @override
  String get cleanupInvalidFavoritesSubtitle =>
      'Найти и удалить удалённые или нерабочие избранное';

  @override
  String get cleanupScanFailed => 'Ошибка сканирования';

  @override
  String get cleanupScanningTitle => 'Сканирование избранного';

  @override
  String cleanupScanProgress(int pages, int found) {
    return 'Просканировано страниц: $pages, найдено нерабочих постов: $found...';
  }

  @override
  String get cleanupDoneTitle => 'Сканирование завершено';

  @override
  String get cleanupNoneFound =>
      'Удалённых или нерабочих избранное не найдено.';

  @override
  String get cleanupConfirmTitle => 'Найдены нерабочие избранное';

  @override
  String cleanupConfirmBody(int count) {
    return 'Найдено удалённых или нерабочих избранного: $count. Убрать их сейчас?';
  }

  @override
  String cleanupActionButton(int count) {
    return 'Убрать ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return 'Убрано нерабочих избранного: $count';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '$count из них удалены и не могут быть снова добавлены в избранное.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return 'Проверены только последние $pages страниц.';
  }

  @override
  String get settingsEyeCareCountdown => 'Обратный отсчёт перерыва для глаз';

  @override
  String get settingsEyeCareCountdownSubtitle =>
      'Показывать время до следующего перерыва для глаз';

  @override
  String get settingsEyeCareInterval => 'Интервал напоминаний';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return 'Каждые $minutes мин';
  }

  @override
  String get eyeCareCardTitle => 'Время дать глазам отдохнуть';

  @override
  String eyeCareCardBody(int minutes) {
    return 'Вы читаете уже $minutes мин. Посмотрите вдаль 20 секунд и мягко поморгайте.';
  }

  @override
  String get eyeCareCardSnooze => 'Напомнить через 5 мин';

  @override
  String get eyeCareCardDone => 'Понятно';

  @override
  String get postNoteTitle => 'Заметка';

  @override
  String get postNoteHint =>
      'Добавить напоминание, заметку о баге или комментарий...';

  @override
  String get postNoteSave => 'Сохранить заметку';

  @override
  String get postNoteDelete => 'Удалить заметку';

  @override
  String get postNoteSaved => 'Заметка сохранена';

  @override
  String get postNoteDeleted => 'Заметка удалена';

  @override
  String get collectionsTitle => 'Коллекции';

  @override
  String get collectionsSubtitle => 'Группировать посты в локальные коллекции';

  @override
  String get collectionsCreate => 'Новая коллекция';

  @override
  String get collectionsRename => 'Переименовать коллекцию';

  @override
  String get collectionsDelete => 'Удалить коллекцию';

  @override
  String collectionsDeleteConfirm(String name) {
    return 'Удалить коллекцию «$name»? Избранное на сайте не изменится.';
  }

  @override
  String get collectionsNameHint => 'например проверки багов, избранное';

  @override
  String get collectionsEmpty => 'Коллекций пока нет';

  @override
  String collectionsCount(int count) {
    return 'постов: $count';
  }

  @override
  String get collectionsAddTo => 'Добавить в коллекцию';

  @override
  String get collectionsUpdated => 'Коллекции обновлены';

  @override
  String get collectionsRemoveFrom => 'Убрать из коллекции';

  @override
  String get collectionsEmptyPosts => 'Эта коллекция пуста';

  @override
  String get settingsSearchTooltip => 'Поиск по настройкам';

  @override
  String get settingsSearchHint => 'Поиск по настройкам...';

  @override
  String get settingsSearchEmpty => 'Нет подходящих настроек';

  @override
  String get settingsRecommendationMode => 'Режим рекомендаций';

  @override
  String get recommendationModeFocused => 'Сфокусированный';

  @override
  String get recommendationModeFocusedDesc =>
      '~70% знакомых тем и отслеживаемых художников (до 4 на художника/страницу)';

  @override
  String get recommendationModeBalanced => 'Сбалансированный';

  @override
  String get recommendationModeBalancedDesc =>
      '~50% личных предпочтений + 50% нового (до 2 на художника/страницу)';

  @override
  String get recommendationModeExplore => 'Исследовать';

  @override
  String get recommendationModeExploreDesc =>
      '~70% неотслеживаемого нового (до 1 на художника/страницу)';

  @override
  String get settingsRecommendationFilterSeen => 'Скрывать просмотренные посты';

  @override
  String get settingsRecommendationFilterSeenOn =>
      'Скрывать посты, уже имеющиеся в локальной истории';

  @override
  String get settingsRecommendationFilterSeenOff =>
      'Ранее просмотренные посты могут появляться снова';

  @override
  String get translationTempSwitchTitle => 'Сменить движок временно';

  @override
  String get translationTempSwitchHint =>
      'Действует только для этой сессии, не меняя глобальные настройки';

  @override
  String get translationDefaultBadge => 'По умолчанию';

  @override
  String get translationTempActive => 'врем.';

  @override
  String get translationRestoreDefault => 'Сбросить';

  @override
  String get diagTitle => 'Диагностика';

  @override
  String get diagCopyAll => 'Скопировать всю диагностику';

  @override
  String get diagSectionApp => 'Приложение';

  @override
  String get diagSectionSystem => 'Система и среда';

  @override
  String get diagSectionDisplay => 'Экран';

  @override
  String get diagSectionPreferences => 'Ключевые настройки';

  @override
  String get diagAppName => 'Название приложения';

  @override
  String get diagVersion => 'Версия';

  @override
  String get diagPackageName => 'Имя пакета';

  @override
  String get diagBuildMode => 'Режим сборки';

  @override
  String get diagInstallSource => 'Источник установки';

  @override
  String get diagDeveloper => 'Разработчик';

  @override
  String get diagOS => 'Операционная система';

  @override
  String get diagOSVersion => 'Версия системы';

  @override
  String get diagLocale => 'Регион системы';

  @override
  String get diagProcessors => 'Ядра CPU';

  @override
  String get diagDartVersion => 'Среда Dart';

  @override
  String get diagScreenSize => 'Логическое разрешение';

  @override
  String get diagPixelRatio => 'Плотность пикселей';

  @override
  String get diagTextScale => 'Масштаб текста';

  @override
  String get diagBrightness => 'Режим яркости системы';

  @override
  String get diagPrivacyNote =>
      'Отчёт не содержит токенов аккаунта, хэшей PIN и ключей API перевода.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (бесплатно, без ключа)';

  @override
  String get translationDisclaimerTitle => 'Уведомление о переводе';

  @override
  String get translationDisclaimerBody =>
      'При включении текст текущей страницы отправляется выбранному стороннему сервису перевода. Машинный перевод носит справочный характер и может содержать неточности. Не переводите конфиденциальные личные данные.';

  @override
  String get translationDisclaimerDontShowAgain => 'Больше не показывать';

  @override
  String get translationDisclaimerAccept => 'Включить';

  @override
  String get topicCreateTitle => 'Новая тема';

  @override
  String get topicCreateFieldTitle => 'Заголовок';

  @override
  String get topicCreateFieldCategory => 'Категория';

  @override
  String get topicCreateFieldBody => 'Текст';

  @override
  String get topicCreateTitleRequired => 'Укажите заголовок';

  @override
  String get topicCreateBodyRequired => 'Введите текст';

  @override
  String get topicCreateSuccess => 'Тема создана';

  @override
  String get topicCreateFailed => 'Не удалось создать тему';

  @override
  String get showMore => 'Показать ещё';

  @override
  String get showLess => 'Свернуть';

  @override
  String get edited => '(изменено)';

  @override
  String userUploadsOf(String user) {
    return 'Загрузки $user';
  }

  @override
  String get translationEndpointInsecureTitle => 'Открытый HTTP-эндпоинт';

  @override
  String get translationEndpointInsecureBody =>
      'Этот эндпоинт не https и находится не на этом устройстве. Ваш ключ API и каждый переводимый текст идут по сети без шифрования.';

  @override
  String get voteUp => 'За';

  @override
  String get voteDown => 'Против';

  @override
  String get actionBackspace => 'Backspace';

  @override
  String onboardingDots(int page, int count) {
    return 'Страница $page из $count';
  }

  @override
  String get settingsNotificationsDenied => 'Уведомления отключены';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      'Уведомления о подписках были отклонены и молчат, пока их не разрешат в системных настройках.';

  @override
  String get settingsOpenSystemSettings => 'Открыть настройки системы';

  @override
  String get machineTranslatedLanguage => 'машинный перевод';

  @override
  String get settingsIncognitoKeyboardStrict =>
      'Строгий режим для старых клавиатур';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      'Принудительно включает клавиатуру пароля в однострочных полях; некоторые старые клавиатуры игнорируют переключатель инкогнито';

  @override
  String get navUpload => 'Загрузить';

  @override
  String get uploadPageTitle => 'Загрузить публикацию';

  @override
  String get uploadSignInRequired =>
      'Войдите с аккаунтом с API-ключом, чтобы загружать публикации';

  @override
  String get uploadSelectFile => 'Выбрать изображение или видео';

  @override
  String get uploadClearFile => 'Убрать файл';

  @override
  String get uploadRatingSafe => 'Безопасно (s)';

  @override
  String get uploadRatingQuestionable => 'Сомнительно (q)';

  @override
  String get uploadRatingExplicit => 'Откровенно (e)';

  @override
  String get uploadTagsLabel => 'Теги (через пробел)';

  @override
  String get uploadSourcesLabel => 'Источники (по одному в строке)';

  @override
  String get uploadParentIdLabel =>
      'ID родительской публикации (необязательно)';

  @override
  String get uploadDescriptionLabel => 'Описание (необязательно)';

  @override
  String get uploadAsPending => 'Отправить как ожидающую';

  @override
  String get uploadCancelAction => 'Отменить загрузку';

  @override
  String get uploadSubmitAction => 'Загрузить';

  @override
  String get uploadCanceled => 'Загрузка отменена';

  @override
  String get uploadErrorNoFile => 'Файл не выбран';

  @override
  String get uploadErrorFileMissing => 'Выбранный файл не существует';

  @override
  String get uploadErrorFileEmpty => 'Выбранный файл пуст';

  @override
  String get uploadErrorFileTooLarge =>
      'Выбранный файл превышает ограничение размера';

  @override
  String uploadErrorBadExtension(String extension) {
    return 'Неподдерживаемое расширение файла: .$extension';
  }

  @override
  String get uploadErrorNoTags => 'Требуется хотя бы один тег';

  @override
  String uploadErrorBadRating(String rating) {
    return 'Неверный рейтинг: $rating';
  }

  @override
  String get uploadErrorBadParentId =>
      'ID родительской публикации должен быть положительным';

  @override
  String get uploadProcessing =>
      'Загрузка отправлена — она продолжает обрабатываться на сервере. Статус можно посмотреть на странице загрузок.';

  @override
  String get taskUnhideAction => 'Показать (экспортировать в галерею)';

  @override
  String get taskUnhideExported => 'Показано и экспортировано в галерею';

  @override
  String get taskUnhideMissing => 'Локальный файл кэша не найден';

  @override
  String get taskUnhideFailed => 'Ошибка экспорта, повторите попытку';

  @override
  String get taskSelectAction => 'Выбрать';

  @override
  String get settingsHideDownloads => 'Скрывать загрузки из галереи';

  @override
  String get settingsHideDownloadsOn =>
      'Загрузки остаются в приватном хранилище приложения';

  @override
  String get settingsHideDownloadsOff =>
      'Загрузки экспортируются в системную галерею';

  @override
  String get taskDeleteCacheTitle => 'Удалить загрузку';

  @override
  String get taskDeleteLocalFile => 'Также удалить локальный файл';

  @override
  String get taskUnhideExport => 'Показать (экспорт в галерею)';

  @override
  String get followCategoryAll => 'Все';

  @override
  String get followCategoryPool => 'Пулы';

  @override
  String get followCategorySingle => 'Авторы / Одиночные';

  @override
  String get followCategoryQuery => 'Запросы тегов';

  @override
  String get downloadNotificationChannel => 'Загрузки';

  @override
  String get downloadNotificationCompleted => 'Завершено';

  @override
  String get downloadNotificationFailed => 'Ошибка загрузки';

  @override
  String get settingsDisableFullscreenVideoSwipe =>
      'Отключить свайп в полноэкранном видео';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      'Предотвращает случайное переключение постов';

  @override
  String get settingsDisableFullscreenVideoSwipeOff =>
      'Свайпайте для переключения постов';

  @override
  String get videoLockTooltip => 'Заблокировать управление видео';

  @override
  String get videoUnlockTooltip => 'Разблокировать управление видео';

  @override
  String uploadTagsSanitized(String tags) {
    return 'Удалены недопустимые или повторяющиеся теги: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return 'Черновики (до $max)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return 'Черновики ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => 'Сохранить текущий черновик';

  @override
  String get editorDraftsEmpty => 'Нет сохранённых черновиков';

  @override
  String get feedbackPromptTitle => 'Нравится приложение?';

  @override
  String feedbackPromptBody(String appName) {
    return 'Вы пользуетесь $appName уже некоторое время. Если оно полезно, поставьте звезду на GitHub.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      'Оставить отзыв всегда можно на странице «О приложении» в боковом меню.';

  @override
  String get feedbackPromptNever => 'Больше не показывать';

  @override
  String get feedbackPromptReportBug => 'Сообщить об ошибке';

  @override
  String get feedbackPromptStar => 'Звезда на GitHub';

  @override
  String get followEditFailed => 'Не удалось обновить подписки!';

  @override
  String get uploadDraftsTitle => 'Черновики загрузок';

  @override
  String get uploadDraftsEmpty => 'Нет сохранённых черновиков';

  @override
  String uploadDraftsCount(int count, int max) {
    return 'Сохранено $count / $max';
  }

  @override
  String get uploadDraftReasonManual => 'Вручную';

  @override
  String get uploadDraftReasonPrecheck => 'Проверка';

  @override
  String get uploadDraftReasonQuota => 'Лимит достигнут';

  @override
  String get uploadDraftSavedNotice => 'Сохранено в черновики';

  @override
  String get uploadSaveDraftAction => 'В черновик';

  @override
  String get uploadSimulateAction => 'Предпросмотр';

  @override
  String get uploadSimulateTitle => 'Проверка и предпросмотр';

  @override
  String get uploadSimulateSubtitle =>
      'Симуляция отправки — ничего не уходит на сервер.';

  @override
  String get uploadBackToEditAction => 'Назад';

  @override
  String get uploadPrecheckPassed => 'Локальная проверка пройдена.';

  @override
  String uploadPrecheckWarningCount(int count) {
    return 'Предупреждений: $count';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return 'Только $count тегов (рекомендуется не менее $min).';
  }

  @override
  String get uploadWarningMissingSource =>
      'Не указан источник (рекомендуется).';

  @override
  String uploadWarningDnpTag(String tags) {
    return 'Обнаружен тег DNP: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => 'Мои публикации на проверке';

  @override
  String get uploadPendingShortcutSubtitle => 'Поиск user:me status:pending';

  @override
  String get uploadPendingViewAction => 'На проверке';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return 'На проверке: $pending / Лимит: $limit';
  }

  @override
  String get uploadQuotaUnlimited => 'Лимит загрузок: снят';

  @override
  String get uploadQuotaAutoDraftNotice =>
      'Лимит достигнут — автоматически сохранено в черновик.';
}
