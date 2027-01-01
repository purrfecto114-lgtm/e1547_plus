import 'dart:math';

import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('PostTile');

class PostImageTile extends StatelessWidget {
  const PostImageTile({
    super.key,
    required this.post,
    this.size,
    this.fit,
    this.showProgress,
    this.withLowRes,
    this.onTap,
    this.bottomBar,
  });

  final Post post;
  final VoidCallback? onTap;
  final PostImageSize? size;
  final BoxFit? fit;
  final bool? showProgress;
  final bool? withLowRes;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Tiles are pure images; naming the post reuses the selection
      // label and gives screen readers something to announce besides
      // the metadata of the info bar.
      label: AppLocalizations.of(context).selectionPost(post.id),
      child: _buildTile(context),
    );
  }

  Widget _buildTile(BuildContext context) {
    if (isSkeleton(context)) {
      final CardThemeData card = Theme.of(context).cardTheme;
      final ShapeBorder? shape = card.shape;
      return Padding(
        padding: card.margin ?? const EdgeInsets.all(4),
        child: Bone(
          width: double.infinity,
          height: double.infinity,
          borderRadius: shape is RoundedRectangleBorder
              ? shape.borderRadius
              : BorderRadius.circular(AppStyle.of(context).smallRadius),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SelectionItemOverlay(
        item: post,
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PostTileOverlay(
                    post: post,
                    child: ContentHero(
                      tag: post.link,
                      content: FittedContent(
                        fit: fit ?? BoxFit.cover,
                        aspectRatio: post.aspectRatio,
                      ),
                      child: ScrollSettleGate(
                        // A fast fling sweeps past dozens of tiles; each
                        // one that starts its download while flying by
                        // delays the tiles the user actually lands on.
                        // The gate holds the image until the fling ends,
                        // and tiles the fling swept past never load at
                        // all — the sliver destroys them as it goes.
                        placeholder: const SizedBox.expand(),
                        child: PostImageWidget(
                          post: post,
                          size: size ?? PostImageSize.sample,
                          fit: fit ?? BoxFit.cover,
                          showProgress: showProgress ?? false,
                          withLowRes: withLowRes ?? false,
                          cacheSize: context.watch<ImageCacheSize?>()?.size,
                        ),
                      ),
                    ),
                  ),
                ),
                if (bottomBar != null) bottomBar!,
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PostStatusBadges(post: post),
                  PostNoteBadge(postId: post.id),
                  PostFollowBadge(post: post),
                  PostImageTag(post: post),
                ],
              ),
            ),
            if (onTap != null)
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
          ],
        ),
      ),
    );
  }
}

class PostImageTag extends StatelessWidget {
  const PostImageTag({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    if (post.ext == 'gif') {
      return const ColoredBox(
        color: Colors.black45,
        child: Icon(Icons.gif, color: Colors.white, size: 20),
      );
    }
    if (post.type == PostType.video) {
      return const ColoredBox(
        color: Colors.black45,
        child: Icon(Icons.play_arrow, color: Colors.white, size: 20),
      );
    }
    return const SizedBox.shrink();
  }
}

/// The reader's own marks on a post, worn on the tile's corner: an
/// orange check for the upvote, a heart for the favorite.
///
/// The marks follow the post across every grid it lands in — the home
/// mix, a search's results, an artist's previews — because a tile the
/// reader has already marked is the one they want to spot again, and
/// that is exactly where spotting it says something. A post without
/// either mark wears nothing, so the grids of unmarked posts stay as
/// quiet as they were.
///
/// The corner mask sits at black45, not the black12 the file-type tag
/// once wore: a colored mark must hold a 3:1 contrast against a white
/// thumbnail underneath it, and an icon on a barely darkened white
/// plate did not. The icons carry semantics labels, so a screen
/// reader hears the mark too — the reader who cannot see the corner
/// is the one the info bar's hidden state served worst.
class PostStatusBadges extends StatelessWidget {
  const PostStatusBadges({super.key, required this.post});

  final PostSummary post;

  @override
  Widget build(BuildContext context) {
    if (post.vote != 1 && !post.isFavorited) {
      return const SizedBox.shrink();
    }
    final labels = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.black45,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (post.vote == 1)
              Icon(
                Icons.check,
                color: Colors.deepOrange,
                size: 20,
                semanticLabel: labels.upvoted,
              ),
            if (post.isFavorited)
              Icon(
                Icons.favorite,
                color: Colors.pinkAccent,
                size: 20,
                semanticLabel: labels.favorited,
              ),
          ],
        ),
      ),
    );
  }
}

/// A star on tiles whose artist is on the follow list — the grid's
/// half of spotting a followed artist's work at a glance; the detail
/// page's artist row carries the same star beside the name.
///
/// Reads the current account's follows once per instance, one query
/// per artist, and never watches: a live watch per tile held the
/// shared database hostage at close, which the detail page's star
/// already learned the hard way. Absent follows render nothing, so
/// unauthenticated readers and unknown artists see the unchanged row.
/// Controls whether [PostFollowBadge] should render inside a subtree (issue #65).
///
/// Pool pages wrap their grid in `PostFollowBadgeScope(show: false)` so inner
/// comic/gallery views stay visually uncluttered.
class PostFollowBadgeScope extends InheritedWidget {
  const PostFollowBadgeScope({
    super.key,
    required this.show,
    required super.child,
  });

