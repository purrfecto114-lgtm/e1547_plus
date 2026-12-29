import 'dart:async';

import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PostFullscreen extends StatefulWidget {
  const PostFullscreen({super.key, required this.post});

  final Post post;

  @override
  State<PostFullscreen> createState() => PostFullscreenState();
}

class PostFullscreenState extends State<PostFullscreen> {
  String? _videoQuality;

  // The video's own display aspect, as the player reports it. The
  // post's metadata serves until the player knows the video's shape —
  // and its shape is not always what the metadata filed: a clip
  // recorded sideways is stored wide and plays upright.
  double? _videoAspect;
  VideoPlayer? _aspectPlayer;
  StreamSubscription<double?>? _aspectSubscription;

  @override
  void initState() {
    super.initState();
    _applyVideoRotation();
  }

  @override
  void didUpdateWidget(covariant PostFullscreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Gallery pages recycle this state for other posts; a quality choice
    // of a previous post must not leak into theirs.
    if (oldWidget.post.id != widget.post.id) {
      _videoQuality = null;
      _forgetVideoAspect();
      _applyVideoRotation();
    }
  }

  /// Follows the player of this page's video, as its shape arrives.
  ///
  /// The subscription re-arms whenever a different player takes the
  /// page — a quality switch replaces the player under the same post —
  /// and re-locks the rotation with the answer the player already
  /// holds, so the shape a player knew before this page asked still
  /// turns the screen the right way round at once.
  void _trackVideoAspect(VideoPlayer player) {
    if (_aspectPlayer == player) return;
    _aspectPlayer = player;
    _aspectSubscription?.cancel();
    _aspectSubscription = player.displayAspectStream.listen((aspect) {
      if (aspect == null) return;
      _applyVideoRotation(aspect);
      if (aspect != _videoAspect) setState(() => _videoAspect = aspect);
    });
    _videoAspect = player.displayAspect;
    if (_videoAspect != null) _applyVideoRotation(_videoAspect);
  }

  void _forgetVideoAspect() {
    _aspectSubscription?.cancel();
    _aspectSubscription = null;
    _aspectPlayer = null;
    _videoAspect = null;
  }

  /// The orientations this page has already asked the platform for,
  /// or null when it has asked for none.
  List<DeviceOrientation>? _appliedOrientations;

  /// Whether this page ever turned the screen, even for a lock it has
  /// since handed back — a release still in flight when the page goes
  /// away must not outlive it.
  bool _lockWasApplied = false;

