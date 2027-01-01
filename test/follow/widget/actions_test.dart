import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/harness.dart';

void main() {
  late Client client;
  late ValueNotifier<Traits> traits;
  late AppDatabase sqlite;
  late Identity identity;

  setUpAll(() async {
    await initializeTestApp();
    sqlite = AppDatabase(NativeDatabase.memory());
    // Follows are keyed by identity; the row has to exist for the insert.
    identity = await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net'));
  });

  tearDownAll(() => sqlite.close());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    traits = ValueNotifier(
      Traits(
        id: identity.id,
        userId: null,
        denylist: const ['pool:7'],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    client = Client(
      identity: identity,
      traits: traits,
      storage: AppStorage(
        preferences: await SharedPreferences.getInstance(),
        temporaryFiles: '.',
        queryCache: CachedQuery.asNewInstance(),
        sqlite: sqlite,
      ),
    );
  });

  tearDown(() => traits.dispose());

  group('toggleTagFollow', () {
    test(
      'creates the follow and lifts the denylist entry for the tag',
      () async {
        await client.toggleTagFollow(
          tags: 'pool:7',
          type: FollowType.update,
          follow: null,
          title: 'Pool 7',
        );
        final List<Follow> follows = await client.follows.all();
        expect(follows.single.tags, 'pool:7');
        expect(follows.single.type, FollowType.update);
        expect(follows.single.title, 'Pool 7');
        expect(traits.value.denylist, isEmpty);
      },
    );

    test(
      'removes a follow of the same type, and a notification on update',
      () async {
        await client.follows.create(tags: 'pool:7', type: FollowType.update);
        final Follow follow = (await client.follows.all()).single;
        await client.toggleTagFollow(
          tags: 'pool:7',
          type: FollowType.update,
          follow: follow,
        );
        expect(await client.follows.all(), isEmpty);

        await client.follows.create(tags: 'pool:7', type: FollowType.notify);
        final Follow notification = (await client.follows.all()).single;
        await client.toggleTagFollow(
          tags: 'pool:7',
          type: FollowType.update,
          follow: notification,
        );
        expect(await client.follows.all(), isEmpty);
      },
    );

    test('turns a bookmark into a subscription', () async {
      await client.follows.create(tags: 'pool:7', type: FollowType.bookmark);
      final Follow bookmark = (await client.follows.all()).single;
      await client.toggleTagFollow(
        tags: 'pool:7',
        type: FollowType.update,
        follow: bookmark,
      );
      final Follow follow = (await client.follows.all()).single;
      expect(follow.id, bookmark.id);
      expect(follow.type, FollowType.update);
    });
  });
}