  final bool show;

  static bool shouldShow(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<PostFollowBadgeScope>()
            ?.show ??
        true;
  }

  @override
  bool updateShouldNotify(PostFollowBadgeScope oldWidget) =>
      show != oldWidget.show;
}

/// Returns whether the followed-artist badge should be hidden for a search
/// query [tags] given the post's [postArtists] (issue #65).
///
/// Hidden inside pool queries (`pool:<id>`) and single-artist pages whose
/// query uniquely targets one of this post's artists.
bool isFollowBadgeHiddenForQuery(String? tags, List<String> postArtists) {
  if (tags == null || tags.trim().isEmpty) return false;
  final tokens = tags
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
  if (tokens.any((t) => t.startsWith('pool:'))) return true;
  final nonMeta = tokens
      .where((t) => !t.contains(':') && !t.startsWith('-'))
      .toList();
  if (nonMeta.length == 1 && postArtists.isNotEmpty) {
    final target = nonMeta.first;
    final normalizedArtists = postArtists.map((e) => e.trim().toLowerCase());
    if (normalizedArtists.contains(target)) return true;
  }
  return false;
}

class PostFollowBadge extends StatefulWidget {
  const PostFollowBadge({super.key, required this.post});

  final Post post;

  @override
  State<PostFollowBadge> createState() => _PostFollowBadgeState();
}

class _PostFollowBadgeState extends State<PostFollowBadge> {
  Future<bool>? _followed;

  Future<bool> _anyFollowed(Client client, List<String> artists) async {
    for (final String artist in artists) {
      if (await client.follows.getByTags(tags: artist) != null) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (!PostFollowBadgeScope.shouldShow(context)) {
      return const SizedBox.shrink();
    }
    final params = context.watch<PostParamsController?>();
    final artists = filterArtists(widget.post.tags['artist'] ?? const []);
    if (isFollowBadgeHiddenForQuery(params?.value.tags, artists)) {
      return const SizedBox.shrink();
    }
    final Client? client = context.read<Client?>();
    _followed ??= (client == null || artists.isEmpty)
        ? Future.value(false)
        : _anyFollowed(client, artists);
    return FutureBuilder<bool>(
      future: _followed,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return ColoredBox(
          color: Colors.black45,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.star,
              color: Colors.amber,
              size: 20,
              semanticLabel: AppLocalizations.of(context).tileFollowedArtist,
            ),
          ),
        );
      },
    );
  }
}

class PostTileOverlay extends StatelessWidget {
  const PostTileOverlay({super.key, required this.post, required this.child});

  final PostSummary post;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (postFileIcon(context, post)) {
    final IconData icon => Center(
      child: Icon(icon, color: dimTextColor(context)),
    ),
    null => child,
  };
}

