import 'package:e1547/app/app.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
  });

  Widget wrap(Widget child) => Provider<Settings>.value(
    value: settings,
    child: MaterialApp(home: Scaffold(body: child)),
  );

  final Finder mask = find.byKey(const ValueKey('eyecare-lid'));

  final Finder lids = find.descendant(
    of: find.byKey(const ValueKey('eyecare-lid')),
    matching: find.byType(ColoredBox),
  );

  /// Pumps the tree with a short blink interval.
  Future<void> pumpOverlay(
    WidgetTester tester, {
    Duration interval = const Duration(milliseconds: 100),
  }) async {
    await tester.pumpWidget(
      wrap(EyeCareOverlay(interval: interval, child: const Text('below'))),
    );
    await tester.pump();
  }

  testWidgets('the overlay blinks a mask after the interval', (tester) async {
    await pumpOverlay(tester);

    await tester.pump(const Duration(milliseconds: 150));
    // The two lids are closing over the content.
    expect(lids, findsNWidgets(2));
    expect(find.text('below'), findsOneWidget);
  });

  testWidgets('the mask opens on its own and re-arms', (tester) async {
    await pumpOverlay(tester);

    await tester.pump(const Duration(milliseconds: 150));
    expect(lids, findsNWidgets(2));

    // The blink ends; the content stands alone again.
    await tester.pump(const Duration(seconds: 2));
    expect(mask, findsNothing);
    expect(find.text('below'), findsOneWidget);

    // The next blink arrives an interval later.
    await tester.pump(const Duration(milliseconds: 150));
    expect(lids, findsNWidgets(2));
  });

  testWidgets('the mask passes touches through', (tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      wrap(
        EyeCareOverlay(
          interval: const Duration(milliseconds: 100),
          child: Center(
            child: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => tapped = true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 150));
    expect(lids, findsNWidgets(2));

    // The reminder is not a wall: the button below still answers.
    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    expect(tapped, isTrue);
  });

  testWidgets('hidden time does not count towards the reminder', (
    tester,
  ) async {
    await pumpOverlay(tester);

    // Halfway through the interval, the app goes into the background.
    await tester.pump(const Duration(milliseconds: 50));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 150));
    expect(mask, findsNothing);

    // Back in the foreground, the countdown continues where it froze:
    // the first half is already served, only the second half remains.
    // A restart-on-resume would never blink for a day of sessions
    // shorter than the full interval.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 50));
    expect(lids, findsNWidgets(2));
  });

  testWidgets('the setting turns the reminder off', (tester) async {
    settings.eyeCare.value = false;
    await pumpOverlay(tester);

    await tester.pump(const Duration(milliseconds: 150));
    expect(mask, findsNothing);
    // The check happens at every fire time, so a mid-session toggle
    // takes effect without a rebuild.
    settings.eyeCare.value = true;
    await tester.pump(const Duration(milliseconds: 150));
    expect(lids, findsNWidgets(2));
  });

  testWidgets('shows countdown pill when eyeCare and eyeCareCountdown are on', (
    tester,
  ) async {
    settings.eyeCare.value = true;
    settings.eyeCareCountdown.value = true;
    await pumpOverlay(tester, interval: const Duration(minutes: 5));

    expect(find.byKey(const ValueKey('eyecare-countdown')), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
    final pillText = tester.widget<Text>(find.text('05:00'));
    expect(pillText.style?.decoration, TextDecoration.none);
    final pillTop = tester
        .getTopLeft(find.byKey(const ValueKey('eyecare-countdown')))
        .dy;
    expect(pillTop, greaterThanOrEqualTo(kToolbarHeight + 8));

    settings.eyeCareCountdown.value = false;
    await tester.pump();
    expect(find.byKey(const ValueKey('eyecare-countdown')), findsNothing);
  });

  testWidgets('countdown pill can be dragged within screen bounds', (
    tester,
  ) async {
    settings.eyeCare.value = true;
    settings.eyeCareCountdown.value = true;
    await pumpOverlay(tester, interval: const Duration(minutes: 5));

    final pill = find.byKey(const ValueKey('eyecare-countdown'));
    final before = tester.getTopLeft(pill);
    await tester.drag(pill, const Offset(-100, 120));
    await tester.pump();
    final after = tester.getTopLeft(pill);

    expect(after.dx, lessThan(before.dx));
    expect(after.dy, greaterThan(before.dy));
  });

  testWidgets('repeated lifecycle pauses deduct the countdown once', (
    tester,
  ) async {
    await pumpOverlay(tester);

    // Mid-beat: 52ms into a 100ms interval, ~50ms remain.
    await tester.pump(const Duration(milliseconds: 52));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    // The platform may deliver several non-resumed states back to back;
    // only the first carries the partial beat away with it.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 10));
    expect(mask, findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    // An over-eager deduction would have zeroed the countdown and
    // blinked right on resume.
    await tester.pump(const Duration(milliseconds: 5));
    expect(mask, findsNothing);

    // The full remaining span still has to be served.
    await tester.pump(const Duration(milliseconds: 33));
    expect(mask, findsNothing);
    await tester.pump(const Duration(milliseconds: 25));
    expect(lids, findsNWidgets(2));
  });

  testWidgets('real sessions show a rest card after blinking', (tester) async {
    settings.eyeCareIntervalMinutes.value = 10;
    final card = find.byKey(const ValueKey('eyecare-card'));
    await tester.pumpWidget(wrap(const EyeCareOverlay(child: Text('below'))));
    await tester.pump();

    await tester.pump(const Duration(minutes: 10));
    expect(lids, findsNWidgets(2));

    // The blink finishes and the rest card takes over.
    await tester.pump(const Duration(seconds: 2));
    expect(card, findsOneWidget);
    expect(mask, findsNothing);

    // Snoozing postpones the reminder by five minutes.
    await tester.tap(find.text('Snooze 5 min'));
    await tester.pump();
    expect(card, findsNothing);
    await tester.pump(const Duration(minutes: 4));
    expect(mask, findsNothing);
    await tester.pump(const Duration(minutes: 2));
    expect(lids, findsNWidgets(2));
    await tester.pump(const Duration(seconds: 2));
    expect(card, findsOneWidget);

    // Acknowledging the card restarts the full interval.
    await tester.tap(find.text('Got it'));
    await tester.pump();
    expect(card, findsNothing);
    await tester.pump(const Duration(minutes: 9));
    expect(mask, findsNothing);
    await tester.pump(const Duration(minutes: 2));
    expect(lids, findsNWidgets(2));
  });

  testWidgets('a zero interval blinks once instead of looping', (tester) async {
    await pumpOverlay(tester, interval: Duration.zero);

    // Nothing to count down: the blink starts at once.
    await tester.pump(const Duration(milliseconds: 10));
    expect(lids, findsNWidgets(2));

    // The blink finishes and the overlay stops there: a zero interval
    // must not blink in a loop.
    await tester.pump(const Duration(seconds: 2));
    expect(mask, findsNothing);
    await tester.pump(const Duration(seconds: 5));
    expect(mask, findsNothing);
    expect(lids, findsNothing);
  });
}
