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
}
