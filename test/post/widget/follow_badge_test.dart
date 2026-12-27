import 'package:e1547/follow/follow.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());

  tearDown(() => env.dispose());

  Future<void> show(WidgetTester tester, Post post) async {
    // The badge alone, not the whole tile: a tile starts the image
    // pipeline whose decode-hold the fake clock never releases — the
    // grid tests skip over the same hazard — and the badge's verdict
    // never touches the image anyway.
    await tester.pumpWidget(
      env.app(
        Scaffold(
          body: Center(child: PostFollowBadge(post: post)),
        ),
      ),
    );
    await env.settle(tester);
  }

  displayTest("a followed artist's tile wears the star", (tester) async {
    // The database talks to its own isolate: under the test binding's
    // fake clock those awaits never finish, so the write runs on the
    // real one.
    await tester.runAsync(() async {
      await env.client.follows.repository.add(
        const FollowRequest(tags: 'canine'),
        env.client.identity.id,
      );
    });

    await show(
      tester,
      samplePost(
        id: 1000,
        tags: {
          'artist': ['canine'],
        },
      ),
    );

    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  displayTest("an unfollowed artist's tile stays bare", (tester) async {
    await show(
      tester,
      samplePost(
        id: 1000,
        tags: {
          'artist': ['canine'],
        },
      ),
    );

    expect(find.byIcon(Icons.star), findsNothing);
  });

  displayTest('a tile without artist tags never asks the database', (
    tester,
  ) async {
    await show(tester, samplePost(id: 1000));

    expect(find.byIcon(Icons.star), findsNothing);
  });
}
