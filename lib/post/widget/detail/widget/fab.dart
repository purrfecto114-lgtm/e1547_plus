import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

class PostDetailFab extends StatelessWidget {
  const PostDetailFab({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    heroTag: null,
    clipBehavior: Clip.antiAlias,
    backgroundColor: Theme.of(context).cardColor,
    foregroundColor: Theme.of(context).iconTheme.color,
    onPressed: () {},
    child: Padding(
      padding: const EdgeInsets.only(left: 2),
      child: FavoriteButton(post: post),
    ),
  );
}

/// The page's own translate toggle.
///
/// It rides above the favorite on the media, so a reader flips this
/// post's translation without a trip to the settings — and without
/// the global switch, which stays as it was for every other page. The
/// icon keeps its shape; the color says which way it points, the way
/// the heart below it does.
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
      child: const Icon(Icons.translate),
    );
  }
}
