import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

class FollowsSubscriptionsPage extends StatefulWidget {
  const FollowsSubscriptionsPage({super.key});

  @override
  State<FollowsSubscriptionsPage> createState() =>
      _FollowsSubscriptionsPageState();
}

class _FollowsSubscriptionsPageState extends State<FollowsSubscriptionsPage> {
  FollowCategory _category = FollowCategory.all;

  String _categoryLabel(BuildContext context, FollowCategory category) {
    final l10n = AppLocalizations.of(context);
    return switch (category) {
      FollowCategory.all => l10n.followCategoryAll,
      FollowCategory.pool => l10n.followCategoryPool,
      FollowCategory.single => l10n.followCategorySingle,
      FollowCategory.query => l10n.followCategoryQuery,
    };
  }

  @override
  Widget build(BuildContext context) {
    return RouterDrawerEntry<FollowsSubscriptionsPage>(
      child: ValueListenableBuilder(
        valueListenable: context.watch<Settings>().filterUnseenFollows,
        builder: (context, filterUnseenFollows, child) =>
            ChangeNotifierProvider<FollowParamsController>(
              create: (_) => FollowParamsController(
                FollowParams(
                  types: const [FollowType.update, FollowType.notify],
                  hasUnseen: filterUnseenFollows ? true : null,
                ),
              ),
              key: ValueKey(filterUnseenFollows),
              child: child,
            ),
        child: SubEffect(
          effect: () {
            final client = context.read<Client>();
            client.followServer.sync();
            return null;
          },
          keys: const [],
          child: FollowPageQueryBuilder(
            builder: (context, state, query) {
              final paramsController = context.read<FollowParamsController>();
              if (paramsController.value.hasUnseen == true &&
                  state is InfiniteQuerySuccess &&
                  (state.data?.pages.expand((p) => p).isEmpty ?? true)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  paramsController.update((p) => p.copyWith(hasUnseen: null));
                });
              }
              return SelectionLayout<Follow>(
                items: state.data?.pages.expand((p) => p).toList(),
                keyOf: (follow) => follow.id,
                child: PromptActions(
                  child: AdaptiveScaffold(
                    appBar: FollowSelectionAppBar(
                      child: DefaultAppBar(
                        title: Text(
                          AppLocalizations.of(context).navSubscriptions,
                        ),
                        actions: const [
                          FollowMarkReadButton(),
                          ContextDrawerButton(),
                        ],
                      ),
                    ),
                    drawer: const RouterDrawer(),
                    endDrawer: ContextDrawer(
                      title: Text(
                        AppLocalizations.of(context).navSubscriptions,
                      ),
                      children: const [
                        FollowEditingTile(),
                        Divider(),
                        FollowFilterReadTile(),
                        FollowMarkReadTile(),
                        Divider(),
                        FollowHideContentTile(),
                        FollowForceSyncTile(),
                      ],
                    ),
                    floatingActionButton: AddTagFab(
                      title: AppLocalizations.of(
                        context,
                      ).followAddToSubscriptions,
                      onSubmit: (value) async {
                        value = value.trim();
                        if (value.isEmpty) return;
                        await context.read<Client>().follows.create(
                          tags: value,
                          type: FollowType.update,
                        );
                      },
                    ),
                    body: Builder(
                      builder: (context) {
                        final allItems =
                            state.data?.pages.expand((p) => p).toList() ??
                            const <Follow>[];
                        final int poolCount = allItems
                            .where(
                              (f) => f.followCategory == FollowCategory.pool,
                            )
                            .length;
                        final int singleCount = allItems
                            .where(
                              (f) => f.followCategory == FollowCategory.single,
                            )
                            .length;
                        final int queryCount = allItems
                            .where(
                              (f) => f.followCategory == FollowCategory.query,
                            )
                            .length;
                        final filteredPaging = _category == FollowCategory.all
                            ? state.paging
                            : state.paging.copyWith(
                                pages: state.paging.pages
                                    ?.map(
                                      (page) => page
                                          .where(
                                            (f) =>
                                                f.followCategory == _category,
                                          )
                                          .toList(),
                                    )
                                    .toList(),
                              );
                        int countOf(FollowCategory c) => switch (c) {
                          FollowCategory.all => allItems.length,
                          FollowCategory.pool => poolCount,
                          FollowCategory.single => singleCount,
                          FollowCategory.query => queryCount,
                        };
                        return Column(
                          children: [
                            if (allItems.isNotEmpty)
                              SizedBox(
                                height: 48,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  itemCount: FollowCategory.values.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final category =
                                        FollowCategory.values[index];
                                    final bool selected = _category == category;
                                    return ChoiceChip(
                                      selected: selected,
                                      label: Text(
                                        '${_categoryLabel(context, category)} (${countOf(category)})',
                                      ),
                                      onSelected: (_) =>
                                          setState(() => _category = category),
                                    );
                                  },
                                ),
                              ),
                            Expanded(
                              child: TileLayout(
                                child: Builder(
                                  // The grid resolves its layout from the
                                  // context beneath the TileLayout, not
                                  // the one above it.
                                  builder: (gridContext) => PullToRefresh(
                                    onRefresh: () async {
                                      final bool synced = await gridContext
                                          .read<Client>()
                                          .followServer
                                          .sync(force: true);
                                      final bool reloaded = await query
                                          .revalidate();
                                      return synced && reloaded;
                                    },
                                    child: PagedAlignedGridView<int, Follow>.count(
                                      primary: true,
                                      padding: defaultActionListPadding,
                                      state: filteredPaging,
                                      fetchNextPage: query.getNextPage,
                                      addAutomaticKeepAlives: false,
                                      builderDelegate:
                                          defaultPagedChildBuilderDelegate(
                                            onRetry: query.getNextPage,
                                            onRetryFirstPage: query.invalidate,
                                            itemBuilder:
                                                (context, item, index) =>
                                                    FollowTile(
                                                      key: ValueKey(
                                                        'follow-${item.id}',
                                                      ),
                                                      follow: item,
                                                    ),
                                            onEmpty: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).followNoSubscriptions,
                                            ),
                                            onError: Text(
                                              AppLocalizations.of(
                                                context,
                                              ).followFailedToLoadSubscriptions,
                                            ),
                                          ),
                                      crossAxisCount: TileLayout.of(
                                        gridContext,
                                      ).crossAxisCount,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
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
