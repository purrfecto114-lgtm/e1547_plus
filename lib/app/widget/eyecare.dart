import 'dart:async';
import 'dart:math' as math;

import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

/// Periodically blinks a dark mask over the whole app to remind the user
/// to rest their eyes.
///
/// A reminder, not a wall: the mask passes every touch through, holds
/// for a blink's length, and always opens on its own. Time the app
/// spends hidden freezes the countdown instead of restarting it, so a
/// day of sessions shorter than the full interval still adds up to a
/// blink (issue #45: with a restart, the reminder never fired at all
/// for exactly that kind of user).
class EyeCareOverlay extends StatefulWidget {
  const EyeCareOverlay({super.key, required this.child, this.interval});

  final Widget child;

  /// The time of continuous use between two blinks.
  final Duration? interval;

  @override
  State<EyeCareOverlay> createState() => _EyeCareOverlayState();
}

class _EyeCareOverlayState extends State<EyeCareOverlay>
    with WidgetsBindingObserver {
  static const Duration defaultInterval = Duration(minutes: 20);

  Timer? _timer;
  bool _blinking = false;
  final GlobalKey _countdownKey = GlobalKey();
  Offset? _countdownOffset;
  bool _draggingCountdown = false;

  // The countdown runs on a heartbeat instead of one long timer: a
  // single timer cannot tell how much of it is left when the app goes
  // into the background, and reading wall clocks back would put the
  // bookkeeping outside the fake time widget tests drive. Each beat
  // already served stays counted when the countdown freezes, so a day
  // of sessions shorter than the interval still adds up to a blink —
  // restarting the full interval on every resume (what this replaces)
  // never blinked for that kind of user at all.
  late Duration _remaining;
  late final ValueNotifier<Duration> _remainingNotifier = ValueNotifier(
    widget.interval ?? defaultInterval,
  );
  Timer? _displayTimer;
  late final Duration _beat = _deriveBeat();

  Duration _deriveBeat() {
    final int total = (widget.interval ?? defaultInterval).inMicroseconds;
    final Duration beat = Duration(microseconds: total ~/ 20);
    return beat <= Duration.zero ? const Duration(microseconds: 1) : beat;
  }

  @override
  void initState() {
    super.initState();
    _remaining = widget.interval ?? defaultInterval;
    _remainingNotifier.value = _remaining;
    WidgetsBinding.instance.addObserver(this);
    _arm();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _displayTimer?.cancel();
    _remainingNotifier.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(EyeCareOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.interval != oldWidget.interval) {
      _remaining = widget.interval ?? defaultInterval;
      _remainingNotifier.value = _remaining;
      _arm();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Hidden time does not count towards the reminder: the countdown
    // freezes while the app is away and continues where it stopped.
    if (state == AppLifecycleState.resumed) {
      _arm();
    } else {
      _timer?.cancel();
      _displayTimer?.cancel();
      if (_blinking) setState(() => _blinking = false);
    }
  }

  void _arm() {
    _timer?.cancel();
    _displayTimer?.cancel();
    _remainingNotifier.value = _remaining;
    _timer = Timer.periodic(_beat, _tick);
    _displayTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _blinking) return;
      final current = _remainingNotifier.value - const Duration(seconds: 1);
      if (current >= Duration.zero) {
        _remainingNotifier.value = current;
      }
    });
  }

  void _tick(Timer timer) {
    if (_remaining <= _beat) {
      timer.cancel();
      _displayTimer?.cancel();
      _remainingNotifier.value = Duration.zero;
      _blink();
      return;
    }
    _remaining -= _beat;
    _remainingNotifier.value = _remaining;
  }

  void _blink() {
    if (!mounted) return;
    // The setting is read at fire time: a mid-session toggle needs no
    // rebuild here to take effect.
    if (!context.read<Settings>().eyeCare.value) {
      _remaining = widget.interval ?? defaultInterval;
      _arm();
      return;
    }
    setState(() => _blinking = true);
  }

  void _onBlinkDone() {
    _remaining = widget.interval ?? defaultInterval;
    setState(() => _blinking = false);
    _arm();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.read<Settings>();
    return Stack(
      // The overlay must cover the whole surface even when its child
      // shrink-wraps (a bare text in a test): the lids and the countdown
      // pill anchor to the screen, not to the child.
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_blinking)
          ValueListenableBuilder<bool>(
            valueListenable: settings.eyeCare,
            builder: (context, eyeCareOn, child) {
              if (!eyeCareOn) return const SizedBox.shrink();
              return ValueListenableBuilder<bool>(
                valueListenable: settings.eyeCareCountdown,
                builder: (context, showCountdown, child) {
                  if (!showCountdown) return const SizedBox.shrink();
                  final media = MediaQuery.of(context);
                  final pill = GestureDetector(
                    onPanStart: (_) {
                      final box =
                          _countdownKey.currentContext?.findRenderObject()
                              as RenderBox?;
                      // The builders above return the Positioned child, so this context's
                      // own render object is the pill; the Stack one ancestor up
                      // is the surface the drag is clamped against.
                      final stackBox = context
                          .findAncestorRenderObjectOfType<RenderStack>();
                      if (box != null && stackBox != null) {
                        final topLeft = box.localToGlobal(
                          Offset.zero,
                          ancestor: stackBox,
                        );
                        setState(() {
                          _countdownOffset ??= topLeft;
                          _draggingCountdown = true;
                        });
                      } else {
                        setState(() => _draggingCountdown = true);
                      }
                    },
                    onPanUpdate: (details) {
                      // The builders above return the Positioned child, so this context's
                      // own render object is the pill; the Stack one ancestor up
                      // is the surface the drag is clamped against.
                      final stackBox = context
                          .findAncestorRenderObjectOfType<RenderStack>();
                      final pillBox =
                          _countdownKey.currentContext?.findRenderObject()
                              as RenderBox?;
                      final stackSize = stackBox?.size ?? media.size;
                      final pillSize = pillBox?.size ?? const Size(72, 24);
                      final minX = media.padding.left + 8.0;
                      final minY = media.padding.top + 8.0;
                      // max, not clamp: a window narrower than the
                      // padding would invert the clamp's bounds and throw.
                      final maxX = math.max(
                        minX,
                        stackSize.width -
                            media.padding.right -
                            pillSize.width -
                            8.0,
                      );
                      final maxY = math.max(
                        minY,
                        stackSize.height -
                            media.padding.bottom -
                            pillSize.height -
                            8.0,
                      );
                      final base = _countdownOffset ?? Offset(maxX, minY);
                      final next = base + details.delta;
                      setState(() {
                        _countdownOffset = Offset(
                          next.dx.clamp(minX, maxX),
                          next.dy.clamp(minY, maxY),
                        );
                      });
                    },
                    onPanEnd: (_) => setState(() => _draggingCountdown = false),
                    onPanCancel: () =>
                        setState(() => _draggingCountdown = false),
                    child: ValueListenableBuilder<Duration>(
                      valueListenable: _remainingNotifier,
                      builder: (context, remaining, child) {
                        final totalSeconds = remaining.inSeconds.clamp(
                          0,
                          360000,
                        );
                        final mins = (totalSeconds ~/ 60).toString().padLeft(
                          2,
                          '0',
                        );
                        final secs = (totalSeconds % 60).toString().padLeft(
                          2,
                          '0',
                        );
                        return DecoratedBox(
                          key: const ValueKey('eyecare-countdown'),
                          decoration: BoxDecoration(
                            color: _draggingCountdown
                                ? Colors.black87
                                : Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            key: _countdownKey,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.visibility_outlined,
                                  size: 12,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$mins:$secs',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                  if (_countdownOffset != null) {
                    return Positioned(
                      left: _countdownOffset!.dx,
                      top: _countdownOffset!.dy,
                      child: pill,
                    );
                  }
                  return Positioned(
                    top: media.padding.top + 8,
                    right: media.padding.right + 8,
                    child: pill,
                  );
                },
              );
            },
          ),
        // A blink that already started finishes even if the setting is
        // switched off mid-way: cutting it short would flash the screen
        // open again instead of easing out.
        if (_blinking) _EyelidBlink(onDone: _onBlinkDone),
      ],
    );
  }
}

/// The blink itself: dark lids close from both edges, hold for a blink's
/// length, and ease open again.
class _EyelidBlink extends StatefulWidget {
  const _EyelidBlink({required this.onDone});

  final VoidCallback onDone;

  @override
  State<_EyelidBlink> createState() => _EyelidBlinkState();
}

class _EyelidBlinkState extends State<_EyelidBlink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone();
      });

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Maps the controller's linear progress to how far the lids are
  /// closed: a fast ease-in close, a hold, a slow ease-out opening.
  double _lidProgress(double t) {
    const double closeEnd = 0.4;
    const double holdEnd = 0.6;
    if (t < closeEnd) {
      return Curves.easeIn.transform(t / closeEnd);
    } else if (t < holdEnd) {
      return 1;
    }
    return 1 - Curves.easeOut.transform((t - holdEnd) / (1 - holdEnd));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double closed = _lidProgress(_controller.value);
        return IgnorePointer(
          key: const ValueKey('eyecare-lid'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: closed,
                  child: const ColoredBox(color: Color(0xF2000000)),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: closed,
                  child: const ColoredBox(color: Color(0xF2000000)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
