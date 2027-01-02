// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'e1547';

  @override
  String get failedToLoad => '로드 실패';

  @override
  String get malformedLink => '이 링크는 형식이 잘못되어 열 수 없습니다.';

  @override
  String get blockedLink => '이 링크는 웹 링크가 아니어서 열 수 없습니다.';

  @override
  String get nothingToSeeHere => '여기는 볼 거 없어요';

  @override
  String get loading => '로딩 중...';

  @override
  String get actionCancel => '취소';

  @override
  String get actionContinue => '계속';

  @override
  String get actionOk => '확인';

  @override
  String get actionTryAgain => '다시 시도';

  @override
  String get actionDownload => '다운로드';

  @override
  String get actionImport => '가져오기';

  @override
  String get actionExport => '내보내기';

  @override
  String get actionClear => '지우기';

  @override
  String get actionUndo => '실행 취소';

  @override
  String get actionRestartNow => '지금 재시작';

  @override
  String get failedToLoadSuggestions => '제안 로드 실패';

  @override
  String selectionItemCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
      one: '1개 항목',
    );
    return '$_temp0';
  }

  @override
  String get actionAbort => '중단';

  @override
  String get actionSelectAll => '전체 선택';

  @override
  String fileSavedAs(String name) {
    return '$name(으)로 저장됨';
  }

  @override
  String get copiedToClipboard => '클립보드에 복사됨';

  @override
  String get saveFile => '파일 저장';

  @override
  String get filterTooltip => '필터';

  @override
  String get rangeInvalidFormat => '잘못된 형식';

  @override
  String get failedToInitialize => '초기화 실패';

  @override
  String get navHome => '홈';

  @override
  String get navHot => '인기';

  @override
  String get navRecommended => '추천';

  @override
  String get navSearch => '검색';

  @override
  String get navFavorites => '즐겨찾기';

  @override
  String get navTimeline => '타임라인';

  @override
  String get navSubscriptions => '구독';

  @override
  String get navBookmarks => '북마크';

  @override
  String get navPools => '풀';

  @override
  String get navForum => '포럼';

  @override
  String get navHistory => '기록';

  @override
  String get navTasks => '작업';

  @override
  String get navSettings => '설정';

  @override
  String get navAbout => '정보';

  @override
  String get settingsTitle => '설정';

  @override
  String get sectionAccount => '계정';

  @override
  String get sectionUser => '사용자';

  @override
  String get sectionSecurity => '보안';

  @override
  String get sectionStorage => '저장 공간';

  @override
  String get sectionDevelopment => '개발';

  @override
  String get settingsBlacklist => '블랙리스트';

  @override
  String get blacklistEnable => '블랙리스트 사용';

  @override
  String get blacklistEnableHint => '끄면 게시물이 블랙리스트로 숨겨지지 않습니다';

  @override
  String get updaterPendingTitle => '다운로드한 업데이트가 아직 설치되지 않았습니다';

  @override
  String get updaterPendingAction => '계속 설치';

  @override
  String get translationQuotaExhausted =>
      '번역 엔진의 일일 한도를 모두 사용했습니다. 한도는 자동으로 초기화되며, 다른 엔진으로 전환할 수도 있습니다.';

  @override
  String tagsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 태그 차단됨',
      one: '1개 태그 차단됨',
    );
    return '$_temp0';
  }

  @override
  String get settingsFollows => '팔로우';

  @override
  String searchesFollowed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 검색 팔로우됨',
      one: '1개 검색 팔로우됨',
    );
    return '$_temp0';
  }

  @override
  String get settingsHistory => '기록';

  @override
  String pagesVisited(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 페이지 방문',
      one: '1개 페이지 방문',
    );
    return '$_temp0';
  }

  @override
  String get settingsTheme => '테마';

  @override
  String get themeDark => '다크';

  @override
  String get themeAmoled => '아모레드';

  @override
  String get themeLight => '라이트';

  @override
  String get themeBlue => '블루';

  @override
  String get themeSystem => '시스템';

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystemDefault => '시스템 기본값';

  @override
  String get settingsHandedness => '선호 손';

  @override
  String get handRight => '오른손';

  @override
  String get handLeft => '왼손';

  @override
  String get settingsHandednessHint => '버튼과 빠른 작업이 이 손이 닿는 범위 내로 이동합니다.';

  @override
  String get thumbnailQuality => '썸네일 화질';

  @override
  String get settingsQuilt => '퀼트';

  @override
  String get gridTitle => '그리드';

  @override
  String get quiltSquare => '타일이 정사각형';

  @override
  String get quiltVertical => '타일이 세로로 확장';

  @override
  String get settingsPostInfo => '게시물 정보';

  @override
  String get settingsEyeCare => '눈 건강 알림';

  @override
  String get settingsEyeCareSubtitle => '20분마다 어두운 마스크를 깜빡입니다';

  @override
  String get settingsRotateVideos => '동영상을 화면 비율에 맞게 회전';

  @override
  String get settingsRotateVideosOnHint => '가로형 동영상은 전체 화면 재생 시 화면을 가로로 돌립니다';

  @override
  String get settingsRotateVideosOffHint => '동영상은 기기 방향에 따라 재생됩니다';

  @override
  String get postInfoShown => '타일에 정보 표시';

  @override
  String get postInfoHidden => '이미지 타일만';

  @override
  String get settingsDownloadLocation => '다운로드 위치';

  @override
  String get settingsTranslation => '번역(Beta)';

  @override
  String get translationEnabled => '게시물과 댓글 번역';

  @override
  String get translationDisclaimer =>
      '번역은 기계로 생성되어 부정확하거나 어색할 수 있습니다. 원문을 대신하지 않습니다.';

  @override
  String get translationEnabledHint => '설명과 댓글을 앱 언어로 표시';

  @override
  String get settingsTranslationService => '엔진';

  @override
  String get translationServiceGoogle => '내장 엔진';

  @override
  String get translationServiceCustom => '자체 엔진(OpenAI 호환)';

  @override
  String get translationServiceDeepl => 'DeepL';

  @override
  String get translationServiceLibreTranslate => 'LibreTranslate';

  @override
  String get translationServiceGemini => 'Gemini';

  @override
  String get translationServiceMicrosoft => 'Microsoft Translator';

  @override
  String get translationServiceMyMemory => 'MyMemory (무료)';

  @override
  String get translationContactEmail => '연락처 이메일 (선택)';

  @override
  String get translationMymemoryQuotaHint =>
      '익명 사용은 하루 5000자까지입니다. 이메일을 입력하면 5만 자로 늘어납니다';

  @override
  String get translationServiceGlm => 'GLM (무료)';

  @override
  String get translationTranslatePost => '이 게시물 번역';

  @override
  String get translationShowOriginal => '원문 표시';

  @override
  String get translationEndpoint => '엔드포인트';

  @override
  String get translationModel => '모델';

  @override
  String get translationApiKey => 'API 키';

  @override
  String get translationCategoryDescription => '설명';

  @override
  String get translationCategoryComment => '댓글';

  @override
  String get translationCategoryLabel => '태그 라벨';

  @override
  String get translationGlmKeyHint => 'Zhipu 무료 계정 키 — open.bigmodel.cn에서 등록';

  @override
  String get menuSeeAll => '모두 보기';

  @override
  String get translationApiKeyOptional => 'API 키 (선택 사항)';

  @override
  String get translationRegion => '리전';

  @override
  String get translationFailed => '번역 실패';

  @override
  String get translationImportTitle => '태그 설명 가져오기';

  @override
  String get translationImportDescription => '태그 이름과 설명이 담긴 JSON 파일을 선택하세요.';

  @override
  String get translationImportButton => '가져오기';

  @override
  String get translationImportEmpty => '파일에 읽을 수 있는 설명이 없습니다.';

  @override
  String get translationImportTooLarge => '파일이 너무 커서 가져올 수 없습니다';

  @override
  String translationImportDone(int count) {
    return '설명 $count개를 가져왔습니다.';
  }

  @override
  String get settingsCacheSize => '캐시 크기';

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
      '기본값은 휴대폰과 태블릿 256 MiB, 데스크톱 1 GiB입니다. 아래에서 크기를 선택해 직접 조정할 수 있으며, 한도를 낮추면 초과 항목이 즉시 정리됩니다.';

  @override
  String get settingsClearCache => '캐시 지우기';

  @override
  String get clearCacheBody => '캐시된 모든 이미지와 파일이 삭제되며, 탐색할 때 다시 다운로드됩니다.';

  @override
  String cacheCleared(String size) {
    return '$size 해제됨';
  }

  @override
  String get settingsUpvoteFavorites => '즐겨찾기에 추천';

  @override
  String get upvoteFavoritesOn => '추천하고 즐겨찾기';

  @override
  String get upvoteFavoritesOff => '즐겨찾기만';

  @override
  String get settingsVideoVolume => '동영상 볼륨';

  @override
  String get videoMuted => '음소거';

  @override
  String get videoWithSound => '소리 있음';

  @override
  String get videoSilent => '소리 없음';

  @override
  String videoSeekSeconds(Object seconds) {
    return '$seconds초';
  }

  @override
  String get videoResSource => '원본';

  @override
  String get videoResNote => '동영상은 항상 표준 크기로 제공되지 않습니다; 선택에 가장 가까운 크기가 사용됩니다.';

  @override
  String get qualityLow => '낮음';

  @override
  String get qualityMedium => '보통';

  @override
  String get qualityHigh => '높음';

  @override
  String get settingsAutoLoadVideos => '인접 동영상 미리 불러오기';

  @override
  String get autoLoadVideosOn => '열려 있는 동영상 옆의 동영상을 미리 불러옵니다';

  @override
  String get autoLoadVideosOff => '동영상은 열 때만 불러옵니다';

  @override
  String get autoLoadVideosDialogTitle => '인접 동영상을 미리 불러올까요?';

  @override
  String get autoLoadVideosDialogBody =>
      '동영상을 열면 그 옆의 동영상도 완전히 다운로드합니다. 종량제 연결에서는 많은 데이터를 사용할 수 있습니다.';

  @override
  String get videoQuality => '동영상 화질';

  @override
  String get videoSpeed => '재생 속도';

  @override
  String get videoPlayback => '재생 속도 및 화질';

  @override
  String get settingsSecureDisplay => '보안 디스플레이';

  @override
  String get secureDisplayOn => '화면 보호됨';

  @override
  String get secureDisplayOff => '화면 표시됨';

  @override
  String get settingsIncognitoKeyboard => '시크릿 키보드';

  @override
  String get enabled => '활성화됨';

  @override
  String get disabled => '비활성화됨';

  @override
  String get settingsPinLock => 'PIN 잠금';

  @override
  String get pinEnabled => 'PIN 활성화됨';

  @override
  String get pinDisabled => 'PIN 비활성화됨';

  @override
  String get settingsBiometricLock => '생체 인식 잠금';

  @override
  String get biometricsEnabled => '생체 인식 활성화됨';

  @override
  String get biometricsDisabled => '생체 인식 비활성화됨';

  @override
  String get biometricsUnavailable => '생체 인식 하드웨어가 없습니다';

  @override
  String get biometricsNotEnrolled => '지문 센서가 있지만 등록된 지문이 없습니다';

  @override
  String get biometricsRequiresPin => '먼저 PIN을 설정하세요: 센서가 고장 나면 대체 수단으로 사용됩니다';

  @override
  String get settingsUpdaterBeta => '최신 업데이트';

  @override
  String get updaterBetaOn => '안정판 및 프리릴리스 버전';

  @override
  String get updaterBetaOff => '안정판만';

  @override
  String get settingsDeveloperMode => '개발자 모드';

  @override
  String get devOptionsShown => '옵션 표시됨';

  @override
  String get devOptionsHidden => '옵션 숨겨짐';

  @override
  String errorsLogged(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 오류 기록됨',
      one: '1개 오류 기록됨',
    );
    return '$_temp0';
  }

  @override
  String get settingsDatabase => '데이터베이스';

  @override
  String get databaseExporting => '데이터베이스 내보내는 중...';

  @override
  String get databaseExported => '데이터베이스 내보내기 성공';

  @override
  String get databaseExportFailed => '내보내기 실패';

  @override
  String get databaseExport => '내보내기';

  @override
  String get databaseImporting => '데이터베이스 가져오는 중...';

  @override
  String databaseInvalidFile(String error) {
    return '잘못된 데이터베이스 파일: $error';
  }

  @override
  String databaseImportFailed(String error) {
    return '가져오기 실패: $error';
  }

  @override
  String get databaseImportTooLarge => '이 파일은 너무 커서 가져올 수 없습니다.';

  @override
  String get databaseImportTitle => '데이터베이스 가져오기';

  @override
  String get databaseRestartTitle => '재시작 필요';

  @override
  String get databaseRestartBody => '변경 사항을 적용하려면 앱을 다시 시작해야 합니다.';

  @override
  String get databaseImport => '가져오기';

  @override
  String get lockEnterPin => 'PIN 입력';

  @override
  String get lockEnterNewPin => '새 PIN 입력';

  @override
  String get lockConfirmNewPin => '새 PIN 확인';

  @override
  String get lockFailedAuth => '인증 실패';

  @override
  String get lockPleaseAuth => '인증해주세요';

  @override
  String get lockRetry => '재시도';

  @override
  String get lockBiometricReason => '잠금을 해제하려면 인증해주세요.';

  @override
  String get lockBiometricFailure => '생체 인증 심각한 오류';

  @override
  String get lockWrongPin => 'PIN이 올바르지 않습니다';

  @override
  String get lockPinMismatch => 'PIN이 일치하지 않습니다';

  @override
  String lockPinCooldown(int seconds) {
    return '시도가 너무 많습니다. $seconds초 후 다시 시도하세요';
  }

  @override
  String get aboutVersion => '버전';

  @override
  String get updaterFetching => '업데이트 확인 중...';

  @override
  String get updaterCheckFailed => '업데이트 확인 실패';

  @override
  String get updaterNewest => '최신 버전입니다';

  @override
  String updaterNewer(String version) {
    return '새 버전이 있습니다: $version';
  }

  @override
  String get updaterNewerHeader => '새 버전이 있습니다: ';

  @override
  String get updaterInstallAction => '설치';

  @override
  String get updaterInstallRetry => '설치 재시도';

  @override
  String get updaterDownloadDone => '다운로드가 확인되었습니다. 지금 설치할까요?';

  @override
  String get updaterDownloading => '새 버전을 다운로드하는 중…';

  @override
  String get updaterDownloadTitle => '업데이트 다운로드 중';

  @override
  String get aboutExperimentalPlatform => '실험적 플랫폼';

  @override
  String get aboutExperimentalBody =>
      '이 플랫폼은 지원되지 않습니다. 버그와 누락된 기능이 있을 수 있습니다.';

  @override
  String get aboutGitHub => 'GitHub';

  @override
  String get aboutIssues => '문제 보고';

  @override
  String get aboutUpstream => '원본 프로젝트';

  @override
  String get aboutUpstreamBody => '이 앱은 clragon/e1547의 포크 버전입니다';

  @override
  String get aboutDiscord => 'Discord';

  @override
  String get aboutForum => '포럼';

  @override
  String aboutForumTopic(num id) {
    return 'e621 스레드 #$id';
  }

  @override
  String get aboutWebsite => '웹사이트';

  @override
  String get aboutKofi => 'Ko-fi';

  @override
  String get aboutEmail => '이메일';

  @override
  String get aboutPlaystore => 'Play Store';

  @override
  String get aboutDonors => '후원자';

  @override
  String get aboutDonorsThanks => '개발을 계속하는 데 도와주셔서 감사합니다!';

  @override
  String get aboutDonorsFailed => '후원자 정보를 가져오지 못했습니다';

  @override
  String get aboutDonorsNotListed => '목록에 없으신가요? 연락주세요!';

  @override
  String get developerUnlocked => '이제 개발자입니다!';

  @override
  String get databaseErrorLoading => '데이터베이스 로드 오류';

  @override
  String get databaseUnknownSize => '알 수 없음';

  @override
  String get databaseExportTitle => '데이터베이스 내보내기';

  @override
  String get databaseExportSubtitle => '데이터베이스 백업 복사본 저장';

  @override
  String get databaseImportSubtitle => '가져온 데이터베이스로 현재 데이터베이스 교체';

  @override
  String get databaseImportWarning =>
      '이것은 현재 데이터베이스를 교체합니다. \n모든 데이터가 손실됩니다. 이는 취소할 수 없습니다!';

  @override
  String get databaseImportNewerFile => '이 파일은 더 새 버전의 앱에서 생성되어 가져올 수 없습니다.';

  @override
  String get databaseImportSanitized => '안을 위해, 가져온 파일에서 저장된 로그인 정보가 제거되었습니다.';

  @override
  String get databaseImportKeepLoginsTitle => '저장된 로그인 정보를 복원할까요?';

  @override
  String get databaseImportKeepLoginsBody =>
      '이 파일은 비밀번호로 잠금 해제되었으므로 내보낸 계정의 저장된 로그인 정보가 포함되어 있을 수 있습니다. 이 기기에서 복원할까요? 복원하지 않으면 파일의 모든 계정은 로그아웃 상태로 유지됩니다.';

  @override
  String get databaseImportLoginsRestored => '암호화된 파일에 저장된 로그인 정보를 복원했습니다.';

  @override
  String databaseImportHostsWarning(String hosts) {
    return '경고: 가져온 파일에 다른 사이트의 계정이 포함되어 있습니다: $hosts';
  }

  @override
  String get databaseImportCancelled => '가져오기 취소됨';

  @override
  String get postsTitle => '게시물';

  @override
  String favoritesOf(String user) {
    return '$user의 즐겨찾기';
  }

  @override
  String get favoritesUnavailable => '익명 사용자는 즐겨찾기를 사용할 수 없습니다';

  @override
  String get favoriteOrder => '즐겨찾기 순서';

  @override
  String get orderAdded => '추가된 순서';

  @override
  String get orderId => 'ID 순서';

  @override
  String get menuShare => '공유';

  @override
  String get menuDownload => '다운로드';

  @override
  String get menuBrowse => '찾아보기';

  @override
  String get menuEdit => '편집';

  @override
  String get menuComment => '댓글';

  @override
  String get menuReport => '신고';

  @override
  String get menuFlag => '표시';

  @override
  String get actionOpen => '열기';

  @override
  String get actionFollow => '팔로우';

  @override
  String get actionUnfollow => '언팔로우';

  @override
  String get actionMute => '뮤트';

  @override
  String get actionNotify => '알림';

  @override
  String get actionBookmark => '북마크';

  @override
  String get actionUnbookmark => '북마크 해제';

  @override
  String get actionBlock => '차단';

  @override
  String get actionUnblock => '차단 해제';

  @override
  String get actionRemove => '제거';

  @override
  String get actionAdd => '추가';

  @override
  String get actionSubtract => '제외';

  @override
  String get upvoted => '이 게시물에 좋게 투표했습니다';

  @override
  String get favorited => '이 게시물을 즐겨찾기했습니다';

  @override
  String get tileFollowedArtist => '팔로우한 화가';

  @override
  String selectionPost(num id) {
    return '게시물 #$id';
  }

  @override
  String selectionPostsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 게시물',
    );
    return '$_temp0';
  }

  @override
  String get noPosts => '게시물 없음';

  @override
  String get failedToLoadPosts => '게시물 불러오기 실패';

  @override
  String get offlineBanner => '오프라인 상태입니다. 캐시된 데이터를 표시합니다.';

  @override
  String get offlineNoData => '오프라인 상태입니다';

  @override
  String postListPageSummary(num count, Object page) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 게시물',
      one: '$count개 게시물',
    );
    return '페이지 $page · $_temp0';
  }

  @override
  String get postListPageLimit => '서버 페이지 한도에 도달했습니다. 검색어를 좁혀주세요.';

  @override
  String get postListJumpToPage => '페이지로 이동';

  @override
  String get postListJumpPageLabel => '페이지 번호';

  @override
  String postListJumpPageRange(Object max) {
    return '1과 $max 사이의 페이지 번호를 입력하세요';
  }

  @override
  String get loginRequiredVote => '투표하려면 로그인해야 합니다!';

  @override
  String get loginRequiredFavorite => '즐겨찾기하려면 로그인해야 합니다!';

  @override
  String get loginRequiredEdit => '글을 편집하려면 로그인해야 합니다!';

  @override
  String get loginRequiredComment => '댓글을 남기려면 로그인해야 합니다!';

  @override
  String get loginRequiredReport => '글을 신고하려면 로그인해야 합니다!';

  @override
  String get loginRequiredFlag => '글을 표시하려면 로그인해야 합니다!';

  @override
  String postsBlocked(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 글 차단됨',
      one: '1개 글 차단됨',
    );
    return '$_temp0';
  }

  @override
  String get blacklistUpdateFailed => '차단 목록 업데이트 실패!';

  @override
  String get blacklistAddTag => '태그 추가';

  @override
  String get blacklistEditTag => '태그 편집';

  @override
  String get denylistEntryDeleted => '차단 항목 제거됨';

  @override
  String get denylistPresetAi => 'AI 콘텐츠 차단';

  @override
  String get denylistPresetAiAdded => 'AI 생성 콘텐츠를 차단했습니다';

  @override
  String get denylistPresetAiExisting => '블랙리스트에 이미 AI 관련 태그가 있습니다';

  @override
  String get blacklistEmpty => '차단 목록이 비어 있습니다';

  @override
  String get blacklistFilterHint => '블랙리스트 필터';

  @override
  String get blacklistNoMatch => '필터와 일치하는 항목이 없습니다';

  @override
  String get menuDelete => '삭제';

  @override
  String get filterScore => '점수';

  @override
  String get filterFavoriteCount => '즐겨찾기 수';

  @override
  String get filterSortBy => '정렬 기준';

  @override
  String get filterNew => '새로운';

  @override
  String get filterRank => '순위';

  @override
  String get filterRandom => '무작위';

  @override
  String get filterDefault => '기본';

  @override
  String get filterRating => '등급';

  @override
  String get filterSafe => '안전';

  @override
  String get filterQuestionable => '의심스러운';

  @override
  String get filterExplicit => '노골적';

  @override
  String get filterAll => '모두';

  @override
  String get filterPool => '풀';

  @override
  String get filterHasPool => '풀 있음';

  @override
  String get filterChild => '하위';

  @override
  String get filterIsChildPost => '하위 글임';

  @override
  String get filterParent => '상위';

  @override
  String get filterIsParentPost => '상위 글임';

  @override
  String get filterUploadDate => '업로드 날짜';

  @override
  String get filterLastDay => '지난 1일';

  @override
  String get filterLastWeek => '지난 1주';

  @override
  String get filterLastMonth => '지난 1개월';

  @override
  String get filterLastYear => '지난 1년';

  @override
  String get filterStatus => '상태';

  @override
  String get filterActive => '활성';

  @override
  String get filterPending => '대기 중';

  @override
  String get filterDeleted => '삭제됨';

  @override
  String get filterFlagged => '표시됨';

  @override
  String get filterAny => '모두';

  @override
  String get filterFileType => '파일 형식';

  @override
  String get filterUploader => '업로더';

  @override
  String get filterWidth => '너비';

  @override
  String get filterHeight => '높이';

  @override
  String get filterTagCount => '태그 수';

  @override
  String get filterTrue => '참';

  @override
  String get filterFalse => '거짓';

  @override
  String get filterImages => '이미지';

  @override
  String get filterVideos => '동영상';

  @override
  String get filterTitleContains => '제목 포함';

  @override
  String get filterCategory => '카테고리';

  @override
  String get filterGeneral => '일반';

  @override
  String get filterSiteBugReports => '사이트 버그 리포트 및 기능 요청';

  @override
  String get filterTagWikiProjects => '태크/위키 프로젝트 및 질문';

  @override
  String get filterTagAliasSuggestions => '태크 별칭 및 함축 제안';

  @override
  String get filterArtTalk => '아트 토크';

  @override
  String get filterOffTopic => '주제 외';

  @override
  String get filterE621Tools => 'e621 도구 및 애플리케이션';

  @override
  String get filterNewestFirst => '최신순';

  @override
  String get filterOldestFirst => '오래된순';

  @override
  String get filterSticky => '고정';

  @override
  String get filterIsSticky => '고정됨';

  @override
  String get filterLocked => '잠김';

  @override
  String get filterIsLocked => '잠겨있음';

  @override
  String get filterDescription => '설명';

  @override
  String get filterCreator => '제작자';

  @override
  String get filterIsActive => '활성 상태';

  @override
  String get filterSeries => '시리즈';

  @override
  String get filterCollection => '컬렉션';

  @override
  String get filterName => '이름';

  @override
  String get filterCreated => '생성됨';

  @override
  String get filterUpdated => '업데이트됨';

  @override
  String get filterPostCount => '글 수';

  @override
  String postUpdateFailed(num id) {
    return '글 업데이트 실패 #$id';
  }

  @override
  String postUpdated(num id) {
    return '글 업데이트됨 #$id';
  }

  @override
  String get failedToLoadPost => '글 불러오기 실패';

  @override
  String get postNotFound => '글을 찾을 수 없음';

  @override
  String get commentsTitle => '댓글';

  @override
  String commentsOfPost(num postId) {
    return '#$postId 댓글';
  }

  @override
  String get commentOrder => '댓글 순서';

  @override
  String get noComments => '댓글 없음';

  @override
  String get failedToLoadComments => '댓글 불러오기 실패';

  @override
  String commentTitle(num id) {
    return '댓글 #$id';
  }

  @override
  String get failedToLoadComment => '댓글 불러오기 실패';

  @override
  String get commentNotFound => '댓글을 찾을 수 없음';

  @override
  String commentEditorTitle(num postId) {
    return '#$postId 댓글';
  }

  @override
  String get commentSendFailed => '댓글 전송 실패!';

  @override
  String get commentSent => '댓글 전송됨!';

  @override
  String get commentHidden => '이 댓글은 숨겨짐';

  @override
  String commentUpvoteFailed(num id) {
    return '댓글 추천 실패 #$id';
  }

  @override
  String commentDownvoteFailed(num id) {
    return '댓글 비추천 실패 #$id';
  }

  @override
  String get commentLoginRequiredEdit => '댓글을 수정하려면 로그인해야 합니다!';

  @override
  String get commentLoginRequiredReply => '댓글에 답글을 달려면 로그인해야 합니다!';

  @override
  String get commentLoginRequiredReport => '댓글을 신고하려면 로그인해야 합니다!';

  @override
  String commentCopiedId(num id) {
    return '댓글 ID 복사됨 #$id';
  }

  @override
  String get warningUserWarned => '이 메시지로 인해 사용자에게 경고가 발생함';

  @override
  String get warningUserRecorded => '이 메시지로 인해 사용자에게 기록이 남음';

  @override
  String get warningUserBanned => '이 메시지로 인해 사용자가 차단됨';

  @override
  String get repliesTitle => '답글';

  @override
  String get replyOrder => '답글 순서';

  @override
  String replyTitle(num id) {
    return '답글 #$id';
  }

  @override
  String get failedToLoadReply => '답글 불러오기 실패';

  @override
  String get replyNotFound => '답글을 찾을 수 없음';

  @override
  String replyEditorTitle(num topicId) {
    return '#$topicId 답글';
  }

  @override
  String get replySendFailed => '답글 전송 실패!';

  @override
  String get replySent => '답글 전송됨!';

  @override
  String get replyHidden => '이 답글은 숨겨짐';

  @override
  String get replyLoginRequiredEdit => '답글을 수정하려면 로그인해야 합니다!';

  @override
  String get replyLoginRequiredReply => '답글에 답글을 달려면 로그인해야 합니다!';

  @override
  String get replyLoginRequiredReport => '답글을 신고하려면 로그인해야 합니다!';

  @override
  String replyCopiedId(num id) {
    return '답글 ID 복사됨 #$id';
  }

  @override
  String get menuReply => '답글';

  @override
  String get menuCopyId => 'ID 복사';

  @override
  String get menuRefresh => '새로고침';

  @override
  String get actionCopy => '복사';

  @override
  String get actionSave => '저장';

  @override
  String get actionShow => '보기';

  @override
  String get actionHide => '숨기기';

  @override
  String get actionCannotBeUndone => '이 작업은 취소할 수 없습니다.';

  @override
  String get info => '정보';

  @override
  String wikiTitle(String idOrTitle) {
    return '위키 $idOrTitle';
  }

  @override
  String get failedToLoadWiki => '위키 불러오기 실패';

  @override
  String get wikiNotFound => '위키를 찾을 수 없음';

  @override
  String wikiCopiedId(num id) {
    return '위키 ID 복사됨 #$id';
  }

  @override
  String get wikiInfoId => 'ID';

  @override
  String get wikiInfoAlias => '별칭';

  @override
  String get wikiInfoCreated => '생성됨';

  @override
  String get wikiInfoUpdated => '업데이트됨';

  @override
  String get wikiInfoLocked => '잠김';

  @override
  String get wikiInfoYes => '예';

  @override
  String get wikiInfoNo => '아니오';

  @override
  String get userSectionAbout => '소개';

  @override
  String get userSectionInfo => '정보';

  @override
  String userTitle(String idOrName) {
    return '사용자 $idOrName';
  }

  @override
  String get failedToLoadUser => '사용자 로드 실패';

  @override
  String get userNotFound => '사용자를 찾을 수 없음';

  @override
  String get userComission => '커미션';

  @override
  String get userId => 'ID';

  @override
  String get userJoined => '가입일';

  @override
  String get userRank => '등급';

  @override
  String get userPosts => '게시물';

  @override
  String get userEdits => '편집';

  @override
  String get userStatus => '상태';

  @override
  String get userPermissions => '권한';

  @override
  String get userFeedback => '피드백';

  @override
  String get userUploadSlots => '업로드 슬롯';

  @override
  String get userUploadKarma => '업로드 카르마';

  @override
  String get userNoteEdits => '노트 편집';

  @override
  String get userWikiEdits => '위키 편집';

  @override
  String get userArtistEdits => '아티스트 편집';

  @override
  String get userPoolEdits => '풀 편집';

  @override
  String get userFavorites => '즐겨찾기';

  @override
  String get userComments => '댓글';

  @override
  String get userForum => '포럼';

  @override
  String userCopiedId(num id) {
    return '사용자 ID #$id 복사됨';
  }

  @override
  String get logsTitle => '로그';

  @override
  String logsTitleDate(String date) {
    return '로그 - $date';
  }

  @override
  String selectionLogsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 로그',
    );
    return '$_temp0';
  }

  @override
  String selectionLogsFilesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 로그 파일',
    );
    return '$_temp0';
  }

  @override
  String get logsLevels => '레벨';

  @override
  String get logsRecording => '녹음 중';

  @override
  String get logsVerbose => '상세';

  @override
  String get logsVerboseAll => '모든 레벨 기록됨';

  @override
  String logsVerboseMinimum(String level) {
    return '$level 이상';
  }

  @override
  String get logFilesTitle => '로그 파일';

  @override
  String get failedToLoadLogFiles => '로그 파일 로드 실패!';

  @override
  String get noLogFiles => '사용 가능한 로그 파일이 없습니다!';

  @override
  String get logsLive => '실시간';

  @override
  String get noLogs => '로그 없음';

  @override
  String get failedToReadLog => '로그 읽기 실패';

  @override
  String get noErrorsLogged => '오류 없음';

  @override
  String logsErrorsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 오류',
      one: '1개 오류',
    );
    return '$_temp0';
  }

  @override
  String get logsAll => '모든 로그';

  @override
  String get logsDismissAll => '모두 닫기';

  @override
  String logsDeleteTitle(num count) {
    return '$count개 로그 파일을 삭제할까요?';
  }

  @override
  String get identityAccounts => '계정';

  @override
  String get identityAdd => '계정 추가';

  @override
  String get identityEdit => '계정 편집';

  @override
  String get identityRemoveTitle => '계정을 제거할까요?';

  @override
  String get identityRemoveBody => '모든 데이터가 영구적으로 제거됩니다, 기록과 팔로우를 포함하여.';

  @override
  String get identityAnonymous => '익명';

  @override
  String get identityCredentialsRejected =>
      '사이트가 이 자격 증명을 거부했습니다. 사용자 이름과 API 키를 확인하세요.';

  @override
  String get identityVerifyUnreachable => '자격 증명을 확인하려는 사이트에 연결할 수 없습니다.';

  @override
  String get identityDuplicate => '이 호스트와 사용자 이름으로 이미 계정이 있습니다.';

  @override
  String identityLoginFailed(String reason) {
    return '로그인 실패. \n$reason';
  }

  @override
  String get identityLoginCheckDetails => '네트워크 연결과 로그인 정보를 확인하세요';

  @override
  String get identitySite => '사이트';

  @override
  String get identityHostRequired => '호스트 URL을 제공해야 합니다.';

  @override
  String get identityHostInvalid => '잘못된 호스트 URL';

  @override
  String get identityHostReadOnly =>
      '사이트를 변경할 수 없습니다. 다른 사이트를 사용하려면 새 계정을 추가하세요.';

  @override
  String get identityUsernameLabel => '사용자 이름';

  @override
  String get identityUsernameRequired => '사용자 이름을 제공해야 합니다.';

  @override
  String get identityApikeyLabel => 'API 키';

  @override
  String get identityApikeyHelp => 'API 키는 어디서 찾을 수 있나요?';

  @override
  String get identityApikeyRequired =>
      'API 키를 제공해야 합니다.\n예: 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identityApikeyInvalid =>
      'API 키는 24 또는 32자의 a-z와 0-9 문자열입니다\n예: 1ca1d165e973d7f8d35b7deb7a2ae54c';

  @override
  String get identitySignupPrompt => '계정이 없으신가요? 여기서 가입하세요';

  @override
  String get identityHostHint => '계정과 게시물을 호스팅하는 사이트.';

  @override
  String get identityInsecureHostBody =>
      '이 주소는 http://를 사용해 사용자 이름과 API 키가 암호화되지 않은 채 네트워크를 통과합니다. 같은 네트워크의 누구나 읽을 수 있습니다. 신뢰하는 네트워크에서만 계속하세요.';

  @override
  String get identityInsecureHostTitle => '안전하지 않은 사이트로 계속할까요?';

  @override
  String get identitySignIn => '로그인';

  @override
  String get identityGuest => '게스트';

  @override
  String get identityLogin => '로그인';

  @override
  String get identityBrowseAnonymously => '익명으로 둘러보기';

  @override
  String identityConnecting(String host, String username) {
    return '$host에 $username로 연결 중...';
  }

  @override
  String identityActivateFailed(Object error) {
    return '계정 활성화 실패: $error';
  }

  @override
  String traitsActivateFailed(Object error) {
    return '특성 활성화 실패: $error';
  }

  @override
  String get failedToLoadIdentities => '계정 로드 실패';

  @override
  String get onboardingBack => '뒤로';

  @override
  String get onboardingNext => '다음';

  @override
  String onboardingWelcomeTitle(String app) {
    return '$app에 오신 것을 환영합니다';
  }

  @override
  String get onboardingWelcomeBody => '정교한 booru 브라우저입니다.';

  @override
  String get onboardingThemeTitle => '외관 선택';

  @override
  String get onboardingThemeBody => '한번 시도해보세요. 나중에 마음을 바꿀 수 있습니다.';

  @override
  String get onboardingQualityTitle => '미디어 조정';

  @override
  String get onboardingQualityBody =>
      '비디오와 썸네일이 얼마나 로드될지 선택하세요. 나중에 설정에서 변경할 수 있습니다.';

  @override
  String get onboardingLoginTitle => '계정 연결';

  @override
  String get onboardingLanguageTitle => '언어 선택';

  @override
  String get followAddToSubscriptions => '구독에 추가';

  @override
  String get followNoSubscriptions => '구독 없음';

  @override
  String get followFailedToLoadSubscriptions => '구독 로드 실패';

  @override
  String get followAddToBookmarks => '북마크에 추가';

  @override
  String get followNoBookmarks => '북마크 없음';

  @override
  String get followFailedToLoadBookmarks => '북마크 로드 실패';

  @override
  String get followUnseenPosts => '읽지 않은 게시물';

  @override
  String followMarkPostsSeen(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 게시물을 본 것으로 표시',
      one: '1개 게시물을 본 것으로 표시',
    );
    return '$_temp0';
  }

  @override
  String get followNoUnseenPosts => '새 게시물 없음';

  @override
  String get followShowUnseenFirst => '새 게시물 우선 표시';

  @override
  String get followFilteringUnseen => '새 게시물 필터링 중';

  @override
  String get followAllPostsShown => '모든 게시물 표시됨';

  @override
  String get followForceSync => '강제 동기화';

  @override
  String get followSyncAllFollows => '모든 팔로우 동기화';

  @override
  String followSyncingFollows(String progress) {
    return '팔로우 동기화 중... $progress';
  }

  @override
  String get followEditorTitle => '팔로우 편집';

  @override
  String get followSubscribe => '구독';

  @override
  String get followEditPrompt => '팔로우 편집';

  @override
  String get followTitlePrompt => '팔로우 제목';

  @override
  String get followMarkAsRead => '읽음으로 표시';

  @override
  String get followDisableNotifications => '알림 끄기';

  @override
  String get followEnableNotifications => '알림 켜기';

  @override
  String get followRename => '이름 변경';

  @override
  String followNewPosts(num count, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 새 게시물',
      one: '새 게시물 1개',
    );
    return '$_temp0';
  }

  @override
  String followSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 팔로우',
      one: '팔로우 1개',
    );
    return '$_temp0';
  }

  @override
  String followAlias(String? alias) {
    return '별칭 $alias';
  }

  @override
  String historySelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 항목',
      one: '항목 1개',
    );
    return '$_temp0';
  }

  @override
  String historyEntriesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록 항목 $count개 삭제됨',
      one: '기록 항목 1개 삭제됨',
    );
    return '$_temp0';
  }

  @override
  String get historyClear => '기록 삭제';

  @override
  String get historyClearSubtitle => '모든 항목 삭제';

  @override
  String get historyClearConfirm => '기록을 삭제하시겠습니까?';

  @override
  String get historyClearConfirmBody =>
      '모든 기록 항목이 영구적으로 삭제됩니다. 이 작업은 취소할 수 없습니다.';

  @override
  String get historyClearAction => '삭제';

  @override
  String get historyLimit => '기록 제한';

  @override
  String historyLimitEnableBody(String amount, num months) {
    return '기록 제한을 사용하면 $amount개를 초과하거나 $months개월이 지난 모든 기록 항목이 자동으로 삭제됩니다.';
  }

  @override
  String get historyLimitTitle => '기록 제한';

  @override
  String historyLimitOn(String amount, num months) {
    return '$months개월 이전 또는 $amount개 이하의 항목으로 제한됨.';
  }

  @override
  String get historyLimitOff => '무한 기록';

  @override
  String get historyEntries => '항목';

  @override
  String get historyType => '유형';

  @override
  String get historyItems => '항목';

  @override
  String get historySearches => '검색';

  @override
  String get historyWikis => '위키';

  @override
  String get historyUsers => '사용자';

  @override
  String get historyEmpty => '기록이 비어 있습니다';

  @override
  String get historyFailedToLoad => '기록 불러오기 실패';

  @override
  String get historyNoDescription => '설명 없음';

  @override
  String get historyHotPosts => '인기 게시물';

  @override
  String historyLinkPost(num id) {
    return '게시물 #$id';
  }

  @override
  String historyLinkUser(num id) {
    return '사용자 #$id';
  }

  @override
  String historyLinkWiki(num id) {
    return '위키 #$id';
  }

  @override
  String historyLinkUserByName(String id) {
    return '$id - 사용자';
  }

  @override
  String historyLinkWikiByName(String id) {
    return '$id - 위키';
  }

  @override
  String historySearchQuery(String type, String query) {
    return '$type - $query';
  }

  @override
  String get historyWiki => '위키';

  @override
  String get poolEmpty => '풀이 없음';

  @override
  String get poolFailedToLoadPools => '풀 불러오기 실패';

  @override
  String get poolTitle => '풀 제목';

  @override
  String get poolInfoPosts => '게시물';

  @override
  String get poolInfoId => 'ID';

  @override
  String get poolInfoActivity => '활동';

  @override
  String get poolInfoActive => '활성';

  @override
  String get poolInfoInactive => '비활성';

  @override
  String get poolInfoCreated => '생성됨';

  @override
  String get poolInfoUpdated => '업데이트됨';

  @override
  String poolCopiedId(num id) {
    return '풀 ID #$id 복사됨';
  }

  @override
  String poolLink(num id) {
    return '풀 #$id';
  }

  @override
  String get poolFailedToLoadPool => '풀 불러오기 실패';

  @override
  String get poolNotFound => '풀을 찾을 수 없음';

  @override
  String get poolOrder => '풀 순서';

  @override
  String get poolOldestFirst => '오래된 것부터';

  @override
  String get poolNewestFirst => '새 것부터';

  @override
  String get poolReaderMode => '풀 읽기 모드';

  @override
  String get poolReaderLargeImages => '큰 이미지';

  @override
  String get poolReaderNormalGrid => '일반 그리드';

  @override
  String get topicsTitle => '주제';

  @override
  String get topicHideTagEdits => '태그 편집 숨기기';

  @override
  String get topicTagEditsHidden => '숨김';

  @override
  String get topicTagEditsVisible => '표시됨';

  @override
  String topicLink(num id) {
    return '주제 #$id';
  }

  @override
  String get topicFailedToLoadTopic => '주제 불러오기 실패';

  @override
  String get topicNotFound => '주제를 찾을 수 없음';

  @override
  String get topicEmpty => '주제가 없음';

  @override
  String get topicFailedToLoadTopics => '주제 불러오기 실패';

  @override
  String get topicInfoReplies => '답글';

  @override
  String get topicInfoId => 'ID';

  @override
  String topicCopiedId(num id) {
    return '주제 ID #$id 복사됨';
  }

  @override
  String get topicInfoLocked => '잠김';

  @override
  String get topicInfoYes => '예';

  @override
  String get topicInfoNo => '아니오';

  @override
  String get topicInfoCreated => '생성됨';

  @override
  String get topicInfoUpdated => '업데이트됨';

  @override
  String get filterTags => '태그';

  @override
  String get loginRequired => '이 작업을 수행하려면 로그인해야 합니다.';

  @override
  String get actionChooseIdentity => '계정 선택';

  @override
  String get dateToday => '오늘';

  @override
  String get dateYesterday => '어제';

  @override
  String detailCommentsButton(num count) {
    return '댓글 ($count)';
  }

  @override
  String get detailFile => '파일';

  @override
  String get detailSources => '출처';

  @override
  String get detailNoSources => '출처 없음';

  @override
  String get detailChildren => '하위 게시물';

  @override
  String get detailDeletion => '삭제';

  @override
  String get detailBlacklisted => '차단됨';

  @override
  String get detailNoArtist => '아티스트 없음';

  @override
  String detailPoolPosts(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 게시물',
      one: '1개 게시물',
    );
    return '$_temp0';
  }

  @override
  String postCopiedId(num id) {
    return '게시물 ID #$id 복사됨';
  }

  @override
  String postUpvoteFailed(num id) {
    return '게시물 #$id 추천 실패';
  }

  @override
  String postDownvoteFailed(num id) {
    return '게시물 #$id 비추천 실패';
  }

  @override
  String postAddFavoriteFailed(num id) {
    return '게시물 #$id를 즐겨찾기에 추가하지 못했습니다';
  }

  @override
  String postRemoveFavoriteFailed(num id) {
    return '게시물 #$id를 즐겨찾기에서 제거하지 못했습니다';
  }

  @override
  String get editorSection => '섹션';

  @override
  String get editorQuote => '인용';

  @override
  String get editorCode => '코드';

  @override
  String get editorSpoiler => '스포일러';

  @override
  String get editorBold => '굵게';

  @override
  String get editorItalic => '기울임';

  @override
  String get editorUnderlined => '밑줄';

  @override
  String get editorStrikethrough => '취소선';

  @override
  String get editorPreviewPlaceholder => '여기에 텍스트 입력';

  @override
  String get editorWrite => '작성';

  @override
  String get editorPreview => '미리보기';

  @override
  String get editorTypeHere => '여기에 입력...';

  @override
  String get tagNoTags => '태그 없음';

  @override
  String get tagFailedToLoadTags => '태그 로드 실패';

  @override
  String get tagUnableToRetrieveWiki => '위키 항목을 가져올 수 없음';

  @override
  String get tagNoWikiEntry => '위키 항목 없음';

  @override
  String get tagCategoryGeneral => '일반';

  @override
  String get tagCategorySpecies => '종';

  @override
  String get tagCategoryCharacter => '캐릭터';

  @override
  String get tagCategoryCopyright => '저작권';

  @override
  String get tagCategoryMeta => '메타';

  @override
  String get tagCategoryLore => '배경설정';

  @override
  String get tagCategoryArtist => '아티스트';

  @override
  String get tagCategoryContributor => '기여자';

  @override
  String get tagCategoryInvalid => '유효하지 않음';

  @override
  String editDescriptionTitle(num postId) {
    return '#$postId 설명';
  }

  @override
  String get editDescriptionHint => '게시물 설명을 입력하세요...';

  @override
  String get editInvalidNumber => '잘못된 숫자 형식';

  @override
  String get editInvalidParent => '잘못된 부모 게시물';

  @override
  String get editParentIdLabel => '부모 ID (선택사항)';

  @override
  String get editParentIdHint => '부모 게시물 ID';

  @override
  String get editReasonLabel => '편집 사유 (선택사항)';

  @override
  String get editReasonHint => '이 게시물을 왜 편집하시나요?';

  @override
  String editSourcesTitle(num postId) {
    return '#$postId 출처';
  }

  @override
  String get editTagsHint => '공백으로 구분된 태그';

  @override
  String editTagPreviewFailed(String error) {
    return '태그 미리보기 로드 오류: $error';
  }

  @override
  String get editTagStatusNew => '새로운';

  @override
  String get editTagStatusInvalid => '유효하지 않음';

  @override
  String get editTagStatusEmpty => '비어있음';

  @override
  String get editTagStatusUnderused => '사용 부족';

  @override
  String reportCommentSuccess(num id) {
    return '댓글 #$id 신고됨';
  }

  @override
  String reportCommentFailed(num id) {
    return '댓글 #$id 신고 실패';
  }

  @override
  String reportReplySuccess(num id) {
    return '답글 #$id 신고됨';
  }

  @override
  String reportReplyFailed(num id) {
    return '답글 #$id 신고 실패';
  }

  @override
  String reportUserSuccess(num id) {
    return '사용자 #$id 신고됨';
  }

  @override
  String reportUserFailed(num id) {
    return '사용자 #$id 신고 실패';
  }

  @override
  String reportPostSuccess(num id) {
    return '게시물 #$id 신고됨';
  }

  @override
  String reportPostFailed(num id) {
    return '게시물 #$id 신고 실패';
  }

  @override
  String get reportTypeRequired => '유형을 입력해야 합니다';

  @override
  String get reportReason => '사유';

  @override
  String get reportReasonRequired => '사유를 입력해야 합니다';

  @override
  String get reportSubmitted => '신고가 제출되었습니다';

  @override
  String get reportSubmitFailed => '신고 제출 실패';

  @override
  String get reportTypeRating => '평오용';

  @override
  String get reportTypeFile => '악성 파일';

  @override
  String get reportTypeSource => '악성 출처';

  @override
  String get reportTypeDescription => '설명 오용';

  @override
  String get reportTypeNote => '노트 오용';

  @override
  String get reportTypeTagging => '태그 오용';

  @override
  String get reportTypeRatingBody => '게시물의 평가가 올바르지 않게 설정되었습니다.';

  @override
  String get reportTypeFileBody =>
      '파일에 악성 코드나 숨겨진 파일 아카이브가 포함되어 있습니다. 이미지 자체에 묘사된 내용이 아닙니다.';

  @override
  String get reportTypeSourceBody => '하나 이상의 출처 악성 페이지나 유료 콘텐츠로 연결됩니다.';

  @override
  String get reportTypeDescriptionBody =>
      '설명에 악성 콘텐츠가 포함되어 있거나, 편집되어 비속한 자료가 포함되었습니다.';

  @override
  String get reportTypeNoteBody =>
      '이 게시물의 노트가 잘못되었거나, 괴롭힘을 당하거나, 그 밖에 비속한 내용을 포함하고 있습니다.';

  @override
  String get reportTypeTaggingBody =>
      '이 게시물의 하나 이상의 태그가 유효하지 않거나, 하나 이상의 유효한 태그가 게시물에서 제거되었습니다.';

  @override
  String flagPostSuccess(num id) {
    return '게시물 #$id가 신호되었습니다';
  }

  @override
  String flagPostFailed(num id) {
    return '게시물 #$id 신고 실패';
  }

  @override
  String get flagParentId => '상위 ID';

  @override
  String get flagParentIdRequired => '상위 ID는 비워둘 수 없습니다';

  @override
  String get flagParentIdInvalid => '상위 ID는 숫자여야 합니다';

  @override
  String get flagTypeUploadingGuidelines => '업로드 가이드라인 미준수';

  @override
  String get flagTypeYoungHuman => '노출 상황의 인간형 캐릭터';

  @override
  String get flagTypeDnpArtist => '이 게시물의 작가는 게시 금지 목록에 있음';

  @override
  String get flagTypePayContent => '유료 사이트, 상업적 또는 구독 콘텐츠';

  @override
  String get flagTypeTrace => '다른 작가 작품의 트레이스';

  @override
  String get flagTypePreviouslyDeleted => '이전에 삭제됨';

  @override
  String get flagTypeRealPorn => '실생색 포르노그래피';

  @override
  String get flagTypeCorrupt => '파일이 손상되었거나 깨졌거나 작동하지 않음';

  @override
  String get flagTypeInferior => '다른 게시물의 중복 또는 열등한 버전';

  @override
  String get flagTypeUploadingGuidelinesBody =>
      '이 게시물은 예술적 가치, 이미지 품질, 관련성 또는 기타 사이트 기준을 충족하지 못합니다.\n개인적 취향은 이에 영향을 미치지 않습니다. 게시물 내용이 문제가 있다면 [[e621:blacklist|차단 목록]]에 추가하세요.';

  @override
  String get flagTypeYoungHumanBody =>
      '성적 또는 노출 방식으로 묘사된 인간 및 인간형 캐릭터가 포함된 게시물은 이 사이트에서 허용되지 않습니다.';

  @override
  String get flagTypeDnpArtistBody =>
      '특정 작가들은 자신의 작품이 이 사이트에 게시되지 않기를 요청했으며, [[avoid_posting|게시 금지]] 상태를 받았습니다.\n때로는 이 상태에 조건이 따르기도 합니다; 자세한 내용은 [[conditional_dnp]]를 참조하세요.';

  @override
  String get flagTypePayContentBody =>
      '우리는 어떤 종류의 유료 사이트 또는 상업적 콘텐츠를 호스팅하지 않습니다. 이에는 Patreon 유출, 불법 웹사이트에서 재업로드 등이 포함됩니다.';

  @override
  String get flagTypeTraceBody =>
      '다른 작가의 작품에서 트레이스된 이미지는 이 사이트에서 허용되지 않습니다. 참조는 괜찮지만, 다른 사람의 작품을 그대로 복제하는 것은 아닙니다.\n댓글에 더 많은 정보를 남기거나, 원작이 이 사이트에 호스팅되어 있다면 원작을 게시물의 상위로 추가하세요.';

  @override
  String get flagTypePreviouslyDeletedBody =>
      '게시물은 보통 좋은 이유로 삭제되며, 삭제된 콘텐츠를 다시 업로드하는 것은 허용되지 않습니다.\n댓글에 더 많은 정보를 남기거나, 원본 게시물을 이 게시물의 상위로 추가하세요.';

  @override
  String get flagTypeRealPornBody =>
      '실생색 포르노그래피가 포함된 게시물은 이 사이트에서 허용되지 않습니다. 예외는 없습니다.\n비에로틱 사진이 포함된 이미지는 허용됩니다.';

  @override
  String get flagTypeCorruptBody =>
      '이 게시물에 문제가 있습니다. 깨진 비디오나 손상된 이미일 수 있습니다.\n어느 쪽이든, 혼란을 피하기 위해 상황을 댓글로 설명해주세요.';

  @override
  String get flagTypeInferiorBody =>
      '이 게시물의 우수한 버전이 이미 사이트에 존재합니다.\n이에는 시각적 품질이 더 좋은 이미지(더 크고, 압축 덜 됨)가 포함될 수 있으며, 작가가 시실적 실수를 수정한 \"수정된\" 버전도 포함될 수 있습니다.\n편집 및 대안 버전은 이 범주에 해당하지 않습니다.';

  @override
  String get taskCancelAll => '모두 취소';

  @override
  String get taskClearDone => '완료된 것 지우기';

  @override
  String get taskClearSelection => '선택 해제';

  @override
  String get taskCancel => '취소';

  @override
  String get taskDismiss => '닫기';

  @override
  String get taskNoTasks => '작업 없음';

  @override
  String get taskFailedToLoadTasks => '작업 불러오기 실패';

  @override
  String taskSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 작업',
      one: '1개 작업',
    );
    return '$_temp0';
  }

  @override
  String get taskTabDownloading => '다운로드 중';

  @override
  String get taskTabLocal => '로컬';

  @override
  String get taskGroupCanceled => '취소됨';

  @override
  String get taskLocalEmpty => '완료된 다운로드는 여기에 사본을 남겨 바로 공유할 수 있습니다';

  @override
  String get taskLocalMissing => '캐시 파일이 더 이상 없습니다';

  @override
  String get taskClearLocal => '로컬 캐시 지우기';

  @override
  String get taskShareCache => '공유';

  @override
  String get taskDeleteCache => '삭제';

  @override
  String get taskGroupActive => '진행 중';

  @override
  String get taskGroupFailed => '실패';

  @override
  String get taskActionDownload => '다운로드';

  @override
  String get taskActionFavorite => '즐겨찾기';

  @override
  String get taskActionUnfavorite => '즐겨찾기 해제';

  @override
  String get taskDownloadRunning => '다운로드 중';

  @override
  String get taskFavoriteRunning => '즐겨찾기 중';

  @override
  String get taskUnfavoriteRunning => '즐겨찾기 해제 중';

  @override
  String get taskDownloadCompleted => '다운로드됨';

  @override
  String get taskFavoriteCompleted => '즐겨찾기됨';

  @override
  String get taskUnfavoriteCompleted => '즐겨찾기 해제됨';

  @override
  String taskQueuedTo(String action) {
    return '$action 대기열에 추가됨';
  }

  @override
  String taskFailedTo(String action) {
    return '$action 실패';
  }

  @override
  String taskCanceledAction(String action) {
    return '$action 취소됨';
  }

  @override
  String taskTileTitle(String label, num id) {
    return '$label 게시물 #$id';
  }

  @override
  String followNotificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 새 게시물이 있습니다!',
      one: '새 게시물이 있습니다!',
    );
    return '$_temp0';
  }

  @override
  String get followNotificationSummary => '새 게시물!';

  @override
  String get followNotificationHiddenBody => '팔로우 중인 태그에 새 게시물이 있습니다.';

  @override
  String get followHideNotificationContent => '알림 내용 숨기기';

  @override
  String get followHideNotificationContentHint => '알림의 제목, 미리보기, 썸네일을 숨깁니다';

  @override
  String get notificationStaleIdentity => '이 알림은 이 기기에 더 이상 없는 계정의 것입니다.';

  @override
  String get followChannelName => '팔로우한 태그';

  @override
  String get followChannelDescription => '팔로우 중인 태그 알림';

  @override
  String get hostUnavailableTitle => '호스트 사용 불가';

  @override
  String hostUnavailableBody(String host) {
    return '$host를 사용할 수 없는 것 같습니다!';
  }

  @override
  String get hostUnavailableResolveHint =>
      '다음 브라우저 창에서 문제를 해결하세요.\n\nCloudflare 캡챠 쿠키가 저장됩니다.';

  @override
  String get hostUnavailableResolve => '해결';

  @override
  String hostUnavailableWaitBody(String host) {
    return '\n$host에서 문제를 해결할 때까지 기다려주세요.';
  }

  @override
  String get downloadChooseFolder => '폴더 선택';

  @override
  String downloadGalleryUnsupportedFormat(String format) {
    return '사진 보관함은 $format 형식을 저장할 수 없어 이 파일을 저장하지 못했습니다';
  }

  @override
  String get searchFilterTitle => '필터';

  @override
  String get searchFilterQueryLabel => '현재 검색어:';

  @override
  String get filterSectionSort => '정렬';

  @override
  String get filterSectionContent => '콘텐츠';

  @override
  String get filterSectionTime => '시간 및 상태';

  @override
  String get filterSectionMedia => '미디어';

  @override
  String get filterSectionOther => '기타';

  @override
  String get searchFilterReset => '필터 초기화';

  @override
  String get dtextParsingFailed => 'DText 파싱 실패';

  @override
  String get filteredShow => '보기';

  @override
  String get filteredHide => '숨기기';

  @override
  String get selectOptions => '옵션 선택...';

  @override
  String get databaseNotE1547 => '이 파일은 e1547 데이터베이스가 아닙니다.';

  @override
  String get adultGateTitle => '간단한 현실 확인';

  @override
  String get adultGateBody =>
      '이 앱은 성인만을 위한 예술 커뮤니티인 e621과 전체 이용가 미러 사이트인 e926으로 직접 연결됩니다. 거주지에서 법적 성인임을 확인해주세요 - 우리는 당신을 믿지만, 변호사들은 그렇지 않습니다.';

  @override
  String get adultGateConfirm => '물론입니다 - 저는 18세 이상입니다';

  @override
  String get adultGateDeny => '돌아가기';

  @override
  String get databaseExportPasswordLabel => '비밀번호 (선택)';

  @override
  String get databaseExportPasswordHint =>
      '내보낸 파일을 암호화합니다. 비워두면 암호화하지 않은 일반 파일로 저장됩니다.';

  @override
  String get databaseImportEncryptedTitle => '암호화된 데이터베이스';

  @override
  String get databaseImportPasswordLabel => '비밀번호';

  @override
  String get databaseImportWrongPassword => '잘못된 비밀번호 또는 손상된 파일입니다.';

  @override
  String get actionUnlock => '잠금 해제';

  @override
  String get editorDiscardTitle => '변경 사항을 버릴까요?';

  @override
  String get editorDiscardBody => '변경 사항이 아직 제출되지 않았습니다.';

  @override
  String get editorDiscardConfirm => '버리기';

  @override
  String get editorContinueEditing => '계속 편집';

  @override
  String postListGoingToPage(num page) {
    return '$page페이지로 이동 중';
  }

  @override
  String get actionRetry => '다시 시도';

  @override
  String get selectionQueueDownloadsFailed => '다운로드 작업을 추가하지 못했습니다';

  @override
  String get selectionQueueFavoritesFailed => '즐겨찾기 작업을 추가하지 못했습니다';

  @override
  String get taskBubbleDone => '완료';

  @override
  String get taskBubbleCanceled => '취소됨';

  @override
  String taskBubbleFailures(int completed, int failed) {
    return '$completed개 완료, $failed개 실패';
  }

  @override
  String get taskBubbleSaving => '저장 중';

  @override
  String get taskBubbleWorking => '진행 중';

  @override
  String taskFailureRetention(int days) {
    return '실패한 작업은 $days일 동안 보관된 후 정리됩니다.';
  }

  @override
  String get taskErrorHintDirectory =>
      '저장 폴더가 없거나 읽기 전용입니다. 다운로드 폴더를 다시 선택하세요.';

  @override
  String get taskErrorHintAuth => '서버가 이 계정을 거부했습니다. 로그인을 확인한 후 다시 시도하세요.';

  @override
  String get taskErrorHintNetwork => '전송에 실패했습니다. 네트워크가 복구되면 다시 시도하세요.';

  @override
  String get taskErrorHintSaving => '갤러리에 저장하지 못했습니다. 여유 공간을 확인한 후 다시 시도하세요.';

  @override
  String get taskErrorHintUnknown => '이 작업이 실패했습니다. 다시 시도하거나 세부 정보를 여세요.';

  @override
  String get adultGateDeniedBody =>
      '이 앱은 성인만 이용할 수 있습니다. 법적 연령을 확인하지 않으면 더 이상 진행할 수 없습니다.';

  @override
  String get refreshCompleted => '완료됨';

  @override
  String get refreshFailed => '새로고침 실패';

  @override
  String get settingsSwipeToClose => '스와이프하여 닫기';

  @override
  String get swipeToCloseOn => '아래로 스와이프하여 닫기';

  @override
  String get swipeToCloseOff => '버튼 및 뒤로 가기 제스처';

  @override
  String get postDeleted => '게시물이 삭제되었습니다';

  @override
  String get postUnavailable => '게시물을 사용할 수 없습니다';

  @override
  String postUnsupportedFiles(Object ext) {
    return '$ext 파일은 지원되지 않습니다';
  }

  @override
  String get postUnsupportedOpen => '열기';

  @override
  String get thumbnailSize => '카드 크기';

  @override
  String get tileSmall => '작게';

  @override
  String get tileMedium => '보통';

  @override
  String get tileLarge => '크게';

  @override
  String get settingsLayoutMirror => '레이아웃 미러';

  @override
  String get settingsLayoutMirrorHint =>
      '전체 레이아웃을 선호하는 손 쪽으로 뒤집습니다. 텍스트는 여전히 자체 방향으로 읽힙니다.';

  @override
  String get gridDensity => '그리드 밀도';

  @override
  String get gridDensityAuto => '자동';

  @override
  String get gridDensityDense => '촘촘하게';

  @override
  String get gridDensityLoose => '여유 있게';

  @override
  String get duplicateDownloadTitle => '이미 다운로드됨';

  @override
  String duplicateDownloadBody(num count) {
    return '선택한 작품 중 $count개는 이전에 다운로드한 적이 있습니다. 다시 다운로드할까요?';
  }

  @override
  String get duplicateDownloadDontAsk => '다시 묻지 않기';

  @override
  String get databaseExportBody =>
      '백업에 포함할 항목을 선택하세요. 로그인 정보는 암호화된 파일에만 저장됩니다.';

  @override
  String get databaseExportKeepLogins => '로그인 정보 및 API 키';

  @override
  String get databaseExportKeepLoginsHint => '암호화된 파일에만 포함됩니다';

  @override
  String get databaseExportKeepHistory => '기록';

  @override
  String get databaseExportKeepFollows => '구독';

  @override
  String get databaseExportLoginsNeedPassword => '로그인 정보에는 암호화 비밀번호가 필요합니다';

  @override
  String get databaseExportPasswordTooShort => '비밀번호는 4자 이상이어야 합니다';

  @override
  String get poolsTitle => '풀';

  @override
  String get translationTranslating => '번역 중…';

  @override
  String get updaterInstalling => '설치 관리자를 시작하는 중…';

  @override
  String get updaterDownloadRetry => '다시 시도';

  @override
  String get updaterDownloadConnecting => '연결 중…';

  @override
  String updaterDownloadCount(String received, String total, String percent) {
    return '$received / $total ($percent)';
  }

  @override
  String updaterDownloadSize(String size) {
    return '다운로드 크기: $size';
  }

  @override
  String get updaterInstallHandedOver =>
      '시스템 설치 관리자가 이어받았습니다. 그쪽에서 업데이트를 완료하세요.';

  @override
  String get updaterErrorDigest =>
      '다운로드가 체크섬과 일치하지 않습니다. 전송 중 손상되었을 수 있으니 다시 시도하세요.';

  @override
  String get updaterErrorDownload => '다운로드에 실패했습니다.';

  @override
  String get updaterErrorNetwork => '네트워크에 실패했습니다.';

  @override
  String get updaterErrorSignature =>
      '다운로드한 패키지가 다른 키로 서명되어 이 앱 위에 설치할 수 없습니다.';

  @override
  String get updaterErrorNoInstaller => '이 기기에서는 패키지 설치 관리자를 사용할 수 없습니다.';

  @override
  String get updaterErrorFileMissing => '다운로드한 파일이 사라졌습니다. 다시 다운로드하세요.';

  @override
  String get updaterErrorInstall => '설치에 실패했습니다.';

  @override
  String get sectionRecommendations => '추천';

  @override
  String get sectionDisplay => '화면 및 언어';

  @override
  String get sectionMedia => '그리드 및 미디어';

  @override
  String get sectionInteractionsDownloads => '상호작용 및 다운로드';

  @override
  String get userUploads => '업로드';

  @override
  String get loginRequiredReportUser => '사용자를 신고하려면 로그인해야 합니다!';

  @override
  String userFavoritesPrivate(String user) {
    return '$user님은 즐겨찾기를 비공개로 유지합니다';
  }

  @override
  String get userSectionFavorites => '즐겨찾기';

  @override
  String get settingsClipboardLinkDetection => '클립보드 링크 감지';

  @override
  String get settingsClipboardLinkDetectionOn =>
      '앱으로 돌아올 때 클립보드의 e621 링크를 감지하고 열도록 제안';

  @override
  String get settingsClipboardLinkDetectionOff => '클립보드 링크 감지 비활성화됨';

  @override
  String clipboardLinkDetected(String link) {
    return '링크 감지됨: $link';
  }

  @override
  String blockSinglePost(String entry) {
    return '이 게시물만 차단 ($entry)';
  }

  @override
  String blockSelectedPostsConfirm(int count) {
    return '선택한 게시물 $count개를 차단할까요?';
  }

  @override
  String blockedPostsCount(int count) {
    return '게시물 $count개 차단됨';
  }

  @override
  String get blockSelectedPostsFailed => '선택한 게시물 차단 실패';

  @override
  String get artistTagBlockTitle => '태그로 아티스트 자동 차단';

  @override
  String get artistTagBlockEnableTitle => '태그 기반 아티스트 자동 차단 사용';

  @override
  String get artistTagBlockEnableSubtitle =>
      '트리거 태그가 포함된 게시물을 올린 아티스트의 모든 게시물을 자동으로 차단';

  @override
  String get artistTagBlockTriggersTitle => '트리거 태그';

  @override
  String get artistTagBlockTriggersSubtitle => '예: ai_generated, ai_assisted';

  @override
  String get artistTagBlockAddLabel => '트리거 태그 추가';

  @override
  String get artistTagBlockAddHint => '태그 입력, 예: ai_generated';

  @override
  String artistTagBlockArtistsHeader(int count) {
    return '자동 차단된 아티스트 ($count)';
  }

  @override
  String get cleanupInvalidFavoritesTitle => '유효하지 않은 즐겨찾기 정리';

  @override
  String get cleanupInvalidFavoritesSubtitle => '삭제되었거나 유효하지 않은 즐겨찾기를 검색해 제거';

  @override
  String get cleanupScanFailed => '검색 실패';

  @override
  String get cleanupScanningTitle => '즐겨찾기 검색 중';

  @override
  String cleanupScanProgress(int pages, int found) {
    return '$pages페이지 검색, 무효 게시물 $found개 발견…';
  }

  @override
  String get cleanupDoneTitle => '검색 완료';

  @override
  String get cleanupNoneFound => '삭제되었거나 유효하지 않은 즐겨찾기가 없습니다.';

  @override
  String get cleanupConfirmTitle => '무효 즐겨찾기 발견';

  @override
  String cleanupConfirmBody(int count) {
    return '삭제되었거나 유효하지 않은 즐겨찾기 $count개를 발견했습니다. 지금 제거할까요?';
  }

  @override
  String cleanupActionButton(int count) {
    return '제거 ($count)';
  }

  @override
  String cleanupRemovedSnack(int count) {
    return '무효 즐겨찾기 $count개 제거됨';
  }

  @override
  String cleanupDeletedNote(int count) {
    return '이 중 $count개는 삭제되어 다시 즐겨찾기할 수 없습니다.';
  }

  @override
  String cleanupScanPartial(int pages) {
    return '최근 $pages페이지만 확인했습니다.';
  }

  @override
  String get settingsEyeCareCountdown => '눈 보호 카운트다운';

  @override
  String get settingsEyeCareCountdownSubtitle => '다음 눈 보호 알림까지 남은 시간 표시';

  @override
  String get settingsEyeCareInterval => '알림 간격';

  @override
  String settingsEyeCareIntervalValue(int minutes) {
    return '$minutes분마다';
  }

  @override
  String get eyeCareCardTitle => '눈을 쉬게 할 시간입니다';

  @override
  String eyeCareCardBody(int minutes) {
    return '$minutes분 동안 계속 사용 중입니다. 20초간 먼 곳을 바라보고 천천히 눈을 깜빡이세요.';
  }

  @override
  String get eyeCareCardSnooze => '5분 후 알림';

  @override
  String get eyeCareCardDone => '확인';

  @override
  String get postNoteTitle => '메모';

  @override
  String get postNoteHint => '상기 사항, 버그 확인 노트, 코멘트 추가...';

  @override
  String get postNoteSave => '메모 저장';

  @override
  String get postNoteDelete => '메모 삭제';

  @override
  String get postNoteSaved => '메모 저장됨';

  @override
  String get postNoteDeleted => '메모 삭제됨';

  @override
  String get collectionsTitle => '컬렉션';

  @override
  String get collectionsSubtitle => '게시물을 로컬 그룹으로 정리';

  @override
  String get collectionsCreate => '새 컬렉션';

  @override
  String get collectionsRename => '컬렉션 이름 바꾸기';

  @override
  String get collectionsDelete => '컬렉션 삭제';

  @override
  String collectionsDeleteConfirm(String name) {
    return '컬렉션 \"$name\"을(를) 삭제할까요? 사이트 즐겨찾기는 유지됩니다.';
  }

  @override
  String get collectionsNameHint => '예: 버그 확인, 즐겨찾기';

  @override
  String get collectionsEmpty => '아직 컬렉션이 없습니다';

  @override
  String collectionsCount(int count) {
    return '$count개';
  }

  @override
  String get collectionsAddTo => '컬렉션에 추가';

  @override
  String get collectionsUpdated => '컬렉션 업데이트됨';

  @override
  String get collectionsRemoveFrom => '컬렉션에서 제거';

  @override
  String get collectionsEmptyPosts => '이 컬렉션은 비어 있습니다';

  @override
  String get settingsSearchTooltip => '설정 검색';

  @override
  String get settingsSearchHint => '설정 검색...';

  @override
  String get settingsSearchEmpty => '일치하는 설정이 없습니다';

  @override
  String get settingsRecommendationMode => '추천 모드';

  @override
  String get recommendationModeFocused => '집중';

  @override
  String get recommendationModeFocusedDesc =>
      '약 70% 익숙한 취향과 팔로우 아티스트 (페이지당 아티스트별 최대 4개)';

  @override
  String get recommendationModeBalanced => '균형';

  @override
  String get recommendationModeBalancedDesc =>
      '약 50% 개인 취향 + 50% 새로운 발견 (페이지당 아티스트별 최대 2개)';

  @override
  String get recommendationModeExplore => '탐색';

  @override
  String get recommendationModeExploreDesc =>
      '약 70% 미팔로우 발견 (페이지당 아티스트별 최대 1개)';

  @override
  String get settingsRecommendationFilterSeen => '본 게시물 숨기기';

  @override
  String get settingsRecommendationFilterSeenOn => '로컬 검색 기록에 있는 게시물을 숨깁니다';

  @override
  String get settingsRecommendationFilterSeenOff => '이전에 본 게시물이 다시 나타날 수 있습니다';

  @override
  String get translationTempSwitchTitle => '엔진 임시 전환';

  @override
  String get translationTempSwitchHint => '전역 설정을 바꾸지 않고 이 세션에만 적용됩니다';

  @override
  String get translationDefaultBadge => '기본';

  @override
  String get translationTempActive => '임시';

  @override
  String get translationRestoreDefault => '재설정';

  @override
  String get diagTitle => '진단 정보';

  @override
  String get diagCopyAll => '진단 정보 모두 복사';

  @override
  String get diagSectionApp => '앱 정보';

  @override
  String get diagSectionSystem => '시스템 및 런타임';

  @override
  String get diagSectionDisplay => '화면 및 표시';

  @override
  String get diagSectionPreferences => '주요 설정';

  @override
  String get diagAppName => '앱 이름';

  @override
  String get diagVersion => '버전';

  @override
  String get diagPackageName => '패키지 이름';

  @override
  String get diagBuildMode => '빌드 모드';

  @override
  String get diagInstallSource => '설치 출처';

  @override
  String get diagDeveloper => '개발자';

  @override
  String get diagOS => '운영체제';

  @override
  String get diagOSVersion => '시스템 버전';

  @override
  String get diagLocale => '시스템 로캘';

  @override
  String get diagProcessors => 'CPU 코어';

  @override
  String get diagDartVersion => 'Dart 런타임';

  @override
  String get diagScreenSize => '논리 해상도';

  @override
  String get diagPixelRatio => '픽셀 밀도';

  @override
  String get diagTextScale => '텍스트 배율';

  @override
  String get diagBrightness => '플랫폼 밝기';

  @override
  String get diagPrivacyNote => '이 보고서에는 계정 토큰, PIN 해시, 번역 API 키가 포함되지 않습니다.';

  @override
  String get translationServiceEdge => 'Microsoft Edge (무료, 키 불필요)';

  @override
  String get translationDisclaimerTitle => '번역 기능 고지';

  @override
  String get translationDisclaimerBody =>
      '사용 설정하면 현재 페이지의 텍스트가 선택한 제3자 번역 서비스로 전송됩니다. 기계 번역은 참고용이며 부정확할 수 있습니다. 민감한 개인 정보는 번역하지 마세요.';

  @override
  String get translationDisclaimerDontShowAgain => '다시 표시하지 않음';

  @override
  String get translationDisclaimerAccept => '사용';

  @override
  String get topicCreateTitle => '새 토픽';

  @override
  String get topicCreateFieldTitle => '제목';

  @override
  String get topicCreateFieldCategory => '분류';

  @override
  String get topicCreateFieldBody => '본문';

  @override
  String get topicCreateTitleRequired => '제목이 필요합니다';

  @override
  String get topicCreateBodyRequired => '본문이 필요합니다';

  @override
  String get topicCreateSuccess => '토픽이 생성되었습니다';

  @override
  String get topicCreateFailed => '토픽 생성 실패';

  @override
  String get showMore => '더 보기';

  @override
  String get showLess => '접기';

  @override
  String get edited => '(편집됨)';

  @override
  String userUploadsOf(String user) {
    return '$user님의 업로드';
  }

  @override
  String get translationEndpointInsecureTitle => '평문 HTTP 엔드포인트';

  @override
  String get translationEndpointInsecureBody =>
      '이 엔드포인트는 https도 아니고 이 기기에 있는 것도 아닙니다. API 키와 번역되는 모든 텍스트가 암호화 없이 네트워크를 통과합니다.';

  @override
  String get voteUp => '추천';

  @override
  String get voteDown => '비추천';

  @override
  String get actionBackspace => '지우기';

  @override
  String onboardingDots(int page, int count) {
    return '$count페이지 중 $page번째';
  }

  @override
  String get settingsNotificationsDenied => '알림이 꺼져 있습니다';

  @override
  String get settingsNotificationsDeniedSubtitle =>
      '팔로우 알림이 거부되어 시스템 설정에서 허용하기 전까지 표시되지 않습니다.';

  @override
  String get settingsOpenSystemSettings => '시스템 설정 열기';

  @override
  String get machineTranslatedLanguage => '기계 번역';

  @override
  String get settingsIncognitoKeyboardStrict => '이전 키보드용 엄격 모드';

  @override
  String get settingsIncognitoKeyboardStrictHint =>
      '한 줄 입력란에 비밀번호 키보드를 강제합니다. 일부 이전 키보드는 시크릿 설정을 무시합니다';

  @override
  String get navUpload => '업로드';

  @override
  String get uploadPageTitle => '게시물 업로드';

  @override
  String get uploadSignInRequired => '게시물을 업로드하려면 API 키가 있는 계정으로 로그인하세요';

  @override
  String get uploadSelectFile => '이미지 또는 동영상 선택';

  @override
  String get uploadClearFile => '파일 지우기';

  @override
  String get uploadRatingSafe => '세이프 (s)';

  @override
  String get uploadRatingQuestionable => '퀘스쳐너블 (q)';

  @override
  String get uploadRatingExplicit => '익스플리시트 (e)';

  @override
  String get uploadTagsLabel => '태그 (공백으로 구분)';

  @override
  String get uploadSourcesLabel => '출처 (한 줄에 하나)';

  @override
  String get uploadParentIdLabel => '부모 게시물 ID (선택)';

  @override
  String get uploadDescriptionLabel => '설명 (선택)';

  @override
  String get uploadAsPending => '대기 중으로 제출';

  @override
  String get uploadCancelAction => '업로드 취소';

  @override
  String get uploadSubmitAction => '업로드';

  @override
  String get uploadCanceled => '업로드가 취소되었습니다';

  @override
  String get uploadErrorNoFile => '선택된 파일이 없습니다';

  @override
  String get uploadErrorFileMissing => '선택한 파일이 존재하지 않습니다';

  @override
  String get uploadErrorFileEmpty => '선택한 파일이 비어 있습니다';

  @override
  String get uploadErrorFileTooLarge => '선택한 파일이 크기 제한을 초과합니다';

  @override
  String uploadErrorBadExtension(String extension) {
    return '지원되지 않는 파일 확장자: .$extension';
  }

  @override
  String get uploadErrorNoTags => '태그가 최소 하나 필요합니다';

  @override
  String uploadErrorBadRating(String rating) {
    return '잘못된 등급: $rating';
  }

  @override
  String get uploadErrorBadParentId => '부모 게시물 ID는 양수여야 합니다';

  @override
  String get uploadProcessing =>
      '업로드가 제출되었습니다. 서버에서 계속 처리됩니다. 업로드 페이지에서 상태를 확인하세요.';

  @override
  String get taskUnhideAction => '숨기기 해제 (갤러리로 내보내기)';

  @override
  String get taskUnhideExported => '숨김 해제 및 갤러리 내보내기 완료';

  @override
  String get taskUnhideMissing => '로컬 캐시 파일을 찾을 수 없습니다';

  @override
  String get taskUnhideFailed => '내보내기에 실패했습니다. 다시 시도해 주세요';

  @override
  String get taskSelectAction => '선택';

  @override
  String get settingsHideDownloads => '다운로드를 갤러리에서 숨기기';

  @override
  String get settingsHideDownloadsOn => '다운로드는 앱의 개인 저장소에 보관됩니다';

  @override
  String get settingsHideDownloadsOff => '다운로드는 시스템 갤러리로 내보냅니다';

  @override
  String get taskDeleteCacheTitle => '다운로드 제거';

  @override
  String get taskDeleteLocalFile => '로컬 파일도 삭제';

  @override
  String get taskUnhideExport => '숨김 해제(갤러리로 내보내기)';

  @override
  String get followCategoryAll => '전체';

  @override
  String get followCategoryPool => '풀';

  @override
  String get followCategorySingle => '작가 / 단일';

  @override
  String get followCategoryQuery => '태그 검색';

  @override
  String get downloadNotificationChannel => '다운로드';

  @override
  String get downloadNotificationCompleted => '완료';

  @override
  String get downloadNotificationFailed => '다운로드 실패';

  @override
  String get settingsDisableFullscreenVideoSwipe => '전체화면 동영상 스와이프 전환 끄기';

  @override
  String get settingsDisableFullscreenVideoSwipeOn =>
      '다른 게시물로 실수로 넘어가는 것을 방지합니다';

  @override
  String get settingsDisableFullscreenVideoSwipeOff => '좌우로 스와이프하여 게시물을 전환합니다';

  @override
  String get videoLockTooltip => '동영상 제어 잠금';

  @override
  String get videoUnlockTooltip => '동영상 제어 잠금 해제';

  @override
  String uploadTagsSanitized(String tags) {
    return '유효하지 않거나 중복된 태그를 제거했습니다: $tags';
  }

  @override
  String editorDraftsTooltip(int max) {
    return '임시저장 (최대 $max개)';
  }

  @override
  String editorDraftsTitle(int count, int max) {
    return '임시저장 ($count/$max)';
  }

  @override
  String get editorDraftsSaveCurrent => '현재 초안 저장';

  @override
  String get editorDraftsEmpty => '저장된 임시저장 글이 없습니다';

  @override
  String get feedbackPromptTitle => '앱이 마음에 드시나요?';

  @override
  String feedbackPromptBody(String appName) {
    return '그동안 $appName 사용해 주셔서 감사합니다. 도움이 되었다면 GitHub에서 Star를 눌러 주세요.';
  }

  @override
  String get feedbackPromptSettingsHint =>
      '피드백은 언제든지 사이드 메뉴의 앱 정보에서 보낼 수 있습니다.';

  @override
  String get feedbackPromptNever => '다시 표시 안 함';

  @override
  String get feedbackPromptReportBug => '버그 신고';

  @override
  String get feedbackPromptStar => 'GitHub에서 Star하기';

  @override
  String get followEditFailed => '팔로우 업데이트 실패!';

  @override
  String get uploadDraftsTitle => '업로드 임시저장함';

  @override
  String get uploadDraftsEmpty => '임시저장된 업로드가 없습니다';

  @override
  String uploadDraftsCount(int count, int max) {
    return '$count / $max개 저장됨';
  }

  @override
  String get uploadDraftReasonManual => '수동 저장';

  @override
  String get uploadDraftReasonPrecheck => '사전 점검';

  @override
  String get uploadDraftReasonQuota => '한도 도달';

  @override
  String get uploadDraftSavedNotice => '임시저장함에 저장했습니다';

  @override
  String get uploadSaveDraftAction => '임시저장';

  @override
  String get uploadSimulateAction => '미리보기';

  @override
  String get uploadSimulateTitle => '사전 점검 및 미리보기';

  @override
  String get uploadSimulateSubtitle => '로컬 시뮬레이션이며 서버로 전송되지 않습니다.';

  @override
  String get uploadBackToEditAction => '수정으로 돌아가기';

  @override
  String get uploadPrecheckPassed => '모든 로컬 사전 점검을 통과했습니다.';

  @override
  String uploadPrecheckWarningCount(int count) {
    return '주의 $count건';
  }

  @override
  String uploadWarningLowTags(int count, int min) {
    return '태그가 $count개뿐입니다 (최소 $min개 권장).';
  }

  @override
  String get uploadWarningMissingSource => '출처 URL이 비어 있습니다 (입력 권장).';

  @override
  String uploadWarningDnpTag(String tags) {
    return '업로드 금지 (DNP) 관련 태그 감지: $tags';
  }

  @override
  String get uploadPendingShortcutTitle => '내 승인 대기 게시물';

  @override
  String get uploadPendingShortcutSubtitle => 'user:me status:pending 검색';

  @override
  String get uploadPendingViewAction => '대기 목록';

  @override
  String uploadQuotaStatus(int pending, int limit) {
    return '대기: $pending / 한도: $limit';
  }

  @override
  String get uploadQuotaUnlimited => '업로드 한도: 면제';

  @override
  String get uploadQuotaAutoDraftNotice => '업로드 한도에 도달하여 임시저장함에 자동 저장되었습니다.';
}
