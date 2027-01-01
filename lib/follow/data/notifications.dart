import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/files/files.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/data/language.dart';
import 'package:e1547/settings/data/settings.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

const String followsBackgroundTaskKey = 'net.clynamic.e1547.follows';

final Logger _logger = Logger('FollowNotificationsBackground');

Future<void> runFollowUpdates({
  required AppStorage storage,
  required FlutterLocalNotificationsPlugin notifications,
  CancelToken? cancelToken,
}) async {
  // this ensures continued scheduling on iOS.
  FollowRepository allFollows = FollowRepository(database: storage.sqlite);
  registerFollowBackgroundTask(allFollows);

  List<Identity> identities = await IdentityClient(
    database: storage.sqlite,
  ).all();

  final clientFactory = ClientFactory();

  for (final identity in identities) {
    TraitsClient traits = TraitsClient(database: storage.sqlite);

    final client = clientFactory.create(
      ClientConfig(
        identity: identity,
        traits: traits.notifier,
        storage: storage,
      ),
    );

    try {
      await traits.activate(identity.id);
      await runClientFollowUpdate(
        client: client,
        database: storage.sqlite,
        notifications: notifications,
        cancelToken: cancelToken,
      );
    } on Object catch (e, s) {
      // One broken identity must not starve the others: the loop used
      // to rethrow, killing every identity queued after the failure in
      // this round and skipping the re-registration below.
      _logger.warn('Follow update failed', {'identity': identity.id}, e, s);
    } finally {
      // The factory hands out a full client stack per identity; without
      // disposing it, every background run leaks its connections until
      // the isolate dies. The traits stack holds a live database watch
      // while activated — leaking that accumulated one subscription per
      // identity per run.
      client.dispose();
      traits.dispose();
    }
  }

  registerFollowBackgroundTask(allFollows);
}

Future<void> runClientFollowUpdate({
  required Client client,
  required GeneratedDatabase database,
  required FlutterLocalNotificationsPlugin notifications,
  CancelToken? cancelToken,
}) async {
  List<Follow> previous = await client.follows.all(
    query: FollowsQuery(types: [FollowType.notify]),
  );

  cancelToken?.whenCancel.then(
    (_) => client.followServer.currentSync?.cancel(),
  );

  // The notification check still runs on the follows as last synced;
  // without this line a failed sync reads as a round with nothing new.
  final bool synced = await client.followServer.sync();
  if (!synced) {
    _logger.warn('Sync failed before notification check', {
      'identity': client.identity.id,
    });
  }

  List<Follow> updated = await client.follows.all(
    query: FollowsQuery(types: [FollowType.notify]),
  );

  // The background task's own cache rides the budget the user picked,
  // read the same way the language preference is read: there is no
  // Settings instance out here.
  final BaseCacheManager cache = createFileCache(
    database: database,
    maxCacheBytes: await readCacheBudgetPreference(),
  );

  try {
    await updateFollowNotifications(
      identity: client.identity.id,
      previous: previous,
      updated: updated,
      notifications: notifications,
      cache: cache,
      // The background task has no Settings instance; read the
      // preference the same way it reads the language.
      hideContent: await readHideNotificationContentPreference(),
    );
  } finally {
    await cache.dispose();
  }
}

/// The text and media a follow notification shows.
typedef FollowNotificationContent = ({
  String title,
  String body,
  bool showThumbnail,
});

/// Describes what a follow notification shows.
///
/// With [hideContent], the follow's name and unseen count never reach the
/// system notification surface: the title and body are generic and the
/// thumbnail is dropped. The screen saver only covers the app window, so
/// this is what keeps followed tags off the lock screen preview.
FollowNotificationContent describeFollowNotification({
  required Follow follow,
  required int unseen,
  required AppLocalizations localizations,
  required bool hideContent,
}) {
  if (hideContent) {
    return (
      title: localizations.followNotificationSummary,
      body: localizations.followNotificationHiddenBody,
      showThumbnail: false,
    );
  }
  return (
    title: follow.name,
    body: localizations.followNotificationBody(unseen),
    showThumbnail: true,
  );
}

