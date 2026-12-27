import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/harness.dart';

/// The vote buttons carry their names for the reader who cannot see
/// their arrows.
void main() {
  setUpAll(() async {
    await initializeTestApp();
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: VoteDisplay(vote: null, score: 12))),
      ),
    );
    await tester.pump();
  }

  displayTest('both vote buttons name their action', (tester) async {
    await show(tester);

    expect(find.byTooltip('Upvote'), findsOneWidget);
    expect(find.byTooltip('Downvote'), findsOneWidget);
  });
}
