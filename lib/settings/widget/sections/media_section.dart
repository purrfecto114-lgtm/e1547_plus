import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// Grid layout, thumbnail quality, and video playback settings grouped together.
class SettingsMediaSection extends StatelessWidget {
  const SettingsMediaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionMedia,
        ),
        ValueListenableBuilder<TileSize>(
          valueListenable: settings.tileSize,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.thumbnailSize),
            subtitle: Text(value.localizedTitle(context)),
            leading: const Icon(Icons.grid_view_outlined),
            onTap: () => showPickerDialog<TileSize>(
              context: context,
              title: l10n.thumbnailSize,
              selected: value,
              options: [
                for (final size in TileSize.values)
                  PickerOption(
                    value: size,
                    label: size.localizedTitle(context),
                  ),
              ],
              onSelected: (size) => settings.tileSize.value = size,
            ),
          ),
        ),
        ValueListenableBuilder<GridDensity>(
          valueListenable: settings.gridDensity,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.gridDensity),
            subtitle: Text(value.localizedTitle(context)),
            leading: const Icon(Icons.view_week_outlined),
            onTap: () => showPickerDialog<GridDensity>(
              context: context,
              title: l10n.gridDensity,
              selected: value,
              options: [
                for (final density in GridDensity.values)
                  PickerOption(
                    value: density,
                    label: density.localizedTitle(context),
                  ),
              ],
              onSelected: (density) => settings.gridDensity.value = density,
            ),
          ),
        ),
        ValueListenableBuilder<GridQuilt>(
          valueListenable: settings.quilt,
          builder: (context, value, child) => GridSettingsTile(
            state: value,
            onChange: (value) => settings.quilt.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.showPostInfo,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsPostInfo),
            subtitle: Text(value ? l10n.postInfoShown : l10n.postInfoHidden),
            secondary: const Icon(Icons.subtitles),
            value: value,
            onChanged: (value) => settings.showPostInfo.value = value,
          ),
        ),
        ValueListenableBuilder<ThumbnailQuality>(
          valueListenable: settings.thumbnailQuality,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.thumbnailQuality),
            subtitle: Text(value.localizedTitle(context)),
            leading: const Icon(Icons.image_outlined),
            onTap: () => showPickerDialog<ThumbnailQuality>(
              context: context,
              title: l10n.thumbnailQuality,
              selected: value,
              options: [
                for (final quality in ThumbnailQuality.values)
                  PickerOption(
                    value: quality,
                    label: quality.localizedTitle(context),
                  ),
              ],
              onSelected: (quality) =>
                  settings.thumbnailQuality.value = quality,
            ),
          ),
        ),
        ValueListenableBuilder<VideoResolution>(
          valueListenable: settings.videoResolution,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.videoQuality),
            subtitle: Text(value.localizedTitle(context)),
            leading: const Icon(Icons.video_settings),
            onTap: () => showPickerDialog<VideoResolution>(
              context: context,
              title: l10n.videoQuality,
              note: l10n.videoResNote,
              selected: value,
              options: [
                for (final resolution in VideoResolution.values)
                  PickerOption(
                    value: resolution,
                    label: resolution.localizedTitle(context),
                  ),
              ],
              onSelected: (resolution) =>
                  settings.videoResolution.value = resolution,
            ),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.muteVideos,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsVideoVolume),
            subtitle: Text(value ? l10n.videoMuted : l10n.videoWithSound),
            secondary: Icon(value ? Icons.volume_off : Icons.volume_up),
            value: value,
            onChanged: (value) => settings.muteVideos.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.rotateVideosToAspect,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsRotateVideos),
            subtitle: Text(
              value
                  ? l10n.settingsRotateVideosOnHint
                  : l10n.settingsRotateVideosOffHint,
            ),
            secondary: const Icon(Icons.screen_rotation),
            value: value,
            onChanged: (value) => settings.rotateVideosToAspect.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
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
        const AutoLoadVideosTile(),
      ],
    );
  }
}
