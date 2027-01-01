import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Shared');

enum LoadingNotificationStatus { loading, cancelled, failed, done }

Future<void> loadingNotification<T>({
  required BuildContext context,
  required Set<T> items,
  required Future<bool> Function(T item) process,
  String Function(Set<T> items, int index)? onProgress,
  String Function(Set<T> items, int index)? onFailure,
  String Function(Set<T> items, int index)? onCancel,
  String Function(Set<T> items)? onDone,
  Duration? timeout,
  Widget? icon,
}) async {
  // Resolved once up front, contexts must not cross async gaps.
  AppLocalizations l10n = AppLocalizations.of(context);
  String getStatus(
    AppLocalizations l10n,
    LoadingNotificationStatus status,
    int progress,
  ) {
    return switch (status) {
      LoadingNotificationStatus.loading =>
        onProgress?.call(items, progress) ??
            l10n.itemProgress(progress + 1, items.length),
      LoadingNotificationStatus.cancelled =>
        onCancel?.call(items, progress) ?? l10n.taskCancelled,
      LoadingNotificationStatus.failed =>
        onFailure?.call(items, progress) ?? l10n.taskFailedAt(progress),
      LoadingNotificationStatus.done => onDone?.call(items) ?? l10n.taskDone,
    };
  }

  IconData getStatusIcon(LoadingNotificationStatus status) {
    return switch (status) {
      LoadingNotificationStatus.loading => Icons.download,
      LoadingNotificationStatus.cancelled => Icons.cancel,
      LoadingNotificationStatus.failed => Icons.warning_amber_outlined,
      LoadingNotificationStatus.done => Icons.check,
    };
  }

  LoadingNotificationStatus status = LoadingNotificationStatus.loading;
  final ValueNotifier<int> progress = ValueNotifier<int>(0);

  ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  Color? iconColor =
      (Theme.of(context).snackBarTheme.contentTextStyle ??
              ThemeData(
                brightness: Theme.of(context).brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              ).textTheme.titleMedium)
          ?.color;

  final loadingSnackbar = messenger.showSnackBar(
    SnackBar(
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: LoadingNotification(
          messageBuilder: (context, value) =>
              Text(getStatus(l10n, status, value)),
          max: items.length,
          progress: progress,
          animationDuration: timeout,
        ),
      ),
      action: SnackBarAction(
        label: l10n.actionCancel,
        onPressed: () => status = LoadingNotificationStatus.cancelled,
      ),
      duration: const Duration(days: 1),
    ),
  );

  for (final (index, item) in items.indexed) {
    if (await process(item)) {
      await Future.delayed(timeout ?? defaultAnimationDuration);
      if (progress.value < items.length - 1) {
        progress.value++;
      }
    } else {
      // The item itself stays out of the log: it is whatever the caller
      // batched, and may carry more than a log should hold.
      _logger.warn('Batch task failed', {
        'index': index,
        'total': items.length,
      });
      status = LoadingNotificationStatus.failed;
      break;
    }
    if (status == LoadingNotificationStatus.cancelled) {
      break;
    }
  }

  if (status == LoadingNotificationStatus.loading) {
    status = LoadingNotificationStatus.done;
  }

  // The task's own snackbar closes through its controller: the
  // current snackbar at this point is whatever appeared while the
  // items were processed — a second task's progress, a verdict toast —
  // and hide-current killed that one and left this task's running.
  loadingSnackbar.close();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(getStatusIcon(status), color: iconColor),
          ),
          Flexible(child: Text(getStatus(l10n, status, progress.value))),
        ],
      ),
      padding: const EdgeInsets.all(8),
      duration: const Duration(milliseconds: 500),
    ),
  );
}

class LoadingNotification extends StatelessWidget {
  const LoadingNotification({
    super.key,
    required this.messageBuilder,
    required this.progress,
    required this.max,
    this.animationDuration,
  });

  final int max;
  final ValueNotifier<int> progress;
  final Duration? animationDuration;
  final Widget Function(BuildContext context, int progress) messageBuilder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: progress,
      builder: (context, value, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: messageBuilder(context, value),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.toDouble()),
            duration: animationDuration ?? defaultAnimationDuration,
            builder: (context, value, child) {
              // An empty item set divides by zero: the fraction is
              // infinite and the multiplication answers NaN, which the
              // indicator asserts away in debug and renders as garbage
              // in release. No items — no fraction at all.
              double? indicator = max > 0 ? 1 / max : null;
              if (indicator != null && indicator < 0) {
                indicator = 1;
              }
              indicator = indicator == null ? null : indicator * value;
              if (indicator == 0) {
                indicator = null;
              }
              return LinearProgressIndicator(
                value: indicator,
                color: Theme.of(context).colorScheme.secondary,
              );
            },
          ),
        ],
      ),
    );
  }
}
