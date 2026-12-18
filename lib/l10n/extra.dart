import 'package:e1547/l10n/app_localizations.dart';

/// Additional localized strings for newly added features, keeping generated
/// [AppLocalizations] files untouched while supporting Chinese and English.
///
/// These keys deliberately stay out of the arb files: a key added there
/// would generate an instance getter that silently shadows the one here.
/// When a key migrates into the arb workflow, delete its member below.
extension AppLocalizationsExtra on AppLocalizations {
  bool get _isZh => localeName.startsWith('zh');

  /// Traditional Chinese for the entries the settings and the dialogs
  /// show first; the rest falls back to the simplified text, matching
  /// the generated zh class's partial-override strategy.
  bool get _isHant => localeName.contains('Hant');

  String get settingsClipboardLinkDetection =>
      _isZh ? '剪贴板链接识别' : 'Clipboard link detection';

  String get settingsClipboardLinkDetectionOn => _isZh
      ? '切回应用时自动识别剪贴板中的 e621 链接并提示打开'
      : 'Detect e621 links in clipboard on resume and offer to open';

  String get settingsClipboardLinkDetectionOff =>
      _isZh ? '已关闭剪贴板链接识别' : 'Clipboard link detection disabled';

  String clipboardLinkDetected(String link) =>
      _isZh ? '检测到链接：$link' : 'Link detected: $link';

  String blockSinglePost(String entry) =>
      _isZh ? '仅屏蔽此作品 ($entry)' : 'Block this post ($entry)';

  String blockSelectedPostsConfirm(int count) =>
      _isZh ? '确定要屏蔽选中的 $count 个作品吗？' : 'Block $count selected post(s)?';

  String blockedPostsCount(int count) =>
      _isZh ? '已屏蔽 $count 个作品' : 'Blocked $count post(s)';

  String get blockSelectedPostsFailed =>
      _isZh ? '批量屏蔽失败' : 'Blocking the selected posts failed';

  String get artistTagBlockTitle => _isZh
      ? (_isHant ? '按標籤自動封鎖畫師' : '按 Tag 自动屏蔽画师')
      : 'Auto-block artists by tag';

  String get artistTagBlockEnableTitle =>
      _isZh ? '启用按作品 Tag 自动屏蔽画师' : 'Enable auto-blocking artists by tag';

  String get artistTagBlockEnableSubtitle => _isZh
      ? '当画师发布过包含以下任意 Tag 的作品时，自动屏蔽该画师的全部作品'
      : 'Automatically block all posts from an artist who has posted any trigger tag';

  String get artistTagBlockTriggersTitle =>
      _isZh ? '触发屏蔽的 Tag 列表' : 'Trigger tags';

  String get artistTagBlockTriggersSubtitle =>
      _isZh ? '例如 ai_generated、ai_assisted' : 'e.g. ai_generated, ai_assisted';

  String get artistTagBlockAddLabel => _isZh ? '添加触发 Tag' : 'Add trigger tag';

  String get artistTagBlockAddHint =>
      _isZh ? '输入英文 Tag，如 ai_generated' : 'Enter tag, e.g. ai_generated';

  String artistTagBlockArtistsHeader(int count) =>
      _isZh ? '已自动屏蔽的画师 ($count)' : 'Auto-blocked artists ($count)';

  String get cleanupInvalidFavoritesTitle =>
      _isZh ? (_isHant ? '一鍵清理失效收藏' : '一键清理失效收藏') : 'Clean invalid favorites';

  String get cleanupInvalidFavoritesSubtitle => _isZh
      ? '扫描并移除已删除或失效的收藏作品'
      : 'Scan and remove deleted or invalid favorites';

  String get cleanupScanFailed => _isZh ? '扫描失败' : 'Scan failed';

  String get cleanupScanningTitle =>
      _isZh ? (_isHant ? '正在掃描失效收藏' : '正在扫描失效收藏') : 'Scanning favorites';

  String cleanupScanProgress(int pages, int found) => _isZh
      ? '已扫描 $pages 页，发现 $found 个失效作品...'
      : 'Scanned $pages page(s), found $found invalid post(s)...';

  String get cleanupDoneTitle => _isZh ? '扫描完成' : 'Scan complete';

  String get cleanupNoneFound =>
      _isZh ? '未发现已删除或失效的收藏作品。' : 'No deleted or invalid favorites found.';

  String get cleanupConfirmTitle =>
      _isZh ? (_isHant ? '發現失效收藏' : '发现失效收藏') : 'Invalid favorites found';

  String cleanupConfirmBody(int count) => _isZh
      ? '共检测到 $count 个已删除或失效的收藏作品，是否一键取消收藏？'
      : 'Found $count deleted or invalid favorite(s). Remove them now?';

  String cleanupActionButton(int count) =>
      _isZh ? '清除 ($count)' : 'Remove ($count)';

