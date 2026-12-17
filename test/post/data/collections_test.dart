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
  });
}
