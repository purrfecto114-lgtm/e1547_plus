import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

/// The anonymous favorite heart stays small as a picture but answers
/// the finger at Material's minimum, and names itself like its
/// logged-in sibling.
void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());
  tearDown(() => env.dispose());

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      env.app(
        Scaffold(
          body: Center(child: LikeDisplay(post: samplePost())),
        ),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
  }

  displayTest('the anonymous heart carries a 48dp finger target', (
    tester,
  ) async {
    await show(tester);

    expect(find.byTooltip('favorite'), findsOneWidget);
    expect(find.byType(IconButton), findsOneWidget);
    final size = tester.getSize(find.byType(IconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });
}
