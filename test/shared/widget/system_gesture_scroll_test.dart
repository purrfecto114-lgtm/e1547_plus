import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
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
