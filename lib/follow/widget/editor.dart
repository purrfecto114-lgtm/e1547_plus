import 'package:collection/collection.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('FollowEditor');

class FollowEditor extends StatefulWidget {
  const FollowEditor({super.key});

  @override
  State<FollowEditor> createState() => _FollowEditorState();
}

class _FollowEditorState extends State<FollowEditor> {
  final String notify = FollowType.notify.name;
  final String subscribe = FollowType.update.name;
  final String bookmark = FollowType.bookmark.name;

  late final client = context.read<Client>();
  late Future<List<Follow>> all = client.follows.all();
  late Future<Map<String, String>> follows = all.then(
    (all) => {
      notify: followString(all.where((e) => e.type == FollowType.notify)),
      subscribe: followString(all.where((e) => e.type == FollowType.update)),
      bookmark: followString(all.where((e) => e.type == FollowType.bookmark)),
    },
  );

  String followString(Iterable<Follow> follows) =>
      follows.map((e) => e.tags).join('\n');

  Future<void> edit({
    List<String>? notifications,
    List<String>? subscriptions,
    List<String>? bookmarks,
  }) async {
    // Resolved up front, the context must not cross async gaps.
    final l10n = AppLocalizations.of(context);
    List<Follow> allRemoved = [];
    List<FollowRequest> allAdded = [];

    Future<void> process(List<String> updateList, FollowType type) async {
      List<Follow> follows = await all.then(
        (value) => value.where((e) => e.type == type).toList(),
      );
      List<Follow> removed = follows
          .whereNot((e) => updateList.contains(e.tags))
          .toList();
      List<String> tags = follows.map((e) => e.tags).toList();
      List<FollowRequest> added = updateList
          .whereNot((e) => tags.contains(e))
          .map((e) => FollowRequest(tags: e, type: type))
          .toList();

      allRemoved.addAll(removed);
      allAdded.addAll(added);
    }

    if (notifications != null) {
      await process(notifications, FollowType.notify);
    }
    if (subscriptions != null) {
      await process(subscriptions, FollowType.update);
    }
    if (bookmarks != null) {
      await process(bookmarks, FollowType.bookmark);
    }

    // One write per follow, no transaction: a failure halfway leaves the
    // edits partially applied, and the counts say how far it got.
    int removed = 0;
    int added = 0;
    try {
      for (final follow in allRemoved) {
        await client.follows.delete(follow.id);
        removed++;
      }
      for (final follow in allAdded) {
        await client.follows.create(tags: follow.tags, type: follow.type);
        added++;
      }
    } on Object catch (e, s) {
      _logger.error(
        'Follow edit failed',
        {'removed': removed, 'added': added},
        e,
        s,
      );
      // The action controller shows an ActionControllerException and
      // keeps the page open; any other exception leaves it showing a
      // blank dialog instead.
      throw ActionControllerException(message: l10n.followEditFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget title = Text(AppLocalizations.of(context).followEditorTitle);
    return FutureLoadingPage<Map<String, String>>(
      title: title,
      future: follows,
      builder: (context, value) => MultiTextEditor(
        title: title,
        content: [
          TextEditorContent(
            key: notify,
            title: AppLocalizations.of(context).actionNotify,
            value: value[notify],
          ),
          TextEditorContent(
            key: subscribe,
            title: AppLocalizations.of(context).followSubscribe,
            value: value[subscribe],
          ),
          TextEditorContent(
            key: bookmark,
            title: AppLocalizations.of(context).navBookmarks,
            value: value[bookmark],
          ),
        ],
        onSubmitted: (value) async {
          Map<String, List<String>> contents = Map.fromEntries(
            value
                .whereNot((e) => e.value == null)
                .map(
                  (e) => MapEntry(
                    e.key,
                    // Trimming keeps ' dog ' from becoming a tag that
                    // never matches any post and stalls the whole sync
                    // batch on the duplicate check.
                    e.value!
                        .split('\n')
                        .map((line) => line.trim())
                        .whereNot((e) => e.isEmpty)
                        .toList(),
                  ),
                ),
          );
          await edit(
            notifications: contents[notify],
            subscriptions: contents[subscribe],
            bookmarks: contents[bookmark],
          );
          return null;
        },
        onClosed: Navigator.of(context).maybePop,
      ),
    );
  }
}
