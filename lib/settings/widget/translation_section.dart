import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

/// The translation settings screen.
///
/// The on/off switch lives here: the feature ships as a beta, so the
/// settings carry it, not a page's app bar.
class TranslationSection extends StatefulWidget {
  const TranslationSection({super.key});

  @override
  State<TranslationSection> createState() => _TranslationSectionState();
}

class _TranslationSectionState extends State<TranslationSection> {
  late final TextEditingController endpoint;
  late final TextEditingController model;
  late final TextEditingController apiKey;

  @override
  void initState() {
    super.initState();
    // The controllers read the stored values once and survive the
    // rebuilds, so what the user typed stays; the fields write every
    // change straight into their setting.
    final settings = context.read<Settings>();
    endpoint = TextEditingController(
      text: settings.translationEndpoint.value,
    );
    model = TextEditingController(text: settings.translationModel.value);
    apiKey = TextEditingController(text: settings.translationApiKey.value);
  }

  @override
  void dispose() {
    endpoint.dispose();
    model.dispose();
    apiKey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    final controller = TranslationScope.read(context);
    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.settingsTranslation)),
      body: LimitedWidthLayout.builder(
        builder: (context) => ListView(
          primary: true,
          padding: defaultActionListPadding.add(
            LimitedWidthLayout.of(context).padding,
          ),
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: settings.translationEnabled,
              builder: (context, value, child) => SwitchListTile(
                title: Text(l10n.translationEnabled),
                subtitle: Text(l10n.translationEnabledHint),
                secondary: const Icon(Icons.translate),
                value: value,
                onChanged: (value) =>
                    settings.translationEnabled.value = value,
              ),
            ),
            ValueListenableBuilder<String>(
              valueListenable: settings.translationService,
              builder: (context, value, child) => ListTile(
                title: Text(l10n.settingsTranslationService),
                subtitle: Text(
                  value == 'openai-compatible'
                      ? l10n.translationServiceCustom
                      : l10n.translationServiceGoogle,
                ),
                leading: const Icon(Icons.dns_outlined),
                onTap: () => showPickerDialog<String>(
                  context: context,
                  title: l10n.settingsTranslationService,
                  selected: value,
                  options: [
                    PickerOption(
                      value: 'google',
                      label: l10n.translationServiceGoogle,
                    ),
                    PickerOption(
                      value: 'openai-compatible',
                      label: l10n.translationServiceCustom,
                    ),
                  ],
                  onSelected: (service) =>
                      settings.translationService.value = service,
                ),
              ),
            ),
            ValueListenableBuilder<String>(
              valueListenable: settings.translationService,
              builder: (context, value, child) {
                if (value != 'openai-compatible') {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.link_outlined),
                      title: TextField(
                        controller: endpoint,
                        decoration: InputDecoration(
                          labelText: l10n.translationEndpoint,
                          hintText: 'http://localhost:11434/v1/chat/completions',
                        ),
                        onChanged: (value) =>
                            settings.translationEndpoint.value = value,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: TextField(
                        controller: model,
                        decoration: InputDecoration(
                          labelText: l10n.translationModel,
                          hintText: 'llama3',
                        ),
                        onChanged: (value) =>
                            settings.translationModel.value = value,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.key_outlined),
                      title: TextField(
                        controller: apiKey,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: l10n.translationApiKey,
                        ),
                        onChanged: (value) =>
                            settings.translationApiKey.value = value,
                      ),
                    ),
                  ],
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: Text(l10n.translationImportTitle),
              subtitle: Text(l10n.translationImportDescription),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const TranslationImportPage(),
                ),
              ),
            ),
            if (controller != null)
              ListenableBuilder(
                listenable: controller,
                builder: (context, child) {
                  if (controller.error == null) {
                    return const SizedBox.shrink();
                  }
                  return ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(l10n.translationFailed),
                    subtitle: Text(controller.error!),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
