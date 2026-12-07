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
    final error = controller?.error;
    if (error == null) return const SizedBox.shrink();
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
              message: error,
              child: Text(
                '${l10n.translationFailed}: $error',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