  /// Turns the screen to a fullscreen video's own shape: a landscape
  /// video goes sideways, a portrait one stays upright. Images and the
  /// setting's off state leave the platform default untouched, and
  /// leaving the fullscreen always returns it.
  ///
  /// The lock holds for as long as the video is on screen: releasing
  /// it early let the system snap a landscape video back upright —
  /// sensor rotation stays available between the orientations the
  /// lock names, so a landscape video may still flip between its two
  /// sideways variants.
  ///
  /// An unchanged lock is never re-sent, and an ask raised during a
  /// build lands after the frame instead: a re-sent lock arriving in
  /// the middle of the system's own rotation wedges the orientation on
  /// some devices — the picture freezes in its old shape and further
  /// sensor rotations go unanswered.
  void _applyVideoRotation([double? aspect]) {
    if (widget.post.type != PostType.video ||
        !context.read<Settings>().rotateVideosToAspect.value) {
      _releaseVideoRotation();
      return;
    }
    final List<DeviceOrientation> orientations = rotationsForVideo(
      aspect ?? widget.post.aspectRatio,
    );
    if (identical(orientations, _appliedOrientations) ||
        listEquals(orientations, _appliedOrientations)) {
      return;
    }
    _appliedOrientations = orientations;
    _lockWasApplied = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A page disposed before its ask flew must not turn the screen
      // behind its own restore.
      if (!mounted) return;
      SystemChrome.setPreferredOrientations(orientations);
    });
  }

  /// Hands a held orientation lock back to the platform default.
  void _releaseVideoRotation() {
    if (_appliedOrientations == null) return;
    _appliedOrientations = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    });
  }

  /// The orientations a fullscreen video of [aspectRatio] locks the
  /// screen to: wider than square goes sideways, anything else — the
  /// square video and the missing-dimensions fallback alike — stays
  /// upright.
  @visibleForTesting
  static List<DeviceOrientation> rotationsForVideo(double aspectRatio) {
    return aspectRatio > 1
        ? const [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]
        : const [DeviceOrientation.portraitUp];
  }

  @override
  void dispose() {
    _forgetVideoAspect();
    // A page that ever turned the screen hands it back — also one
    // whose release was still in flight when it went away. The image
    // fullscreen and the aspect-lock-off path never locked anything.
    if (_lockWasApplied) {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    }
    super.dispose();
  }

  /// Overrides which video url plays in this fullscreen.
  ///
  /// The url is loaded immediately, resuming the position of the player
  /// it replaces. Passing null returns to resolution-based selection.
  void setVideoQuality(String? url) => setState(() => _videoQuality = url);

  @override
  Widget build(BuildContext context) {
    return PostHistoryConnector(
      post: widget.post,
      // The scope is always provided, even without an override, so that
      // PostVideoRoute reacts to quality changes while it is mounted.
      child: Provider<PostVideoQuality?>.value(
        value: _videoQuality == null
            ? null
            : PostVideoQuality(url: _videoQuality!),
        child: PostVideoRoute(
          post: widget.post,
          stopOnDispose: false,
          child: PostFullscreenFrame(
            post: widget.post,
            child: PostImageOverlay(
              post: widget.post,
              builder: (context) {
                switch (widget.post.type) {
                  case PostType.image:
                    return _PostFullscreenImage(post: widget.post);
                  case PostType.video:
                    VideoPlayer? player = widget.post.getVideo(
                      context,
                      autoLoad: true,
                    );
                    if (player != null) _trackVideoAspect(player);
                    return Center(
                      child: ContentHero(
                        tag: widget.post.link,
                        // The player's own shape answers once it knows
                        // the video — a clip recorded sideways is
                        // upright here before anything else learns it,
                        // and the post's metadata serves until then.
                        content: FittedContent(
                          fit: BoxFit.contain,
                          aspectRatio: _videoAspect ?? widget.post.aspectRatio,
                        ),
                        child: player != null
                            ? VideoGestures(
                                player: player,
                                child: PostVideoWidget(post: widget.post),
                              )
                            : PostVideoWidget(post: widget.post),
                      ),
                    );
                  case PostType.unsupported:
                    // this never occurs, ImageOverlay will display instead.
                    throw StateError(
                      'PostFullscreen received an unsupported image!',
                    );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PostFullscreenImage extends StatefulWidget {
  const _PostFullscreenImage({required this.post});

  final Post post;

  @override
  State<_PostFullscreenImage> createState() => _PostFullscreenImageState();
}

class _PostFullscreenImageState extends State<_PostFullscreenImage> {
  final ZoomController zoom = ZoomController();
  final ImageLoadController load = ImageLoadController();

  @override
  void dispose() {
    zoom.dispose();
    load.dispose();
    super.dispose();
  }

  void onSpare(Offset spare) =>
      DismissController.maybeOf(context)?.push(spare.dy);

  void onSpareEnd(Velocity velocity) {
    final DismissController? dismiss = DismissController.maybeOf(context);
    if (dismiss != null && dismiss.release(velocity.pixelsPerSecond.dy)) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Post post = widget.post;
    // The zoom math only cares about proportions, so the pixel sizes are
    // normalized away — a post without dimensions would feed it a zero
    // or NaN ratio, and a 10×1000 strip an unbounded one.
    final Size content = Size(post.aspectRatio, 1);
    return Stack(
      fit: StackFit.expand,
      children: [
        DismissPointers(
          child: DismissTransform(
            child: Zoomable(
              controller: zoom,
              content: content,
              onSpare: onSpare,
              onSpareEnd: onSpareEnd,
              onSpareCancel: () => DismissController.maybeOf(context)?.settle(),
              child: Center(
                child: AspectRatio(
                  aspectRatio: content.aspectRatio,
                  child: ContentHero(
                    tag: post.link,
                    content: FittedContent(
                      fit: BoxFit.contain,
                      aspectRatio: content.aspectRatio,
                    ),
                    child: PostImageWidget(
                      post: post,
                      fit: BoxFit.cover,
                      size: PostImageSize.file,
                      cacheSize: context.watch<ImageCacheSize?>()?.size,
                      lowResCacheSize: context.watch<ImageCacheSize?>()?.size,
                      maxPixels: fullscreenImageMaxPixels,
                      load: load,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        DismissFade(
          child: ImageLoadOverlay(
            load: load,
            moves: zoom.transformation,
            locate: (size) => switch (containedRect(content, size)) {
              final Rect image => MatrixUtils.transformRect(
                zoom.transformation.value,
                image,
              ),
              null => null,
            },
          ),
        ),
      ],
    );
  }
}
