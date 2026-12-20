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

/// The label of an engine id, for the picker and the subtitle alike.
String _serviceLabel(AppLocalizations l10n, String service) =>
    switch (service) {
      'edge' => l10n.translationServiceEdge,
      'deepl' => l10n.translationServiceDeepl,
      'libretranslate' => l10n.translationServiceLibreTranslate,
      'gemini' => l10n.translationServiceGemini,
      'microsoft' => l10n.translationServiceMicrosoft,
      'glm' => l10n.translationServiceGlm,
      'mymemory' => l10n.translationServiceMyMemory,
      'openai-compatible' => l10n.translationServiceCustom,
      _ => l10n.translationServiceGoogle,
    };

class _TranslationSectionState extends State<TranslationSection> {
  late final TextEditingController endpoint;
  late final TextEditingController model;
  late final TextEditingController apiKey;
  late final TextEditingController region;
  late final TextEditingController contactEmail;

  @override
  void initState() {
    super.initState();
    // The controllers read the stored values once and survive the
    // rebuilds, so what the user typed stays; the fields write every
    // change straight into their setting.
    final settings = context.read<Settings>();
    endpoint = TextEditingController(text: settings.translationEndpoint.value);
    model = TextEditingController(text: settings.translationModel.value);
    apiKey = TextEditingController(text: settings.translationApiKey.value);
    region = TextEditingController(text: settings.translationRegion.value);
    contactEmail = TextEditingController(
      text: settings.translationContactEmail.value,
    );
  }

  @override
  void dispose() {
    endpoint.dispose();
    model.dispose();
    apiKey.dispose();
    region.dispose();
    contactEmail.dispose();
    super.dispose();
  }

