import 'dart:async';
import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// Interaction gestures, clipboard helpers, and download location settings.
class SettingsInteractionsSection extends StatelessWidget {
  const SettingsInteractionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionInteractionsDownloads,
        ),
        if (!Platform.isIOS) const SettingsDownloadLocationTile(),
        const SettingsHideDownloadsTile(),
        ValueListenableBuilder<bool>(
          valueListenable: settings.deniedNotifications,
          builder: (context, denied, child) =>
              denied ? child! : const SizedBox.shrink(),
          child: ListTile(
            leading: const Icon(Icons.notifications_off),
            title: Text(l10n.settingsNotificationsDenied),
            subtitle: Text(l10n.settingsNotificationsDeniedSubtitle),
            isThreeLine: true,
            trailing: TextButton.icon(
              // The scheme lands on the app's own system settings
              // page, one tap from its notification switch.
              onPressed: () => launch('app-settings:'),
              icon: const Icon(Icons.settings),
              label: Text(l10n.settingsOpenSystemSettings),
            ),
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

/// The download location picker, shared between the interactions section and
/// the settings search index so both stay in step.
class SettingsDownloadLocationTile extends StatelessWidget {
  const SettingsDownloadLocationTile({super.key});

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<String?>(
      valueListenable: settings.downloadPath,
      builder: (context, value, child) => ListTile(
        title: Text(l10n.settingsDownloadLocation),
        subtitle: value != null
            ? Text(Uri.decodeComponent(Uri.parse(value).path))
            : null,
        leading: const Icon(Icons.folder),
        onTap: () async {
          final String? result = await FileDownloader.pickDirectory(
            initial: value,
          );
          if (result != null) {
            unawaited(FileDownloader.forgetDirectory(value));
            settings.downloadPath.value = result;
          }
        },
      ),
    );
  }
}

/// Whether finished downloads keep out of the system gallery, staying
/// in app-private storage instead. Shared between the interactions
/// section and the settings search index.
class SettingsHideDownloadsTile extends StatelessWidget {
  const SettingsHideDownloadsTile({super.key});

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<bool>(
      valueListenable: settings.hideDownloadsFromGallery,
      builder: (context, value, child) => SwitchListTile(
        title: Text(l10n.settingsHideDownloads),
        subtitle: Text(
          value ? l10n.settingsHideDownloadsOn : l10n.settingsHideDownloadsOff,
        ),
        secondary: const Icon(Icons.hide_image_outlined),
        value: value,
        onChanged: (value) => settings.hideDownloadsFromGallery.value = value,
      ),
    );
  }
}
