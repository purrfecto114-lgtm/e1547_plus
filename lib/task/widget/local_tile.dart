import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:relative_time/relative_time.dart';

final Logger _logger = Logger('Tasks');

/// A finished download as a local cache entry.
///
/// The tile stands for the copy the task kept on disk: its size, a share
/// that hands the file to the system, and a delete that removes the copy
/// together with the task. A file the system has cleared since shows as
/// invalidated until its task is removed.
class LocalCacheTile extends StatelessWidget {
  const LocalCacheTile({
    super.key,
    required this.task,
    required this.controller,
    required this.layoutData,
  });

  final Task task;
  final TasksController controller;
  final SelectionLayoutData<Task> layoutData;

  @override
  Widget build(BuildContext context) {
    final bool selecting = layoutData.selections.isNotEmpty;
    final bool selected = layoutData.selections.contains(task);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? fileUrl = task.metadata?.fileUrl;
    final String name = task.metadata?.fileName ?? '#${task.postId}';

    return MouseCursorRegion(
      onSecondaryTap: () => layoutData.toggleSelection(task),
      child: Material(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.3)
            : Colors.transparent,
        child: ListTile(
          onTap: selecting
              ? () => layoutData.toggleSelection(task)
              : const E621LinkParser().parseOnTap(
                  context,
                  PostLinking.getPostLink(task.postId),
                ),
          onLongPress: selecting
              ? () => layoutData.toggleSelection(task)
              : () => _showLocalCacheActions(
                  context,
                  task,
                  controller,
                  layoutData,
                ),
          leading: TaskThumbnail(
            task: task,
            controller: controller,
            isRunning: false,
          ),
          title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: fileUrl == null
              ? Text(
                  RelativeTime.locale(
                    Localizations.localeOf(context),
                  ).format(task.completedAt ?? task.createdAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : FutureBuilder<File>(
                  future: resolveCachedDownloadFile(
                    fileUrl,
                    preferPrivate:
                        controller.settings.hideDownloadsFromGallery.value,
                  ),
                  builder: (context, snapshot) {
                    final File? file = snapshot.data;
                    final bool exists = file?.existsSync() ?? false;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          RelativeTime.locale(
                            Localizations.localeOf(context),
                          ).format(task.completedAt ?? task.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (file != null && !exists)
                          Text(
                            l10n.taskLocalMissing,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: scheme.error),
                          )
                        else if (file != null)
                          Text(
                            formatTransferBytes(file.lengthSync()),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    );
                  },
                ),
          trailing: InkResponse(
            onTap: () => layoutData.toggleSelection(task),
            radius: 24,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: selecting
                    ? TaskSelectionCheck(selected: selected)
                    : _CacheMenu(task: task, controller: controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _unhideWithFeedback(
  BuildContext context,
  Task task,
  TasksController controller,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final String? exported = await controller.unhideLocalCache(task);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          exported != null ? l10n.taskUnhideExported : l10n.taskUnhideMissing,
        ),
      ),
    );
  } on Object catch (e, s) {
    _logger.warn('Exporting a hidden download failed', {'task': task.id}, e, s);
    messenger?.showSnackBar(SnackBar(content: Text(l10n.taskUnhideFailed)));
  }
}

Future<void> _showLocalCacheActions(
  BuildContext context,
  Task task,
  TasksController controller,
  SelectionLayoutData<Task> layoutData,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.visibility),
            title: Text(l10n.taskUnhideExport),
            onTap: () async {
              Navigator.of(sheetContext).pop();
              if (context.mounted) {
                await _unhideWithFeedback(context, task, controller);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.checklist),
            title: Text(l10n.taskSelectAction),
            onTap: () {
              Navigator.of(sheetContext).pop();
              layoutData.toggleSelection(task);
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> _confirmDeleteLocalCache(
  BuildContext context,
  Task task,
  TasksController controller,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  var deleteLocalFile = false;
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.taskDeleteCacheTitle),
        content: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: deleteLocalFile,
          onChanged: (value) {
            setState(() => deleteLocalFile = value ?? false);
          },
          title: Text(l10n.taskDeleteLocalFile),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.taskCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.menuDelete),
          ),
        ],
      ),
    ),
  );
  if (confirmed == true) {
    await controller.removeLocalCache(task, deleteFile: deleteLocalFile);
  }
}

enum _CacheAction { unhide, share, delete }

class _CacheMenu extends StatelessWidget {
  const _CacheMenu({required this.task, required this.controller});

  final Task task;
  final TasksController controller;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<_CacheAction>(
      onSelected: (_CacheAction action) async {
        switch (action) {
          case _CacheAction.unhide:
            if (context.mounted) {
              await _unhideWithFeedback(context, task, controller);
            }
          case _CacheAction.share:
            final String? fileUrl = task.metadata?.fileUrl;
            if (fileUrl == null) return;
            final File file = await resolveCachedDownloadFile(
              fileUrl,
              preferPrivate: controller.settings.hideDownloadsFromGallery.value,
            );
            if (file.existsSync()) {
              // A hidden copy wears the `.bin` disguise; receivers need
              // the real name to preview what was shared.
              String path = file.path;
              if (p.extension(path) == '.bin') {
                final String? name = task.metadata?.fileName;
                if (name != null && name.isNotEmpty) {
                  final Directory temp = await Directory.systemTemp.createTemp(
                    'e1547-share-',
                  );
                  path = (await file.copy(p.join(temp.path, name))).path;
                }
              }
              // the menu's route is gone by the time the share sheet may
              // still want the navigator from the original context
              if (context.mounted) {
                await Share.file(context, path);
              }
            }
          case _CacheAction.delete:
            if (context.mounted) {
              await _confirmDeleteLocalCache(context, task, controller);
            }
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _CacheAction.unhide,
          child: Text(l10n.taskUnhideAction),
        ),
        PopupMenuItem(
          value: _CacheAction.share,
          child: Text(l10n.taskShareCache),
        ),
        PopupMenuItem(
          value: _CacheAction.delete,
          child: Text(l10n.taskDeleteCache),
        ),
      ],
    );
  }
}
