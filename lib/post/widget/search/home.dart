import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return RouterDrawerEntry<HomePage>(
      child: FilterControllerProvider(
        create: (context) =>
            PostFilter(client, settings: context.read<Settings>()),
        keys: (_) => [client],
        child: ChangeNotifierProvider(
          create: (_) {
            final saved = client.traits.value.homeTags.trim();
            final initialTags = saved.isEmpty
                ? 'order:${PostOrder.recommended.value}'
                : saved;
            return PostParamsController(initial: PostParams(tags: initialTags));
          },
          builder: (context, _) => SubValueListener(
            listenable: context.watch<PostParamsController>(),
            listener: (PostParams value) => client.traits.value = client
                .traits
                .value
                .copyWith(homeTags: value.tags ?? ''),
            builder: (context, _) {
              // The recommended feed's query key encodes the mode and the
              // seen-filter: rebuilding on their notifiers swaps the key
              // and refreshes the mounted feed as soon as the settings
              // change, without leaving the page.
              final settings = context.read<Settings>();
              return ListenableBuilder(
                listenable: Listenable.merge([
                  settings.recommendationMode,
                  settings.recommendationFilterSeen,
                ]),
                builder: (context, _) => PostPageHistoryConnector(
                  child: PostPageQueryBuilder(
                    builder: (context, state, query) => SelectionLayout<Post>(
                      items: state.data?.pages.expand((p) => p).toList(),
                      keyOf: (post) => post.id,
                      child: AdaptiveScaffold(
                        appBar: const PostSelectionAppBar(
                          child: DefaultAppBar(
                            title: AppIcon(),
                            centerTitle: true,
                            leading: FollowUnseenDrawerButton(),
                            actions: [
                              PostsPageFilterButton(),
                              PostsContextDrawerButton(),
                            ],
                          ),
                        ),
                        floatingActionButton: const PostsPageFab(),
                        drawer: const RouterDrawer(),
                        endDrawer: ContextDrawer(
                          title: Text(AppLocalizations.of(context).postsTitle),
                          children: [
                            const DrawerDenySwitch(),
                            // The footer's own jump control hides behind the
                            // list's infinite scrolling, so the drawer keeps a
                            // copy of it within reach — the search page and the
                            // pools carry the same one.
                            DrawerPageJumper(state: state, query: query),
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
              );
            },
          ),
        ),
      ),
    );
  }
}
