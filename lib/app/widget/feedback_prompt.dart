import 'dart:async';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:notified_preferences/notified_preferences.dart'
    show SharedPreferences;

final Logger _logger = Logger('FeedbackPrompt');

/// Asks engaged users once per [FeedbackPrompt.cooldownDuration] for a GitHub
/// star or a bug report, [FeedbackPrompt.minLaunchDelay] after the shell is up.
///
/// The prompt is skipped while another route is open (a login sheet, a post
/// page), and skipping it does not start the cooldown: the next launch that
/// lands on an empty stack asks instead.
class FeedbackPromptGate extends StatefulWidget {
  const FeedbackPromptGate({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<FeedbackPromptGate> createState() => _FeedbackPromptGateState();
}

class _FeedbackPromptGateState extends State<FeedbackPromptGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final Settings settings = context.read<Settings>();
      unawaited(FeedbackPrompt.maybeShow(widget.navigatorKey, settings));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Counts launches in SharedPreferences and shows a small dialog linking to
/// the repository once the user has kept the app for [minInstallDuration]
/// and opened it [minLaunches] times (#70).
///
/// The cooldown starts before the dialog opens, so a process killed while it
/// is visible does not ask again on the next launch. "Don't show again" is
/// permanent.
class FeedbackPrompt {
  FeedbackPrompt._();

  static const Duration minLaunchDelay = Duration(seconds: 2);
  static const Duration minInstallDuration = Duration(days: 7);
  static const Duration cooldownDuration = Duration(days: 90);
  static const int minLaunches = 5;

  static const String firstInstallKey = 'feedback_first_install_ms';
  static const String launchCountKey = 'feedback_launch_count';
  static const String lastPromptKey = 'feedback_last_prompt_ms';
  static const String dismissedForeverKey = 'feedback_dismissed_forever';

  static Future<void> maybeShow(
    GlobalKey<NavigatorState> navigatorKey,
    Settings settings,
  ) async {
    final String? repository = AppInfo.instance.github;
    if (repository == null) return;
    final SharedPreferences prefs = settings.preferences;
    await Future<void>.delayed(minLaunchDelay);
    if (prefs.getBool(dismissedForeverKey) ?? false) return;

    final int now = DateTime.now().millisecondsSinceEpoch;
    int? firstInstall = prefs.getInt(firstInstallKey);
    if (firstInstall == null) {
      firstInstall = now;
      await prefs.setInt(firstInstallKey, now);
    }
    final int launches = (prefs.getInt(launchCountKey) ?? 0) + 1;
    await prefs.setInt(launchCountKey, launches);

    if (now - firstInstall < minInstallDuration.inMilliseconds) return;
    if (launches < minLaunches) return;
    final int lastPrompt = prefs.getInt(lastPromptKey) ?? 0;
    if (lastPrompt > 0 && now - lastPrompt < cooldownDuration.inMilliseconds) {
      return;
    }

    final NavigatorState? navigator = navigatorKey.currentState;
    final BuildContext? context = navigatorKey.currentContext;
    if (navigator == null || context == null || !context.mounted) return;
    if (navigator.canPop()) return;

    await prefs.setInt(lastPromptKey, now);
    if (!context.mounted) return;
    _logger.debug('Showing the feedback prompt', {
      'days': (now - firstInstall) ~/ Duration.millisecondsPerDay,
      'launches': launches,
    });
    await showFeedbackPromptDialog(
      context,
      prefs: prefs,
      repository: repository,
    );
  }

  static Future<void> showFeedbackPromptDialog(
    BuildContext context, {
    required SharedPreferences prefs,
    required String repository,
  }) async {
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final AppLocalizations l10n = AppLocalizations.of(dialogContext);
        final ThemeData theme = Theme.of(dialogContext);
        final Uri issues = Uri.parse('https://github.com/$repository/issues');
        final Uri repo = Uri.parse('https://github.com/$repository');
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.star_rounded, color: _starColor),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.feedbackPromptTitle)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.feedbackPromptBody(AppInfo.instance.appName)),
              const SizedBox(height: 12),
              Text(
                l10n.feedbackPromptSettingsHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: dimTextColor(dialogContext),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final BuildContext ctx = dialogContext;
                await prefs.setBool(dismissedForeverKey, true);
                if (ctx.mounted) popDialog(ctx);
              },
              child: Text(l10n.feedbackPromptNever),
            ),
            OutlinedButton(
              onPressed: () {
                popDialog(dialogContext);
                launch(issues.toString(), context: dialogContext);
              },
              child: Text(l10n.feedbackPromptReportBug),
            ),
            FilledButton(
              onPressed: () {
                popDialog(dialogContext);
                launch(repo.toString(), context: dialogContext);
              },
              child: Text(l10n.feedbackPromptStar),
            ),
          ],
        );
      },
    );
  }
}

/// GitHub's star yellow, readably bright on both themes.
const Color _starColor = Color(0xFFF5B935);
