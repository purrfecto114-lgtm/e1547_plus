import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

class PostFullscreenGallery extends StatefulWidget {
  const PostFullscreenGallery({
    super.key,
    this.initialPostId,
    this.pageController,
    this.onPageSettled,
  }) : assert(
         initialPostId == null || pageController == null,
         'Cannot pass both initialPostId and pageController',
       );

  final int? initialPostId;
  final PageController? pageController;
  final ValueChanged<int>? onPageSettled;

  @override
  State<PostFullscreenGallery> createState() => _PostFullscreenGalleryState();
}

class _PostFullscreenGalleryState extends State<PostFullscreenGallery>
    with PostSearchRouteAware<PostFullscreenGallery> {
  late int? postId = widget.initialPostId;

  // The last position whose neighbours were prefetched, so the first
  // frame (and every page change) prefetches exactly once.
  int? _preloadedIndex;
  bool _videoLocked = false;

  /// Whether the page the gallery rests on is a video; null until the
  /// first build resolves it from the current page.
  bool? _isCurrentVideo;

  @override
  Widget build(BuildContext context) {
    closeWhenSearchChanged(context);
    return PostPageQueryBuilder(
      builder: (context, state, query) {
        final items = state.paging.items;
        final index = postId == null
            ? 0
            : items?.indexWhere((post) => post.id == postId) ?? -1;

        if (index < 0) {
          if (items != null) close();
          return const ScaffoldFrame(
            child: Center(child: HexagonalLoadingIndicator()),
          );
        }

        // The pager's onPageChanged never fires for the page it starts
        // on: the neighbours of the video the user opened are prefetched
        // here instead, once per resolved position.
        if (_preloadedIndex != index) {
          _preloadedIndex = index;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              preloadNeighborVideos(
                context: context,
                index: index,
                posts: items ?? [],
              );
              preloadPostImages(
                context: context,
                index: index,
                posts: items ?? [],
                size: PostImageSize.file,
              );
            }
          });
        }

        return SubDefault<PageController>(
          value: widget.pageController,
          create: () => PageController(initialPage: index),
          builder: (context, pageController) => ScaffoldFrame(
            child: GalleryButtons(
              controller: pageController,
              child: NotificationListener<ScrollEndNotification>(
                onNotification: (notification) {
                  final metrics = notification.metrics;
                  final page = metrics is PageMetrics ? metrics.page : null;
                  if (notification.depth == 0 && page != null) {
                    widget.onPageSettled?.call(page.round());
                  }
                  final items = state.paging.items;
                  final int index = page!.round();
                  if (items != null && index < items.length) {
                    final bool nextIsVideo =
                        items[index].type == PostType.video;
                    if (_isCurrentVideo != nextIsVideo) {
                      setState(() => _isCurrentVideo = nextIsVideo);
                    }
                  }
                  return false;
                },
                child: NotificationListener<FullscreenLockNotification>(
                  onNotification: (notification) {
                    if (_videoLocked != notification.locked) {
                      setState(() => _videoLocked = notification.locked);
                    }
                    return true;
                  },
                  child: ValueListenableBuilder<bool>(
                    valueListenable: context
                        .watch<Settings>()
                        .disableFullscreenVideoSwipe,
                    builder: (context, disableVideoSwipe, _) {
                      final bool currentIsVideo =
                          _isCurrentVideo ??
                          (items != null &&
                              index < items.length &&
                              items[index].type == PostType.video);
                      final bool blockSwipe =
                          _videoLocked || (currentIsVideo && disableVideoSwipe);
                      return SystemGestureScroll(
                        claimEdges: true,
                        child: PagedPageView<Object, Post>(
                          pageController: pageController,
                          state: state.paging,
                          physics: blockSwipe
                              ? const NeverScrollableScrollPhysics()
                              : null,
                          fetchNextPage: query.getNextPage,
                          onPageChanged: (index) {
                            final items = state.paging.items;
                            if (items != null && index < items.length) {
                              postId = items[index].id;
                              // physics only swaps once the page settles,
                              // so a drag in flight keeps its scroll position
                              if (_videoLocked) {
                                setState(() => _videoLocked = false);
                              }
                            }
                            preloadPostImages(
                              context: context,
                              index: index,
                              posts: items ?? [],
                              size: PostImageSize.file,
                            );
                            preloadNeighborVideos(
                              context: context,
                              index: index,
                              posts: items ?? [],
                            );
                          },
                          builderDelegate: defaultPagedChildBuilderDelegate(
                            onRetry: query.getNextPage,
                            onRetryFirstPage: query.invalidate,
                            itemBuilder: (context, item, index) =>
                                PostFullscreen(post: item),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
