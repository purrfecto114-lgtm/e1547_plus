import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/flag/flag.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('PostMenu');

List<PopupMenuItem<VoidCallback>> postMenuPostActions(
  BuildContext context,
  Post post,
) {
  return [
    PopupMenuTile(
      value: () async =>
          Share.text(context, context.read<Client>().withHost(post.link)),
      title: AppLocalizations.of(context).menuShare,
      icon: Icons.share,
    ),
    PopupMenuTile(
      value: () => showPostNoteDialog(context, post.id),
      title: AppLocalizations.of(context).postNoteTitle,
      icon: Icons.sticky_note_2_outlined,
    ),
    PopupMenuTile(
      value: () => showPostCollectionsDialog(context, [post.id]),
      title: AppLocalizations.of(context).collectionsAddTo,
      icon: Icons.collections_bookmark_outlined,
    ),
    PopupMenuTile(
      value: () => _showPostDenylistDialog(context, post),
      title: AppLocalizations.of(context).actionBlock,
      icon: Icons.block,
    ),
    if (post.file != null)
      PopupMenuTile(
        // The enqueue is fire-and-forget from the menu; without a handler a
        // failure would only surface as an uncaught error.
        value: () async {
          try {
            await postDownloadingNotification(context, {post});
          } on Object catch (e, s) {
            _logger.warn('Download enqueue failed', {'post_id': post.id}, e, s);
          }
        },
        title: AppLocalizations.of(context).menuDownload,
        icon: Icons.download,
      ),
    PopupMenuTile(
      value: () async => launch(context.read<Client>().withHost(post.link)),
      title: AppLocalizations.of(context).menuBrowse,
      icon: Icons.open_in_browser,
    ),
  ];
}

/// Lets a reader block selected tags from the current post while in the
/// detail or fullscreen gallery. It uses the same account traits denylist as
/// the existing tag action, so the filter applies throughout the app.
Future<void> _showPostDenylistDialog(BuildContext context, Post post) async {
  final client = context.read<Client>();
  final l10n = AppLocalizations.of(context);
  final postEntry = 'id:${post.id}';
  final tags = post.allTags.toSet().toList()..sort();
  final blocked = client.traits.value.denylist
      .map((tag) => tag.toLowerCase())
      .toSet();
  final selected = <String>{};

  final shouldApply = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.actionBlock),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: SingleChildScrollView(
            // A shrink-wrapping viewport cannot report intrinsic
            // dimensions inside the dialog's width measurement.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l10n.blockSinglePost(postEntry), softWrap: true),
                  value:
                      blocked.contains(postEntry) ||
                      selected.contains(postEntry),
                  onChanged: blocked.contains(postEntry)
                      ? null
                      : (value) => setState(() {
                          if (value ?? false) {
                            selected.add(postEntry);
                          } else {
                            selected.remove(postEntry);
                          }
                        }),
                ),
                if (tags.isNotEmpty) const Divider(),
                for (final tag in tags)
                  CheckboxListTile(
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(tag, softWrap: true),
                    value:
                        blocked.contains(tag.toLowerCase()) ||
                        selected.contains(tag),
                    onChanged: blocked.contains(tag.toLowerCase())
                        ? null
                        : (value) => setState(() {
                            if (value ?? false) {
                              selected.add(tag);
                            } else {
                              selected.remove(tag);
                            }
                          }),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: selected.isEmpty
                ? null
                : () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionBlock),
          ),
        ],
      ),
    ),
  );
  if (shouldApply != true || selected.isEmpty) return;

  final current = client.traits.value;
  final currentNames = current.denylist.map((tag) => tag.toLowerCase()).toSet();
  final additions = selected
      .where((tag) => !currentNames.contains(tag.toLowerCase()))
      .toList();
  if (additions.isEmpty) return;
  try {
    await client.accounts.push(
      traits: current.copyWith(denylist: [...current.denylist, ...additions]),
    );
  } on Exception catch (error) {
    _logger.warn('Denylist change failed', {'post_id': post.id}, error);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error.toString())));
  }
}

List<PopupMenuItem<VoidCallback>> postMenuUserActions(
  BuildContext context,
  Post post,
) {
  final cacheSize = context.read<ImageCacheSize?>()?.size;
  return [
    PopupMenuTile(
      title: AppLocalizations.of(context).menuEdit,
      icon: Icons.edit,
      value: () => guardWithLogin(
        context: context,
        callback: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ImageCacheSizeProvider(
              size: cacheSize,
              child: PostEditPage(post: post),
            ),
          ),
        ),
        error: AppLocalizations.of(context).loginRequiredEdit,
      ),
    ),
    PopupMenuTile(
      title: AppLocalizations.of(context).menuComment,
      icon: Icons.comment,
      value: () => guardWithLogin(
        context: context,
        callback: () => writeComment(context: context, postId: post.id),
        error: AppLocalizations.of(context).loginRequiredComment,
      ),
    ),
    PopupMenuTile(
      title: AppLocalizations.of(context).menuReport,
      icon: Icons.report,
      value: () => guardWithLogin(
        context: context,
        callback: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PostReportScreen(post: post)),
        ),
        error: AppLocalizations.of(context).loginRequiredReport,
      ),
    ),
    PopupMenuTile(
      title: AppLocalizations.of(context).menuFlag,
      icon: Icons.flag,
      value: () => guardWithLogin(
        context: context,
        callback: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => PostFlagScreen(post: post)),
        ),
        error: AppLocalizations.of(context).loginRequiredFlag,
      ),
    ),
  ];
}
