import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

Pool samplePool({
  required int id,
  String name = 'a_pool',
  List<int> postIds = const [],
  int? postCount,
}) => Pool(
  id: id,
  name: name,
  createdAt: DateTime.utc(2020),
  updatedAt: DateTime.utc(2020),
  description: '',
  postIds: postIds,
  postCount: postCount ?? postIds.length,
  active: true,
);

void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());

  tearDown(() => env.dispose());

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    PostFilter? filter,
  }) async {
    await tester.runAsync(
      () => tester.pumpWidget(
        env.app(
          Scaffold(body: SingleChildScrollView(child: child)),
          providers: [
            if (filter != null)
              ListenableProvider<FilterController<Post>>.value(value: filter),
          ],
        ),
      ),
    );
    await env.settle(tester);
  }

  group('RelationshipDisplay', () {
    displayTest('names the artists of a cached parent', (tester) async {
      env.client.posts.postCache.set(
        samplePost(
          id: 20,
          tags: const {
            'artist': ['sample_artist'],
          },
        ),
      );

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: 20,
              hasChildren: false,
              hasActiveChildren: null,
              children: [],
            ),
          ),
        ),
      );

      expect(find.text('Parent'), findsOneWidget);
      expect(find.text('sample artist'), findsOneWidget);
    });

    displayTest('counts children and previews each one', (tester) async {
      for (final id in [21, 22]) {
        env.client.posts.postCache.set(samplePost(id: id));
      }

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [21, 22],
            ),
          ),
        ),
      );

      expect(find.text('Children'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.byType(PostRelationPreview), findsNWidgets(2));
    });

    displayTest('drops children the server marked inactive', (tester) async {
      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: false,
              children: [21],
            ),
          ),
        ),
      );

      expect(find.text('Children'), findsNothing);
    });

    displayTest('hides a denied child entirely', (tester) async {
      env.traits.value = env.traits.value.copyWith(denylist: const ['bad_tag']);
      env.client.posts.postCache.set(
        samplePost(
          id: 21,
          tags: const {
            'general': ['bad_tag'],
          },
          file: 'http://example.invalid/21.jpg',
          preview: 'http://example.invalid/21.jpg',
        ),
      );
      env.client.posts.postCache.set(
        samplePost(
          id: 22,
          file: 'http://example.invalid/22.jpg',
          preview: 'http://example.invalid/22.jpg',
        ),
      );

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [21, 22],
            ),
          ),
        ),
        filter: PostFilter(env.client),
      );

      // The denied child renders nothing at all — no block icon, no
      // placeholder card — while its sibling still shows, and the
      // count names the child that is actually on screen.
      expect(find.byIcon(Icons.block), findsNothing);
      expect(find.byType(PostImageWidget), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    displayTest('leaves no section behind when every child is denied', (
      tester,
    ) async {
      env.traits.value = env.traits.value.copyWith(denylist: const ['bad_tag']);
      for (final id in [21, 22]) {
        env.client.posts.postCache.set(
          samplePost(
            id: id,
            tags: const {
              'general': ['bad_tag'],
            },
            file: 'http://example.invalid/$id.jpg',
            preview: 'http://example.invalid/$id.jpg',
          ),
        );
      }

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [21, 22],
            ),
          ),
        ),
        filter: PostFilter(env.client),
      );

      // No header over an empty strip, no blank band, no divider —
      // the denylist's verdict on the family is the section's own.
      expect(find.text('Children'), findsNothing);
      expect(find.byType(PostRelationPreview), findsNothing);
      expect(find.byType(Divider), findsNothing);
    });

    displayTest('leaves no trace of a child the site no longer has', (
      tester,
    ) async {
      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [21],
            ),
          ),
        ),
      );

      // The bulk query answered without the child, so it is gone the
      // way a denied one is — no warning card holding its place.
      expect(find.text('Children'), findsNothing);
      expect(find.byIcon(Icons.warning_amber_outlined), findsNothing);
    });

    displayTest('falls back to per-child tiles when the family query fails', (
      tester,
    ) async {
      env.fake.failing = true;

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [21],
            ),
          ),
        ),
      );

      // A transient network failure keeps the old strip, where every
      // child carries its own warning and its own retry.
      expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
    });

    displayTest(
      'keeps a fully denied cached family hidden when the site is down',
      (tester) async {
        env.traits.value = env.traits.value.copyWith(
          denylist: const ['bad_tag'],
        );
        env.fake.failing = true;
        env.client.posts.postCache.set(
          samplePost(
            id: 21,
            tags: const {
              'general': ['bad_tag'],
            },
            file: 'http://example.invalid/21.jpg',
            preview: 'http://example.invalid/21.jpg',
          ),
        );

        await show(
          tester,
          RelationshipDisplay(
            post: samplePost(
              id: 10,
              relationships: const Relationships(
                parentId: null,
                hasChildren: true,
                hasActiveChildren: true,
                children: [21],
              ),
            ),
          ),
          filter: PostFilter(env.client),
        );

        // The bulk query failing cannot bring the blank band back: the
        // cache already judged the family, and its verdict stands.
        expect(find.text('Children'), findsNothing);
        expect(find.byType(PostRelationPreview), findsNothing);
        expect(find.byType(Divider), findsNothing);
      },
    );

    displayTest('resolves a cold family through the site', (tester) async {
      final Map<String, Object?> recorded = env.fake.state.posts.first;
      env.fake.state.posts.addAll([
        for (final int id in [31, 32, 33])
          {
            ...recorded,
            'id': id,
            'relationships': {
              ...(recorded['relationships']! as Map<String, Object?>),
              'parent_id': 30,
            },
          },
      ]);

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 30,
            relationships: const Relationships(
              parentId: null,
              hasChildren: true,
              hasActiveChildren: true,
              children: [31, 32, 33],
            ),
          ),
        ),
      );

      expect(find.text('Children'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.byType(PostRelationPreview), findsNWidgets(3));
    });

    displayTest('hides the parent section when the parent is denied', (
      tester,
    ) async {
      env.traits.value = env.traits.value.copyWith(denylist: const ['bad_tag']);
      env.client.posts.postCache.set(
        samplePost(
          id: 20,
          tags: const {
            'general': ['bad_tag'],
          },
          file: 'http://example.invalid/20.jpg',
          preview: 'http://example.invalid/20.jpg',
        ),
      );

      await show(
        tester,
        RelationshipDisplay(
          post: samplePost(
            id: 10,
            relationships: const Relationships(
              parentId: 20,
              hasChildren: false,
              hasActiveChildren: null,
              children: [],
            ),
          ),
        ),
        filter: PostFilter(env.client),
      );

      expect(find.text('Parent'), findsNothing);
      expect(find.byType(PostRelationTile), findsNothing);
      expect(find.byType(Divider), findsNothing);
    });
  });

  group('PoolDisplay', () {
    displayTest('names a cached pool and its size', (tester) async {
      env.client.pools.poolCache.set(
        samplePool(id: 30, name: 'sample_pool', postIds: const [21, 22, 23]),
      );

      await show(
        tester,
        PoolDisplay(post: samplePost(id: 10, pools: const [30])),
      );

      expect(find.text('sample pool'), findsOneWidget);
      expect(find.text('3 posts'), findsOneWidget);
    });

    displayTest('falls back to the id while a pool resolves', (tester) async {
      await show(
        tester,
        PoolDisplay(post: samplePost(id: 10, pools: const [30])),
      );

      expect(find.text('#30'), findsOneWidget);
    });

    displayTest('shows nothing when a post has no pools', (tester) async {
      await show(tester, PoolDisplay(post: samplePost(id: 10)));

      expect(find.text('Pools'), findsNothing);
    });
  });
}
