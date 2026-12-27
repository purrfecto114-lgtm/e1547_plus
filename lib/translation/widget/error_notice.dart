import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

/// The translation failure of the page, as a line under the post.
///
/// The switch menus carry the failure too, but it belongs where the
/// texts are: a reader who turned the page's translation on sees
/// right under the post why half of it stayed in the original. The
/// message keeps to two lines — the whole text sits behind a long
/// press, where the full sentence is welcome.
class TranslationErrorNotice extends StatelessWidget {
  const TranslationErrorNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = TranslationScope.watch(context);
    final Object? failure = controller?.errorException;
    if (failure == null) return const SizedBox.shrink();
    // The quota refusal is the one failure a reader can act on —
    // another engine skips the cap entirely — so it speaks the
    // reader's language instead of the engine's English words.
    final String message = switch (failure) {
      TranslationException(exhaustsQuota: true) =>
        l10n.translationQuotaExhausted,
      _ => failure.toString(),
    };
    // The controller is the app-wide one, and its error outlives the
    // switch state that produced it: a page that turned its own
    // translation off — or a reader behind a global off — shows no
    // translation that could have failed, and the notice would sit
    // under every post naming a run nothing on the screen asked for.
    // It only speaks where translations are actually showing.
    final showing =
        TranslationPageScope.read(context)?.showsTranslations ??
        (controller?.enabled ?? false);
    if (!showing) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              Icons.error_outline,
              size: 18,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          Expanded(
            child: Tooltip(
              message: message,
              child: Text(
                '${l10n.translationFailed}: $message',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('translation-error-dismiss'),
            icon: const Icon(Icons.close, size: 16),
            color: Theme.of(context).colorScheme.error,
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            visualDensity: VisualDensity.compact,
            onPressed: controller?.dismissError,
          ),
        ],
      ),
    );
  }
}
