import 'dart:async';
import 'dart:collection';
import 'dart:ffi';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';
import 'package:rxdart/rxdart.dart';

final Logger _logger = Logger('PostVideo');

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
  bool _wasPlayingBeforeScrub = false;
  double? _scrubFraction;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  Duration buffer = Duration.zero;

  // Bounded LRU cache of captured preview frames keyed by quantized second
  // so scrubbing stays smooth without growing memory on low-RAM devices.
  static bool get _is32BitAndroid => switch (Abi.current()) {
    Abi.androidArm || Abi.androidIA32 => true,
    _ => false,
  };
  static final int _maxPreviewFrames = _is32BitAndroid ? 12 : 24;
  // Keep a tighter preview-frame byte budget on 32-bit Android so scrubbing
  // cannot starve the process alongside the 48 MiB global ImageCache.
  static final int _maxPreviewBytes = (_is32BitAndroid ? 8 : 24) * 1024 * 1024;
  final LinkedHashMap<int, Uint8List> _previewFrames = LinkedHashMap();
  int _previewBytes = 0;
  DateTime? _lastPreviewCapture;
  int? _lastPreviewSecond;
  Timer? _previewDebounceTimer;
  bool _capturingPreview = false;
  // The scrub generation the captures belong to: a release or a new
  // drag invalidates the ones still in flight.
  int _previewEpoch = 0;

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
    _scrubFraction = null;
    _previewDebounceTimer?.cancel();
    _previewDebounceTimer = null;
    _lastPreviewSecond = null;
    _previewFrames.clear();
    _previewBytes = 0;
  }

  void _schedulePreviewCapture(Duration target) {
    if (widget.player.isDeferred) return;
    final int sec = target.inSeconds;
    if (_previewFrames.containsKey(sec)) {
      final Uint8List cached = _previewFrames.remove(sec)!;
      _previewFrames[sec] = cached;
      return;
    }
    if (_lastPreviewSecond == sec) return;
    // Debounce seek+screenshot so continuous dragging stays at 60fps instead
    // of choking the decoder with back-to-back seeks and JPEG encodes.
    _previewDebounceTimer?.cancel();
    _previewDebounceTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted || !seeking) return;
      unawaited(_capturePreviewAt(target));
    });
  }

  Future<void> _capturePreviewAt(Duration target) async {
    if (widget.player.isDeferred || _capturingPreview) return;
    final int sec = target.inSeconds;
    if (_previewFrames.containsKey(sec)) {
      final Uint8List cached = _previewFrames.remove(sec)!;
      _previewFrames[sec] = cached;
      return;
    }
    final DateTime now = DateTime.now();
    if (_lastPreviewCapture != null &&
        now.difference(_lastPreviewCapture!) <
            const Duration(milliseconds: 400)) {
      return;
    }
    _capturingPreview = true;
    _lastPreviewCapture = now;
    _lastPreviewSecond = sec;
    final int epoch = _previewEpoch;
    try {
      // The scrub that spawned this capture may end while its seek and
      // screenshot are still in flight: the release bumps the epoch and
      // everything after the current await is dropped — an orphaned seek
      // would drag the resumed playback back to the preview point.
      if (_previewEpoch != epoch) return;
      await widget.player.seek(target);
      if (_previewEpoch != epoch || !mounted) return;
      final Uint8List? shot = await widget.player.screenshot();
      if (_previewEpoch != epoch || !mounted) return;
      if (shot == null || shot.isEmpty) return;
      setState(() {
        _previewFrames[sec] = shot;
        _previewBytes += shot.length;
        while (_previewFrames.length > _maxPreviewFrames ||
            _previewBytes > _maxPreviewBytes) {
          final Uint8List? evicted = _previewFrames.remove(
            _previewFrames.keys.first,
          );
          if (evicted == null) break;
          _previewBytes -= evicted.length;
        }
      });
    } on Object catch (e) {
      // Ignore screenshot failures on unsupported backends or uninitialized players.
      _logger.debug('Video seek preview failed', {
        'second': sec,
        'error': '$e',
      });
    } finally {
      _capturingPreview = false;
    }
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
        if (seeking) return;
        // Coalesce high-frequency position ticks to cut full bar rebuilds.
        if (event != duration &&
            event.inSeconds == position.inSeconds &&
            (event - position).abs() < const Duration(milliseconds: 200)) {
          return;
        }
        setState(() {
          position = event;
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
    _previewDebounceTimer?.cancel();
    _unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldFrameChild(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xB3000000)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final Widget bar = constraints.maxWidth < 600
                  ? _compactBar(context)
                  : _wideBar(context);
              if (!seeking ||
                  duration <= Duration.zero ||
                  _scrubFraction == null) {
                return bar;
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSeekPreview(context, constraints.maxWidth),
                  const SizedBox(height: 8),
                  bar,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSeekPreview(BuildContext context, double maxWidth) {
    const double previewWidth = 144;
    const double previewHeight = 81;
    final double fraction = (_scrubFraction ?? 0).clamp(0.0, 1.0);
    final double available = math.max(0, maxWidth - previewWidth - 24);
    final double left = 12 + available * fraction;
    final Uint8List? frame = _previewFrames[position.inSeconds];

    return SizedBox(
      width: maxWidth,
      height: previewHeight + 28,
      child: Stack(
        children: [
          Positioned(
            left: left,
            bottom: 0,
            child: Container(
              width: previewWidth,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: previewWidth,
                    height: previewHeight,
                    child: frame != null
                        ? Image.memory(
                            frame,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            // The preview shows at 144dp wide: decoding
                            // the capture at its source size spent a 4K
                            // frame's worth of bitmap on an eighth of
                            // the screen.
                            cacheWidth:
                                (144 * MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                          )
                        : widget.post != null
                        ? PostImageWidget(
                            post: widget.post!,
                            size: PostImageSize.preview,
                            fit: BoxFit.cover,
                            showProgress: false,
                            withLowRes: false,
                          )
                        : const ColoredBox(
                            color: Colors.black54,
                            child: Center(
                              child: Icon(
                                Icons.movie_outlined,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      formatVideoDuration(position),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Keep timestamps at their intrinsic width so they never steal flex
  // space from the progress slider; still shrink down if very long or
  // under large accessibility text scales.
  Widget _durationLabel(Duration value) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 72),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        formatVideoDuration(value),
        style: const TextStyle(
          color: Colors.white,
          shadows: [Shadow(color: Color(0xCC000000), blurRadius: 4)],
        ),
      ),
    ),
  );

  Widget _wideBar(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VideoServiceVolumeControl(player: widget.player),
              const SizedBox(width: 4),
              _durationLabel(position),
              Expanded(child: _slider(context)),
              _durationLabel(duration),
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
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _durationLabel(position),
              Expanded(child: _slider(context)),
              _durationLabel(duration),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VideoServiceVolumeControl(player: widget.player),
              VideoPlaybackButton(post: widget.post),
              ..._trailing(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _slider(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SliderTheme(
      data: theme.sliderTheme.copyWith(
        trackHeight: 3,
        activeTrackColor: Colors.white,
        secondaryActiveTrackColor: const Color(0xB3FFFFFF),
        inactiveTrackColor: const Color(0x73FFFFFF),
        thumbColor: Colors.white,
        overlayColor: const Color(0x33FFFFFF),
      ),
      child: Slider(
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
          _wasPlayingBeforeScrub = widget.player.state.playing;
          if (_wasPlayingBeforeScrub) {
            unawaited(widget.player.pause());
          }
          setState(() {
            seeking = true;
            _scrubFraction = duration.inMilliseconds > 0
                ? (e / duration.inMilliseconds).clamp(0.0, 1.0)
                : 0.0;
          });
          ScaffoldFrame.maybeOf(context)?.toggleFrame(shown: true);
        },
        // A loaded video can be seeked before its first step: gate on the
        // known duration instead of the playhead, which starts at zero.
        onChanged: duration.inMilliseconds > 0
            ? (e) {
                final Duration target = Duration(milliseconds: e ~/ 1);
                setState(() {
                  position = target;
                  _scrubFraction = (e / duration.inMilliseconds).clamp(
                    0.0,
                    1.0,
                  );
                });
                _schedulePreviewCapture(target);
              }
            : null,
        onChangeEnd: (e) {
          final Duration target = Duration(milliseconds: e ~/ 1);
          // The scrub is over: captures it left in flight are stale, and
          // their seeks must not land after the release's own.
          _previewDebounceTimer?.cancel();
          _previewDebounceTimer = null;
          _previewEpoch++;
          setState(() {
            seeking = false;
            _scrubFraction = null;
          });
          unawaited(widget.player.seek(target));
          if (_wasPlayingBeforeScrub) {
            unawaited(widget.player.play());
          }
          _wasPlayingBeforeScrub = false;
          ScaffoldFrame.maybeOf(context)?.toggleFrame(shown: false);
        },
      ),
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
        child: const Padding(
          // A 4dp pad left a 32dp target: the bar's smallest button sat
          // beside two larger neighbours and read as the hard one to hit.
          padding: EdgeInsets.all(12),
          child: Icon(
            Icons.fullscreen_exit,
            size: 24,
            color: Colors.white,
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
VideoPlaybackDialog buildVideoPlaybackDialog(
  BuildContext context,
  Post? post, {
  bool listen = true,
}) {
  // The quality section rides the fullscreen scope that owns the
  // override; outside one the panel names the speeds alone.
  PostFullscreenState? fullscreen = post == null
      ? null
      : context.findAncestorStateOfType<PostFullscreenState>();
  // The quality scope only exists inside a fullscreen scope; watching
  // it outside one reads nothing, and the old button shrank there.
  PostVideoQuality? quality = fullscreen != null
      ? (listen
            ? context.watch<PostVideoQuality?>()
            : context.read<PostVideoQuality?>())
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
    return Tooltip(
      message: AppLocalizations.of(context).videoPlayback,
      child: InkWell(
        onTap: () {
          final VideoPlaybackDialog dialog = buildVideoPlaybackDialog(
            context,
            post,
            listen: false,
          );
          showDialog(context: context, builder: (context) => dialog);
        },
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
    return Tooltip(
      message: AppLocalizations.of(context).videoPlayback,
      child: InkWell(
        onTap: () {
          final VideoPlaybackDialog dialog = buildVideoPlaybackDialog(
            context,
            post,
            listen: false,
          );
          showDialog(context: context, builder: (context) => dialog);
        },
        child: const Padding(
          padding: EdgeInsets.all(4),
          child: Icon(
            Icons.video_settings,
            size: 24,
            color: Colors.white,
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

enum _ActiveGestureKind { brightness, volume, seek, speed }

class VideoGestures extends StatefulWidget {
  const VideoGestures({super.key, required this.player, required this.child});

  final Widget child;
  final VideoPlayer player;

  @override
  State<VideoGestures> createState() => _VideoGesturesState();
}

class _VideoGesturesState extends State<VideoGestures> {
  _ActiveGestureKind? _activeKind;
  double _brightness = 0.5;
  double _volume = 1;
  Duration? _seekTarget;
  Duration _seekDelta = Duration.zero;
  Duration? _seekBase;
  double? _speedBeforeBoost;
  Timer? _hudClearTimer;
  bool _brightnessTouched = false;

  @override
  void dispose() {
    _hudClearTimer?.cancel();
    if (_speedBeforeBoost != null) {
      unawaited(widget.player.setRate(_speedBeforeBoost!));
    }
    if (_brightnessTouched) {
      // The window brightness was dragged away from the system's: the
      // leaving fullscreen hands it back, or the rest of the app stays
      // at the video's darkness.
      unawaited(PlayerPlatform.setBrightness(-1));
    }
    super.dispose();
  }

  void _scheduleHudClear() {
    _hudClearTimer?.cancel();
    _hudClearTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _activeKind = null;
        _seekTarget = null;
        _seekDelta = Duration.zero;
      });
    });
  }

  Future<void> _startBrightnessDrag() async {
    _hudClearTimer?.cancel();
    _brightness = await PlayerPlatform.getBrightness();
    if (!mounted) return;
    setState(() => _activeKind = _ActiveGestureKind.brightness);
  }

  void _updateBrightnessDrag(double dy, double height) {
    if (height <= 0) return;
    final double next = (_brightness - dy / height).clamp(0.0, 1.0);
    setState(() {
      _brightness = next;
      _activeKind = _ActiveGestureKind.brightness;
    });
    _brightnessTouched = true;
    unawaited(PlayerPlatform.setBrightness(next));
  }

  Future<void> _startVolumeDrag() async {
    _hudClearTimer?.cancel();
    final double? sysVol = await PlayerPlatform.getVolume();
    _volume = sysVol ?? (widget.player.state.volume / 100.0).clamp(0.0, 1.0);
    if (!mounted) return;
    setState(() => _activeKind = _ActiveGestureKind.volume);
  }

  void _updateVolumeDrag(double dy, double height) {
    if (height <= 0) return;
    final double next = (_volume - dy / height).clamp(0.0, 1.0);
    setState(() {
      _volume = next;
      _activeKind = _ActiveGestureKind.volume;
    });
    unawaited(() async {
      final bool handled = await PlayerPlatform.setVolume(next);
      if (!handled) {
        await widget.player.setVolume(next * 100.0);
      }
    }());
  }

  void _startSeekDrag(Offset position) {
    if (widget.player.isDeferred ||
        widget.player.state.duration <= Duration.zero) {
      return;
    }
    // A drag that starts inside the system's gesture strip belongs to
    // the system unless the app claimed the band back (the galleries
    // and the fullscreen video do): letting a seek start there reads
    // as a playhead that snaps back while the app navigates away.
    final Rect free = MediaQuery.systemGestureInsetsOf(
      context,
    ).deflateRect(Offset.zero & MediaQuery.sizeOf(context));
    final Rect? band = gestureExclusionBand(context);
    if (!free.contains(position) && !(band?.contains(position) ?? false)) {
      return;
    }
    _hudClearTimer?.cancel();
    _seekBase = widget.player.state.position;
    setState(() {
      _activeKind = _ActiveGestureKind.seek;
      _seekTarget = widget.player.state.position;
      _seekDelta = Duration.zero;
    });
  }

  void _updateSeekDrag(double dx, double width) {
    if (_activeKind != _ActiveGestureKind.seek || width <= 0) return;
    final Duration total = widget.player.state.duration;
    if (total <= Duration.zero) return;
    // Full width drag spans min(90s, duration) for fine control.
    final int spanMs = math.min(
      const Duration(seconds: 90).inMilliseconds,
      total.inMilliseconds,
    );
    final Duration step = Duration(milliseconds: (dx / width * spanMs).round());
    final Duration nextDelta = _seekDelta + step;
    // The drag measures from where it started: a playhead that keeps
    // moving under the finger would eat every second the video plays.
    final Duration base = _seekBase ?? widget.player.state.position;
    final Duration target = videoSeekTarget(
      position: base,
      duration: total,
      offset: nextDelta,
    );
    setState(() {
      _seekDelta = target - base;
      _seekTarget = target;
    });
  }

  void _endSeekDrag() {
    if (_activeKind != _ActiveGestureKind.seek) return;
    if (_seekTarget case final Duration target) {
      unawaited(widget.player.seek(target));
    }
    _scheduleHudClear();
  }

  void _startSpeedBoost() {
    if (widget.player.isDeferred) return;
    _hudClearTimer?.cancel();
    final double current = widget.player.state.rate;
    _speedBeforeBoost ??= current;
    final double boosted = current >= 1.5 ? math.min(3, current * 1.5) : 2;
    unawaited(widget.player.setRate(boosted));
    setState(() => _activeKind = _ActiveGestureKind.speed);
  }

  void _endSpeedBoost() {
    if (_speedBeforeBoost case final double previous) {
      _speedBeforeBoost = null;
      unawaited(widget.player.setRate(previous));
    }
    if (_activeKind == _ActiveGestureKind.speed) {
      setState(() => _activeKind = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (d) => _startSeekDrag(d.globalPosition),
              onHorizontalDragUpdate: (d) =>
                  _updateSeekDrag(d.delta.dx, constraints.maxWidth),
              onHorizontalDragEnd: (_) => _endSeekDrag(),
              onHorizontalDragCancel: _endSeekDrag,
              onLongPressStart: (_) => _startSpeedBoost(),
              onLongPressEnd: (_) => _endSpeedBoost(),
              onLongPressCancel: _endSpeedBoost,
              child: Row(
                children: [
                  Expanded(
                    flex: 35,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragStart: (_) => _startBrightnessDrag(),
                      onVerticalDragUpdate: (d) => _updateBrightnessDrag(
                        d.delta.dy,
                        constraints.maxHeight,
                      ),
                      onVerticalDragEnd: (_) => _scheduleHudClear(),
                      onVerticalDragCancel: _scheduleHudClear,
                      child: VideoGesture(
                        forward: false,
                        player: widget.player,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 30,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onDoubleTap: () {
                        if (widget.player.state.playing) {
                          unawaited(widget.player.pause());
                        } else {
                          unawaited(widget.player.play());
                        }
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Expanded(
                    flex: 35,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragStart: (_) => _startVolumeDrag(),
                      onVerticalDragUpdate: (d) =>
                          _updateVolumeDrag(d.delta.dy, constraints.maxHeight),
                      onVerticalDragEnd: (_) => _scheduleHudClear(),
                      onVerticalDragCancel: _scheduleHudClear,
                      child: VideoGesture(forward: true, player: widget.player),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_activeKind != null) _buildHud(context),
        ],
      ),
    );
  }

  Widget _buildHud(BuildContext context) {
    final Widget content = switch (_activeKind!) {
      _ActiveGestureKind.brightness => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _brightness < 0.35
                ? Icons.brightness_low
                : _brightness < 0.7
                ? Icons.brightness_medium
                : Icons.brightness_high,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            '${(_brightness * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      _ActiveGestureKind.volume => () {
        final bool isVideoMuted =
            (context.read<VideoService?>()?.muteVideos ?? false) ||
            widget.player.state.volume <= 0.01;
        final double displayVolume = isVideoMuted ? 0 : _volume;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              displayVolume <= 0.01
                  ? Icons.volume_off
                  : displayVolume < 0.5
                  ? Icons.volume_down
                  : Icons.volume_up,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              '${(displayVolume * 100).round()}%',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }(),
      _ActiveGestureKind.seek => Text(
        '${formatVideoDuration(_seekTarget ?? Duration.zero)} '
        '(${_seekDelta.isNegative ? '-' : '+'}'
        '${formatVideoDuration(_seekDelta.abs())})',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      _ActiveGestureKind.speed => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.fast_forward, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Text(
            videoSpeedLabel(widget.player.state.rate),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    };

    return IgnorePointer(
      child: Align(
        alignment: _activeKind == _ActiveGestureKind.speed
            ? const Alignment(0, -0.75)
            : Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
          ),
          child: content,
        ),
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
  StreamSubscription<Duration>? _progressSub;
  StreamSubscription<bool>? _completedSub;
  DateTime? _lastSavedProgressAt;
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
    final VideoService videos = context.read<VideoService>();
    final Duration? initialSeek =
        seekTo ??
        _carriedPosition ??
        (widget.autoLoad && player == null
            ? videos.savedPositionFor(widget.post.id)
            : null);
    VideoPlayer? next = widget.post.getVideo(
      context,
      // The host decides what opening means: the fullscreen gallery
      // watches, the detail and edit pages only embed.
      autoLoad: widget.autoLoad,
      seekTo: initialSeek,
      resume: resume || (_carriedResume && player == null),
    );
    if (next == player) return;
    if (player case VideoPlayer previous) {
      _saveCurrentProgress(widget.post.id, previous);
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
    _bindProgress(next, widget.post.id);
  }

  /// Keeps the screen awake while this route's video plays.
  ///
  /// media_kit's built-in wakelock failed silently on devices with
  /// aggressive power management; doing it here makes the flag follow
  /// the playback state of the player this route actually owns.
  void _bindProgress(VideoPlayer? player, int postId) {
    _progressSub?.cancel();
    _progressSub = null;
    _completedSub?.cancel();
    _completedSub = null;
    if (player == null) return;
    _progressSub = player.stream.position.listen((pos) {
      final DateTime now = DateTime.now();
      if (_lastSavedProgressAt != null &&
          now.difference(_lastSavedProgressAt!) < const Duration(seconds: 2)) {
        return;
      }
      _lastSavedProgressAt = now;
      unawaited(
        _videos?.saveProgress(
          postId,
          position: pos,
          duration: player.state.duration,
        ),
      );
    });
    _completedSub = player.stream.completed.listen((done) {
      if (!done) return;
      unawaited(
        _videos?.saveProgress(
          postId,
          position: player.state.duration,
          duration: player.state.duration,
        ),
      );
    });
  }

  void _saveCurrentProgress(int postId, VideoPlayer held) {
    unawaited(
      _videos?.saveProgress(
        postId,
        position: held.state.position,
        duration: held.state.duration,
      ),
    );
  }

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
    }
    // The dependencies body is the acquisition; run it for every post
    // change, not only when a previous player existed. A recycled state
    // that watched an image (or a refused video) has no player to
    // release — and because getVideo returned before it registered any
    // inherited dependency, the framework would never re-run
    // didChangeDependencies on its own. Without the fetch the new post's
    // player stayed unleased: evictable mid-playback by any background
    // prefetch, unbound from the wakelock and from progress saving, and
    // still sounding after the route popped, since dispose had nothing
    // to release or pause.
    didChangeDependencies();
  }

  @override
  void dispose() {
    // The lease outlives this state by a frame, so that pausing cannot land
    // on a player that has already been recycled for another video.
    if (player case VideoPlayer held) {
      _saveCurrentProgress(widget.post.id, held);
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
    // The subscriptions ride the player, not this state: the lease
    // outlives the route by a frame and can be re-leased by another
    // route, whose positions must not land under this post's id.
    _progressSub?.cancel();
    _progressSub = null;
    _completedSub?.cancel();
    _completedSub = null;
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
                  onPressed: media == null ? null : player.retry,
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
