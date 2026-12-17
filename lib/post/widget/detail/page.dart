import 'package:e1547/app/app.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

class PostDetail extends StatelessWidget {
  const PostDetail({super.key, required this.post, this.onTapImage});

  final Post post;
  final VoidCallback? onTapImage;

  Widget image(BuildContext context, Size size) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: (size.height / 2),
        // The media box must stay inside the viewport: the detail
        // display anchors its bottom controls to the box's lower
        // edge, and an uncapped portrait video used to push them
        // under the fold. Tall content letterboxes inside the cap.
        maxHeight: size.height * 0.8,
      ),
      child: AnimatedSize(
        duration: defaultAnimationDuration,
        child: PostDetailImageDisplay(
          post: post,
          onTap: () {
            PostVideoRoute.of(context).keepPlaying();
            if (onTapImage != null) {
              onTapImage!();
            } else {
              Navigator.of(context).push(
                DismissRoute<void>(
                  builder: (context) => ImageCacheSizeProvider(
                    size: fullscreenImageCacheSize,
                    child: PostFullscreen(post: post),
                  ),
                ),
              );
            }
          },
        ),
      ),
    ),
  );

  Widget upperBody(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ArtistDisplay(post: post),
        DeletionDisplay(post: post),
        LikeDisplay(post: post),
        DescriptionDisplay(post: post),
      ],
    ),
  );

  Widget middleBody(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        PostNoteDisplay(post: post),
        CommentDisplay(post: post),
      ],
    ),
  );

  Widget lowerBody(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        RelationshipDisplay(post: post),
        PoolDisplay(post: post),
        DenylistTagDisplay(post: post),
        TagDisplay(post: post),
        FileDisplay(post: post),
        SourceDisplay(post: post),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    // iOS 14 runs without the translation feature: the page scope
    // stays unmounted, so the toggle shrinks away and every DText
    // reads the original text.
    final Widget page = Builder(
      builder: (context) {
        // The description's DText and the comments' DTexts register
        // with the page on their own, so the toggle above the media
        // has the page's texts without a wiring here.
        return LinkPreviewProvider(
          // Hosts the page's single link preview provider, so the
          // description and every comment share one overlay entry
          // instead of creating a provider each. DTexts look for this
          // ancestor before creating a provider of their own.
          child: PostVideoRoute(
            post: post,
            // A detail page is browsing, not watching: its video stays
            // deferred until the play button.
            autoLoad: false,
            child: PostHistoryConnector(
              post: post,
              child: ScrollToDismiss(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  extendBodyBehindAppBar: true,
                  appBar: PostDetailAppBar(post: post),
                  floatingActionButtonLocation: Handedness.of(
                    context,
                  ).floatingActionButtonLocation,
                  // Keep the translation toggle as the only floating
                  // action. The favorite action lives inline beside the
                  // vote controls, so the two actions never overlap.
                  floatingActionButton: const DismissFade(
                    child: PostDetailTranslationFab(),
                  ),
                  body: MediaQuery.removeViewInsets(
                    context: context,
                    removeTop: true,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DismissFade(
                          child: ColoredBox(
                            color: Theme.of(context).scaffoldBackgroundColor,
                          ),
                        ),
                        Builder(
                          builder: (context) {
                            final size = MediaQuery.sizeOf(context);
                            if (size.width < 1000) {
                              return ListView(
                                primary: true,
                                padding: EdgeInsets.only(
                                  top: MediaQuery.of(context).padding.top,
                                  bottom: kBottomNavigationBarHeight + 24,
                                ),
                                children: [
                                  image(context, size),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: TranslationErrorNotice(),
                                  ),

                                  DismissFade(child: upperBody(context)),
                                  DismissFade(child: middleBody(context)),
                                  DismissFade(child: lowerBody(context)),
                                ],
                              );
                            } else {
                              double sideBarWidth;
                              if (size.width > 1400) {
                                sideBarWidth = 404;
                              } else {
                                sideBarWidth = 304;
                              }
                              return CustomScrollView(
                                primary: true,
                                slivers: [
                                  SliverCrossAxisGroup(
                                    slivers: [
                                      SliverMainAxisGroup(
                                        slivers: [
                                          SliverToBoxAdapter(
                                            child: Column(
                                              children: [
                                                image(context, size),
                                                DismissFade(
                                                  child: upperBody(context),
                                                ),
                                              ],
                                            ),
                                          ),
                                          DismissSliverFade(
                                            sliver: SliverPostCommentSection(
                                              postId: post.id,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SliverConstrainedCrossAxis(
                                        maxExtent: sideBarWidth,
                                        sliver: SliverToBoxAdapter(
                                          child: DismissFade(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(height: 56),
                                                // The narrow layout shows
                                                // the translation error
                                                // under the image; the
                                                // wide sidebar gets the
                                                // same notice so its
                                                // readers are not left
                                                // guessing why a
                                                // translation stopped.
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                  ),
                                                  child:
                                                      TranslationErrorNotice(),
                                                ),
                                                lowerBody(context),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (!PlatformCapabilities.hasTranslation) return page;
    return TranslationPageProvider(
      controller: TranslationScope.read(context),
      child: page,
    );
  }
}
