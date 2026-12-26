import 'package:e1547/app/app.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

/// Locks in the home page's path to the rest of the app: the drawer
/// button must sit in the home app bar, the drawer must list every
/// section, and its entries must navigate to their pages.
void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());

  tearDown(() => env.dispose());

  displayTest('the home drawer opens and jumps to every section', (
    tester,
  ) async {
    final controller = RouterDrawerController(destinations: rootDestintations);
    await tester.runAsync(
      () => tester.pumpWidget(
        env.app(
          const HomePage(),
          providers: [
            ChangeNotifierProvider<RouterDrawerController>.value(
              value: controller,
            ),
          ],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) => controller.routes[settings.name]!(context),
            settings: settings,
          ),
        ),
      ),
    );
    await env.settle(tester);

    // The drawer button sits in the home app bar.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    // Every named section of the drawer is listed. The drawer is a
    // lazily built list: entries below the fold build only once the
    // list scrolls them into view.
    for (final name in [
      'Home',
      'Hot',
      'Search',
      'Favorites',
      'Timeline',
      'Subscriptions',
      'Bookmarks',
      'Upload',
      'Pools',
      'Forum',
      'History',
      'Tasks',
      'Settings',
      'About',
    ]) {
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text(name), findsOneWidget, reason: name);
    }

    // And an entry jumps to its page.
    await tester.tap(find.text('Subscriptions'));
    await env.settle(tester, animating: true);
    expect(find.byType(FollowsSubscriptionsPage), findsOneWidget);
    expect(find.text('Subscriptions'), findsOneWidget);
  });

  displayTest('the home filter drawer carries the page jump', (tester) async {
    final controller = RouterDrawerController(destinations: rootDestintations);
    await tester.runAsync(
      () => tester.pumpWidget(
        env.app(
          const HomePage(),
          providers: [
            ChangeNotifierProvider<RouterDrawerController>.value(
              value: controller,
            ),
          ],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) => controller.routes[settings.name]!(context),
            settings: settings,
          ),
        ),
      ),
    );
    await env.settle(tester);

    // The filter drawer's copy of the jump control: the footer's own
    // hides behind the list's infinite scrolling, and the home page
    // went without any reachable jump until the drawer carried one.
    await tester.tap(find.byIcon(Icons.tune));
    await env.settle(tester, animating: true);

    expect(find.text('Jump to page'), findsOneWidget);
  });
}
