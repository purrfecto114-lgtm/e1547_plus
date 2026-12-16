import 'dart:async';
import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// The tiles that shape how posts are loaded and interacted with.
class SettingsInteractionsSection extends StatelessWidget {
  const SettingsInteractionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      // stretch keeps the section header pinned to the list edge instead
      // of letting the column center its narrower children.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionInteractions,
        ),
        if (!Platform.isIOS)
          ValueListenableBuilder<String?>(
            valueListenable: settings.downloadPath,
            builder: (context, value, child) => ListTile(
              title: Text(l10n.settingsDownloadLocation),
              subtitle: value != null
                  ? Text(Uri.decodeComponent(Uri.parse(value).path))
                  : null,
              leading: const Icon(Icons.folder),
              onTap: () async {
                String? result = await FileDownloader.pickDirectory(
                  initial: value,
                );
                if (result != null) {
                  unawaited(FileDownloader.forgetDirectory(value));
                  settings.downloadPath.value = result;
                }
              },
            ),
          ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.upvoteFavs,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsUpvoteFavorites),
            subtitle: Text(
              value ? l10n.upvoteFavoritesOn : l10n.upvoteFavoritesOff,
            ),
            secondary: const Icon(Icons.arrow_upward),
            value: value,
            onChanged: (value) => settings.upvoteFavs.value = value,
          ),
        ),
        // The recommended feed orders itself by the reader's own
        // history; this is the off switch the ordering answers to.
        ValueListenableBuilder<bool>(
          valueListenable: settings.personalizedRecommendations,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsPersonalizedRecommendations),
            subtitle: Text(value ? l10n.personalizedOn : l10n.personalizedOff),
            secondary: const Icon(Icons.thumb_up),
            value: value,
            onChanged: (value) =>
                settings.personalizedRecommendations.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.swipeToClose,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsSwipeToClose),
            subtitle: Text(value ? l10n.swipeToCloseOn : l10n.swipeToCloseOff),
            secondary: const Icon(Icons.swipe_down),
            value: value,
            onChanged: (value) => settings.swipeToClose.value = value,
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
        const AutoLoadVideosTile(),
        ValueListenableBuilder<bool>(
          valueListenable: settings.clipboardLinkDetection,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsClipboardLinkDetection),
            subtitle: Text(
              value
                  ? l10n.settingsClipboardLinkDetectionOn
                  : l10n.settingsClipboardLinkDetectionOff,
            ),
            secondary: const Icon(Icons.content_paste_go),
            value: value,
            onChanged: (value) => settings.clipboardLinkDetection.value = value,
          ),
        ),
      ],
    );
  }
}
