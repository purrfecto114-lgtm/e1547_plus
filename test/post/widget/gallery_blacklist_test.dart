import 'package:e1547/client/client.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/post/widget/shared/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(
    () async => env = await TestEnvironment.start(
      credentials: const Credentials(username: 'tester', password: 'key'),
    ),
  );

  tearDown(() => env.dispose());

  displayTest('a gallery post can add selected tags to the blacklist', (
    tester,
  ) async {
    final post = samplePost(
      id: 1000,
      tags: const {
        'general': ['cat', 'wolf'],
        'species': ['canine'],
      },
    );
    await tester.pumpWidget(
      env.app(
        Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              actions: [
                PopupMenuButton<VoidCallback>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) => action(),
                  itemBuilder: (context) => postMenuPostActions(context, post),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block').first);
    await tester.pumpAndSettle();

    expect(find.text('cat'), findsOneWidget);
    expect(find.text('wolf'), findsOneWidget);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'wolf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block').last);
    await env.settle(tester);

    expect(env.client.traits.value.denylist, contains('wolf'));
    expect(env.client.traits.value.denylist, isNot(contains('cat')));
  });
}
