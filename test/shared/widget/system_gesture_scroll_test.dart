import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pager's drags keep out of the system gesture zones: a drag
/// that starts on an edge belongs to the system, and moving nothing
/// of its own is what lets the system take it cleanly.
void main() {
  SystemGestureScrollPhysics physics({required bool inGestureZone}) {
    return SystemGestureScrollPhysics(
      inGestureZone: ValueNotifier<bool>(inGestureZone),
    );
  }

  FixedScrollMetrics metrics({Axis axis = Axis.horizontal}) =>
      FixedScrollMetrics(
        minScrollExtent: 0,
        maxScrollExtent: 1000,
        pixels: 0,
        viewportDimension: 500,
        axisDirection: axis == Axis.horizontal
            ? AxisDirection.right
            : AxisDirection.down,
        devicePixelRatio: 1,
      );

  test('a drag from a gesture zone moves nothing of its own', () {
    expect(
      physics(inGestureZone: true).applyPhysicsToUserOffset(metrics(), -30),
      0,
    );
  });

  test('a drag from inside the page moves the page', () {
    expect(
      physics(inGestureZone: false).applyPhysicsToUserOffset(metrics(), -30),
      -30,
    );
  });

  test('a vertical drag never rides the gesture zone verdict', () {
    expect(
      physics(
        inGestureZone: true,
      ).applyPhysicsToUserOffset(metrics(axis: Axis.vertical), -30),
      -30,
    );
  });

  testWidgets('the band covers the reach a page turn starts from', (
    tester,
  ) async {
    Rect? band;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          systemGestureInsets: EdgeInsets.only(left: 24, right: 24),
        ),
        child: Builder(
          builder: (context) {
            band = gestureExclusionBand(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(band, isNotNull);
    expect(band!.height, 200);
    expect(band!.center.dy, closeTo(400, 0.01));
    // The band spans the whole width: the verdict asks it about the
    // drag's vertical reach, whatever x it starts at.
    expect(band!.left, 0);
    expect(band!.right, 360);
  });

  testWidgets('a popped claimant hands the band to the one beneath it', (
    tester,
  ) async {
    final List<List<dynamic>> calls = [];
    const MethodChannel channel = MethodChannel('e1547/gesture');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'setGestureExclusionRects') {
        calls.add(call.arguments['rects'] as List<dynamic>);
      }
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    MediaQuery tree({required bool innerClaim}) => MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        systemGestureInsets: EdgeInsets.only(left: 24, right: 24),
      ),
      child: SystemGestureScroll(
        claimEdges: true,
        child: innerClaim
            ? const SystemGestureScroll(
                claimEdges: true,
                child: SizedBox.shrink(),
              )
            : const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(tree(innerClaim: true));
    expect(calls, isNotEmpty);
    expect(calls.last, isNotEmpty);

    // The inner claimant leaves — a popped fullscreen gallery — while
    // the one beneath it stays: the band must be re-sent, not cleared.
    await tester.pumpWidget(tree(innerClaim: false));
    expect(calls.last, isNotEmpty);
  });

  testWidgets('a button-nav device claims nothing', (tester) async {
    Rect? band;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(360, 800)),
        child: Builder(
          builder: (context) {
            band = gestureExclusionBand(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(band, isNull);
  });
}