class PostInfoBar extends StatelessWidget {
  const PostInfoBar({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: Theme.of(context).iconTheme.copyWith(size: 16),
      child: ColoredBox(
        color: Theme.of(context).cardColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(post.score.toString()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            post.score >= 0
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: switch (post.vote) {
                              1 => Colors.deepOrange,
                              -1 => Colors.blue,
                              _ => null,
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(post.favCount.toString()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.favorite,
                            color: post.isFavorited ? Colors.pinkAccent : null,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${post.commentCount}'),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(Icons.comment),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(post.rating.name.toUpperCase()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: post.rating.icon,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void defaultPushPostDetail(BuildContext context, Post post) {
  int? cacheSize = context.read<ImageCacheSize>().size;
  final params = context.read<PostParamsController?>();
  final filter = context.read<PostFilter?>();
  Navigator.of(context).push(
    DismissRoute<void>(
      builder: (context) => ImageCacheSizeProvider(
        size: cacheSize,
        child: PostRouteScope(
          params: params,
          filter: filter,
          child: params != null
              ? PostDetailGallery(initialPostId: post.id)
              : PostDetail(post: post),
        ),
      ),
    ),
  );
}

class PostTile extends StatelessWidget {
  const PostTile({super.key, required this.post, this.size, this.onTap});

  final Post post;

  /// The image size the tile decodes; defaults to the sample, with the
  /// grid deciding the tier through it.
  final PostImageSize? size;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PostImageTile(
      post: post,
      size: size,
      onTap: onTap ?? () => defaultPushPostDetail(context, post),
      bottomBar: ValueListenableBuilder<bool>(
        // A ValueNotifier reference, not a watch: watching the whole
        // Settings object would rebuild every tile on screen for any
        // setting that flips anywhere.
        valueListenable: context.read<Settings>().showPostInfo,
        builder: (context, value, child) =>
            value ? PostInfoBar(post: post) : const SizedBox(),
      ),
    );
  }
}

class PostComicTile extends StatelessWidget {
  const PostComicTile({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: post.aspectRatio,
      child: PostImageTile(
        post: post,
        size: post.type == PostType.video
            ? PostImageSize.sample
            : PostImageSize.file,
        withLowRes: true,
        showProgress: false,
        onTap: () => defaultPushPostDetail(context, post),
      ),
    );
  }
}

class PostFeedTile extends StatelessWidget {
  const PostFeedTile({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    int? cacheSize = context.read<ImageCacheSize>().size;

    Widget actions() {
      return Dimmed(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.comment),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PostCommentsPage(postId: post.id),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(post.commentCount.toString()),
              ],
            ),
            MutationBuilder(
              mutation: context.watch<Client>().posts.useVote(id: post.id),
              builder: (context, state, mutate) {
                final client = context.watch<Client>();
                final enabled = client.hasLogin && !state.isLoading;
                final failure = voteFailure(context);
                final l10n = AppLocalizations.of(context);

                return VoteDisplay(
                  vote: post.vote,
                  score: post.score,
                  onUpvote: enabled
                      ? (isLiked) async {
                          if ((await mutate((
                            upvote: true,
                            replace: !isLiked,
                          ))).isError) {
                            showVoteFailed(failure, post.id, upvote: true);
                            return isLiked;
                          }
                          return !isLiked;
                        }
                      : (isLiked) async {
                          // An anonymous reader's tap is not silence:
                          // the vote needs an account, and the reader
                          // learns so with a way to pick one instead of
                          // a button that does nothing.
                          guardWithLogin(
                            context: context,
                            callback: () {},
                            error: l10n.loginRequiredVote,
                          );
                          return isLiked;
                        },
                  onDownvote: enabled
                      ? (isLiked) async {
                          if ((await mutate((
                            upvote: false,
                            replace: !isLiked,
                          ))).isError) {
                            showVoteFailed(failure, post.id, upvote: false);
                            return isLiked;
                          }
                          return !isLiked;
                        }
                      : (isLiked) async {
                          guardWithLogin(
                            context: context,
                            callback: () {},
                            error: l10n.loginRequiredVote,
                          );
                          return isLiked;
                        },
                );
              },
            ),
            if (context.watch<Client>().hasLogin)
              Row(
                children: [
                  FavoriteButton(post: post),
                  const SizedBox(width: 4),
                  Text(post.favCount.toString()),
                ],
              )
            else
              // An anonymous reader still learns what the heart needs:
              // the tap answers with the login hint the vote buttons
              // give, not a failed request.
              Row(
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => guardWithLogin(
                      context: context,
                      callback: () {},
                      error: AppLocalizations.of(context).loginRequiredFavorite,
                    ),
                    icon: Icon(
                      Icons.favorite,
                      color: post.isFavorited
                          ? Colors.pinkAccent
                          : IconTheme.of(context).color,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(post.favCount.toString()),
                ],
              ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => Share.text(
                context,
                context.read<Client>().withHost(post.link),
              ),
            ),
          ],
        ),
      );
    }

    Widget menu() {
      return PopupMenuButton<VoidCallback>(
        icon: Icon(Icons.more_vert, color: dimTextColor(context)),
        iconSize: 18,
        onSelected: (value) => value(),
        itemBuilder: (context) => [
          if (post.file != null)
            PopupMenuTile(
              // The enqueue is fire-and-forget from the menu; without a
              // handler a failure would only surface as an uncaught error.
              value: () async {
                try {
                  await postDownloadingNotification(context, {post});
                } on Object catch (e, s) {
                  _logger.warn(
                    'Download enqueue failed',
                    {'post_id': post.id},
                    e,
                    s,
                  );
                }
              },
              title: AppLocalizations.of(context).menuDownload,
              icon: Icons.file_download,
            ),
          PopupMenuTile(
            value: () => launch(context.read<Client>().withHost(post.link)),
            title: AppLocalizations.of(context).menuBrowse,
            icon: Icons.open_in_browser,
          ),
        ],
      );
    }

    Widget image() {
      final params = context.read<PostParamsController?>();
      final filter = context.read<PostFilter?>();
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 400),
        child: AspectRatio(
          aspectRatio: max(post.aspectRatio, 0.9),
          child: PostImageTile(
            post: post,
            onTap: () => Navigator.of(context).push(
              DismissRoute<void>(
                builder: (context) => ImageCacheSizeProvider(
                  size: cacheSize,
                  child: PostRouteScope(
                    params: params,
                    filter: filter,
                    child: params != null
                        ? PostFullscreenGallery(initialPostId: post.id)
                        : PostFullscreen(post: post),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(4),
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () => defaultPushPostDetail(context, post),
            child: Padding(
              padding: const EdgeInsets.all(8).copyWith(bottom: 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 4),
                      Expanded(
                        child: TimedText(
                          created: post.createdAt,
                          child: DefaultTextStyle(
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                            child: ArtistName(post: post),
                          ),
                        ),
                      ),
                      menu(),
                    ],
                  ),
                  if (post.description.isNotEmpty)
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: DText(post.description.ellipse(200)),
                          ),
                        ),
                      ],
                    ),
                  image(),
                  const SizedBox(height: 8),
                  actions(),
                ],
              ),
            ),
          ),
        ),
        const Divider(indent: 8, endIndent: 8),
      ],
    );
  }
}