Future<void> updateFollowNotifications({
  required int identity,
  required List<Follow> previous,
  required List<Follow> updated,
  required FlutterLocalNotificationsPlugin notifications,
  required BaseCacheManager cache,
  bool hideContent = false,
}) async {
  final Logger logger = Logger('FollowNotifications', {'identity': identity});

  Map<Follow, int> updates = {};
  List<Follow> seen = [];

  for (final update in updated) {
    Follow? old = previous.firstWhereOrNull((e) => e.tags == update.tags);
    if (old == null) continue;
    int previousUnseen = old.unseen ?? 0;
    int nextUnseen = update.unseen ?? 0;
    if (previousUnseen < nextUnseen) {
      updates[update] = nextUnseen - previousUnseen;
    } else if (previousUnseen > 0 && nextUnseen <= 0) {
      seen.add(update);
    }
  }

  // Loads localizations from the stored language preference; this runs
  // without a BuildContext, since it may run in a background isolate.
  //
  // This is also what keeps the notification channel's name and description
  // localized: Android only allows changing a channel's name and description
  // after creation, so re-registering it renames the channel for existing
  // users after they change the app language.
  final AppLocalizations localizations = await loadPreferenceLocalizations();

  if (Platform.isAndroid) {
    await notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            'follows',
            localizations.followChannelName,
            description: localizations.followChannelDescription,
          ),
        );
  }

  for (final MapEntry(key: follow, value: unseen) in updates.entries) {
    final FollowNotificationContent content = describeFollowNotification(
      follow: follow,
      unseen: unseen,
      localizations: localizations,
      hideContent: hideContent,
    );
    String? thumbnail = content.showThumbnail ? follow.thumbnail : null;
    String? picture;
    if (thumbnail != null) {
      try {
        picture = (await cache.getSingleFile(thumbnail)).path;
      } on Exception catch (e, s) {
        logger.warn(
          'Failed to load thumbnail for {tags}',
          {'tags': follow.tags},
          e,
          s,
        );
      }
    }

    logger.debug('{tags} has {unseen} new posts', {
      'tags': follow.tags,
      'unseen': unseen,
    });

    NotificationDetails notificationDetails = _createNotificationDetails(
      thumbnailPath: picture,
      localizations: localizations,
      hideContent: hideContent,
    );

    String title = content.title;
    String description = content.body;

    try {
      await notifications.show(
        id: follow.id,
        title: title,
        body: description,
        notificationDetails: notificationDetails,
        payload: json.encode(
          NotificationPayload(
            identity: identity,
            type: 'follow',
            query: {'tags': follow.tags},
            id: unseen == 1 ? follow.latest : null,
          ),
        ),
      );
    } on Object catch (e, s) {
      // A follow the system refused to notify must not starve the
      // follows queued behind it.
      logger.error(
        'Notification show failed',
        {'tags': follow.tags, 'id': follow.id},
        e,
        s,
      );
      continue;
    }

    if (Platform.isAndroid) {
      try {
        List<ActiveNotification> active = await notifications
            .getActiveNotifications();

        List<ActiveNotification> grouped = active
            .where((e) => e.groupKey == followsBackgroundTaskKey)
            .toList();

        if (grouped.length > 3) {
          NotificationDetails notificationDetails = _createNotificationDetails(
            summary: true,
            localizations: localizations,
            hideContent: hideContent,
          );
          await notifications.show(
            id: followsBackgroundTaskKey.hashCode,
            title: localizations.followNotificationSummary,
            notificationDetails: notificationDetails,
            payload: json.encode(
              NotificationPayload(identity: identity, type: 'follow'),
            ),
          );
        } else {
          await notifications.cancel(id: followsBackgroundTaskKey.hashCode);
        }
      } on Object catch (e, s) {
        // The follow's own notification is already up; only the group
        // summary is affected.
        logger.error('Notification group update failed', null, e, s);
      }
    }

    logger.info('Notified: {title} {body}', {
      'title': title,
      'body': description,
    });
  }

  for (final follow in seen) {
    try {
      await notifications.cancel(id: follow.id);
    } on Object catch (e, s) {
      // The notification stays up; nothing else retries the cancel.
      logger.error('Notification cancel failed', {'id': follow.id}, e, s);
    }
  }
}

NotificationDetails _createNotificationDetails({
  String? thumbnailPath,
  bool? summary,
  required AppLocalizations localizations,
  bool hideContent = false,
}) {
  return NotificationDetails(
    android: AndroidNotificationDetails(
      'follows',
      localizations.followChannelName,
      channelDescription: localizations.followChannelDescription,
      largeIcon: thumbnailPath != null
          ? FilePathAndroidBitmap(thumbnailPath)
          : null,
      styleInformation: thumbnailPath != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(thumbnailPath),
              hideExpandedLargeIcon: true,
            )
          : null,
      groupKey: followsBackgroundTaskKey,
      setAsGroupSummary: summary ?? false,
      // Hidden content stays off the lock screen; the generic title
      // and body keep it off the shade preview as well.
      visibility: hideContent ? NotificationVisibility.secret : null,
    ),
    iOS: DarwinNotificationDetails(
      threadIdentifier: followsBackgroundTaskKey,
      attachments: [
        if (thumbnailPath != null) DarwinNotificationAttachment(thumbnailPath),
      ],
    ),
  );
}
