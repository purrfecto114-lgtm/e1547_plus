import 'dart:async';

import 'package:e1547/client/client.dart';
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
    child: Column(children: [CommentDisplay(post: post)]),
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
    return TranslationPageProvider(
      controller: TranslationScope.read(context),
      child: Builder(
        builder: (context) {
          // The description joins the page's texts as soon as the page
          // is on screen, so the toggle above the media has something
          // to translate. Registering sends nothing: the engine is only
          // asked once the reader flips the toggle or the global
          // switch.
          unawaited(
            TranslationPageScope.read(context)!.addTexts([post.description]),
          );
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
                    // The toggle rides above the favorite: the two are
                    // the page's own rail over the media, and the
                    // toggle asks for no login the way the favorite
                    // does.
                    floatingActionButton: Builder(
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const DismissFade(
                            child: PostDetailTranslationFab(),
                          ),
                          if (context.read<Client>().hasLogin) ...[
                            const SizedBox(height: 16),
                            DismissFade(child: PostDetailFab(post: post)),
                          ],
                        ],
                      ),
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
      ),
    );
  }
}
