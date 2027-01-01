import 'package:e1547/app/app.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

import '../../_support/harness.dart';

void main() {
  late Settings settings;
  late GlobalKey<NavigatorState> navigatorKey;

  setUpAll(() async {
    await initializeTestApp();
    await AppInfo.initializePlatform(
      developer: 'test',
      github: 'owner/repo',
      discord: null,
      website: null,
      kofi: null,
      email: null,
      forumTopicId: null,
    );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      FeedbackPrompt.firstInstallKey:
          DateTime.now().millisecondsSinceEpoch -
          8 * Duration.millisecondsPerDay,
      FeedbackPrompt.launchCountKey: 4,
    });
    settings = Settings(await SharedPreferences.getInstance());
    navigatorKey = GlobalKey<NavigatorState>();
  });

  Future<void> showGate(
    WidgetTester tester, {
    Widget? home,
    Future<void> Function(WidgetTester tester)? duringDelay,
  }) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: testLocalizations,
          builder: (context, child) =>
              FeedbackPromptGate(navigatorKey: navigatorKey, child: child!),
          home: home ?? const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    // The gate waits two seconds after the first frame so the shell can
    // settle before anything is put over it.
    await tester.pump();
    await duringDelay?.call(tester);
    await tester.pump(FeedbackPrompt.minLaunchDelay);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  bool asked(WidgetTester tester) =>
      find.text('Enjoying the app?').evaluate().isNotEmpty;

  group('FeedbackPrompt', () {
    displayTest('asks an engaged reader on an empty stack', (tester) async {
      await showGate(tester);
      expect(asked(tester), isTrue);
      expect(
        settings.preferences.getInt(FeedbackPrompt.lastPromptKey),
        isNotNull,
      );
    });

    displayTest('stays silent behind another route, without a cooldown', (
      tester,
    ) async {
      await showGate(
        tester,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('other page')),
              ),
            ),
            child: const Text('open'),
          ),
        ),
        duringDelay: (tester) async {
          await tester.tap(find.text('open'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        },
      );
      expect(find.text('other page'), findsOneWidget);
      expect(asked(tester), isFalse);
      expect(settings.preferences.getInt(FeedbackPrompt.lastPromptKey), isNull);
      // The launch still counted: the next one that lands on the shell asks.
      expect(settings.preferences.getInt(FeedbackPrompt.launchCountKey), 5);
    });

    displayTest('"Don\'t show again" ends the prompts for good', (
      tester,
    ) async {
      await showGate(tester);
      await tester.tap(find.text("Don't show again"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        settings.preferences.getBool(FeedbackPrompt.dismissedForeverKey),
        isTrue,
      );

      settings.preferences.remove(FeedbackPrompt.lastPromptKey);
      final Future<void> again = FeedbackPrompt.maybeShow(
        navigatorKey,
        settings,
      );
      await tester.pump();
      await tester.pump(FeedbackPrompt.minLaunchDelay);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await again;
      expect(asked(tester), isFalse);
    });
  });
}