  String cleanupRemovedSnack(int count) =>
      _isZh ? '已清除 $count 个失效收藏' : 'Removed $count invalid favorite(s)';

  String cleanupDeletedNote(int count) => _isZh
      ? '其中 $count 个作品已删除，无法恢复收藏。'
      : '$count of them are deleted and cannot be re-favorited.';

  String cleanupScanPartial(int pages) => _isZh
      ? '仅扫描了最近 $pages 页，更早的收藏未检查。'
      : 'Only the most recent $pages page(s) were checked.';

  String get settingsEyeCareCountdown =>
      _isZh ? (_isHant ? '護眼倒數計時顯示' : '护眼倒计时显示') : 'Eye care countdown';

  String get settingsEyeCareCountdownSubtitle => _isZh
      ? '在屏幕角落显示距离下次护眼提醒的剩余时间'
      : 'Show remaining time until the next eye care reminder';

  String get postNoteTitle => _isZh ? '作品备注' : 'Post note';
  String get postNoteHint => _isZh
      ? '记录收藏原因、待验证的 Bug 或其他备注...'
      : 'Add a reminder, bug verification note, or comment...';
  String get postNoteSave => _isZh ? '保存备注' : 'Save note';
  String get postNoteDelete => _isZh ? '删除备注' : 'Delete note';
  String get postNoteSaved => _isZh ? '备注已保存' : 'Note saved';
  String get postNoteDeleted => _isZh ? '备注已删除' : 'Note deleted';

  String get collectionsTitle => _isZh ? '收藏集' : 'Collections';
  String get collectionsSubtitle =>
      _isZh ? '按用途分类整理作品（如待验证 Bug、最爱等）' : 'Organize posts into local groups';
  String get collectionsCreate => _isZh ? '新建收藏集' : 'New collection';
  String get collectionsRename => _isZh ? '重命名收藏集' : 'Rename collection';
  String get collectionsDelete => _isZh ? '删除收藏集' : 'Delete collection';
  String collectionsDeleteConfirm(String name) => _isZh
      ? '确定删除收藏集“$name”吗？不会取消原站点收藏。'
      : 'Delete collection "$name"? Your site favorites stay intact.';
  String get collectionsNameHint =>
      _isZh ? '例如：待验证 Bug / 最爱 / 参考' : 'e.g. Bug checks, Favorites';
  String get collectionsEmpty => _isZh ? '暂无收藏集，点击右下角新建' : 'No collections yet';
  String collectionsCount(int count) => _isZh ? '$count 个作品' : '$count post(s)';
  String get collectionsAddTo => _isZh ? '加入收藏集' : 'Add to collection';
  String get collectionsUpdated => _isZh ? '已更新收藏集' : 'Collections updated';
  String get collectionsRemoveFrom =>
      _isZh ? '从当前收藏集移除' : 'Remove from collection';
  String get collectionsEmptyPosts =>
      _isZh ? '此收藏集暂无作品' : 'This collection is empty';

  String get settingsSearchTooltip => _isZh ? '搜索设置' : 'Search settings';
  String get settingsSearchHint =>
      _isZh ? '搜索设置项，如 推荐 / 视频 / 护眼 / 缓存' : 'Search settings...';
  String get settingsSearchEmpty =>
      _isZh ? '未找到匹配的设置项' : 'No matching settings';

  String get settingsRecommendationMode =>
      _isZh ? '推荐策略' : 'Recommendation mode';
  String get recommendationModeFocused => _isZh ? '精准偏好' : 'Focused';
  String get recommendationModeFocusedDesc => _isZh
      ? '约 70% 熟悉题材与关注画师，放宽同作者上限（每页最多 4 张）'
      : '~70% familiar taste & followed artists (up to 4 per artist/page)';
  String get recommendationModeBalanced => _isZh ? '均衡推荐' : 'Balanced';
  String get recommendationModeBalancedDesc => _isZh
      ? '约 50% 个人偏好 + 50% 新鲜发现，同作者每页最多 2 张'
      : '~50% personal taste + 50% discovery (up to 2 per artist/page)';
  String get recommendationModeExplore => _isZh ? '探索发现' : 'Explore';
  String get recommendationModeExploreDesc => _isZh
      ? '约 70% 未关注新画师，强力去重（每页最多 1 张）'
      : '~70% unfollowed discovery (up to 1 per artist/page)';

  String get settingsRecommendationFilterSeen =>
      _isZh ? '过滤已看过的作品' : 'Hide viewed posts';
  String get settingsRecommendationFilterSeenOn => _isZh
      ? '在首页推荐中自动隐藏本地历史浏览过的作品'
      : 'Hide posts already present in local browsing history';
  String get settingsRecommendationFilterSeenOff => _isZh
      ? '推荐中可能再次出现已浏览过的作品'
      : 'Previously viewed posts may reappear in recommendations';

