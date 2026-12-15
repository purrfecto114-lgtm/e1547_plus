import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  const SystemGestureScroll({super.key, required this.child, this.claimEdges});

  final Widget child;

  /// Whether the band of the screen edges is claimed back from the
  /// system's gestures while this scrollable is mounted — the
  /// galleries, whose page turns want the reach a back gesture takes
  /// from them. Off, nothing is claimed and the verdict concedes the
  /// edges as before.
  final bool? claimEdges;

  bool get _claims => claimEdges ?? false;

  @override
  State<SystemGestureScroll> createState() => _SystemGestureScrollState();
}

/// The vertical band the app claims from the system's edge gestures,
/// in global logical coordinates, or null when the device carries no
/// horizontal gesture insets.
///
/// Android caps what an app may exclude per edge (200dp on current
/// releases); the band takes that cap, centered on the screen so it
/// covers the reach a page turn actually starts from. The geometry is
/// shared by the claim that reports it and the verdict that admits it,
/// so the two can never disagree about whose drag it is.
Rect? gestureExclusionBand(BuildContext context) {
  final insets = MediaQuery.systemGestureInsetsOf(context);
  if (insets.left <= 0 && insets.right <= 0) return null;
  final size = MediaQuery.sizeOf(context);
  final band = 200.0 < size.height ? 200.0 : size.height;
  final top = (size.height - band) / 2;
  return Rect.fromLTRB(0, top, size.width, top + band);
}

/// The channel that carries the exclusion rects to the host view.
/// Off android — desktop, iOS, tests — nothing answers and the call
/// is a no-op.
const MethodChannel _gestureChannel = MethodChannel('e1547/gesture');

class _SystemGestureScrollState extends State<SystemGestureScroll> {
  /// The claimants that hold the band, newest last. The claim is
  /// global to the host view, yet more than one page can want it at
  /// once — the detail gallery keeps its claim alive under the
  /// fullscreen gallery that covers it — so a claimant leaving must
  /// not clear what another still needs.
  static final List<_SystemGestureScrollState> _claimants = [];

  final ValueNotifier<bool> _inGestureZone = ValueNotifier<bool>(false);

  /// The rects this claimant last sent — its own band, as claimed. A
  /// handover resends them verbatim: the survivor's element can be
  /// deactivated mid-teardown when another claimant's dispose runs,
  /// and an ancestor lookup from a foreign dispose is unsafe.
  List<Map<String, int>> _sentRects = const [];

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
    if (widget._claims) _claim();
  }

  @override
  void dispose() {
    // The claim is global to the host view: the last claimant leaving
    // clears it, but one leaving over another claimant hands the band
    // to the survivor instead — a popped fullscreen gallery must not
    // unclaim the edges of the detail gallery beneath it.
    if (widget._claims) {
      _claimants.remove(this);
      if (_claimants.isEmpty) {
        _send(const []);
      } else {
        // The survivor's own band, resent verbatim: looking up its
        // context from here is unsafe during teardown.
        final survivor = _claimants.last;
        if (survivor._sentRects.isEmpty) {
          _send(const []);
        } else {
          survivor._send(survivor._sentRects);
        }
      }
    }
    _inGestureZone.dispose();
    super.dispose();
  }

  void _claim() {
    if (!_claimants.contains(this)) _claimants.add(this);
    final Rect? band = gestureExclusionBand(context);
    if (band == null) {
      // A button-nav device carries no gesture insets: nothing to
      // claim, and the empty list clears any stale one.
      _send(const []);
      return;
    }
    final view = View.of(context);
    final double scale = view.devicePixelRatio;
    final double width = view.physicalSize.width;
    final insets = MediaQuery.systemGestureInsetsOf(context);
    final int top = (band.top * scale).round();
    final int bottom = (band.bottom * scale).round();
    _sentRects = [
      if (insets.left > 0)
        {
          'left': 0,
          'top': top,
          'right': (insets.left * scale).round(),
          'bottom': bottom,
        },
      if (insets.right > 0)
        {
          'left': (width - insets.right * scale).round(),
          'top': top,
          'right': width.round(),
          'bottom': bottom,
        },
    ];
    _send(_sentRects);
  }

  void _send(List<Map<String, int>> rects) {
    if (kIsWeb) return;
    _gestureChannel
        .invokeMethod('setGestureExclusionRects', {'rects': rects})
        .catchError((_) {
          // A host without the handler (desktop, iOS, older android) keeps
          // its gestures whole; the claim is best-effort by design.
          return null;
        });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (_pointers.isEmpty) {
          final Rect free = MediaQuery.systemGestureInsetsOf(
            context,
          ).deflateRect(Offset.zero & MediaQuery.sizeOf(context));
          // The band the app claimed back from the system is app
          // territory again: a drag that starts in it pages, edge or
          // not.
          final Rect? band = widget._claims
              ? gestureExclusionBand(context)
              : null;
          _inGestureZone.value =
              !free.contains(event.position) &&
              !(band?.contains(event.position) ?? false);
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
