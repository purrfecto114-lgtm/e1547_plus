import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/l10n/extra.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// Prompts for a collection name and returns the trimmed value, or null.
Future<String?> _promptCollectionName(
  BuildContext context, {
  required String title,
  String initialValue = '',
}) async {
  final result = await showDialog<String?>(
    context: context,
    builder: (dialogContext) =>
        _CollectionNameDialog(title: title, initialValue: initialValue),
  );
  if (result == null || result.isEmpty) return null;
  return result;
}

class _CollectionNameDialog extends StatefulWidget {
  const _CollectionNameDialog({
    required this.title,
    required this.initialValue,
  });

  final String title;
  final String initialValue;

  @override
  State<_CollectionNameDialog> createState() => _CollectionNameDialogState();
}

class _CollectionNameDialogState extends State<_CollectionNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.collectionsNameHint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.actionOk),
        ),
      ],
    );
  }
}

/// Dialog allowing the user to assign [postIds] to one or more collections.
Future<void> showPostCollectionsDialog(
  BuildContext context,
  List<int> postIds,
) async {
  if (postIds.isEmpty) return;
  final settings = context.read<Settings?>();
  if (settings == null) return;
  final store = PostCollectionStore.forPreferences(settings.preferences);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Dismissing the dialog without touching anything is a cancel, not an
  // update; only announce changes the user actually made.
  var changed = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final collections = store.all;
        return AlertDialog(
          title: Text(l10n.collectionsAddTo),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final col in collections)
                    CheckboxListTile(
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(col.name),
                      subtitle: Text(l10n.collectionsCount(col.postIds.length)),
                      value: postIds.every(col.postIds.contains),
                      onChanged: (checked) async {
                        if (checked == true) {
                          await store.addPosts(col.id, postIds);
                        } else {
                          for (final id in postIds) {
                            await store.removePost(col.id, id);
                          }
                        }
                        changed = true;
                      },
                    ),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.add),
                    title: Text(l10n.collectionsCreate),
                    onTap: () async {
                      final name = await _promptCollectionName(
                        context,
                        title: l10n.collectionsCreate,
                      );
                      if (name == null) return;
                      final created = await store.createCollection(name);
                      await store.addPosts(created.id, postIds);
                      changed = true;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.actionOk),
            ),
          ],
        );
      },
    ),
  );
  if (!changed) return;
  messenger?.showSnackBar(
    SnackBar(
      duration: shortSnackBarDuration,
      content: Text(l10n.collectionsUpdated),
    ),
  );
}

/// Lists and manages all local post collections (issue #56).
class PostCollectionsPage extends StatelessWidget {
  const PostCollectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings>();
    final store = PostCollectionStore.forPreferences(settings.preferences);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.collectionsTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.collectionsCreate,
        onPressed: () async {
          final name = await _promptCollectionName(
            context,
            title: l10n.collectionsCreate,
          );
          if (name == null) return;
          await store.createCollection(name);
        },
        child: const Icon(Icons.create_new_folder_outlined),
      ),
      body: LimitedWidthLayout(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, child) {
            final collections = store.all;
            if (collections.isEmpty) {
              return IconMessage(
                icon: const Icon(Icons.collections_bookmark_outlined),
                title: Text(l10n.collectionsEmpty),
              );
            }
            return ListView.separated(
              padding: defaultActionListPadding,
              itemCount: collections.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final col = collections[index];
                return ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(col.name),
                  subtitle: Text(l10n.collectionsCount(col.postIds.length)),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'rename') {
                        final name = await _promptCollectionName(
                          context,
                          title: l10n.collectionsRename,
                          initialValue: col.name,
                        );
                        if (name != null) {
                          await store.renameCollection(col.id, name);
                        }
                      } else if (action == 'delete') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(l10n.collectionsDelete),
                            content: Text(
                              l10n.collectionsDeleteConfirm(col.name),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                child: Text(l10n.actionCancel),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                child: Text(l10n.collectionsDelete),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await store.deleteCollection(col.id);
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(l10n.collectionsRename),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.collectionsDelete),
                      ),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          PostCollectionDetailPage(collectionId: col.id),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Displays the posts saved in a specific local [PostCollection].
class PostCollectionDetailPage extends StatelessWidget {
  const PostCollectionDetailPage({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings>();
    final store = PostCollectionStore.forPreferences(settings.preferences);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final col = store.byId(collectionId);
        if (col == null) {
          return Scaffold(
            appBar: DefaultAppBar(title: Text(l10n.collectionsTitle)),
            body: IconMessage(
              icon: const Icon(Icons.folder_off_outlined),
              title: Text(l10n.collectionsEmptyPosts),
            ),
          );
        }
        return Scaffold(
          appBar: DefaultAppBar(title: Text(col.name)),
          body: LimitedWidthLayout(
            child: col.postIds.isEmpty
                ? IconMessage(
                    icon: const Icon(Icons.collections_bookmark_outlined),
                    title: Text(l10n.collectionsEmptyPosts),
                  )
                : ListView.separated(
                    padding: defaultActionListPadding,
                    itemCount: col.postIds.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final postId = col.postIds[index];
                      final note = PostNoteStore.forPreferences(
                        settings.preferences,
                      ).noteFor(postId);
                      return ListTile(
                        leading: const Icon(Icons.image_outlined),
                        title: Text('#$postId'),
                        subtitle: note != null && note.isNotEmpty
                            ? Text(
                                note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: IconButton(
                          tooltip: l10n.collectionsRemoveFrom,
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => store.removePost(col.id, postId),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PostLoadingPage(postId),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
