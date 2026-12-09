import 'dart:async';

import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Periodically blinks a dark mask over the whole app to remind the user
/// to rest their eyes.
///
/// A reminder, not a wall: the mask passes every touch through, holds
/// for a blink's length, and always opens on its own. Time the app
/// spends hidden does not count towards the next blink.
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _arm();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Hidden time does not count towards the reminder: a blink only
    // ever catches an active viewer.
    if (state == AppLifecycleState.resumed) {
      _arm();
    } else {
      _timer?.cancel();
      if (_blinking) setState(() => _blinking = false);
    }
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(widget.interval ?? defaultInterval, _blink);
  }

  void _blink() {
    if (!mounted) return;
    // The setting is read at fire time: a mid-session toggle needs no
    // rebuild here to take effect.
    if (!context.read<Settings>().eyeCare.value) {
      _arm();
      return;
    }
    setState(() => _blinking = true);
  }

  void _onBlinkDone() {
    setState(() => _blinking = false);
    _arm();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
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
