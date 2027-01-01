import 'package:e1547/app/app.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:workmanager/workmanager.dart';

/// Handles all background tasks that the app registered.
@pragma('vm:entry-point')
void executeBackgroundTasks() => Workmanager().executeTask((
  task,
  inputData,
) async {
  await initializeAppInfo();
  final logs = await initializeLogger(postfix: 'background');

  final logger = Logger('BackgroundTasks', {'task': task});
  logger.info('Running {task}');

  AppStorage? storage;

  try {
    storage = await initializeAppStorage();
    setLogLevel(
      verboseLogLevel(verbose: Settings(storage.preferences).verboseLogs.value),
    );

    final cancelToken = createBackgroundCancelToken(task);
    cancelToken.whenCancel.then((e) {
      logger.info('Cancelled {task}: {reason}', {'reason': '${e.error}'});
    });

    FlutterLocalNotificationsPlugin notifications =
        await initializeNotifications();

    switch (task) {
      case followsBackgroundTaskKey:
        await runFollowUpdates(
          storage: storage,
          notifications: notifications,
          cancelToken: cancelToken,
        );
      default:
        throw StateError('Task $task is unknown!');
    }

    return true;
  } on Object catch (e, stack) {
    logger.error('Task {task} failed', null, e, stack);
    rethrow;
  } finally {
    try {
      await storage?.close();
    } on Object catch (e, stack) {
      // A close that throws must not replace the task's own outcome: the
      // error that reached this block, if any, is the one that matters.
      logger.warn('Closing background resources failed', null, e, stack);
    }
    logger.info('Finished {task}');
    await logs.close();
  }
});
