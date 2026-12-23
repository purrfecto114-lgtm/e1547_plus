import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const String downloadNotificationChannelId = 'downloads';

/// Formats a byte count into a compact human-readable string.
String formatTransferBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const List<String> units = ['B', 'KB', 'MB', 'GB'];
  double value = bytes.toDouble();
  int unitIndex = 0;
  while (value >= 1024 && unitIndex < units.length - 1) {
    value /= 1024;
    unitIndex++;
  }
  if (unitIndex == 0) {
    return '$bytes B';
  }
  final String formatted = value >= 100
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$formatted ${units[unitIndex]}';
}

/// Best-effort local notification helper for download progress and status.
class DownloadNotificationHelper {
  DownloadNotificationHelper({
    FlutterLocalNotificationsPlugin? notifications,
    this.minUpdateInterval = const Duration(milliseconds: 500),
  }) : _notifications = notifications;

  final FlutterLocalNotificationsPlugin? _notifications;
  final Duration minUpdateInterval;
  final Map<int, DateTime> _lastUpdate = <int, DateTime>{};

  Future<void> showProgress({
    required int taskId,
    required String fileName,
    required int received,
    int? total,
  }) async {
    final plugin = _notifications;
    if (plugin == null) return;

    final now = DateTime.now();
    final previous = _lastUpdate[taskId];
    final bool isComplete = total != null && total > 0 && received >= total;
    if (!isComplete &&
        previous != null &&
        now.difference(previous) < minUpdateInterval) {
      return;
    }
    _lastUpdate[taskId] = now;

    final bool hasTotal = total != null && total > 0;
    final int maxProgress = hasTotal ? 100 : 0;
    final int progress = hasTotal
        ? ((received / total) * 100).round().clamp(0, 100)
        : 0;
    final String body = hasTotal
        ? '${formatTransferBytes(received)} / ${formatTransferBytes(total)} ($progress%)'
        : formatTransferBytes(received);

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        'Downloads',
        importance: Importance.low,
        priority: Priority.low,
        onlyAlertOnce: true,
        ongoing: true,
        showProgress: true,
        maxProgress: maxProgress,
        progress: progress,
        indeterminate: !hasTotal,
      ),
    );

    await plugin.show(
      id: taskId,
      title: fileName,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> showComplete({
    required int taskId,
    required String fileName,
    int? total,
  }) async {
    _lastUpdate.remove(taskId);
    final plugin = _notifications;
    if (plugin == null) return;

    final String body = total != null && total > 0
        ? 'Completed (${formatTransferBytes(total)})'
        : 'Completed';

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        'Downloads',
        onlyAlertOnce: true,
      ),
    );

    await plugin.show(
      id: taskId,
      title: fileName,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> showFailed({
    required int taskId,
    required String fileName,
  }) async {
    _lastUpdate.remove(taskId);
    final plugin = _notifications;
    if (plugin == null) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        'Downloads',
        onlyAlertOnce: true,
      ),
    );

    await plugin.show(
      id: taskId,
      title: fileName,
      body: 'Download failed',
      notificationDetails: details,
    );
  }

  Future<void> cancel(int taskId) async {
    _lastUpdate.remove(taskId);
    final plugin = _notifications;
    if (plugin == null) return;
    await plugin.cancel(id: taskId);
  }
}
