import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// Home recommendation tuning tiles (3-tier mode and seen-history filter).
class SettingsRecommendationsSection extends StatelessWidget {
  const SettingsRecommendationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionRecommendations,
        ),
        ValueListenableBuilder<String>(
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
              subtitle: Text(label),
              onTap: () => showRecommendationModeDialog(context, settings),
            );
          },
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.recommendationFilterSeen,
          builder: (context, value, child) => SwitchListTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: Text(l10n.settingsRecommendationFilterSeen),
            subtitle: Text(
              value
                  ? l10n.settingsRecommendationFilterSeenOn
                  : l10n.settingsRecommendationFilterSeenOff,
            ),
            value: value,
            onChanged: (v) => settings.recommendationFilterSeen.value = v,
          ),
        ),
      ],
    );
  }
}

/// Opens the 3-tier recommendation mode picker dialog.
Future<void> showRecommendationModeDialog(
  BuildContext context,
  Settings settings,
) async {
  final l10n = AppLocalizations.of(context);
  final String current = settings.recommendationMode.value;
  final String? selected = await showDialog<String>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(l10n.settingsRecommendationMode),
      children: [
        RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.of(dialogContext).pop(v),
          child: Column(
            children: [
              RadioListTile<String>(
                value: 'focused',
                title: Text(l10n.recommendationModeFocused),
                subtitle: Text(l10n.recommendationModeFocusedDesc),
              ),
              RadioListTile<String>(
                value: 'balanced',
                title: Text(l10n.recommendationModeBalanced),
                subtitle: Text(l10n.recommendationModeBalancedDesc),
              ),
              RadioListTile<String>(
                value: 'explore',
                title: Text(l10n.recommendationModeExplore),
                subtitle: Text(l10n.recommendationModeExploreDesc),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  if (selected != null) {
    settings.recommendationMode.value = selected;
  }
}
