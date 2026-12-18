import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Displays non-sensitive app, runtime, display, and preference diagnostics
/// for bug reports, with a quick copy button in the top-right AppBar.
class DiagnosticsPage extends StatelessWidget {
  const DiagnosticsPage({super.key});

  String _buildMode() {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  List<({String section, List<({String label, String value})> entries})>
  _collect(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AppInfo info = AppInfo.instance;
    final Settings? settings = context.read<Settings?>();
    final MediaQueryData media = MediaQuery.of(context);
    final Size size = media.size;

    final List<({String label, String value})> appEntries = [
      (label: l10n.diagAppName, value: info.appName),
      (label: l10n.diagVersion, value: '${info.version}+${info.buildNumber}'),
      (label: l10n.diagPackageName, value: info.packageName),
      (label: l10n.diagBuildMode, value: _buildMode()),
      (label: l10n.diagInstallSource, value: info.source.name),
      (label: l10n.diagDeveloper, value: info.developer),
      (label: 'User-Agent', value: info.userAgent),
    ];

    final List<({String label, String value})> systemEntries = [
      (label: l10n.diagOS, value: Platform.operatingSystem),
      (label: l10n.diagOSVersion, value: Platform.operatingSystemVersion),
      (label: l10n.diagLocale, value: Platform.localeName),
      (label: l10n.diagProcessors, value: '${Platform.numberOfProcessors}'),
      (label: l10n.diagDartVersion, value: Platform.version.split(' ').first),
    ];

    final List<({String label, String value})> displayEntries = [
      (
        label: l10n.diagScreenSize,
        value: '${size.width.round()}×${size.height.round()}',
      ),
      (
        label: l10n.diagPixelRatio,
        value: media.devicePixelRatio.toStringAsFixed(2),
      ),
      (
        label: l10n.diagTextScale,
        value: media.textScaler.scale(1).toStringAsFixed(2),
      ),
      (label: l10n.diagBrightness, value: media.platformBrightness.name),
    ];

    final List<({String label, String value})> prefEntries = settings == null
        ? const []
        : [
            (label: 'theme', value: settings.theme.value.name),
            (label: 'language', value: settings.language.value ?? 'system'),
            (label: 'tileSize', value: settings.tileSize.value.name),
            (label: 'gridDensity', value: settings.gridDensity.value.name),
            (
              label: 'videoResolution',
              value: settings.videoResolution.value.name,
            ),
            (
              label: 'recommendationMode',
              value: settings.recommendationMode.value,
            ),
            (
              label: 'recommendationFilterSeen',
              value: '${settings.recommendationFilterSeen.value}',
            ),
            (label: 'eyeCare', value: '${settings.eyeCare.value}'),
            (
              label: 'eyeCareIntervalMinutes',
              value:
                  '${Settings.clampEyeCareInterval(settings.eyeCareIntervalMinutes.value)}',
            ),
            (label: 'layoutMirror', value: '${settings.layoutMirror.value}'),
            (
              label: 'translationEnabled',
              value: '${settings.translationEnabled.value}',
            ),
            (
              label: 'translationService',
              value: settings.translationService.value,
            ),
          ];

    return [
      (section: l10n.diagSectionApp, entries: appEntries),
      (section: l10n.diagSectionSystem, entries: systemEntries),
      (section: l10n.diagSectionDisplay, entries: displayEntries),
      if (prefEntries.isNotEmpty)
        (section: l10n.diagSectionPreferences, entries: prefEntries),
    ];
  }

  /// Formats diagnostics into a copy-friendly plain-text report.
  static String formatReport(
    List<({String section, List<({String label, String value})> entries})>
    sections,
  ) {
    final buffer = StringBuffer();
    for (final group in sections) {
      buffer.writeln('[${group.section}]');
      for (final entry in group.entries) {
        buffer.writeln('${entry.label}: ${entry.value}');
      }
      buffer.writeln();
    }
    return buffer.toString().trimRight();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = _collect(context);
    final String report = formatReport(sections);

    return Scaffold(
      appBar: DefaultAppBar(
        title: Text(l10n.diagTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_all_outlined),
            tooltip: l10n.diagCopyAll,
            onPressed: () => Share.clipboard(context, report),
          ),
        ],
      ),
      body: LimitedWidthLayout.builder(
        builder: (context) => ListView(
          padding: defaultActionListPadding.add(
            LimitedWidthLayout.of(context).padding,
          ),
          children: [
            for (final group in sections) ...[
              SectionHeader(
                indent: SectionHeader.listTileIndent,
                title: group.section,
              ),
              for (final entry in group.entries)
                ListTile(
                  dense: true,
                  title: Text(entry.label),
                  subtitle: SelectableText(entry.value),
                  trailing: const Icon(Icons.copy, size: 16),
                  onTap: () => Share.clipboard(
                    context,
                    '${entry.label}: ${entry.value}',
                  ),
                ),
              const Divider(),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                l10n.diagPrivacyNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