  /// Gives an insecure endpoint its confirmation ask.
  ///
  /// The field saves private endpoints as they are typed; a plain
  /// http endpoint on another host waits until the reader finishes
  /// the field, and only their word saves it. A canceled ask puts the
  /// field back to what the settings hold.
  Future<void> _settleEndpoint(
    BuildContext context,
    Settings settings,
    AppLocalizations l10n,
    String value,
  ) async {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        endpointTransportIsPrivate(uri)) {
      return;
    }
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('translation-endpoint-insecure-dialog'),
        title: Text(l10n.translationEndpointInsecureTitle),
        content: Text(l10n.translationEndpointInsecureBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey('translation-endpoint-insecure-accept'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionContinue),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      settings.translationEndpoint.value = value;
    } else {
      endpoint.text = settings.translationEndpoint.value ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    Settings settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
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
                onChanged: (next) async {
                  if (next) {
                    final ok = await confirmTranslationDisclaimer(
                      context,
                      settings,
                    );
                    if (!ok || !context.mounted) return;
                  }
                  settings.translationEnabled.value = next;
                },
              ),
            ),
            // Everything below the master switch is its machinery: with
            // the feature off, the part toggles would do nothing on any
            // page that follows the global switch, and picking engines
            // or importing dictionaries only tunes a feature that never
            // runs. The section dims and locks until the switch comes
            // back, so its state stays exactly as the reader left it.
            ValueListenableBuilder<bool>(
              valueListenable: settings.translationEnabled,
              builder: (context, enabled, child) => IgnorePointer(
                ignoring: !enabled,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: enabled ? 1 : 0.4,
                  child: child,
                ),
              ),
              child: Column(
                children: [
                  // Machine translation is a convenience, not a
                  // replacement: a reader deserves to know the words
                  // under the original text are a machine's guess.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Dimmed(
                      child: Text(
                        l10n.translationDisclaimer,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  _buildEngineSettings(context, settings, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The engine rows and part toggles, all of which the master switch
  /// governs.
  Widget _buildEngineSettings(
    BuildContext context,
    Settings settings,
    AppLocalizations l10n,
  ) {
    final controller = TranslationScope.read(context);
    return Column(
      children: [
        // The parts the master switch translates. Each part's
        // switch is the default every page starts from; a page's
        // own menu can still flip its own parts over these, so a
        // reader who wants the descriptions everywhere but the
        // comments only on one post has both switches in reach.
        ValueListenableBuilder<bool>(
          valueListenable: settings.translationCategoryDescription,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.translationCategoryDescription),
            value: value,
            onChanged: (value) =>
                settings.translationCategoryDescription.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.translationCategoryComment,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.translationCategoryComment),
            value: value,
            onChanged: (value) =>
                settings.translationCategoryComment.value = value,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: settings.translationCategoryLabel,
          builder: (context, value, child) => SwitchListTile(
            title: Text(l10n.translationCategoryLabel),
            value: value,
            onChanged: (value) =>
                settings.translationCategoryLabel.value = value,
          ),
        ),
        ValueListenableBuilder<String>(
          valueListenable: settings.translationService,
          builder: (context, value, child) => ListTile(
            title: Text(l10n.settingsTranslationService),
            subtitle: Text(_serviceLabel(l10n, value)),
            leading: const Icon(Icons.dns_outlined),
            onTap: () => showPickerDialog<String>(
              context: context,
              title: l10n.settingsTranslationService,
              selected: value,
              options: [
                for (final id in TranslationServiceFactory.engineIds)
                  PickerOption(value: id, label: _serviceLabel(l10n, id)),
              ],
              onSelected: (service) =>
                  settings.translationService.value = service,
            ),
          ),
        ),
        ValueListenableBuilder<String>(
          valueListenable: settings.translationService,
          builder: (context, value, child) {
            // Each engine asks for its own fields: the endpoint
            // belongs to the two engines the user hosts or points
            // at, the model to the two chat-style ones, and every
            // key-carrying engine asks for its key.
            final showEndpoint =
                value == 'openai-compatible' || value == 'libretranslate';
            final showModel = value == 'openai-compatible' || value == 'gemini';
            if (value == 'google' || value == 'edge') {
              return const SizedBox.shrink();
            }
            if (value == 'mymemory') {
              // The daily quota lifts tenfold behind an address
              // the service can reach: anonymous use answers five
              // thousand characters a day, a contact email fifty
              // thousand.
              return ListTile(
                leading: const Icon(Icons.mail_outline),
                title: TextField(
                  controller: contactEmail,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.translationContactEmail,
                    helperText: l10n.translationMymemoryQuotaHint,
                    helperMaxLines: 3,
                  ),
                  onChanged: (value) =>
                      settings.translationContactEmail.value = value,
                ),
              );
            }
            return Column(
              children: [
                if (showEndpoint)
                  ListTile(
                    leading: const Icon(Icons.link_outlined),
                    title: TextField(
                      controller: endpoint,
                      decoration: InputDecoration(
                        labelText: l10n.translationEndpoint,
                        hintText: value == 'libretranslate'
                            ? 'http://localhost:5000/translate'
                            : 'http://localhost:11434/v1/chat/completions',
                      ),
                      onChanged: (value) {
                        // A private endpoint saves as it is typed; an
                        // insecure one waits for the field to settle,
                        // and the reader's word decides below.
                        final uri = Uri.tryParse(value);
                        final bool private;
                        if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
                          private = true;
                        } else {
                          private = endpointTransportIsPrivate(uri);
                        }
                        if (private) {
                          settings.translationEndpoint.value = value;
                        }
                      },
                      onSubmitted: (value) =>
                          _settleEndpoint(context, settings, l10n, value),
                      onTapOutside: (_) => _settleEndpoint(
                        context,
                        settings,
                        l10n,
                        endpoint.text,
                      ),
                    ),
                  ),
                if (showModel)
                  ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: TextField(
                      controller: model,
                      decoration: InputDecoration(
                        labelText: l10n.translationModel,
                        hintText: value == 'gemini'
                            ? 'gemini-2.5-flash'
                            : 'llama3',
                        hintStyle: TextStyle(color: dimTextColor(context)),
                      ),
                      onChanged: (value) =>
                          settings.translationModel.value = value,
                    ),
                  ),
                if (value == 'microsoft')
                  ListTile(
                    leading: const Icon(Icons.public_outlined),
                    title: TextField(
                      controller: region,
                      decoration: InputDecoration(
                        labelText: l10n.translationRegion,
                        hintText: 'eastus',
                        hintStyle: TextStyle(color: dimTextColor(context)),
                      ),
                      onChanged: (value) =>
                          settings.translationRegion.value = value,
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: TextField(
                    controller: apiKey,
                    obscureText: true,
                    decoration: InputDecoration(
                      // The hosted engines ask for their key; the two
                      // the user can point at their own instance — a
                      // public LibreTranslate, a local
                      // OpenAI-compatible model — work without one.
                      labelText:
                          value == 'libretranslate' ||
                              value == 'openai-compatible'
                          ? l10n.translationApiKeyOptional
                          : l10n.translationApiKey,
                      helperText: value == 'glm'
                          ? l10n.translationGlmKeyHint
                          : null,
                      helperMaxLines: 2,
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
                isThreeLine: true,
                leading: const Icon(Icons.error_outline),
                title: Text(l10n.translationFailed),
                subtitle: Tooltip(
                  message: controller.error!,
                  child: Text(
                    controller.error!,
                    softWrap: true,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
