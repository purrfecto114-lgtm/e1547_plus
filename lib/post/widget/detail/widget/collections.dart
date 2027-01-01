import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('PostCollections');

/// Runs a collection store write and logs a failure to persist. The store
/// applies every change in memory before it saves, so the change shows in
/// the UI either way; a failure loses only the saved copy, which the next
/// start reverts to.
Future<void> _write(String collection, Future<void> Function() write) async {
  try {
    await write();
  } on Object catch (e, s) {
    _logger.warn(
      'Collection change failed to persist',
      {'collection': collection},
      e,
      s,
    );
  }
}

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
                          await _write(
                            col.name,
                            () => store.addPosts(col.id, postIds),
                          );
                        } else {
                          for (final id in postIds) {
                            await _write(
                              col.name,
                              () => store.removePost(col.id, id),
                            );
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
                      // The created collection is needed by the write that
                      // follows, so its own failure is caught here.
                      final PostCollection created;
                      try {
                        created = await store.createCollection(name);
                      } on Object catch (e, s) {
                        _logger.warn(
                          'Collection change failed to persist',
                          {'collection': name},
                          e,
                          s,
                        );
                        return;
                      }
                      await _write(
                        name,
                        () => store.addPosts(created.id, postIds),
                      );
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
          await _write(name, () => store.createCollection(name));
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
                          await _write(
                            col.name,
                            () => store.renameCollection(col.id, name),
                          );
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
                          await _write(
                            col.name,
                            () => store.deleteCollection(col.id),
                          );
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
        final int resumeIndex = store.resumeIndexFor(col);
        return Scaffold(
          appBar: DefaultAppBar(title: Text(col.name)),
          floatingActionButton: col.postIds.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PostCollectionReaderPage(
                        collectionId: col.id,
                        initialIndex: resumeIndex,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text('${resumeIndex + 1}/${col.postIds.length}'),
                ),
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
                      final bool isLastRead = col.lastPostId == postId;
                      final note = PostNoteStore.forPreferences(
                        settings.preferences,
                      ).noteFor(postId);
                      return ListTile(
                        leading: Icon(
                          isLastRead ? Icons.bookmark : Icons.image_outlined,
                          color: isLastRead
                              ? Theme.of(context).colorScheme.primary
                              : null,
                        ),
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
                          onPressed: () => _write(
                            col.name,
                            () => store.removePost(col.id, postId),
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PostCollectionReaderPage(
                              collectionId: col.id,
                              initialIndex: index,
                            ),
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

/// Continuous horizontal swipe reader for a local [PostCollection] (issue #67).
///
/// Follows the collection's own [PostCollection.postIds] order, displays a
/// compact position pill (`current/total`), and persists the last viewed post
/// so reading resumes cleanly on return.
class PostCollectionReaderPage extends StatefulWidget {
  const PostCollectionReaderPage({
    super.key,
    required this.collectionId,
    this.initialIndex = 0,
  });

  final String collectionId;
  final int initialIndex;

  @override
  State<PostCollectionReaderPage> createState() =>
      _PostCollectionReaderPageState();
}

class _PostCollectionReaderPageState extends State<PostCollectionReaderPage> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex < 0 ? 0 : widget.initialIndex,
  );
  late int _currentIndex = widget.initialIndex < 0 ? 0 : widget.initialIndex;
  bool _recordedInitial = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _recordPosition(PostCollectionStore store, List<int> ids, int index) {
    if (index < 0 || index >= ids.length) return;
    store.setLastPostId(widget.collectionId, ids[index]);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings>();
    final store = PostCollectionStore.forPreferences(settings.preferences);
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final col = store.byId(widget.collectionId);
        if (col == null || col.postIds.isEmpty) {
          return Scaffold(
            appBar: DefaultAppBar(title: Text(l10n.collectionsTitle)),
            body: IconMessage(
              icon: const Icon(Icons.collections_bookmark_outlined),
              title: Text(l10n.collectionsEmptyPosts),
            ),
          );
        }

        final ids = col.postIds;
        final int safeIndex = _currentIndex.clamp(0, ids.length - 1);
        if (!_recordedInitial) {
          _recordedInitial = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _recordPosition(store, ids, safeIndex);
            }
          });
        }

        return Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: ids.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
                _recordPosition(store, ids, index);
              },
              itemBuilder: (context, index) => PostLoadingPage(
                ids[index],
                key: ValueKey('collection-post-${ids[index]}'),
              ),
            ),
            IgnorePointer(
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.85,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Text(
                          '${safeIndex + 1}/${ids.length}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
