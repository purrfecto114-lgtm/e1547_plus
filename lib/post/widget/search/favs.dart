import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('PostFavorites');

class FavPage extends StatelessWidget {
  const FavPage({super.key});

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return RouterDrawerEntry<FavPage>(
      child: client.identity.username == null
          ? AdaptiveScaffold(
              appBar: DefaultAppBar(
                title: Text(AppLocalizations.of(context).navFavorites),
              ),
              body: IconMessage(
                icon: const Icon(Icons.person_search),
                title: Text(AppLocalizations.of(context).favoritesUnavailable),
              ),
            )
          : FilterControllerProvider<PostFilter, Post>(
              create: (context) => FavoritePostFilter(
                client,
                settings: context.read<Settings>(),
              ),
              keys: (_) => [client],
              child: ChangeNotifierProvider(
                create: (_) => PostParamsController(
                  initial: PostParams(tags: 'fav:${client.identity.username}'),
                ),
                child: PostPageHistoryConnector(
                  child: PostPageQueryBuilder(
                    builder: (context, state, query) => SelectionLayout<Post>(
                      items: state.data?.pages.expand((p) => p).toList(),
                      keyOf: (post) => post.id,
                      child: AdaptiveScaffold(
                        appBar: const PostSelectionAppBar(
                          child: PostPageAppBar(),
                        ),
                        floatingActionButton: const PostsPageFab(),
                        drawer: const RouterDrawer(),
                        endDrawer: ContextDrawer(
                          title: Text(AppLocalizations.of(context).postsTitle),
                          children: [
                            const FavoriteOrderSwitch(),
                            ListTile(
                              leading: const Icon(
                                Icons.collections_bookmark_outlined,
                              ),
                              title: Text(
                                AppLocalizations.of(context).collectionsTitle,
                              ),
                              subtitle: Text(
                                AppLocalizations.of(
                                  context,
                                ).collectionsSubtitle,
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const PostCollectionsPage(),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.cleaning_services_outlined,
                              ),
                              title: Text(
                                AppLocalizations.of(
                                  context,
                                ).cleanupInvalidFavoritesTitle,
                              ),
                              subtitle: Text(
                                AppLocalizations.of(
                                  context,
                                ).cleanupInvalidFavoritesSubtitle,
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                _runInvalidFavoritesCleanup(
                                  context,
                                  client,
                                  query,
                                );
                              },
                            ),
                            const Divider(),
                            const DrawerDenySwitch(),
                            DrawerTagCounter(
                              posts: state.data?.pages
                                  .expand((p) => p)
                                  .toList(),
                              error: state.error,
                            ),
                          ],
                        ),
                        body: LimitedWidthLayout(
                          child: TileLayout(
                            child: PostList(state: state, query: query),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class FavoriteOrderSwitch extends StatelessWidget {
  const FavoriteOrderSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PostParamsController>();
    final tags = TagMap(controller.value.tags);
    final order = tags['order'];
    final addedOrder = order == null || order == 'fav';
    return SwitchListTile(
      secondary: const Icon(Icons.sort),
      title: Text(AppLocalizations.of(context).favoriteOrder),
      subtitle: Text(
        addedOrder
            ? AppLocalizations.of(context).orderAdded
            : AppLocalizations.of(context).orderId,
      ),
      value: addedOrder,
      onChanged: (value) {
        final next = TagMap(controller.value.tags);
        if (value) {
          next.remove('order');
        } else {
          next['order'] = PostOrder.newest.value;
        }
        controller.update((p) => p.copyWith(tags: next.toString()));
      },
    );
  }
}

Future<void> _runInvalidFavoritesCleanup(
  BuildContext context,
  Client client,
  PostPageQuery query,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  var started = false;
  var completed = false;
  var scannedPages = 0;
  var foundCount = 0;
  var scanComplete = true;
  List<Post> invalidPosts = const [];
  String? errorMessage;
  final cancelToken = CancelToken();

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        if (!started) {
          started = true;
          InvalidFavoritesCleaner.scanInvalidFavorites(
                client,
                cancelToken: cancelToken,
                onProgress: (page, found) {
                  if (!dialogContext.mounted) return;
                  setState(() {
                    scannedPages = page;
                    foundCount = found;
                  });
                },
              )
              .then((result) {
                if (!dialogContext.mounted) return;
                setState(() {
                  completed = true;
                  invalidPosts = result.$1;
                  scanComplete = result.$2;
                  errorMessage = null;
                });
              })
              .catchError((Object error) {
                // A canceled scan needs no error dialog: the cancel button
                // closed it already.
                if (cancelToken.isCancelled) return;
                _logger.warn('Favorites cleanup scan failed', {
                  'pages': scannedPages,
                }, error);
                if (!dialogContext.mounted) return;
                setState(() {
                  completed = true;
                  errorMessage = error.toString();
                });
              });
        }

        final isDone = completed || errorMessage != null;
        if (errorMessage != null) {
          return AlertDialog(
            title: Text(l10n.cleanupScanFailed),
            content: Text(errorMessage!),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.actionCancel),
              ),
            ],
          );
        }

        if (!isDone) {
          return AlertDialog(
            title: Text(l10n.cleanupScanningTitle),
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n.cleanupScanProgress(scannedPages, foundCount),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelToken.cancel();
                  Navigator.of(dialogContext).pop();
                },
                child: Text(l10n.actionCancel),
              ),
            ],
          );
        }

        if (invalidPosts.isEmpty) {
          return AlertDialog(
            title: Text(l10n.cleanupDoneTitle),
            content: Text(
              scanComplete
                  ? l10n.cleanupNoneFound
                  : l10n.cleanupScanPartial(scannedPages),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.actionOk),
              ),
            ],
          );
        }

        return AlertDialog(
          title: Text(l10n.cleanupConfirmTitle),
          content: Text(
            scanComplete
                ? l10n.cleanupConfirmBody(invalidPosts.length)
                : '${l10n.cleanupConfirmBody(invalidPosts.length)}\n'
                      '${l10n.cleanupScanPartial(scannedPages)}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final removedIds =
                    await InvalidFavoritesCleaner.removeFavorites(
                      client,
                      invalidPosts.map((e) => e.id),
                    );
                query.invalidate();
                // Deleted posts cannot be re-favorited: the undo stays
                // off when the whole batch is deleted, and the note
                // says so.
                final deletedCount = invalidPosts
                    .where((e) => removedIds.contains(e.id) && e.isDeleted)
                    .length;
                messenger.showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 6),
                    content: Text(
                      deletedCount > 0
                          ? '${l10n.cleanupRemovedSnack(removedIds.length)}\n'
                                '${l10n.cleanupDeletedNote(deletedCount)}'
                          : l10n.cleanupRemovedSnack(removedIds.length),
                      maxLines: 2,
                    ),
                    action: removedIds.length > deletedCount
                        ? SnackBarAction(
                            label: l10n.actionUndo,
                            onPressed: () async {
                              await InvalidFavoritesCleaner.restoreFavorites(
                                client,
                                removedIds,
                              );
                              query.invalidate();
                            },
                          )
                        : null,
                  ),
                );
              },
              child: Text(l10n.cleanupActionButton(invalidPosts.length)),
            ),
          ],
        );
      },
    ),
  );
}
