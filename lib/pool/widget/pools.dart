import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';

class PoolsPage extends StatefulWidget {
  const PoolsPage({super.key, this.search});

  final PoolParams? search;

  @override
  State<StatefulWidget> createState() => _PoolsPageState();
}

class _PoolsPageState extends State<PoolsPage> with RouterDrawerEntryWidget {
  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return ChangeNotifierProvider(
      create: (_) => PoolParamsController(widget.search),
      child: FilterControllerProvider<PostFilter, Post>(
        create: (context) =>
            PostFilter(client, settings: context.read<Settings>()),
        keys: (_) => [client],
        child: PoolsHistoryConnector(
          child: PoolPageQueryBuilder(
            builder: (context, state, query) {
              final thumbnails =
                  (state.data?.pages.expand((p) => p) ?? const <Pool>[])
                      .map(
                        (p) => p.postIds.isEmpty
                            ? null
                            : client.posts.postCache.get(p.postIds.first),
                      )
                      .whereType<Post>()
                      .toList();
              return AdaptiveScaffold(
                appBar: DefaultAppBar(
                  title: Text(AppLocalizations.of(context).poolsTitle),
                  actions: const [PostsContextDrawerButton()],
                ),
                floatingActionButton: const PoolsPageFab(),
                drawer: const RouterDrawer(),
                endDrawer: ContextDrawer(
                  title: Text(AppLocalizations.of(context).poolsTitle),
                  children: [
                    const DrawerDenySwitch(),
                    DrawerTagCounter(posts: thumbnails, error: state.error),
                  ],
                ),
                body: LimitedWidthLayout(
                  child: TileLayout(
                    child: PoolGrid(state: state, query: query),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class PoolGrid extends StatelessWidget {
  const PoolGrid({super.key, required this.state, required this.query});

  final InfiniteQueryStatus<List<Pool>, int> state;
  final InfiniteQuery<List<int>, int> query;

  @override
  Widget build(BuildContext context) {
    final postFilter = context.watch<PostFilter?>();
    final filteredPaging = (postFilter == null || !postFilter.denying)
        ? state.paging
        : state.paging.copyWith(
            pages: state.paging.pages
                ?.map(
                  (page) => page
                      .where(
                        (pool) => !isPoolDenied(
                          pool,
                          denylist: postFilter.denylist,
                          postFilter: postFilter,
                        ),
                      )
                      .toList(),
                )
                .toList(),
          );
    return PullToRefresh(
      onRefresh: query.invalidate,
      child: CustomScrollView(
        primary: true,
        slivers: [
          SliverPadding(
            padding: defaultListPadding,
            sliver: SliverSkeletonPaging<Pool>(
              state: filteredPaging,
              fetchNextPage: query.getNextPage,
              ghost: PoolGhost.new,
              builder: (context, paging, fetchNextPage) =>
                  PagedSliverMasonryGrid<int, Pool>.count(
                    showNewPageProgressIndicatorAsGridChild: false,
                    showNewPageErrorIndicatorAsGridChild: false,
                    showNoMoreItemsIndicatorAsGridChild: false,
                    state: paging,
                    fetchNextPage: fetchNextPage,
                    crossAxisCount:
                        (TileLayout.of(context).crossAxisCount * 0.5)
                            .round()
                            .clamp(2, 8),
                    crossAxisSpacing: 8,
                    builderDelegate: defaultPagedChildBuilderDelegate<Pool>(
                      onRetry: query.getNextPage,
                      onRetryFirstPage: query.invalidate,
                      itemBuilder: (context, item, index) =>
                          ImageCacheSizeProvider(
                            size: TileLayout.of(context).tileSize * 2,
                            child: PoolTile(
                              pool: item,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PoolPage(pool: item),
                                ),
                              ),
                            ),
                          ),
                      onEmpty: Text(AppLocalizations.of(context).poolEmpty),
                      onError: Text(
                        AppLocalizations.of(context).poolFailedToLoadPools,
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
