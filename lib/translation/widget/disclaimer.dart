import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';

/// Shows a disclaimer dialog before turning translation on unless the user has
/// already pressed "Don't show again".
///
/// Returns `true` when translation may proceed, or `false` if cancelled.
Future<bool> confirmTranslationDisclaimer(
  BuildContext context,
  Settings settings,
) async {
  if (settings.translationDisclaimerDismissed.value) {
    return true;
  }
  final l10n = AppLocalizations.of(context);
  final bool? accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('translation-disclaimer-dialog'),
      title: Text(l10n.translationDisclaimerTitle),
      content: Text(l10n.translationDisclaimerBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const ValueKey('translation-disclaimer-dont-show'),
          onPressed: () {
            settings.translationDisclaimerDismissed.value = true;
            Navigator.of(dialogContext).pop(true);
          },
          child: Text(l10n.translationDisclaimerDontShowAgain),
        ),
        FilledButton(
          key: const ValueKey('translation-disclaimer-accept'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.translationDisclaimerAccept),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
