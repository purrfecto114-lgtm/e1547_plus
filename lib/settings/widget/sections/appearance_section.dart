import 'package:collection/collection.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// Display, language, translation, handedness, and eye-care settings.
class SettingsAppearanceSection extends StatelessWidget {
  const SettingsAppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          indent: SectionHeader.listTileIndent,
          title: l10n.sectionDisplay,
        ),
        ValueListenableBuilder<AppTheme>(
          valueListenable: settings.theme,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.settingsTheme),
            subtitle: Text(localizedThemeName(context, value)),
            leading: const Icon(Icons.brightness_6),
            onTap: () => showPickerDialog<AppTheme>(
              context: context,
              title: l10n.settingsTheme,
              options: [
                for (final theme in AppTheme.values)
                  PickerOption(
                    value: theme,
                    label: localizedThemeName(context, theme),
                    trailing: Container(
                      height: 28,
                      width: 28,
                      decoration: theme.swatch.copyWith(
                        border: Border.all(
                          color: Theme.of(context).iconTheme.color!,
                        ),
                      ),
                    ),
                  ),
              ],
              onSelected: (theme) => settings.theme.value = theme,
            ),
          ),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: settings.language,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.settingsLanguage),
            subtitle: Text(
              value == null
                  ? l10n.languageSystemDefault
                  : appLanguages
                            .firstWhereOrNull((e) => e.value == value)
                            ?.label ??
                        value,
            ),
            leading: const Icon(Icons.translate),
            onTap: () => showPickerDialog<String?>(
              context: context,
              title: l10n.settingsLanguage,
              selected: value,
              options: [
                PickerOption(value: null, label: l10n.languageSystemDefault),
                for (final language in appLanguages)
                  PickerOption(value: language.value, label: language.label),
              ],
              onSelected: (language) => settings.language.value = language,
            ),
          ),
        ),
        if (PlatformCapabilities.hasTranslation)
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(l10n.settingsTranslation),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const TranslationSection(),
              ),
            ),
          ),
        ValueListenableBuilder<Handedness>(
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
        ValueListenableBuilder<bool>(
          valueListenable: settings.eyeCare,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.settingsEyeCare),
            subtitle: Text(l10n.settingsEyeCareSubtitle),
            secondary: const Icon(Icons.remove_red_eye),
            value: value,
            onChanged: (value) => settings.eyeCare.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.eyeCare,
          builder: (context, eyeCareOn, child) {
            if (!eyeCareOn) return const SizedBox.shrink();
            return Column(
              children: [
                ValueListenableBuilder<int>(
                  valueListenable: settings.eyeCareIntervalMinutes,
                  builder: (context, minutes, child) {
                    final int clamped = Settings.clampEyeCareInterval(minutes);
                    return ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: Text(l10n.settingsEyeCareInterval),
                      subtitle: Text(
                        l10n.settingsEyeCareIntervalValue(clamped),
                      ),
                      onTap: () => showEyeCareIntervalDialog(context, settings),
                    );
                  },
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: settings.eyeCareCountdown,
                  builder: (context, value, child) => SwitchListTile(
                    title: Text(l10n.settingsEyeCareCountdown),
                    subtitle: Text(l10n.settingsEyeCareCountdownSubtitle),
                    secondary: const Icon(Icons.timer_outlined),
                    value: value,
                    onChanged: (v) => settings.eyeCareCountdown.value = v,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Dialog letting the user pick a custom eye care reminder interval
/// between [Settings.minEyeCareIntervalMinutes] and
/// [Settings.maxEyeCareIntervalMinutes].
Future<void> showEyeCareIntervalDialog(
  BuildContext context,
  Settings settings,
) async {
  final int initial = Settings.clampEyeCareInterval(
    settings.eyeCareIntervalMinutes.value,
  );
  final int? selected = await showDialog<int>(
    context: context,
    builder: (dialogContext) => _EyeCareIntervalDialog(initialMinutes: initial),
  );
  if (selected != null) {
    settings.eyeCareIntervalMinutes.value = Settings.clampEyeCareInterval(
      selected,
    );
  }
}

class _EyeCareIntervalDialog extends StatefulWidget {
  const _EyeCareIntervalDialog({required this.initialMinutes});

  final int initialMinutes;

  @override
  State<_EyeCareIntervalDialog> createState() => _EyeCareIntervalDialogState();
}

class _EyeCareIntervalDialogState extends State<_EyeCareIntervalDialog> {
  static const List<int> _presets = [10, 20, 30, 45, 60, 90, 120];
  late int _minutes = widget.initialMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsEyeCareInterval),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsEyeCareIntervalValue(_minutes),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: _minutes.toDouble(),
            min: Settings.minEyeCareIntervalMinutes.toDouble(),
            max: Settings.maxEyeCareIntervalMinutes.toDouble(),
            divisions:
                (Settings.maxEyeCareIntervalMinutes -
                    Settings.minEyeCareIntervalMinutes) ~/
                5,
            label: '$_minutes min',
            onChanged: (v) => setState(() => _minutes = v.round()),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in _presets)
                ChoiceChip(
                  label: Text('${preset}m'),
                  selected: _minutes == preset,
                  onSelected: (_) => setState(() => _minutes = preset),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_minutes),
          child: Text(l10n.actionOk),
        ),
      ],
    );
  }
}
