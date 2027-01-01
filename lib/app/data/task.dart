import 'dart:async';
import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/logs/logs.dart';
import 'package:workmanager/workmanager.dart';

export 'package:flutter_local_notifications/flutter_local_notifications.dart';

final Logger _logger = Logger('BackgroundTasks');

/// Registers background tasks for the app.
Future<void> initializeBackgroundTasks() async {
  if (!PlatformCapabilities.hasBackgroundWorker) return;
  try {
    await Workmanager().initialize(executeBackgroundTasks);
    _logger.debug('Background worker initialized');
  } on Object catch (e, s) {
    // Without the worker no follow notification runs in the background;
    // the app itself keeps working, so this is reported, not raised.
    _logger.warn('Background worker initialization failed', null, e, s);
  }
}

CancelToken createBackgroundCancelToken(String task) {
  final cancelToken = CancelToken();

  Timer(
    // Android forces a 10 minute timeout on background tasks.
    // We generally don't want to run for that long, so we'll
    // cancel any task that runs for more than 9 minutes.
    // This gives us enough time to shut down gracefully.
    const Duration(minutes: 9),
    () => cancelToken.cancel('Took too long to complete'),
  );

  return cancelToken;
}

Future<void> cancelFollowBackgroundTask() async {
  if (!PlatformCapabilities.hasBackgroundWorker) return;
  _logger.debug('Unregistered {task}', {'task': followsBackgroundTaskKey});
  await Workmanager().cancelByUniqueName(followsBackgroundTaskKey);
}

/// Registers the follow background task from the repository itself.
///
/// The caller's stream only reports the follows of its own account; a
/// registration decision based on that list unregisters the task while
/// another account still has notification follows. The repository spans
/// every account, so the decision covers all of them.
Future<void> registerFollowBackgroundTask(FollowRepository follows) async {
  if (!PlatformCapabilities.hasBackgroundWorker) return;
  if ((await follows.all(types: [FollowType.notify])).isEmpty) {
    return cancelFollowBackgroundTask();
  }
  // Both platforms are awaited so a refusal to register is seen here
  // rather than as an unhandled error in the caller.
  try {
    if (Platform.isIOS) {
      await Workmanager().registerProcessingTask(
        followsBackgroundTaskKey,
        followsBackgroundTaskKey,
        initialDelay: const Duration(hours: 1),
        constraints: Constraints(networkType: NetworkType.connected),
      );
      _logger.debug('Registered {schedule} {task} on {platform}', {
        'task': followsBackgroundTaskKey,
        'platform': 'ios',
        'schedule': 'one_off',
      });
    } else if (Platform.isAndroid) {
      await Workmanager().registerPeriodicTask(
        followsBackgroundTaskKey,
        followsBackgroundTaskKey,
        initialDelay: const Duration(hours: 1),
        frequency: const Duration(hours: 1),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        constraints: Constraints(networkType: NetworkType.connected),
      );
      _logger.debug('Registered {schedule} {task} on {platform}', {
        'task': followsBackgroundTaskKey,
        'platform': 'android',
        'schedule': 'periodic',
      });
    }
  } on Object catch (e, s) {
    _logger.warn('Registering the follow background task failed', null, e, s);
  }
}

Future<FlutterLocalNotificationsPlugin> initializeNotifications({
  DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  DidReceiveBackgroundNotificationResponseCallback?
  onDidReceiveBackgroundNotificationResponse,
}) async {
  FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestSoundPermission: false,
        requestBadgePermission: false,
        requestAlertPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    onDidReceiveBackgroundNotificationResponse:
        onDidReceiveBackgroundNotificationResponse,
  );
  return notifications;
}
