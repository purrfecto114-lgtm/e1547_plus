import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/data/language.dart';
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
/// The app-global notification id of the download with [taskId].
///
/// Android notification ids are app-global and the follow notifications
/// share that space with small autoincrement ids; download ids offset the
/// task id into a high segment neither feature can reach, so a download
/// can never replace a follow reminder, or the reverse.
int downloadNotificationId(int taskId) => (1 << 20) + taskId;

class DownloadNotificationHelper {
  DownloadNotificationHelper({
    FlutterLocalNotificationsPlugin? notifications,
    this.minUpdateInterval = const Duration(milliseconds: 500),
    bool alreadyRequested = false,
  }) : _notifications = notifications,
       _permissionRequested = alreadyRequested;

  /// Notifications fire without a BuildContext; the stored language
  /// preference leads, the same way the follow notifications resolve it.
  Future<AppLocalizations> _l10n() => loadPreferenceLocalizations();

  FlutterLocalNotificationsPlugin? _notifications;
  final Duration minUpdateInterval;
  final Map<int, DateTime> _lastUpdate = <int, DateTime>{};
  bool _permissionRequested;

  /// The initialized [FlutterLocalNotificationsPlugin] to show through.
  ///
  /// The handler attaches its instance once the plugin is ready; downloads
  /// that started before that degrade to no notifications.
  FlutterLocalNotificationsPlugin? get plugin => _notifications;
  set plugin(FlutterLocalNotificationsPlugin value) => _notifications = value;

  /// Ensures notification permission is granted before showing download
  /// progress. Prompts at most once per helper instance.
  Future<bool> ensurePermission() async {
    final plugin = _notifications;
    if (plugin == null) return false;
    final bool shouldPrompt = !_permissionRequested;
    final bool granted = await hasSystemNotificationPermission(
      plugin,
      prompt: shouldPrompt,
    );
    if (shouldPrompt) _permissionRequested = true;
    return granted;
  }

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

    final AppLocalizations l10n = await _l10n();

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        l10n.downloadNotificationChannel,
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
      id: downloadNotificationId(taskId),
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

    final AppLocalizations l10n = await _l10n();

    final String body = total != null && total > 0
        ? '${l10n.downloadNotificationCompleted} (${formatTransferBytes(total)})'
        : l10n.downloadNotificationCompleted;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        l10n.downloadNotificationChannel,
        onlyAlertOnce: true,
      ),
    );

    await plugin.show(
      id: downloadNotificationId(taskId),
      title: fileName,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> showFailed({
    required int taskId,
    // a favorite task has no file name; the notification stands without one
    required String? fileName,
  }) async {
    _lastUpdate.remove(taskId);
    final plugin = _notifications;
    if (plugin == null) return;

    final AppLocalizations l10n = await _l10n();

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        downloadNotificationChannelId,
        l10n.downloadNotificationChannel,
        onlyAlertOnce: true,
      ),
    );

    await plugin.show(
      id: downloadNotificationId(taskId),
      title: fileName,
      body: l10n.downloadNotificationFailed,
      notificationDetails: details,
    );
  }

  Future<void> cancel(int taskId) async {
    _lastUpdate.remove(taskId);
    final plugin = _notifications;
    if (plugin == null) return;
    await plugin.cancel(id: downloadNotificationId(taskId));
  }
}

/// Returns whether system notifications may currently be shown.
///
/// On Android this queries directly without prompting unless [prompt] is true.
/// On iOS, calling [requestSystemNotificationPermission] returns the stored
/// decision once the user has been asked.
Future<bool> hasSystemNotificationPermission(
  FlutterLocalNotificationsPlugin plugin, {
  required bool prompt,
}) async {
  final AndroidFlutterLocalNotificationsPlugin? android = plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android == null) {
    return prompt ? requestSystemNotificationPermission(plugin) : false;
  }
  final bool? enabled = await android.areNotificationsEnabled();
  if (enabled ?? false) return true;
  if (!prompt) return false;
  return requestSystemNotificationPermission(plugin);
}

/// Requests the system notification permission on iOS and Android.
Future<bool> requestSystemNotificationPermission(
  FlutterLocalNotificationsPlugin plugin,
) async {
  // Each platform resolves its own implementation, so at most one of the
  // two lookups finds a plugin. The results must not share a variable: on
  // iOS the Android lookup would overwrite the granted answer with null,
  // turning every permission request into an unconditional true.
  final IOSFlutterLocalNotificationsPlugin? ios = plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  if (ios != null) {
    final bool? granted = await ios.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return granted ?? true;
  }
  final AndroidFlutterLocalNotificationsPlugin? android = plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    final bool? granted = await android.requestNotificationsPermission();
    return granted ?? true;
  }
  return true;
}
