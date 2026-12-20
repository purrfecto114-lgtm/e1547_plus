import 'package:e1547/app/widget/pin.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/harness.dart';

/// The pin pad's unlabelled pictures answer to the reader who cannot
/// see them: the backspace key carries its name.
void main() {
  setUpAll(() async {
    await initializeTestApp();
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PinEntry(title: 'Create a PIN', onEntered: (_) => null),
        ),
      ),
    );
    await tester.pump();
  }

  displayTest('the backspace key carries its name', (tester) async {
    await show(tester);

    expect(find.byTooltip('Backspace'), findsOneWidget);
  });
}
