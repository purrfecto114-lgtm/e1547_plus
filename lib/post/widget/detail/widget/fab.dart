import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

String _engineLabel(AppLocalizations l10n, String engineId) =>
    switch (engineId) {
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

/// The page's own translate toggle.
///
/// Opens a bottom sheet with per-page and per-category switches, a cancel
/// button for in-flight requests, and a temporary engine switcher that does
/// not overwrite global settings.
class PostDetailTranslationFab extends StatelessWidget {
  const PostDetailTranslationFab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = TranslationPageScope.watch(context);
    if (page == null) return const SizedBox.shrink();
    final showsTranslations = page.showsTranslations;
    final translating = TranslationScope.watch(context)?.translating ?? false;
    return FloatingActionButton(
      heroTag: null,
      clipBehavior: Clip.antiAlias,
      backgroundColor: Theme.of(context).cardColor,
      foregroundColor: showsTranslations
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).iconTheme.color,
      onPressed: () => _showTranslationMenu(context, page, l10n),
      tooltip: translating
          ? l10n.translationTranslating
          : showsTranslations
          ? l10n.translationShowOriginal
          : l10n.translationTranslatePost,
      child: translating
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Icon(Icons.translate),
    );
  }

  Future<void> _showEnginePicker(
    BuildContext context,
    TranslationController controller,
    Settings settings,
    AppLocalizations l10n,
  ) async {
    final String activeId = TranslationServiceFactory.engineIdOf(
      controller.service,
    );
    final String defaultId = settings.translationService.value;
    final String? selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.translationTempSwitchTitle),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              l10n.translationTempSwitchHint,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
          ),
          RadioGroup<String>(
            groupValue: activeId,
            onChanged: (v) => Navigator.of(dialogContext).pop(v),
            child: Column(
              children: [
                for (final id in TranslationServiceFactory.engineIds)
                  RadioListTile<String>(
                    value: id,
                    title: Text(_engineLabel(l10n, id)),
                    subtitle: id == defaultId
                        ? Text(l10n.translationDefaultBadge)
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (selected == null) return;
    controller.setService(
      TranslationServiceFactory.createForEngine(settings, selected),
    );
  }

  Future<void> _showTranslationMenu(
    BuildContext context,
    TranslationPageController page,
    AppLocalizations l10n,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => ListenableBuilder(
        listenable: page,
        builder: (context, child) {
          final controller = TranslationScope.watch(context);
          final settings = context.read<Settings?>();
          final error = controller?.error;
          final translating = controller?.translating ?? false;
          final String? activeId = controller == null
              ? null
              : TranslationServiceFactory.engineIdOf(controller.service);
          final String? defaultId = settings?.translationService.value;
          final bool isOverridden =
              activeId != null && defaultId != null && activeId != defaultId;

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  value: page.showsTranslations,
                  onChanged: (next) async {
                    if (next && settings != null) {
                      final ok = await confirmTranslationDisclaimer(
                        context,
                        settings,
                      );
                      if (!ok || !context.mounted) return;
                    }
                    page.toggle();
                  },
                  title: Text(l10n.translationTranslatePost),
                ),
                SwitchListTile(
                  value: page.categoryEnabled(TranslationCategory.description),
                  onChanged: (_) =>
                      page.toggleCategory(TranslationCategory.description),
                  title: Text(l10n.translationCategoryDescription),
                ),
                SwitchListTile(
                  value: page.categoryEnabled(TranslationCategory.comment),
                  onChanged: (_) =>
                      page.toggleCategory(TranslationCategory.comment),
                  title: Text(l10n.translationCategoryComment),
                ),
                SwitchListTile(
                  value: page.categoryEnabled(TranslationCategory.label),
                  onChanged: (_) =>
                      page.toggleCategory(TranslationCategory.label),
                  title: Text(l10n.translationCategoryLabel),
                ),
                if (controller != null && settings != null && activeId != null)
                  ListTile(
                    leading: const Icon(Icons.swap_horiz),
                    title: Text(l10n.translationTempSwitchTitle),
                    subtitle: Text(
                      isOverridden
                          ? '${_engineLabel(l10n, activeId)} (${l10n.translationTempActive})'
                          : _engineLabel(l10n, activeId),
                    ),
                    trailing: isOverridden
                        ? TextButton(
                            onPressed: () => controller.setService(
                              TranslationServiceFactory.createForEngine(
                                settings,
                                defaultId,
                              ),
                            ),
                            child: Text(l10n.translationRestoreDefault),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () =>
                        _showEnginePicker(context, controller, settings, l10n),
                  ),
                if (translating && controller != null)
                  ListTile(
                    dense: true,
                    leading: const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text(l10n.translationTranslating),
                    trailing: TextButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: Text(l10n.actionCancel),
                      onPressed: controller.cancelPending,
                    ),
                  ),
                if (error != null)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.error_outline),
                    title: Text(l10n.translationFailed),
                    subtitle: Tooltip(
                      message: error,
                      child: Text(
                        error,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
