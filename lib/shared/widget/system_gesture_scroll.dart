import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Keeps a horizontal pager's own drags out of the system gesture
/// zones.
///
/// A PageView claims horizontal drags across its whole width, screen
/// edges included — exactly where Android's gesture navigation keeps
/// its back swipes. The system steals such a drag mid-flight once it
/// recognizes its own gesture, so a page turn that started at the
/// edge moves, snaps back and the app goes back instead: swiping near
/// an edge reads as random. A drag that starts inside the system
/// gesture insets now moves nothing of its own — the edges belong to
/// the system, paging starts inboard — the same split the dismiss
/// drag already gets.
class SystemGestureScroll extends StatefulWidget {
  const SystemGestureScroll({super.key, required this.child});

  final Widget child;

  @override
  State<SystemGestureScroll> createState() => _SystemGestureScrollState();
}

class _SystemGestureScrollState extends State<SystemGestureScroll> {
  final ValueNotifier<bool> _inGestureZone = ValueNotifier<bool>(false);

  // The pointers of the interaction in flight. The verdict belongs to
  // the finger that started it: a second finger landing elsewhere
  // must not flip it mid-drag, and it holds until the last one lifts.
  final Set<int> _pointers = {};

  late ScrollBehavior? _behavior;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollBehavior behavior = ScrollConfiguration.of(context);
    _behavior = behavior.copyWith(
      physics: SystemGestureScrollPhysics(
        inGestureZone: _inGestureZone,
      ).applyTo(behavior.getScrollPhysics(context)),
    );
  }

  @override
  void dispose() {
    _inGestureZone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (_pointers.isEmpty) {
          final Rect free = MediaQuery.systemGestureInsetsOf(
            context,
          ).deflateRect(Offset.zero & MediaQuery.sizeOf(context));
          _inGestureZone.value = !free.contains(event.position);
        }
        _pointers.add(event.pointer);
      },
      onPointerUp: (event) {
        _pointers.remove(event.pointer);
        if (_pointers.isEmpty) _inGestureZone.value = false;
      },
      onPointerCancel: (event) {
        _pointers.remove(event.pointer);
        if (_pointers.isEmpty) _inGestureZone.value = false;
      },
      child: ScrollConfiguration(behavior: _behavior!, child: widget.child),
    );
  }
}

/// Absorbs the drag of a pointer that started inside a system gesture
/// zone, so the pager beneath moves nothing the system would contest.
class SystemGestureScrollPhysics extends ScrollPhysics {
  const SystemGestureScrollPhysics({required this.inGestureZone, super.parent});

  final ValueListenable<bool> inGestureZone;

  @override
  SystemGestureScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SystemGestureScrollPhysics(
        inGestureZone: inGestureZone,
        parent: buildParent(ancestor),
      );

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (position.axis == Axis.horizontal && inGestureZone.value) return 0;
    return super.applyPhysicsToUserOffset(position, offset);
  }
}
