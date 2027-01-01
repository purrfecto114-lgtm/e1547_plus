import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';
import 'package:intl/intl.dart';

/// The follows of the current query with their unseen tally, and the "mark
/// as seen" that clears exactly that tally: the repository's `null` means
/// every follow of the identity, which the count on screen never included.
class FollowUnseenBuilder extends StatelessWidget {
  const FollowUnseenBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Follow>? follows, int unseen)
  builder;

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final FollowParamsController controller = context
        .watch<FollowParamsController>();
    return QueryBuilder(
      query: client.follows.useAll(query: controller.value.toQuery()),
      builder: (context, state) {
        final List<Follow>? follows = state.data;
        return builder(
          context,
          follows,
          follows?.fold<int>(0, (a, b) => a + (b.unseen ?? 0)) ?? 0,
        );
      },
    );
  }
}

void _markSeen(Client client, List<Follow>? follows) => client.follows
    .markAllSeen(follows?.map((f) => f.id).toList() ?? const <int>[]);

/// The subscriptions app bar's "mark read": a badge with the unseen count.
class FollowMarkReadButton extends StatelessWidget {
  const FollowMarkReadButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FollowUnseenBuilder(
      builder: (context, follows, unseen) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        return IconButton(
          icon: unseen > 0
              ? Badge.count(
                  count: unseen,
                  child: const Icon(Icons.mark_email_read),
                )
              : const Icon(Icons.drafts),
          tooltip: unseen > 0
              ? l10n.followMarkPostsSeen(unseen)
              : l10n.followNoUnseenPosts,
          onPressed: unseen > 0
              ? () => _markSeen(context.read<Client>(), follows)
              : null,
        );
      },
    );
  }
}

/// The drawer's worded twin of [FollowMarkReadButton].
class FollowMarkReadTile extends StatelessWidget {
  const FollowMarkReadTile({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FollowUnseenBuilder(
      builder: (context, follows, unseen) => ListTile(
        enabled: unseen > 0,
        leading: Icon(unseen > 0 ? Icons.mark_email_read : Icons.drafts),
        title: Text(AppLocalizations.of(context).followUnseenPosts),
        subtitle: unseen > 0
            ? TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: unseen),
                duration: defaultAnimationDuration,
                builder: (context, value, child) => Text(
                  AppLocalizations.of(context).followMarkPostsSeen(value),
                ),
              )
            : Text(AppLocalizations.of(context).followNoUnseenPosts),
        onTap: unseen > 0
            ? () {
                Scaffold.of(context).closeEndDrawer();
                _markSeen(context.read<Client>(), follows);
                onTap?.call();
              }
            : null,
      ),
    );
  }
}

class FollowFilterReadTile extends StatelessWidget {
  const FollowFilterReadTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: context.watch<Settings>().filterUnseenFollows,
      builder: (context, filterUnseenFollows, child) => SwitchListTile(
        value: filterUnseenFollows,
        onChanged: (value) {
          context.read<Settings>().filterUnseenFollows.value = value;
        },
        secondary: Icon(
          filterUnseenFollows ? Icons.mark_email_unread : Icons.email,
        ),
        title: Text(AppLocalizations.of(context).followShowUnseenFirst),
        subtitle: filterUnseenFollows
            ? Text(AppLocalizations.of(context).followFilteringUnseen)
            : Text(AppLocalizations.of(context).followAllPostsShown),
      ),
    );
  }
}

class FollowHideContentTile extends StatelessWidget {
  const FollowHideContentTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: context.watch<Settings>().hideNotificationContent,
      builder: (context, hideContent, child) => SwitchListTile(
        value: hideContent,
        onChanged: (value) {
          context.read<Settings>().hideNotificationContent.value = value;
        },
        secondary: Icon(
          hideContent ? Icons.notifications_off : Icons.notifications_active,
        ),
        title: Text(AppLocalizations.of(context).followHideNotificationContent),
        subtitle: Text(
          AppLocalizations.of(context).followHideNotificationContentHint,
        ),
      ),
    );
  }
}

class FollowEditingTile extends StatelessWidget {
  const FollowEditingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(AppLocalizations.of(context).menuEdit),
      leading: const Icon(Icons.edit),
      onTap: () {
        Scaffold.of(context).closeEndDrawer();
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const FollowEditor()));
      },
    );
  }
}

class FollowForceSyncTile extends StatelessWidget {
  const FollowForceSyncTile({super.key});

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return SubStream<FollowSync?>(
      create: () => client.followServer.syncStream,
      keys: [client],
      builder: (context, syncSnapshot) {
        bool enabled = false;
        FollowSync? sync = syncSnapshot.data;
        if (syncSnapshot.connectionState == ConnectionState.active) {
          enabled = sync == null;
        }
        return StreamBuilder<double>(
          stream: sync?.progress,
          builder: (context, progressSnapshot) => Column(
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context).followForceSync),
                leading: const Icon(Icons.sync),
                subtitle: (sync?.completed ?? true)
                    ? Text(AppLocalizations.of(context).followSyncAllFollows)
                    : Text(
                        AppLocalizations.of(context).followSyncingFollows(
                          NumberFormat(
                            '0.#%',
                          ).format(progressSnapshot.data ?? 0),
                        ),
                      ),
                enabled: enabled,
                onTap: () {
                  // Scaffold.of(context).closeEndDrawer();
                  client.followServer.sync(force: true);
                },
              ),
              if (sync != null)
                TweenAnimationBuilder(
                  duration: defaultAnimationDuration,
                  tween: Tween<double>(
                    begin: 0,
                    end: progressSnapshot.data ?? 0,
                  ),
                  builder: (context, value, child) =>
                      LinearProgressIndicator(value: value == 0 ? null : value),
                ),
            ],
          ),
        );
      },
    );
  }
}
