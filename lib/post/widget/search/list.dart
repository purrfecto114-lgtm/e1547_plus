import 'dart:math';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

/// The resolved paged state of a posts search.
typedef PostPageState = InfiniteQueryStatus<List<Post>, Object>;

/// The id query backing a [PostPageState].
typedef PostPageQuery = InfiniteQuery<List<Object>, Object>;

class PostList extends StatelessWidget {
  const PostList({super.key, this.displayType, this.state, this.query});

  final PostDisplayType? displayType;

  /// A prebuilt resolved paged state of the posts to show.
  ///
  /// When this and [query] are given, they are used directly, so the route
  /// shares a single set of query subscriptions instead of every layer
  /// resolving its own; otherwise this widget builds its own
  /// [PostPageQueryBuilder]. Both must be passed together.
  final PostPageState? state;

  /// The query backing [state].
  final PostPageQuery? query;

  @override
  Widget build(BuildContext context) {
    Widget buildList(
      BuildContext context,
      PostPageState state,
      PostPageQuery query,
    ) {
      // The scroll view shadows the primary scroll controller from the
      // footer inside it, so it is handed in from out here.
      final scrollController = PrimaryScrollController.of(context);
      return PullToRefresh(
        onRefresh: query.revalidate,
        child: CustomScrollView(
          primary: true,
          slivers: [
            if (state.error case final error?
                when isConnectionError(error) &&
                    (state.data?.pages.isNotEmpty ?? false))
              SliverToBoxAdapter(
                child: _OfflineBanner(onRetry: query.invalidate),
              ),
            SliverPadding(
              padding: defaultListPadding,
              sliver: SliverPostList(
                displayType: displayType,
                state: state,
                query: query,
              ),
            ),
            // The footer carries the bottom clearance of the list, so the
            // posts end flush above it.
            SliverPadding(
              padding: defaultListPadding.copyWith(
                bottom: defaultActionListPadding.bottom,
              ),
              sliver: SliverToBoxAdapter(
                child: PostListFooter(
                  state: state,
                  query: query,
                  scrollController: scrollController,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final PostPageState? state = this.state;
    final PostPageQuery? query = this.query;
    if (state != null && query != null) {
      return buildList(context, state, query);
    }
    return PostPageQueryBuilder(
      builder: (context, state, query) => buildList(context, state, query),
    );
  }
}

class SliverPostList extends StatelessWidget {
  const SliverPostList({super.key, this.displayType, this.state, this.query});

  final PostDisplayType? displayType;

  /// A prebuilt resolved paged state of the posts to show.
  ///
  /// When this and [query] are given, they are used directly; otherwise
  /// this widget builds its own [PostPageQueryBuilder]. Both must be
  /// passed together.
  final PostPageState? state;

  /// The query backing [state].
  final PostPageQuery? query;

  @override
  Widget build(BuildContext context) {
    Widget buildSliver(
      BuildContext context,
      PostPageState state,
      PostPageQuery query,
    ) {
      // The paged mapping defaults hasNextPage to true on every
      // non-success state, so a search that ended naturally (an empty
      // last page) and then failed a refresh showed the load-failed
      // footer — whose retry is getNextPage, which the ended search
      // answers with nothing at all: the indicator never cleared and
      // the retry never worked. The query's own next-arg verdict is
      // the truth for the non-success states; a fetch that really did
      // fail mid-sequence still has a next arg, still shows the
      // indicator, and its retry still works.
      final paging = state.paging.copyWith(
        hasNextPage: switch (state) {
          InfiniteQuerySuccess e => e.hasNextPage,
          _ => query.hasNextPage(),
        },
      );
      return switch (displayType ??
          context.watch<PostDisplayController?>()?.value ??
          PostDisplayType.grid) {
        PostDisplayType.grid => PostGridSliver(
          state: paging,
          fetchNextPage: query.getNextPage,
          onRetryFirstPage: query.invalidate,
        ),
        PostDisplayType.comic => PostComicSliver(
          state: paging,
          fetchNextPage: query.getNextPage,
          onRetryFirstPage: query.invalidate,
        ),
        PostDisplayType.timeline => PostTimelineSliver(
          state: paging,
          fetchNextPage: query.getNextPage,
          onRetryFirstPage: query.invalidate,
        ),
      };
    }

    final PostPageState? state = this.state;
    final PostPageQuery? query = this.query;
    if (state != null && query != null) {
      return buildSliver(context, state, query);
    }
    return PostPageQueryBuilder(
      builder: (context, state, query) => buildSliver(context, state, query),
    );
  }
}

/// The error message of a post list's first page.
///
/// Every display type answers the same: an offline reader hears about
/// the connection, everyone else about the load.
Text postListError(BuildContext context, Object? error) => switch (error) {
  final connectionError when isConnectionError(connectionError) => Text(
    AppLocalizations.of(context).offlineNoData,
  ),
  _ => Text(AppLocalizations.of(context).failedToLoadPosts),
};

class PostGridSliver extends StatelessWidget {
  const PostGridSliver({
    super.key,
    required this.state,
    required this.fetchNextPage,
    this.onRetryFirstPage,
  });

  final PagingState<Object, Post> state;
  final VoidCallback fetchNextPage;
  final VoidCallback? onRetryFirstPage;

  @override
  Widget build(BuildContext context) {
    PagedChildBuilderDelegate<Post> buildBuilderDelegate(
      ItemWidgetBuilder<Post> itemBuilder,
    ) => defaultPagedChildBuilderDelegate<Post>(
      onRetry: fetchNextPage,
      onRetryFirstPage: onRetryFirstPage ?? fetchNextPage,
      onEmpty: Text(AppLocalizations.of(context).noPosts),
      onError: postListError(context, state.error),
      itemBuilder: itemBuilder,
    );

    Widget itemBuilder(context, item, index) {
      final TileLayoutData layout = TileLayout.of(context);
      final double dpr = MediaQuery.devicePixelRatioOf(context);
      return ImageCacheSizeProvider(
        // The decode cap tracks the thumbnail quality setting, not the
        // card size: changing quality never reflows the grid, and the
        // card's device pixels times the quality factor stay sharp on
        // dense screens while the cap keeps a very dense one from
        // decoding thumbnails like fullscreen images. The quality comes
        // down through the layout so builder contexts need no provider
        // subscription of their own.
        size: min(
          (layout.tileSize * layout.qualityFactor * dpr).round(),
          layout.qualityCap,
        ),
        child: PostTile(
          post: item,
          // The low tier reads as "low quality" only if it actually
          // fetches less: its tiles decode the preview instead of the
          // sample, which cuts both traffic and memory on top of the
          // smaller decode cap. A post without a sample keeps the
          // preview either way.
          size: switch (layout.qualityFactor) {
            <= 1 => PostImageSize.preview,
            >= 3
                when item.ext != 'webm' &&
                    item.ext != 'mp4' &&
                    item.ext != 'swf' =>
              PostImageSize.file,
            _ => PostImageSize.sample,
          },
        ),
      );
    }

    return switch (TileLayout.of(context).stagger) {
      GridQuilt.square => PagedSliverGrid<Object, Post>(
        showNewPageErrorIndicatorAsGridChild: false,
        showNewPageProgressIndicatorAsGridChild: false,
        showNoMoreItemsIndicatorAsGridChild: false,
        state: state,
        fetchNextPage: fetchNextPage,
        builderDelegate: buildBuilderDelegate(itemBuilder),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: TileLayout.of(context).crossAxisCount,
          childAspectRatio: 1 / TileLayout.of(context).tileHeightFactor,
        ),
      ),
      GridQuilt.vertical => PagedSliverMasonryGrid<Object, Post>.count(
        showNewPageErrorIndicatorAsGridChild: false,
        showNewPageProgressIndicatorAsGridChild: false,
        showNoMoreItemsIndicatorAsGridChild: false,
        state: state,
        fetchNextPage: fetchNextPage,
        builderDelegate: buildBuilderDelegate(
          (context, item, index) => AspectRatio(
            // The masonry tile keeps its true proportions, but a post
            // with extreme ones (a 10×1000 strip is a 16,000 pixel
            // column card at 160 pixels wide) or missing ones (0×0 is
            // a NaN ratio that kills the whole grid) gets clamped;
            // wider than the square grid's 0.5-2.0 band, because
            // staggered heights are the point of this layout.
            aspectRatio: item.aspectRatio.clamp(0.25, 4.0),
            child: itemBuilder(context, item, index),
          ),
        ),
        crossAxisCount: TileLayout.of(context).crossAxisCount,
      ),
    };
  }
}

class PostComicSliver extends StatelessWidget {
  const PostComicSliver({
    super.key,
    required this.state,
    required this.fetchNextPage,
    this.onRetryFirstPage,
  });

  final PagingState<Object, Post> state;
  final VoidCallback fetchNextPage;
  final VoidCallback? onRetryFirstPage;

  @override
  Widget build(BuildContext context) {
    return PagedSliverList(
      state: state,
      fetchNextPage: fetchNextPage,
      builderDelegate: defaultPagedChildBuilderDelegate<Post>(
        onRetry: fetchNextPage,
        onRetryFirstPage: onRetryFirstPage ?? fetchNextPage,
        onEmpty: Text(AppLocalizations.of(context).noPosts),
        onError: postListError(context, state.error),
        itemBuilder: (context, item, index) => Padding(
          padding:
              LimitedWidthLayout.maybeOf(context)?.padding ?? EdgeInsets.zero,
          child: ImageCacheSizeProvider(
            size: 800,
            child: PostComicTile(post: item),
          ),
        ),
      ),
    );
  }
}

class PostTimelineSliver extends StatelessWidget {
  const PostTimelineSliver({
    super.key,
    required this.state,
    required this.fetchNextPage,
    this.onRetryFirstPage,
  });

  final PagingState<Object, Post> state;
  final VoidCallback fetchNextPage;
  final VoidCallback? onRetryFirstPage;

  @override
  Widget build(BuildContext context) {
    return PagedSliverList(
      state: state,
      fetchNextPage: fetchNextPage,
      builderDelegate: defaultPagedChildBuilderDelegate<Post>(
        onRetry: fetchNextPage,
        onRetryFirstPage: onRetryFirstPage ?? fetchNextPage,
        onEmpty: Text(AppLocalizations.of(context).noPosts),
        onError: postListError(context, state.error),
        itemBuilder: (context, item, index) => Padding(
          padding:
              LimitedWidthLayout.maybeOf(context)?.padding ?? EdgeInsets.zero,
          child: ImageCacheSizeProvider(
            size: 800,
            child: PostFeedTile(post: item),
          ),
        ),
      ),
    );
  }
}

/// A dismissible banner shown while a post list shows cached data offline.
class _OfflineBanner extends StatefulWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  State<_OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<_OfflineBanner> {
  bool dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (dismissed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return MaterialBanner(
      content: Text(l10n.offlineBanner),
      actions: [
        TextButton(onPressed: widget.onRetry, child: Text(l10n.actionTryAgain)),
        TextButton(
          onPressed: () => setState(() => dismissed = true),
          child: Text(l10n.actionCancel),
        ),
      ],
    );
  }
}
