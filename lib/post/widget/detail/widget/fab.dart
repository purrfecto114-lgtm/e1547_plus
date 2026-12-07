import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

/// The page's own translate toggle.
///
/// It is the only floating action on the detail page; favorite now lives
/// inline beside the vote controls. A reader can flip this post's translation
/// without changing the global switch, which stays as it was for every page.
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
      onPressed: () => page.toggle(),
      tooltip: showsTranslations
          ? l10n.translationShowOriginal
          : l10n.translationTranslatePost,
      child: const Icon(Icons.subtitles_outlined),
    );
  }
}
