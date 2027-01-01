import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase sqlite;
  late FollowRepository repository;
  late int identity;

  setUp(() async {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = FollowRepository(database: sqlite);
    identity = (await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net', username: 'tester'))).id;
  });

  tearDown(() => sqlite.close());

  group('FollowRepository.add', () {
    test('keeps one follow for a tag followed twice at once', () async {
      const FollowRequest follow = FollowRequest(tags: 'cat');

      await Future.wait([
        repository.add(follow, identity),
        repository.add(follow, identity),
      ]);

      expect(await repository.length(identity: identity), 1);
    });
  });

  test('finds a follow by its tags in any case', () async {
    await repository.add(const FollowRequest(tags: 'Cat'), identity);

    expect((await repository.getByTags('cat', identity))?.tags, 'Cat');
  });

  test('matches tags exactly, not by fragment', () async {
    await repository.add(const FollowRequest(tags: 'cat'), identity);
    await repository.add(const FollowRequest(tags: 'cat_video'), identity);

    expect((await repository.getByTags('cat', identity))?.tags, 'cat');
  });

  test('matches tags with regexp metacharacters as plain text', () async {
    await repository.add(const FollowRequest(tags: 'a (b).c+d'), identity);

    expect(
      (await repository.getByTags('A (B).C+D', identity))?.tags,
      'a (b).c+d',
    );
  });

  group('FollowRepository.replaceSynced', () {
    Future<Follow> seed() async {
      await repository.add(
        const FollowRequest(tags: 'cat', title: 'Cats'),
        identity,
      );
      return (await repository.getByTags('cat', identity))!;
    }

    test(
      'keeps a markAllSeen and a title edit made while the sync ran',
      () async {
        final stale = (await seed()).copyWith(unseen: 4, latest: 100);
        await repository.replace(stale);
        // While the sync's request flew, two posts arrived (the sync adds
        // them to the tally it read), the user read everything and renamed
        // the follow.
        await repository.replace(stale.copyWith(title: 'Cats!'));
        await repository.markAllSeen(identity: identity);
        final fresh = stale.copyWith(unseen: 6, latest: 102);

        await repository.replaceSynced(stale, fresh);

        final current = await repository.get(stale.id);
        expect(current.unseen, 2, reason: 'only the sync\'s delta is added');
        expect(current.title, 'Cats!');
        expect(current.latest, 102);
      },
    );

    test('never lets latest regress', () async {
      final stale = (await seed()).copyWith(latest: 100);
      await repository.replace(stale);
      await repository.replace(
        stale.copyWith(latest: 200, thumbnail: '/preview/200'),
      );
      final fresh = stale.copyWith(latest: 102, thumbnail: '/preview/102');

      await repository.replaceSynced(stale, fresh);

      final current = await repository.get(stale.id);
      expect(current.latest, 200);
      expect(current.thumbnail, '/preview/200');
    });

    test('returns early when the row was deleted meanwhile', () async {
      final stale = await seed();
      await repository.remove(stale.id);

      await repository.replaceSynced(stale, stale.copyWith(unseen: 3));

      expect(await repository.length(identity: identity), 0);
    });
  });
}
