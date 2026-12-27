import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// The app's main settings page.
///
/// Uses a flat, domain-grouped layout with an AppBar search button so every
/// preference is reachable directly without nested accordions.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<Settings>(
      builder: (context, settings, child) => Scaffold(
        appBar: DefaultAppBar(
          title: Text(l10n.settingsTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: l10n.settingsSearchTooltip,
              onPressed: () => showSearch<void>(
                context: context,
                delegate: _SettingsSearchDelegate(
                  settings: settings,
                  hintText: l10n.settingsSearchHint,
                ),
              ),
            ),
          ],
        ),
        body: LimitedWidthLayout.builder(
          builder: (context) => ListView(
            primary: true,
            padding: defaultActionListPadding.add(
              LimitedWidthLayout.of(context).padding,
            ),
            children: [
              SectionHeader(
                indent: SectionHeader.listTileIndent,
                title: l10n.sectionAccount,
              ),
              Consumer<IdentityClient>(
                builder: (context, client, child) => IdentityTile(
                  identity: client.identity,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const IdentitiesPage(),
                    ),
                  ),
                  trailing: const Icon(Icons.swap_horiz),
                ),
              ),
              const SettingsUserSection(),
              const Divider(),
              const SettingsRecommendationsSection(),
              const Divider(),
              const SettingsAppearanceSection(),
              const Divider(),
              const SettingsMediaSection(),
              const Divider(),
              const SettingsInteractionsSection(),
              const Divider(),
              const SettingsSecuritySection(),
              const Divider(),
              const SettingsStorageSection(),
              const Divider(),
              const SettingsDevelopmentSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSearchEntry {
  const _SettingsSearchEntry({
    required this.title,
    required this.section,
    required this.icon,
    required this.keywords,
    required this.builder,
  });

  final String title;
  final String section;
  final IconData icon;
  final List<String> keywords;
  final Widget Function(BuildContext context, Settings settings) builder;

  bool matches(String rawQuery) {
    final String query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    final haystack = [title, section, ...keywords].join(' ').toLowerCase();
    return query.split(RegExp(r'\s+')).every(haystack.contains);
  }
}

List<_SettingsSearchEntry> _buildSearchEntries(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return [
    _SettingsSearchEntry(
      title: l10n.sectionAccount,
      section: l10n.sectionAccount,
      icon: Icons.switch_account,
      keywords: const ['account', 'identity', 'login', '账号', '登录', '切换'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.switch_account),
        title: Text(l10n.sectionAccount),
        subtitle: Text(l10n.sectionAccount),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const IdentitiesPage()),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsBlacklist,
      section: l10n.sectionUser,
      icon: Icons.block,
      keywords: const ['blacklist', 'denylist', 'block', '黑名单', '屏蔽'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.block),
        title: Text(l10n.settingsBlacklist),
        subtitle: Text(l10n.sectionUser),
        onTap: () => Navigator.pushNamed(context, '/blacklist'),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsFollows,
      section: l10n.sectionUser,
      icon: Icons.person_add,
      keywords: const ['follows', 'artist', 'subscribe', '关注', '订阅', '画师'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.person_add),
        title: Text(l10n.settingsFollows),
        subtitle: Text(l10n.sectionUser),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FollowEditor()),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsHistory,
      section: l10n.sectionUser,
      icon: Icons.history,
      keywords: const ['history', 'visited', '历史', '浏览'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.history),
        title: Text(l10n.settingsHistory),
        subtitle: Text(l10n.sectionUser),
        onTap: () => Navigator.pushNamed(context, '/history'),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsRecommendationMode,
      section: l10n.sectionRecommendations,
      icon: Icons.explore_outlined,
      keywords: const [
        'recommend',
        'discovery',
        'explore',
        'balanced',
        'focused',
        '推荐',
        '策略',
        '探索',
        '均衡',
        '精准',
      ],
      builder: (context, settings) => ValueListenableBuilder<String>(
        valueListenable: settings.recommendationMode,
        builder: (context, value, child) {
          final String label = switch (value) {
            'focused' => l10n.recommendationModeFocused,
            'explore' => l10n.recommendationModeExplore,
            _ => l10n.recommendationModeBalanced,
          };
          return ListTile(
            leading: const Icon(Icons.explore_outlined),
            title: Text(l10n.settingsRecommendationMode),
            subtitle: Text('${l10n.sectionRecommendations} · $label'),
            onTap: () => showRecommendationModeDialog(context, settings),
          );
        },
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsRecommendationFilterSeen,
      section: l10n.sectionRecommendations,
      icon: Icons.visibility_off_outlined,
      keywords: const [
        'seen',
        'history',
        'filter',
        'recommend',
        '过滤',
        '看过',
        '推荐',
        '历史',
      ],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.recommendationFilterSeen,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.visibility_off_outlined),
          title: Text(l10n.settingsRecommendationFilterSeen),
          subtitle: Text(l10n.sectionRecommendations),
          value: value,
          onChanged: (v) => settings.recommendationFilterSeen.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsTheme,
      section: l10n.sectionDisplay,
      icon: Icons.brightness_6,
      keywords: const ['theme', 'dark', 'light', 'color', '主题', '暗色', '浅色'],
      builder: (context, settings) => ValueListenableBuilder<AppTheme>(
        valueListenable: settings.theme,
        builder: (context, value, child) => ListTile(
          leading: const Icon(Icons.brightness_6),
          title: Text(l10n.settingsTheme),
          subtitle: Text(
            '${l10n.sectionDisplay} · ${localizedThemeName(context, value)}',
          ),
          onTap: () => showPickerDialog<AppTheme>(
            context: context,
            title: l10n.settingsTheme,
            options: [
              for (final theme in AppTheme.values)
                PickerOption(
                  value: theme,
                  label: localizedThemeName(context, theme),
                ),
            ],
            onSelected: (theme) => settings.theme.value = theme,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsLanguage,
      section: l10n.sectionDisplay,
      icon: Icons.translate,
      keywords: const [
        'language',
        'locale',
        'chinese',
        'english',
        '语言',
        '中文',
        '英文',
      ],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.translate),
        title: Text(l10n.settingsLanguage),
        subtitle: Text(l10n.sectionDisplay),
        onTap: () => showPickerDialog<String?>(
          context: context,
          title: l10n.settingsLanguage,
          selected: settings.language.value,
          options: [
            PickerOption(value: null, label: l10n.languageSystemDefault),
            for (final language in appLanguages)
              PickerOption(
                value: language.value,
                label: machineTranslatedLanguages.contains(language.value)
                    ? '${language.label} · ${l10n.machineTranslatedLanguage}'
                    : language.label,
              ),
          ],
          onSelected: (language) => settings.language.value = language,
        ),
      ),
    ),
    if (PlatformCapabilities.hasTranslation)
      _SettingsSearchEntry(
        title: l10n.settingsTranslation,
        section: l10n.sectionDisplay,
        icon: Icons.swap_horiz,
        keywords: const ['translation', 'translate', 'engine', '翻译', '词典'],
        builder: (context, settings) => ListTile(
          leading: const Icon(Icons.swap_horiz),
          title: Text(l10n.settingsTranslation),
          subtitle: Text(l10n.sectionDisplay),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const TranslationSection()),
          ),
        ),
      ),
    _SettingsSearchEntry(
      title: l10n.settingsEyeCare,
      section: l10n.sectionDisplay,
      icon: Icons.remove_red_eye,
      keywords: const ['eye', 'care', 'reminder', 'rest', '护眼', '提醒', '休息'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.eyeCare,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.remove_red_eye),
          title: Text(l10n.settingsEyeCare),
          subtitle: Text(l10n.sectionDisplay),
          value: value,
          onChanged: (v) => settings.eyeCare.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsEyeCareInterval,
      section: l10n.sectionDisplay,
      icon: Icons.schedule_outlined,
      keywords: const [
        'eye',
        'interval',
        'minute',
        'timer',
        '护眼',
        '间隔',
        '时间',
        '分钟',
      ],
      builder: (context, settings) => ValueListenableBuilder<int>(
        valueListenable: settings.eyeCareIntervalMinutes,
        builder: (context, minutes, child) {
          final int clamped = Settings.clampEyeCareInterval(minutes);
          return ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.settingsEyeCareInterval),
            subtitle: Text(
              '${l10n.sectionDisplay} · ${l10n.settingsEyeCareIntervalValue(clamped)}',
            ),
            onTap: () => showEyeCareIntervalDialog(context, settings),
          );
        },
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsEyeCareCountdown,
      section: l10n.sectionDisplay,
      icon: Icons.timer_outlined,
      keywords: const ['countdown', 'timer', 'eye', '护眼', '倒计时'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.eyeCareCountdown,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.timer_outlined),
          title: Text(l10n.settingsEyeCareCountdown),
          subtitle: Text(l10n.sectionDisplay),
          value: value,
          onChanged: (v) => settings.eyeCareCountdown.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.thumbnailSize,
      section: l10n.sectionMedia,
      icon: Icons.grid_view_outlined,
      keywords: const ['thumbnail', 'size', 'tile', 'grid', '缩略图', '大小', '网格'],
      builder: (context, settings) => ValueListenableBuilder<TileSize>(
        valueListenable: settings.tileSize,
        builder: (context, value, child) => ListTile(
          leading: const Icon(Icons.grid_view_outlined),
          title: Text(l10n.thumbnailSize),
          subtitle: Text(
            '${l10n.sectionMedia} · ${value.localizedTitle(context)}',
          ),
          onTap: () => showPickerDialog<TileSize>(
            context: context,
            title: l10n.thumbnailSize,
            selected: value,
            options: [
              for (final size in TileSize.values)
                PickerOption(value: size, label: size.localizedTitle(context)),
            ],
            onSelected: (size) => settings.tileSize.value = size,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.gridDensity,
      section: l10n.sectionMedia,
      icon: Icons.view_week_outlined,
      keywords: const ['grid', 'density', 'column', '网格', '密度', '列数'],
      builder: (context, settings) => ValueListenableBuilder<GridDensity>(
        valueListenable: settings.gridDensity,
        builder: (context, value, child) => ListTile(
          leading: const Icon(Icons.view_week_outlined),
          title: Text(l10n.gridDensity),
          subtitle: Text(
            '${l10n.sectionMedia} · ${value.localizedTitle(context)}',
          ),
          onTap: () => showPickerDialog<GridDensity>(
            context: context,
            title: l10n.gridDensity,
            selected: value,
            options: [
              for (final d in GridDensity.values)
                PickerOption(value: d, label: d.localizedTitle(context)),
            ],
            onSelected: (d) => settings.gridDensity.value = d,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.thumbnailQuality,
      section: l10n.sectionMedia,
      icon: Icons.image_outlined,
      keywords: const ['thumbnail', 'quality', 'image', '缩略图', '画质', '质量'],
      builder: (context, settings) => ValueListenableBuilder<ThumbnailQuality>(
        valueListenable: settings.thumbnailQuality,
        builder: (context, value, child) => ListTile(
          leading: const Icon(Icons.image_outlined),
          title: Text(l10n.thumbnailQuality),
          subtitle: Text(
            '${l10n.sectionMedia} · ${value.localizedTitle(context)}',
          ),
          onTap: () => showPickerDialog<ThumbnailQuality>(
            context: context,
            title: l10n.thumbnailQuality,
            selected: value,
            options: [
              for (final q in ThumbnailQuality.values)
                PickerOption(value: q, label: q.localizedTitle(context)),
            ],
            onSelected: (q) => settings.thumbnailQuality.value = q,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsPostInfo,
      section: l10n.sectionMedia,
      icon: Icons.subtitles,
      keywords: const ['post', 'info', 'badge', '角标', '作品信息'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.showPostInfo,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.subtitles),
          title: Text(l10n.settingsPostInfo),
          subtitle: Text(l10n.sectionMedia),
          value: value,
          onChanged: (v) => settings.showPostInfo.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.videoQuality,
      section: l10n.sectionMedia,
      icon: Icons.video_settings,
      keywords: const ['video', 'quality', 'resolution', '视频', '画质', '分辨率'],
      builder: (context, settings) => ValueListenableBuilder<VideoResolution>(
        valueListenable: settings.videoResolution,
        builder: (context, value, child) => ListTile(
          leading: const Icon(Icons.video_settings),
          title: Text(l10n.videoQuality),
          subtitle: Text(
            '${l10n.sectionMedia} · ${value.localizedTitle(context)}',
          ),
          onTap: () => showPickerDialog<VideoResolution>(
            context: context,
            title: l10n.videoQuality,
            note: l10n.videoResNote,
            selected: value,
            options: [
              for (final r in VideoResolution.values)
                PickerOption(value: r, label: r.localizedTitle(context)),
            ],
            onSelected: (r) => settings.videoResolution.value = r,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsVideoVolume,
      section: l10n.sectionMedia,
      icon: Icons.volume_off,
      keywords: const ['video', 'mute', 'sound', 'volume', '视频', '静音', '音量'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.muteVideos,
        builder: (context, value, child) => SwitchListTile(
          secondary: Icon(value ? Icons.volume_off : Icons.volume_up),
          title: Text(l10n.settingsVideoVolume),
          subtitle: Text(l10n.sectionMedia),
          value: value,
          onChanged: (v) => settings.muteVideos.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsRotateVideos,
      section: l10n.sectionMedia,
      icon: Icons.screen_rotation,
      keywords: const ['video', 'rotate', 'orientation', '视频', '旋转'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.rotateVideosToAspect,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.screen_rotation),
          title: Text(l10n.settingsRotateVideos),
          subtitle: Text(l10n.sectionMedia),
          value: value,
          onChanged: (v) => settings.rotateVideosToAspect.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsUpvoteFavorites,
      section: l10n.sectionInteractionsDownloads,
      icon: Icons.arrow_upward,
      keywords: const ['upvote', 'favorite', 'fav', '点赞', '收藏'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.upvoteFavs,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.arrow_upward),
          title: Text(l10n.settingsUpvoteFavorites),
          subtitle: Text(l10n.sectionInteractionsDownloads),
          value: value,
          onChanged: (v) => settings.upvoteFavs.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsSwipeToClose,
      section: l10n.sectionInteractionsDownloads,
      icon: Icons.swipe_down,
      keywords: const ['swipe', 'close', 'gesture', '下拉', '关闭', '手势'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.swipeToClose,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.swipe_down),
          title: Text(l10n.settingsSwipeToClose),
          subtitle: Text(l10n.sectionInteractionsDownloads),
          value: value,
          onChanged: (v) => settings.swipeToClose.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsClipboardLinkDetection,
      section: l10n.sectionInteractionsDownloads,
      icon: Icons.content_paste_go,
      keywords: const ['clipboard', 'link', 'paste', '剪贴板', '链接'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.clipboardLinkDetection,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.content_paste_go),
          title: Text(l10n.settingsClipboardLinkDetection),
          subtitle: Text(l10n.sectionInteractionsDownloads),
          value: value,
          onChanged: (v) => settings.clipboardLinkDetection.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsClearCache,
      section: l10n.sectionStorage,
      icon: Icons.cleaning_services_outlined,
      keywords: const ['cache', 'clear', 'storage', '缓存', '清理', '存储'],
      builder: (context, settings) => const CacheClearTile(),
    ),
    if (!Platform.isIOS)
      _SettingsSearchEntry(
        title: l10n.settingsDownloadLocation,
        section: l10n.sectionInteractionsDownloads,
        icon: Icons.folder,
        keywords: const [
          'download',
          'path',
          'save',
          'folder',
          'location',
          '下载',
          '路径',
          '保存',
          '位置',
        ],
        builder: (context, settings) => const SettingsDownloadLocationTile(),
      ),
    _SettingsSearchEntry(
      title: l10n.settingsDisableFullscreenVideoSwipe,
      section: l10n.sectionMedia,
      icon: Icons.lock_outline,
      keywords: const [
        'video',
        'fullscreen',
        'swipe',
        'lock',
        'post',
        '视频',
        '全屏',
        '滑动',
        '切帖',
        '锁定',
        '防误触',
      ],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.disableFullscreenVideoSwipe,
        builder: (context, value, child) => SwitchListTile(
          title: Text(l10n.settingsDisableFullscreenVideoSwipe),
          subtitle: Text(
            value
                ? l10n.settingsDisableFullscreenVideoSwipeOn
                : l10n.settingsDisableFullscreenVideoSwipeOff,
          ),
          secondary: Icon(
            value ? Icons.lock_outline : Icons.swipe_outlined,
          ),
          value: value,
          onChanged: (value) =>
              settings.disableFullscreenVideoSwipe.value = value,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsHideDownloads,
      section: l10n.sectionInteractionsDownloads,
      icon: Icons.hide_image_outlined,
      keywords: const [
        'download',
        'gallery',
        'hide',
        'privacy',
        'nomedia',
        'encrypt',
        'encrypted',
        'bin',
        '下载',
        '相册',
        '隐藏',
        '隐私',
        '加密',
        '防扫描',
      ],
      builder: (context, settings) => const SettingsHideDownloadsTile(),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsCacheSize,
      section: l10n.sectionStorage,
      icon: Icons.storage_outlined,
      keywords: const ['cache', 'size', 'limit', '缓存', '上限', '大小'],
      builder: (context, settings) => const SettingsCacheSizeTile(),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsPinLock,
      section: l10n.sectionSecurity,
      icon: Icons.pin,
      keywords: const ['pin', 'lock', 'passcode', '密码', '锁'],
      builder: (context, settings) => const SettingsPinLockTile(),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsBiometricLock,
      section: l10n.sectionSecurity,
      icon: Icons.fingerprint,
      keywords: const ['biometric', 'fingerprint', '指纹', '生物识别'],
      builder: (context, settings) => const SettingsBiometricLockTile(),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsSecureDisplay,
      section: l10n.sectionSecurity,
      icon: Icons.security,
      keywords: const [
        'secure',
        'display',
        'screenshot',
        'privacy',
        '安全',
        '防截屏',
        '隐私',
      ],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.secureDisplay,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.security),
          title: Text(l10n.settingsSecureDisplay),
          subtitle: Text(l10n.sectionSecurity),
          value: value,
          onChanged: (v) => settings.secureDisplay.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsIncognitoKeyboard,
      section: l10n.sectionSecurity,
      icon: Icons.keyboard_alt_outlined,
      keywords: const [
        'keyboard',
        'incognito',
        'input',
        'keyboard',
        '无痕',
        '键盘',
      ],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.incognitoKeyboard,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.keyboard_alt_outlined),
          title: Text(l10n.settingsIncognitoKeyboard),
          subtitle: Text(l10n.sectionSecurity),
          value: value,
          onChanged: (v) => settings.incognitoKeyboard.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsHandedness,
      section: l10n.sectionDisplay,
      icon: Icons.back_hand_outlined,
      keywords: const [
        'handedness',
        'left',
        'right',
        'mirror',
        'layout',
        '利手',
        '左撇',
        '镜像',
        '布局',
      ],
      builder: (context, settings) => ValueListenableBuilder<Handedness>(
        valueListenable: settings.handedness,
        builder: (context, value, child) => ValueListenableBuilder<bool>(
          valueListenable: settings.layoutMirror,
          builder: (context, mirror, child) => HandednessSettingsTile(
            state: value,
            onChange: (value) => settings.handedness.value = value,
            mirror: mirror,
            onMirrorChange: (value) => settings.layoutMirror.value = value,
          ),
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsQuilt,
      section: l10n.sectionMedia,
      icon: Icons.dashboard_outlined,
      keywords: const ['quilt', 'grid', 'layout', 'mosaic', '拼接', '网格'],
      builder: (context, settings) => ValueListenableBuilder<GridQuilt>(
        valueListenable: settings.quilt,
        builder: (context, value, child) => GridSettingsTile(
          state: value,
          onChange: (value) => settings.quilt.value = value,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsAutoLoadVideos,
      section: l10n.sectionMedia,
      icon: Icons.download_for_offline_outlined,
      keywords: const ['video', 'auto', 'load', 'preload', '视频', '自动加载', '预载'],
      builder: (context, settings) => const AutoLoadVideosTile(),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsDeveloperMode,
      section: l10n.sectionDevelopment,
      icon: Icons.developer_mode,
      keywords: const ['developer', 'dev', 'debug', '开发者', '调试'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.showDev,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.developer_mode),
          title: Text(l10n.settingsDeveloperMode),
          subtitle: Text(l10n.sectionDevelopment),
          value: value,
          onChanged: (v) => settings.showDev.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsUpdaterBeta,
      section: l10n.sectionDevelopment,
      icon: Icons.update,
      keywords: const ['beta', 'update', 'channel', '更新', '测试版'],
      builder: (context, settings) => ValueListenableBuilder<bool>(
        valueListenable: settings.updaterBeta,
        builder: (context, value, child) => SwitchListTile(
          secondary: const Icon(Icons.update),
          title: Text(l10n.settingsUpdaterBeta),
          subtitle: Text(l10n.sectionDevelopment),
          value: value,
          onChanged: (v) => settings.updaterBeta.value = v,
        ),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.logsTitle,
      section: l10n.sectionDevelopment,
      icon: Icons.format_list_numbered,
      keywords: const ['log', 'error', 'debug', '日志', '错误'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.format_list_numbered),
        title: Text(l10n.logsTitle),
        subtitle: Text(l10n.sectionDevelopment),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const LogsPage())),
      ),
    ),
    _SettingsSearchEntry(
      title: l10n.settingsDatabase,
      section: l10n.sectionDevelopment,
      icon: Icons.storage,
      keywords: const ['database', 'sqlite', 'db', '数据库'],
      builder: (context, settings) => ListTile(
        leading: const Icon(Icons.storage),
        title: Text(l10n.settingsDatabase),
        subtitle: Text(l10n.sectionDevelopment),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const DatabaseManagementPage(),
          ),
        ),
      ),
    ),
  ];
}

class _SettingsSearchDelegate extends SearchDelegate<void> {
  _SettingsSearchDelegate({required this.settings, required String hintText})
    : super(searchFieldLabel: hintText);

  final Settings settings;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildMatches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches(context);

  Widget _buildMatches(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matches = _buildSearchEntries(
      context,
    ).where((entry) => entry.matches(query)).toList();
    if (matches.isEmpty) {
      return IconMessage(
        icon: const Icon(Icons.search_off),
        title: Text(l10n.settingsSearchEmpty),
      );
    }
    final Map<String, List<_SettingsSearchEntry>> grouped = {};
    for (final entry in matches) {
      grouped.putIfAbsent(entry.section, () => []).add(entry);
    }
    final sections = grouped.entries.toList();
    final List<Widget> children = [];
    for (var i = 0; i < sections.length; i++) {
      if (i > 0) {
        children.add(const Divider());
      }
      children.add(
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: sections[i].key,
        ),
      );
      for (final entry in sections[i].value) {
        children.add(entry.builder(context, settings));
      }
    }
    return LimitedWidthLayout.builder(
      builder: (context) => ListView(
        padding: defaultActionListPadding.add(
          LimitedWidthLayout.of(context).padding,
        ),
        children: children,
      ),
    );
  }
}
