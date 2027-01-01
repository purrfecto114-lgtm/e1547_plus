import 'package:collection/collection.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Pools');

class PoolPage extends StatelessWidget {
  const PoolPage({super.key, required this.pool, this.orderByOldest});

  final Pool pool;
  final bool? orderByOldest;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final oldestFirst = orderByOldest ?? true;
    return FilterControllerProvider(
      create: (context) =>
          PostFilter(client, settings: context.read<Settings>()),
      keys: (_) => [client],
      child: ChangeNotifierProvider(
        create: (_) => PostParamsController(
          initial: PostParams(
            tags: oldestFirst
                ? 'pool:${pool.id} order:pool'
                : 'pool:${pool.id} order:${PostOrder.newest.value}',
          ),
          canSearch: false,
        ),
        child: ChangeNotifierProvider(
          create: (_) => PostDisplayController(PostDisplayType.comic),
          child: PoolHistoryConnector(
            pool: pool,
            child: FollowSeenConnector(
              child: PostPageQueryBuilder(
                builder: (context, state, query) => SelectionLayout<Post>(
                  items: state.data?.pages.expand((p) => p).toList(),
                  keyOf: (post) => post.id,
                  child: AdaptiveScaffold(
                    appBar: PostSelectionAppBar(
                      child: DefaultAppBar(
                        title: TranslatableText(tagToName(pool.name)),
                        actions: [
                          PoolFollowButton(pool: pool),
                          ValueListenableBuilder(
                            valueListenable: client.traits,
                            builder: (context, traits, child) {
                              final token = 'pool:${pool.id}';
                              final blocked = traits.denylist.any(
                                (e) => e.trim().toLowerCase() == token,
                              );
                              return IconButton(
                                icon: Icon(
                                  blocked ? Icons.block_flipped : Icons.block,
                                ),
                                tooltip: blocked
                                    ? AppLocalizations.of(context).actionUnblock
                                    : AppLocalizations.of(context).actionBlock,
                                onPressed: () async {
                                  final current = client.traits.value;
                                  final nextDenylist = blocked
                                      ? current.denylist
                                            .where(
                                              (e) =>
                                                  e.trim().toLowerCase() !=
                                                  token,
                                            )
                                            .toList()
                                      : [...current.denylist, token];
                                  try {
                                    await client.accounts.push(
                                      traits: current.copyWith(
                                        denylist: nextDenylist,
                                      ),
                                    );
                                  } on Object catch (e, s) {
                                    // The account client rolls the denylist
                                    // back before it rethrows, so the icon
                                    // reverts on its own; the error itself
                                    // must not escape the button unhandled.
                                    _logger.warn(
                                      'Pool block toggle failed',
                                      {'pool': pool.id, 'blocked': !blocked},
                                      e,
                                      s,
                                    );
                                  }
                                },
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.info_outline),
                            tooltip: AppLocalizations.of(context).info,
                            onPressed: () =>
                                showPoolPrompt(context: context, pool: pool),
                          ),
                          const PostsContextDrawerButton(),
                        ],
                      ),
                    ),
                    endDrawer: ContextDrawer(
                      title: Text(AppLocalizations.of(context).filterPool),
                      children: [
                        const PoolReaderSwitch(),
                        const PoolOrderSwitch(),
                        const DrawerDenySwitch(),
                        // The posts search's context drawer keeps a page
                        // jump within reach because the footer's own
                        // hides behind infinite scrolling; a pool's post
                        // list pages the same way and needs the same
                        // reach. This was lost when the pool page's
                        // drawer was rebuilt without it.
                        DrawerPageJumper(state: state, query: query),
                        DrawerTagCounter(
                          posts: state.data?.pages.expand((p) => p).toList(),
                          error: state.error,
                        ),
                      ],
                    ),
                    bottomNavigationBar: PoolChapterBar(
                      pool: pool,
                      orderByOldest: orderByOldest,
                    ),
                    body: PostFollowBadgeScope(
                      show: false,
                      child: LimitedWidthLayout(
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
        ),
      ),
    );
  }
}

class PoolOrderSwitch extends StatelessWidget {
  const PoolOrderSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PostParamsController>();
    final oldestFirst = controller.value.poolOldestFirst;
    return SwitchListTile(
      secondary: const Icon(Icons.sort),
      title: Text(AppLocalizations.of(context).poolOrder),
      subtitle: Text(
        oldestFirst
            ? AppLocalizations.of(context).poolOldestFirst
            : AppLocalizations.of(context).poolNewestFirst,
      ),
      value: oldestFirst,
      onChanged: (value) {
        final next = TagMap(controller.value.tags);
        if (value) {
          next['order'] = 'pool';
        } else {
          next['order'] = PostOrder.newest.value;
        }
        controller.update((p) => p.copyWith(tags: next.toString()));
      },
    );
  }
}

class PoolReaderSwitch extends StatelessWidget {
  const PoolReaderSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final display = context.watch<PostDisplayController>();
    final readerMode = display.value == PostDisplayType.comic;
    return SwitchListTile(
      secondary: const Icon(Icons.auto_stories),
      title: Text(AppLocalizations.of(context).poolReaderMode),
      subtitle: Text(
        readerMode
            ? AppLocalizations.of(context).poolReaderLargeImages
            : AppLocalizations.of(context).poolReaderNormalGrid,
      ),
      value: readerMode,
      onChanged: (value) {
        display.value = value ? PostDisplayType.comic : PostDisplayType.grid;
        Scaffold.of(context).closeEndDrawer();
      },
    );
  }
}

class PoolChapterBar extends StatelessWidget {
  const PoolChapterBar({super.key, required this.pool, this.orderByOldest});

  final Pool pool;
  final bool? orderByOldest;

  @override
  Widget build(BuildContext context) {
    final bool hasDescLinks = parsePoolDescriptionLinks(
      pool.description,
      currentPoolId: pool.id,
    ).hasAny;
    if (parsePoolChapter(pool.name) == null && !hasDescLinks) {
      return const SizedBox.shrink();
    }
    final Client client = context.watch<Client>();
    return QueryBuilder<QueryStatus<({Pool? previous, Pool? next})>>(
      query: client.pools.useAdjacentChapters(pool: pool),
      builder: (context, state) {
        final data = state.data;
        if (data == null || (data.previous == null && data.next == null)) {
          return const SizedBox.shrink();
        }
        void openChapter(Pool target) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  PoolPage(pool: target, orderByOldest: orderByOldest),
            ),
          );
        }

        return SafeArea(
          top: false,
          child: Material(
            elevation: 2,
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  if (data.previous case final Pool prev)
                    TextButton.icon(
                      onPressed: () => openChapter(prev),
                      icon: const Icon(Icons.chevron_left),
                      label: Text(
                        tagToName(prev.name),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const Spacer(),
                  if (data.next case final Pool next)
                    FilledButton.tonalIcon(
                      onPressed: () => openChapter(next),
                      icon: Text(
                        tagToName(next.name),
                        overflow: TextOverflow.ellipsis,
                      ),
                      label: const Icon(Icons.chevron_right),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class PoolFollowButton extends StatefulWidget {
  const PoolFollowButton({super.key, required this.pool});

  final Pool pool;

  @override
  State<PoolFollowButton> createState() => _PoolFollowButtonState();
}

class _PoolFollowButtonState extends State<PoolFollowButton> {
  bool _busy = false;

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (e, s) {
      _logger.warn('Pool follow toggle failed', {'pool': widget.pool.id}, e, s);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final String token = 'pool:${widget.pool.id}';
    final query = client.follows.useAll(
      query: FollowsQuery(tags: token).toQuery(),
    );
    return QueryBuilder(
      query: query,
      builder: (context, state) {
        final Follow? follow = state.data?.firstWhereOrNull(
          (f) => f.tags.toLowerCase() == token,
        );
        final bool isFollowing =
            follow != null && follow.type != FollowType.bookmark;
        final bool isNotifying =
            follow != null && follow.type == FollowType.notify;
        final bool isBookmarked =
            follow != null && follow.type == FollowType.bookmark;

        final AppLocalizations l10n = AppLocalizations.of(context);
        final ThemeData theme = Theme.of(context);
        final IconData icon = switch (follow?.type) {
          FollowType.notify => Icons.notifications_active,
          FollowType.update => Icons.star,
          FollowType.bookmark => Icons.bookmark,
          null => Icons.star_border,
        };
        // The tooltip names what a tap does: a subscription ends, a
        // bookmark becomes a subscription again.
        final String tooltip = isBookmarked
            ? l10n.followSubscribe
            : isFollowing
            ? l10n.actionUnfollow
            : l10n.actionFollow;

        return IconButton(
          icon: GestureDetector(
            // Inside the button the long press wins against the tooltip's own.
            onLongPress: isFollowing
                ? () => _guard(() async {
                    await client.follows.update(
                      id: follow.id,
                      type: isNotifying ? FollowType.update : FollowType.notify,
                    );
                    query.invalidate();
                  })
                : null,
            child: Icon(
              icon,
              color: isFollowing ? theme.colorScheme.primary : null,
            ),
          ),
          tooltip: tooltip,
          onPressed: _busy
              ? null
              : () => _guard(() async {
                  // An inactive pool is kept as a bookmark, as the sync files it.
                  await client.toggleTagFollow(
                    tags: token,
                    type: widget.pool.active
                        ? FollowType.update
                        : FollowType.bookmark,
                    follow: follow,
                    title: tagToName(widget.pool.name),
                  );
                  query.invalidate();
                }),
        );
      },
    );
  }
}
