import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

/// The collection reader swipes through a collection's posts and
/// persists where reading stopped (issue #67).
Future<void> main() async {
  setUpAll(initializeTestApp);

  late TestEnvironment env;
  late PostCollectionStore store;
  late String collectionId;

  setUp(() async {
    env = await TestEnvironment.start();
    store = PostCollectionStore.forPreferences(env.settings.preferences);
    final collection = await store.createCollection('Series');
    collectionId = collection.id;
    await store.addPosts(collectionId, [1000, 1021]);
  });

  tearDown(() => env.dispose());

  Future<void> show(WidgetTester tester, {int initialIndex = 0}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // PostLoadingPage runs real queries; pumping inside runAsync and
    // settling through the env keeps their async round trips inside
    // the test's lifetime.
    await tester.runAsync(
      () => tester.pumpWidget(
        env.app(
          PostCollectionReaderPage(
            collectionId: collectionId,
            initialIndex: initialIndex,
          ),
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await env.settle(tester, animating: true);
  }

  displayTest('shows the position pill and records the first post', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('1/2'), findsOneWidget);
    expect(store.byId(collectionId)!.lastPostId, 1000);
  });

  displayTest('swiping records the new position for resuming', (tester) async {
    await show(tester);
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await env.settle(tester, animating: true);
    expect(find.text('2/2'), findsOneWidget);
    expect(store.byId(collectionId)!.lastPostId, 1021);
  });

  displayTest('opening at the saved index resumes where reading stopped', (
    tester,
  ) async {
    await store.setLastPostId(collectionId, 1021);
    await show(tester, initialIndex: 1);
    expect(find.text('2/2'), findsOneWidget);
    expect(store.byId(collectionId)!.lastPostId, 1021);
  });
}
