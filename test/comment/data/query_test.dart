import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/query/query.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/fake_e621.dart';
import '../../_support/fixtures.dart';
import '../../_support/harness.dart';

void main() {
  late FakeE621 fake;
  late CommentClient client;
  late CachedQuery cache;

  setUpAll(initializeTestApp);

  setUp(() async {
    fake = await FakeE621.start();
    cache = CachedQuery.asNewInstance();
    final dio = createDefaultDio(
      Identity(
        id: 1,
        host: fake.url,
        username: 'tester',
        headers: {
          'authorization': const Credentials(
            username: 'tester',
            password: 'key',
          ).basicAuth,
        },
      ),
      queryCache: cache,
    );
    client = CommentClient(dio: dio);
  });

  tearDown(() async {
    await fake.stop();
    await cache.dispose();
  });

  test('a vote sets the score from its response', () async {
    final Map recorded = loadFixtureList('comments.json').first;
    final int id = recorded['id']! as int;
    final int serverScore = recorded['score']! as int;

    // Seed the cache with a total the optimistic arithmetic would keep
    // trusting: the response's own score is what must win.
    final Comment stale = (await client.get(id: id)).copyWith(score: -5);
    client.commentCache.set(stale);

    await client.useVote(id: id).mutate((upvote: true, replace: false));

    final Comment? comment = client.commentCache.get(id);
    expect(comment?.score, serverScore + 1);
    expect(comment?.score, isNot(-4));
  });
}
