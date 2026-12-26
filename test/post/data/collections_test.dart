import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
  group('PostCollectionStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'creates, renames, adds/removes posts, persists, and deletes',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final store = PostCollectionStore(prefs);

        final col = await store.createCollection('Bug Checks');
        await store.addPosts(col.id, [10, 20, 10]);
        expect(store.byId(col.id)?.postIds, [10, 20]);
        expect(store.collectionsContaining(20).map((e) => e.id), [col.id]);

        await store.renameCollection(col.id, 'Verified Bugs');
        await store.removePost(col.id, 10);

        final reloaded = PostCollectionStore(prefs);
        expect(reloaded.byId(col.id)?.name, 'Verified Bugs');
        expect(reloaded.byId(col.id)?.postIds, [20]);

        await reloaded.deleteCollection(col.id);
        expect(reloaded.all, isEmpty);
      },
    );

    test(
      'persists lastPostId, resumes safely, and clears when removed',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final store = PostCollectionStore(prefs);

        final col = await store.createCollection('Series');
        await store.addPosts(col.id, [101, 102, 103]);
        expect(store.resumeIndexFor(store.byId(col.id)!), 0);

        await store.setLastPostId(col.id, 102);
        final reloaded = PostCollectionStore(prefs);
        final reloadedCol = reloaded.byId(col.id)!;
        expect(reloadedCol.lastPostId, 102);
        expect(reloaded.resumeIndexFor(reloadedCol), 1);

        // Removing the bookmarked post clears lastPostId cleanly.
        await reloaded.removePost(col.id, 102);
        final afterRemove = reloaded.byId(col.id)!;
        expect(afterRemove.lastPostId, isNull);
        expect(reloaded.resumeIndexFor(afterRemove), 0);

        // Legacy JSON without lastPostId remains readable.
        final parsed = PostCollection.fromJson({
          'id': 'legacy',
          'name': 'Legacy',
          'postIds': [1, 2],
          'createdAt': '2026-01-01T00:00:00.000',
        });
        expect(parsed, isNotNull);
        expect(parsed!.lastPostId, isNull);
      },
    );
  });
}
