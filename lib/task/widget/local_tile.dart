import 'dart:io';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter/material.dart';
import 'package:relative_time/relative_time.dart';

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
          onLongPress: () => layoutData.toggleSelection(task),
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
                  future: cachedDownloadFile(fileUrl),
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

enum _CacheAction { share, delete }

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
          case _CacheAction.share:
            final String? fileUrl = task.metadata?.fileUrl;
            if (fileUrl == null) return;
            final File file = await cachedDownloadFile(fileUrl);
            // the menu's route is gone by the time the share sheet may
            // still want the navigator from the original context
            if (file.existsSync() && context.mounted) {
              await Share.file(context, file.path);
            }
          case _CacheAction.delete:
            await controller.removeLocalCache(task);
        }
      },
      itemBuilder: (context) => [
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
