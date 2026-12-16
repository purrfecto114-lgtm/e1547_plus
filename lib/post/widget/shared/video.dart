import 'dart:async';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';
import 'package:rxdart/rxdart.dart';

class VideoButton extends StatelessWidget {
  const VideoButton({super.key, required this.player, this.size = 54});

  final VideoPlayer player;
  final double size;

  @override
  Widget build(BuildContext context) {
    ScaffoldFrameController? frameController = ScaffoldFrame.maybeOf(context);
    return SubStream<List<bool>>(
      create: () => CombineLatestStream.list([
        player.stream.playing.startWith(player.state.playing),
        player.stream.buffering.startWith(player.state.buffering),
        player.initialized.startWith(player.isInitialized),
      ]),
      keys: [player],
      builder: (context, states) => SubAnimationController(
        duration: defaultAnimationDuration,
        keys: [player],
        builder: (context, animationController) => AnimatedBuilder(
          animation: Listenable.merge([frameController]),
          builder: (context, child) {
            final [playing, buffering, initialized] =
                states.data ??
                [
                  player.state.playing,
                  player.state.buffering,
                  player.isInitialized,
                ];

            bool loading = !initialized || buffering;
            bool alwaysVisible = !playing || loading;
            bool shown = alwaysVisible || (frameController?.visible ?? false);
            // A player that is actively loading (media opened, first frame
            // not rendered) or buffering shows the loading hexagon instead
            // of the play arrow. A deferred player has opened nothing and
            // loads nothing: it stays a play button until it is pressed.
            bool showPlayButton = !loading || player.isDeferred;

            // A failed load answers through the surface's own error UI:
            // an arrow over an empty video read as broken content, and
            // pressing it did nothing.
            if (player.failed) return const SizedBox.shrink();

            return ScaffoldFrameChild(
              shown: shown,
              child: Material(
                clipBehavior: Clip.antiAlias,
                shape: const CircleBorder(),
                color: Colors.black26,
                child: IconButton(
                  iconSize: size,
                  onPressed: () {
                    if (player.state.playing) {
                      frameController?.cancel();
                      player.pause();
                    } else {
                      player.play();
                      frameController?.hideFrame(
                        duration: const Duration(milliseconds: 500),
                      );
                    }
                  },
                  // The icon slot is not tightly constrained, so a bare
                  // Center would expand to the whole video and drag the
                  // circle's Material along with it; a fixed box keeps
                  // the button at its own size.
                  icon: SizedBox(
                    width: size,
                    height: size,
                    child: CrossFade(
                      showChild: showPlayButton,
                      duration: const Duration(milliseconds: 100),
                      secondChild: const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: HexagonalLoadingIndicator(),
                        ),
                      ),
                      child: SubValue<StreamSubscription<bool>>(
                        create: () {
                          if (player.state.playing) {
                            animationController.forward();
                          } else {
                            animationController.reverse();
                          }
                          return player.stream.playing.listen((event) {
                            if (event) {
                              animationController.forward();
                            } else {
                              animationController.reverse();
                            }
                          });
                        },
                        keys: [player, animationController],
                        dispose: (value) => value.cancel(),
                        builder: (context, _) => AnimatedBuilder(
                          animation: animationController,
                          builder: (context, child) => AnimatedIcon(
                            icon: AnimatedIcons.play_pause,
                            progress: animationController,
                            size: size,
                            color: Colors.white,
                          ),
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
    );
  }
}

class VideoBar extends StatefulWidget {
  const VideoBar({super.key, required this.player, this.post});

  final VideoPlayer player;

  /// The post whose video is playing, when known.
  ///
  /// It enables the quality section of the playback panel.
  final Post? post;

  @override
  State<VideoBar> createState() => _VideoBarState();
}

class _VideoBarState extends State<VideoBar> {
  bool playing = false;
  bool seeking = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  Duration buffer = Duration.zero;

  List<StreamSubscription> subscriptions = [];

  @override
  void initState() {
    super.initState();
    _syncWith(widget.player);
    _subscribeTo(widget.player);
  }

  @override
  void didUpdateWidget(VideoBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player != widget.player) {
      _unsubscribe();
      _syncWith(widget.player);
      _subscribeTo(widget.player);
    }
  }

  void _syncWith(VideoPlayer player) {
    playing = player.state.playing;
    position = player.state.position;
    duration = player.state.duration;
    buffer = player.state.buffer;
    seeking = false;
  }

  void _subscribeTo(VideoPlayer player) {
    subscriptions.addAll([
      player.stream.playing.listen((event) {
        setState(() {
          playing = event;
        });
      }),
      player.stream.completed.listen((event) {
        setState(() {
          position = Duration.zero;
        });
      }),
      player.stream.position.listen((event) {
        setState(() {
          if (!seeking) position = event;
        });
      }),
      player.stream.duration.listen((event) {
        setState(() {
          duration = event;
        });
      }),
      player.stream.buffer.listen((event) {
        // Buffering chunks stream far more often than the bar redraws;
        // coalesce them so playback and seeks keep their frame budget.
        if ((event - buffer).abs() > const Duration(milliseconds: 500) ||
            event == duration) {
          setState(() {
            buffer = event;
          });
        }
      }),
    ]);
  }

  void _unsubscribe() {
    for (final s in subscriptions) {
      s.cancel();
    }
    subscriptions.clear();
  }

  @override
  void dispose() {
    _unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ScaffoldFrameChild(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // An upright phone is too narrow for the single-row bar: the
            // timestamps and the slider squeeze each other into slivers.
            // Below the width both need, the slider takes its own row and
            // the controls get one of their own; landscape keeps the row.
            if (constraints.maxWidth < 600) return _compactBar(context);
            return _wideBar(context);
          },
        ),
      ),
    );
  }

  Widget _wideBar(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const VideoServiceVolumeControl(),
              const SizedBox(width: 4),
              // Long durations and large text scales overflow a
              // phone wide bar: the timestamps shrink instead.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatVideoDuration(position)),
                ),
              ),
              Flexible(child: _slider(context)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatVideoDuration(duration)),
                ),
              ),
              const SizedBox(width: 4),
              VideoPlaybackButton(post: widget.post),
              const SizedBox(width: 4),
              ..._trailing(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compactBar(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The timestamps flank the slider the way the wide bar's row
        // does: a single left-aligned stamp left every control piled on
        // the other side, and the upright bar read lopsided.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatVideoDuration(position)),
                ),
              ),
              Expanded(child: _slider(context)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatVideoDuration(duration)),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const VideoServiceVolumeControl(),
              VideoPlaybackButton(post: widget.post),
              ..._trailing(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _slider(BuildContext context) {
    return Slider(
      max: duration.inMilliseconds.toDouble(),
      value: position.inMilliseconds.toDouble().clamp(
        0.0,
        duration.inMilliseconds.toDouble(),
      ),
      secondaryTrackValue: buffer.inMilliseconds.toDouble().clamp(
        0.0,
        duration.inMilliseconds.toDouble(),
      ),
      onChangeStart: (e) {
        seeking = true;
        ScaffoldFrame.maybeOf(context)?.toggleFrame(shown: true);
      },
      // A loaded video can be seeked before its first step: gate on the
      // known duration instead of the playhead, which starts at zero.
      onChanged: duration.inMilliseconds > 0
          ? (e) {
              setState(() {
                position = Duration(milliseconds: e ~/ 1);
              });
            }
          : null,
      onChangeEnd: (e) {
        seeking = false;
        widget.player.seek(Duration(milliseconds: e ~/ 1));
        ScaffoldFrame.maybeOf(context)?.toggleFrame(shown: false);
      },
    );
  }

  // The playback panel opens from two entries: the speed label on the
  // bar and the video settings icon here, one panel for both — and the
  // fullscreen exit stays the last control of the bar.
  List<Widget> _trailing(BuildContext context) {
    return [
      VideoSettingsButton(post: widget.post),
      InkWell(
        onTap: () => popDialog(context),
        child: Padding(
          // A 4dp pad left a 32dp target: the bar's smallest button sat
          // beside two larger neighbours and read as the hard one to hit.
          padding: const EdgeInsets.all(12),
          child: Icon(
            Icons.fullscreen_exit,
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
      ),
    ];
  }
}

const Duration videoSeekStep = Duration(seconds: 10);

/// Formats a playback speed as its panel label: `1×`, `1.5×`.
///
/// A number needs no translation.
String videoSpeedLabel(double rate) => rate == rate.roundToDouble()
    ? '${rate.toInt()}×'
    : '${rate.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '')}×';

/// Builds the playback panel for the scope [post] plays in: the speed
/// the pool plays at and, inside a fullscreen scope that offers
/// qualities, the video quality beside it (issues #48 and #49 — one
/// panel, two sections).
///
/// Both bar entries — the speed label and the video settings icon —
/// open this same panel; the watches belong to the caller's build, so
/// the values the panel opens with are the ones on screen.
VideoPlaybackDialog buildVideoPlaybackDialog(BuildContext context, Post? post) {
  // The quality section rides the fullscreen scope that owns the
  // override; outside one the panel names the speeds alone.
  PostFullscreenState? fullscreen = post == null
      ? null
      : context.findAncestorStateOfType<PostFullscreenState>();
  // The quality scope only exists inside a fullscreen scope; watching
  // it outside one reads nothing, and the old button shrank there.
  PostVideoQuality? quality = fullscreen != null
      ? context.watch<PostVideoQuality?>()
      : null;
  Settings settings = context.read<Settings>();
  return VideoPlaybackDialog(
    post: post,
    quality: fullscreen != null && post!.hasVideoQualities
        ? quality?.url ?? post.videoUrl(settings.videoResolution.value)
        : null,
    onQualitySelected: fullscreen != null && post!.hasVideoQualities
        ? fullscreen.setVideoQuality
        : null,
  );
}

/// The speed label on the bar: carries the current speed as its text
/// and opens the playback panel.
class VideoPlaybackButton extends StatelessWidget {
  const VideoPlaybackButton({super.key, this.post});

  final Post? post;

  @override
  Widget build(BuildContext context) {
    VideoService service = context.watch<VideoService>();
    double rate = service.videoRate;
    VideoPlaybackDialog dialog = buildVideoPlaybackDialog(context, post);
    return Tooltip(
      message: AppLocalizations.of(context).videoPlayback,
      child: InkWell(
        onTap: () => showDialog(context: context, builder: (context) => dialog),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            videoSpeedLabel(rate),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// The video settings icon on the trailing end of the bar: opens the
/// same playback panel the speed label opens, and reads as the quality
/// entry point the bar always carried.
class VideoSettingsButton extends StatelessWidget {
  const VideoSettingsButton({super.key, this.post});

  final Post? post;

  @override
  Widget build(BuildContext context) {
    VideoPlaybackDialog dialog = buildVideoPlaybackDialog(context, post);
    return Tooltip(
      message: AppLocalizations.of(context).videoPlayback,
      child: InkWell(
        onTap: () => showDialog(context: context, builder: (context) => dialog),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            Icons.video_settings,
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
      ),
    );
  }
}

/// Lists the playback speeds and — when a fullscreen scope offers
/// qualities — the video qualities of the post, in one panel.
class VideoPlaybackDialog extends StatelessWidget {
  const VideoPlaybackDialog({
    super.key,
    this.post,
    this.quality,
    this.onQualitySelected,
  });

  /// The speeds the panel names, slowest to fastest.
  static const List<double> speeds = [0.5, 0.75, 1, 1.25, 1.5, 2];

  final Post? post;

  /// The url the quality section marks as active; null hides the
  /// section.
  final String? quality;

  /// Receives the picked url.
  final ValueChanged<String>? onQualitySelected;

  Widget header(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  @override
  Widget build(BuildContext context) {
    VideoService service = context.watch<VideoService>();
    double rate = service.videoRate;
    Settings settings = context.read<Settings>();

    Widget speedEntry(double speed) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(videoSpeedLabel(speed)),
      trailing: rate == speed ? const Icon(Icons.check) : null,
      onTap: () {
        settings.videoPlaybackSpeed.value = speed;
        popDialog(context);
      },
    );

    return SimpleDialog(
      title: Text(AppLocalizations.of(context).videoPlayback),
      children: [
        header(context, AppLocalizations.of(context).videoSpeed),
        for (final double speed in speeds) speedEntry(speed),
        if (quality != null && post != null) ...[
          header(context, AppLocalizations.of(context).videoQuality),
          ..._qualityEntries(context),
        ],
      ],
    );
  }

  // Variant keys are expected as "WIDTHxHEIGHT", but the format comes
  // from the server; unparsable keys sort last instead of crashing.
  List<Widget> _qualityEntries(BuildContext context) {
    Post post = this.post!;
    int pixels(String key) => key
        .split('x')
        .map((e) => int.tryParse(e) ?? 0)
        .fold(1, (a, b) => a * b);
    // A variant that serves the untouched source file is covered by the
    // dedicated source entry, so only re-encodes get their own row.
    final variants =
        post.videoVariants.entries
            .where((entry) => entry.value != post.file)
            .toList()
          ..sort((a, b) => pixels(a.key).compareTo(pixels(b.key)));

    Widget entry({required String title, required String url}) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(title),
      trailing: quality == url ? const Icon(Icons.check) : null,
      onTap: () {
        // Picking the current entry just closes the dialog.
        if (popDialog(context) && url != quality) {
          onQualitySelected?.call(url);
        }
      },
    );

    return [
      for (final MapEntry(:key, :value) in variants)
        entry(title: videoVariantLabel(key, value), url: value),
      if (post.file case String file)
        entry(title: AppLocalizations.of(context).videoResSource, url: file),
    ];
  }
}

/// Formats [duration] as mm:ss, or h:mm:ss once it outgrows an hour.
///
/// [Duration.toString] cannot be trimmed to a fixed range: past an hour
/// the string starts at the hours digit, so cutting it would silently
/// drop the hour from the displayed time.
String formatVideoDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  final String minutes = twoDigits(duration.inMinutes % 60);
  final String seconds = twoDigits(duration.inSeconds % 60);
  return duration.inHours > 0
      ? '${duration.inHours}:$minutes:$seconds'
      : '${twoDigits(duration.inMinutes)}:$seconds';
}

Duration videoSeekTarget({
  required Duration position,
  required Duration duration,
  required Duration offset,
}) {
  final target = position + offset;
  if (target < Duration.zero) return Duration.zero;
  if (duration > Duration.zero && target > duration) return duration;
  return target;
}

class VideoGesture extends StatefulWidget {
  const VideoGesture({super.key, required this.forward, required this.player});

  final bool forward;
  final VideoPlayer player;

  @override
  State<VideoGesture> createState() => _VideoGestureState();
}

class _VideoGestureState extends State<VideoGesture>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final CurvedAnimation fadeAnimation = CurvedAnimation(
    parent: animationController,
    curve: Curves.easeInOut,
  );
  int combo = 0;
  Timer? comboReset;

  @override
  void dispose() {
    comboReset?.cancel();
    fadeAnimation.dispose();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTap: () async {
        // A deferred player holds no media to seek through yet.
        if (widget.player.isDeferred) return;
        Duration current = widget.player.state.position;
        Duration target = videoSeekTarget(
          position: current,
          duration: widget.player.state.duration,
          offset: widget.forward ? videoSeekStep : -videoSeekStep,
        );
        if (target == current) return;

        setState(() {
          combo++;
        });

        widget.player.seek(target);
        comboReset?.cancel();
        comboReset = Timer(
          const Duration(milliseconds: 900),
          () => setState(() => combo = 0),
        );
        try {
          await animationController.forward().orCancel;
          await animationController.reverse().orCancel;
        } on TickerCanceled {
          // the widget was unmounted mid-animation
        }
      },
      child: FadeTransition(
        opacity: fadeAnimation,
        child: Stack(
          children: [
            IconMessage(
              icon: Icon(
                widget.forward ? Icons.fast_forward : Icons.fast_rewind,
                color: Colors.white,
              ),
              title: Text(
                AppLocalizations.of(
                  context,
                ).videoSeekSeconds(videoSeekStep.inSeconds * combo),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                double size = constraints.maxHeight * 2;
                return AnimatedBuilder(
                  animation: fadeAnimation,
                  builder: (context, child) => Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        right: widget.forward
                            ? null
                            : constraints.maxWidth * 0.2,
                        left: widget.forward
                            ? constraints.maxWidth * 0.2
                            : null,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            color: Theme.of(context).splashColor,
                            borderRadius: widget.forward
                                ? BorderRadius.only(
                                    topLeft: Radius.circular(size),
                                    bottomLeft: Radius.circular(size),
                                  )
                                : BorderRadius.only(
                                    topRight: Radius.circular(size),
                                    bottomRight: Radius.circular(size),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class VideoGestures extends StatelessWidget {
  const VideoGestures({super.key, required this.player, required this.child});

  final Widget child;
  final VideoPlayer player;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        alignment: Alignment.center,
        children: [
          child,
          Positioned.fill(
            child: Row(
              children: [
                Expanded(child: VideoGesture(forward: false, player: player)),
                SizedBox(width: constraints.maxWidth * 0.1),
                Expanded(child: VideoGesture(forward: true, player: player)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PostVideoRoute extends StatefulWidget {
  const PostVideoRoute({
    super.key,
    required this.child,
    required this.post,
    this.stopOnDispose = true,
    // Whether opening this route is the intent to watch. The fullscreen
    // gallery is; the detail and edit pages only embed the route, and
    // their videos stay deferred until the play button.
    this.autoLoad = true,
  });

  final Widget child;
  final Post post;
  final bool stopOnDispose;
  final bool autoLoad;

  static PostVideoRouteState of(BuildContext context) =>
      context.findAncestorStateOfType<PostVideoRouteState>()!;

  static PostVideoRouteState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<PostVideoRouteState>();

  @override
  State<PostVideoRoute> createState() => PostVideoRouteState();
}

class PostVideoRouteState extends State<PostVideoRoute> {
  VideoPlayer? player;
  StreamSubscription<bool>? _wakelock;
  VideoService? _videos;
  bool _wasPlaying = false;
  bool _keepPlaying = false;

  // The handover state of a player that had to give its slot up. The pool
  // can refuse the successor while every player is still leased, and the
  // retry after the released lease must not restart the video from zero.
  Duration? _carriedPosition;
  bool _carriedResume = false;

  void keepPlaying() => _keepPlaying = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _wasPlaying = player?.state.playing ?? false;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // When the player for this route changes, e.g. because the video quality
    // switched, the playback position and state carry over to its successor.
    Duration? seekTo;
    bool resume = false;
    if (player case VideoPlayer previous) {
      seekTo = previous.state.position;
      resume = previous.state.playing;
      if (seekTo == Duration.zero) seekTo = null;
      _carriedPosition = seekTo;
      _carriedResume = resume;
    }
    VideoPlayer? next = widget.post.getVideo(
      context,
      // The host decides what opening means: the fullscreen gallery
      // watches, the detail and edit pages only embed.
      autoLoad: widget.autoLoad,
      seekTo: seekTo ?? _carriedPosition,
      resume: resume || (_carriedResume && player == null),
    );
    if (next == player) return;
    if (player case VideoPlayer previous) {
      if (!_keepPlaying) previous.pause();
      _keepPlaying = false;
      _videos?.release(previous);
    }
    player = next;
    if (next != null) {
      _videos = context.read<VideoService>();
      _videos!.acquire(next);
      // the successor consumed the handover state
      _carriedPosition = null;
      _carriedResume = false;
    }
    _bindWakelock(next);
  }

  /// Keeps the screen awake while this route's video plays.
  ///
  /// media_kit's built-in wakelock failed silently on devices with
  /// aggressive power management; doing it here makes the flag follow
  /// the playback state of the player this route actually owns.
  void _bindWakelock(VideoPlayer? player) {
    _wakelock?.cancel();
    _wakelock = null;
    if (player == null) {
      // This route plays nothing anymore, but the flag is global: a route
      // that still plays keeps the screen awake through its own claim.
      if (!VideoService.hasActivePlayer) unawaited(VideoWakelock.disable());
      return;
    }
    if (player.state.playing) {
      unawaited(VideoWakelock.enable());
    }
    _wakelock = player.stream.playing.listen((playing) {
      playing ? VideoWakelock.enable() : VideoWakelock.disable();
    });
  }

  @override
  void didUpdateWidget(PostVideoRoute oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Gallery pages recycle this state for other posts; the previous post's
    // player must not stay leased, and its playback state must not leak
    // into the next post's video. Releasing the lease notifies the service,
    // so a following didChangeDependencies fetches the new post's player
    // from scratch instead of carrying the old one's position over.
    if (oldWidget.post.id == widget.post.id) return;
    _carriedPosition = null;
    _carriedResume = false;
    if (player case VideoPlayer previous) {
      if (!_keepPlaying) previous.pause();
      _keepPlaying = false;
      _wasPlaying = false;
      _videos?.release(previous);
      player = null;
      // This state gave up its player, so its wakelock claim goes with it.
      // The flag is global: keep it up while a surviving lease plays the
      // same video, because that route's subscription never re-fires for
      // a state that did not change.
      if (previous.isLeased && previous.state.playing) {
        unawaited(VideoWakelock.enable());
      } else if (!VideoService.hasActivePlayer) {
        unawaited(VideoWakelock.disable());
      }
      // The release only frees the old player — nothing schedules the
      // fetch of the new post's one: release's notify reaches the
      // refused keys only, and didChangeDependencies does not re-run
      // for a widget update. The state sat here unleased until an
      // unrelated notify — evictable by any background prefetch, so
      // the video the reader was watching could be stopped under them.
      // The dependencies body is the acquisition; run it directly
      // (_carriedPosition was reset above, so the new post opens from
      // its own start).
      didChangeDependencies();
    }
  }

  @override
  void dispose() {
    // The lease outlives this state by a frame, so that pausing cannot land
    // on a player that has already been recycled for another video.
    if (player case VideoPlayer held) {
      bool stop = widget.stopOnDispose && !_wasPlaying;
      VideoService? videos = _videos;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        videos?.release(held);
        if (stop || !held.isLeased) held.pause();
        // The wakelock flag is global: this route released its claim, but
        // a route underneath (the detail page under the fullscreen player)
        // may still be playing. That route's subscription never re-fires
        // for a state that did not change, so re-arm the flag here.
        if (held.isLeased && held.state.playing) {
          unawaited(VideoWakelock.enable());
        }
      });
    }
    _wakelock?.cancel();
    _wakelock = null;
    unawaited(VideoWakelock.disable());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class PostVideoWidget extends StatelessWidget {
  const PostVideoWidget({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    VideoPlayer? player = post.getVideo(context);

    Widget placeholder({bool waiting = false}) {
      // A missing player means the pool refused the request until a lease
      // frees up. Surface that as a spinner on the sample image instead of
      // a frozen-looking tile. When a player exists but has not rendered
      // its first frame yet, no spinner is drawn here: the VideoButton
      // these embeds stack on top already shows the loading hexagon, and
      // drawing both reads as two stacked indicators fighting over the
      // same spot (the old circular spinner layered under the play
      // arrow). The low-res bridge stays off with it: its own progress
      // hexagon would stack under the button's while the sample loads.
      return Stack(
        alignment: Alignment.center,
        children: [
          PostImageWidget(
            post: post,
            size: PostImageSize.sample,
            fit: BoxFit.cover,
            showProgress: false,
            withLowRes: false,
            lowResCacheSize: context.watch<ImageCacheSize?>()?.size,
          ),
          if (waiting)
            const Padding(
              padding: EdgeInsets.all(8),
              child: HexagonalLoadingIndicator(size: 28),
            ),
        ],
      );
    }

    if (player == null) return placeholder(waiting: true);

    return SubStream<bool>(
      create: () => player.initialized,
      keys: [player],
      builder: (context, snapshot) {
        bool initialized = snapshot.data ?? player.isInitialized;
        if (!initialized) return placeholder();
        // A failed load answers with a retry instead of a dead surface:
        // the play arrow over an empty video read as broken content,
        // and pressing it did nothing.
        if (player.failed) {
          final media = player.media;
          return Stack(
            fit: StackFit.expand,
            children: [
              PostImageWidget(
                post: post,
                size: PostImageSize.sample,
                fit: BoxFit.cover,
                showProgress: false,
                withLowRes: false,
                lowResCacheSize: context.watch<ImageCacheSize?>()?.size,
              ),
              IconMessage(
                icon: const Icon(Icons.error_outline),
                title: Text(AppLocalizations.of(context).failedToLoad),
                action: TextButton.icon(
                  onPressed: media == null ? null : () => player.load(media),
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context).actionRetry),
                ),
              ),
            ],
          );
        }
        // The player's own shape answers once it knows the video — a
        // clip recorded sideways is upright here, and the post's
        // metadata serves until then.
        return SubStream<double?>(
          create: () => player.displayAspectStream,
          keys: [player],
          builder: (context, snapshot) => AspectRatio(
            aspectRatio:
                snapshot.data ?? player.displayAspect ?? post.aspectRatio,
            child: Video(
              controller: player.controller,
              fill: Colors.transparent,
              controls: null,
            ),
          ),
        );
      },
    );
  }
}