  String get translationTempSwitchTitle =>
      _isZh ? '临时切换翻译模型' : 'Switch engine temporarily';
  String get translationTempSwitchHint => _isZh
      ? '仅对当前会话生效，不会覆盖全局翻译设置'
      : 'Applies to this session only without changing global settings';
  String get translationDefaultBadge => _isZh ? '全局默认' : 'Default';
  String get translationTempActive => _isZh ? '临时' : 'temp';
  String get translationRestoreDefault => _isZh ? '恢复默认' : 'Reset';

  String get settingsEyeCareInterval => _isZh ? '护眼提醒间隔' : 'Reminder interval';
  String settingsEyeCareIntervalValue(int minutes) =>
      _isZh ? '每 $minutes 分钟提醒一次' : 'Every $minutes min';
  String get eyeCareCardTitle => _isZh ? '休息一下眼睛' : 'Time to rest your eyes';
  String eyeCareCardBody(int minutes) => _isZh
      ? '已连续使用 $minutes 分钟，建议远眺 20 秒并轻轻眨眼放松。'
      : "You've been browsing for $minutes min. Look 20 feet away for 20 seconds and blink gently.";
  String get eyeCareCardSnooze => _isZh ? '5 分钟后提醒' : 'Snooze 5 min';
  String get eyeCareCardDone => _isZh ? '好的' : 'Got it';

  String get diagTitle => _isZh ? '诊断信息' : 'Diagnostics';
  String get diagCopyAll => _isZh ? '复制全部诊断信息' : 'Copy all diagnostics';
  String get diagSectionApp => _isZh ? '应用信息' : 'Application';
  String get diagSectionSystem => _isZh ? '系统与运行时' : 'System & Runtime';
  String get diagSectionDisplay => _isZh ? '屏幕与显示' : 'Display';
  String get diagSectionPreferences => _isZh ? '关键配置' : 'Preferences';
  String get diagAppName => _isZh ? '应用名称' : 'App name';
  String get diagVersion => _isZh ? '版本号' : 'Version';
  String get diagPackageName => _isZh ? '包名' : 'Package name';
  String get diagBuildMode => _isZh ? '构建模式' : 'Build mode';
  String get diagInstallSource => _isZh ? '安装来源' : 'Install source';
  String get diagDeveloper => _isZh ? '开发者' : 'Developer';
  String get diagOS => _isZh ? '操作系统' : 'OS';
  String get diagOSVersion => _isZh ? '系统版本' : 'OS version';
  String get diagLocale => _isZh ? '系统区域' : 'System locale';
  String get diagProcessors => _isZh ? 'CPU 核心数' : 'CPU cores';
  String get diagDartVersion => _isZh ? 'Dart 运行时' : 'Dart runtime';
  String get diagScreenSize => _isZh ? '逻辑分辨率' : 'Screen size';
  String get diagPixelRatio => _isZh ? '像素密度' : 'Pixel ratio';
  String get diagTextScale => _isZh ? '字体缩放' : 'Text scale';
  String get diagBrightness => _isZh ? '系统亮度模式' : 'Platform brightness';
  String get diagPrivacyNote => _isZh
      ? '以上信息仅用于排查问题，不包含账号令牌、PIN 或翻译 API 密钥。'
      : 'This report excludes account tokens, PIN hashes, and translation API keys.';

  String get translationServiceEdge =>
      _isZh ? 'Microsoft Edge（免费免密钥）' : 'Microsoft Edge (Free, no key)';

  String get translationDisclaimerTitle =>
      _isZh ? '翻译功能免责声明' : 'Translation Disclaimer';
  String get translationDisclaimerBody => _isZh
      ? '开启翻译后，当前页面待翻译文本将发送至你选择的第三方翻译服务。机翻结果仅供参考，可能存在语义偏差或误译，请勿用于提交敏感个人信息。'
      : 'When enabled, text on the current page is sent to your selected third-party translation service. Machine translations are for reference only and may contain inaccuracies. Please avoid translating sensitive personal information.';
  String get translationDisclaimerDontShowAgain =>
      _isZh ? '不再提示' : "Don't show again";
  String get translationDisclaimerAccept => _isZh ? '继续开启' : 'Enable';

  String get topicCreateTitle => _isZh ? '发布新主题' : 'New topic';
  String get topicCreateFieldTitle => _isZh ? '标题' : 'Title';
  String get topicCreateFieldCategory => _isZh ? '分类' : 'Category';
  String get topicCreateFieldBody => _isZh ? '正文内容' : 'Body';
  String get topicCreateTitleRequired => _isZh ? '请输入标题' : 'Title is required';
  String get topicCreateBodyRequired => _isZh ? '请输入正文内容' : 'Body is required';
  String get topicCreateSuccess => _isZh ? '主题发布成功' : 'Topic created';
  String get topicCreateFailed =>
      _isZh ? '发布主题失败，请检查网络或登录状态' : 'Failed to create topic';
}
