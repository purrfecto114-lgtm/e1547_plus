import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

/// The page's own translate toggle.
///
/// It is the only floating action on the detail page; favorite now lives
/// inline beside the vote controls. A tap opens the page's translation
/// menu: the main switch flips this page's translation without touching
/// the global one, and the part switches — the descriptions, the
/// comments, the tag labels — answer on their own: they start from the
/// settings' part defaults and flip this page's parts over them,
/// whether the page's main switch is on or off.
class PostDetailTranslationFab extends StatelessWidget {
  const PostDetailTranslationFab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = TranslationPageScope.watch(context);
    if (page == null) return const SizedBox.shrink();
    final showsTranslations = page.showsTranslations;
    return FloatingActionButton(
      heroTag: null,
      clipBehavior: Clip.antiAlias,
      backgroundColor: Theme.of(context).cardColor,
      foregroundColor: showsTranslations
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).iconTheme.color,
      onPressed: () => _showTranslationMenu(context, page, l10n),
      tooltip: showsTranslations
          ? l10n.translationShowOriginal
          : l10n.translationTranslatePost,
      child: const Icon(Icons.subtitles_outlined),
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
          final error = controller?.error;
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  value: page.showsTranslations,
                  onChanged: (_) => page.toggle(),
                  title: Text(l10n.translationTranslatePost),
                ),
                // The part switches answer on their own: each starts
                // from the settings' part default and flips this
                // page's part over it. They stay reachable while the
                // main switch is off — a reader may want the tag
                // labels translated on this page while its
                // descriptions and comments stay original — so none
                // of them greys out behind the main switch.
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
