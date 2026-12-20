import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

import '../../../_support/harness.dart';

/// A reader who refused notifications learns what stayed silent, with
/// the way to change their answer.
void main() {
  setUpAll(() async {
    await initializeTestApp();
  });

  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SettingsInteractionsSection()),
        ),
      ),
    );
    await tester.pump();
  }

  displayTest('a remembered denial explains the silence', (tester) async {
    settings.deniedNotifications.value = true;
    await show(tester);

    expect(find.text('Notifications are turned off'), findsOneWidget);
    expect(find.text('Open system settings'), findsOneWidget);
  });

  displayTest('no denial keeps the section quiet', (tester) async {
    await show(tester);

    expect(find.text('Notifications are turned off'), findsNothing);
  });
}
