import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/fixtures.dart';

import '../../_support/posts.dart';

void main() {
  late AppDatabase sqlite;
  late Identity identity;
  late FollowRepository repository;
  late ValueNotifier<Traits> traits;
  late FollowServer server;

  setUp(() async {
    sqlite = AppDatabase(NativeDatabase.memory());
    identity = await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net', username: 'tester'));
    repository = FollowRepository(database: sqlite);
    traits = ValueNotifier(
      const Traits(
        id: 1,
        userId: null,
        denylist: ['wolf'],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    // syncWith never talks to the network, so a bare client suffices.
    final dio = Dio();
    server = FollowServer(
      database: sqlite,
      identity: identity,
      traits: traits,
      postsClient: PostClient(
        dio: dio,
        pools: PoolClient(dio: dio),
        tags: TagClient(dio: dio),
        traits: traits,
        identity: identity,
      ),
    );
  });

  tearDown(() async {
    server.dispose();
    traits.dispose();
    await sqlite.close();
  });

  Future<Follow> seedFollow() async {
    await repository.add(const FollowRequest(tags: 'canine'), identity.id);
    return (await repository.getByTags('canine', identity.id))!;
  }

  group('FollowServer.syncWith', () {
    test('keeps denied posts out of the preview', () async {
      final follow = await seedFollow();

      await server.syncWith(
        id: follow.id,
        posts: [
          samplePost(preview: '/preview/1'),
          samplePost(id: 2, preview: '/preview/2'),
          samplePost(
            id: 3,
            tags: const {
              'species': ['wolf'],
            },
            preview: '/preview/3',
          ),
        ],
      );

      final updated = await repository.get(follow.id);
      expect(updated.latest, 2);
      expect(updated.thumbnail, '/preview/2');
    });

    test('takes the sample of the newest allowed post', () async {
      final follow = await seedFollow();

      await server.syncWith(
        id: follow.id,
        posts: [
          samplePost(id: 2, preview: '/preview/2'),
          samplePost(
            id: 3,
            preview: '/preview/3',
          ).copyWith(sample: '/sample/3'),
          samplePost(
            id: 4,
            tags: const {
              'species': ['wolf'],
            },
            preview: '/preview/4',
          ),
        ],
      );

      final updated = await repository.get(follow.id);
      expect(updated.latest, 3);
      expect(updated.thumbnail, '/sample/3');
    });

    test('keeps the previous preview', () async {
      final follow = await seedFollow();
      await repository.replace(
        follow.copyWith(latest: 1000, thumbnail: '/preview/1000'),
      );

      await server.syncWith(
        id: follow.id,
        posts: [
          samplePost(
            tags: const {
              'species': ['wolf'],
            },
          ),
          samplePost(
            id: 2,
            tags: const {
              'species': ['wolf'],
            },
          ),
        ],
      );

      final updated = await repository.get(follow.id);
      expect(updated.latest, 1000);
      expect(updated.thumbnail, '/preview/1000');
    });

    test('filters no post', () async {
      traits.value = traits.value.copyWith(denylist: []);
      final follow = await seedFollow();

      await server.syncWith(
        id: follow.id,
        posts: [
          samplePost(preview: '/preview/1'),
          samplePost(
            id: 2,
            tags: const {
              'species': ['wolf'],
            },
            preview: '/preview/2',
          ),
        ],
      );

      final updated = await repository.get(follow.id);
      expect(updated.latest, 2);
      expect(updated.thumbnail, '/preview/2');
    });

    test('clears unseen by default and keeps it when seen is false', () async {
      final follow = await seedFollow();
      await repository.replace(
        follow.copyWith(unseen: 7, latest: 2, thumbnail: '/preview/2'),
      );

      await server.syncWith(
        id: follow.id,
        posts: [samplePost(id: 2, preview: '/preview/2')],
      );
      expect((await repository.get(follow.id)).unseen, 0);

      await repository.replace(
        (await repository.get(follow.id)).copyWith(unseen: 7),
      );
      await server.syncWith(
        id: follow.id,
        posts: [samplePost(id: 2, preview: '/preview/2')],
        seen: false,
      );
      expect((await repository.get(follow.id)).unseen, 7);
    });

    test('never regresses latest on a stale cached page', () async {
      final follow = await seedFollow();
      await repository.replace(
        follow.copyWith(latest: 1000, thumbnail: '/preview/1000'),
      );

      // A cached page from before the follow saw post 1000 still holds
      // the older posts; the visit must not drag latest back.
      await server.syncWith(
        id: follow.id,
        posts: [samplePost(id: 2, preview: '/preview/2')],
      );

      final updated = await repository.get(follow.id);
      expect(updated.latest, 1000, reason: 'latest must not regress');
      // The thumbnail still shows what the visitor saw.
      expect(updated.thumbnail, '/preview/2');
    });
  });

  group('FollowServer.sync', () {
    test(
      'forcing one account leaves the other account refresh time intact',
      () async {
        const tags = 'park trees';
        final other = await IdentityRepository(sqlite).add(
          const IdentityRequest(
            host: 'https://example.test',
            username: 'other',
          ),
        );
        final previousUpdate = DateTime.now().subtract(
          const Duration(minutes: 10),
        );
        for (final account in [identity, other]) {
          await repository.add(const FollowRequest(tags: tags), account.id);
          final follow = (await repository.getByTags(tags, account.id))!;
          await repository.replace(follow.copyWith(updated: previousUpdate));
        }
        server.postsClient.dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) => handler.resolve(
              Response(
                requestOptions: options,
                data: <Object>[],
                statusCode: 200,
              ),
            ),
          ),
        );

        await server.sync(force: true);

        final active = (await repository.getByTags(tags, identity.id))!;
        final inactive = (await repository.getByTags(tags, other.id))!;
        expect(active.updated?.isAfter(previousUpdate), isTrue);
        expect(
          inactive.updated?.millisecondsSinceEpoch,
          previousUpdate.millisecondsSinceEpoch ~/ 1000 * 1000,
        );
      },
    );

    test('a stalled pass does not repeat the same request forever', () async {
      // A full page that no follow can claim leaves the batch
      // without progress; the sync used to collect the same follows
      // again and request the same page forever (an assert caught
      // it in debug builds only).
      const tags = 'tag_none';
      await repository.add(const FollowRequest(tags: tags), identity.id);

      final recorded = loadFixtureList('posts.json');
      var postRequests = 0;
      server.postsClient.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.uri.path == '/posts.json') {
              postRequests++;
              return handler.resolve(
                Response(
                  requestOptions: options,
                  data: [
                    for (int id = 0; id < 5; id++)
                      {...recorded[id % recorded.length], 'id': 90001 + id},
                  ],
                  statusCode: 200,
                ),
              );
            }
            return handler.resolve(
              Response(
                requestOptions: options,
                data: <Object>[],
                statusCode: 200,
              ),
            );
          },
        ),
      );

      await server.sync().timeout(const Duration(seconds: 5));

      expect(postRequests, 1);
    });

    test('a canceled sync discards the late response before writing', () async {
      const tags = 'park trees';
      await repository.add(const FollowRequest(tags: tags), identity.id);
      final started = Completer<void>();
      final release = Completer<void>();
      server.postsClient.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            started.complete();
            await release.future;
            handler.resolve(
              Response(
                requestOptions: options,
                data: <Object>[],
                statusCode: 200,
              ),
            );
          },
        ),
      );
      final running = server.sync();
      final sync = server.currentSync!;
      final finished = sync.progress.drain<void>();
      try {
        await started.future.timeout(const Duration(seconds: 5));
        sync.cancel();
        await running;
      } finally {
        release.complete();
      }
      await finished.timeout(const Duration(seconds: 5));

      final retained = (await repository.getByTags(tags, identity.id))!;
      expect(retained.updated, isNull);
    });

    test('disposing mid-sync does not write to the closed stream', () async {
      // A separate server: the shared tearDown would dispose it twice.
      final dio = Dio();
      final localServer = FollowServer(
        database: sqlite,
        identity: identity,
        traits: traits,
        postsClient: PostClient(
          dio: dio,
          pools: PoolClient(dio: dio),
          tags: TagClient(dio: dio),
          traits: traits,
          identity: identity,
        ),
      );

      // sync() suspends inside its run; dispose() cancels the sync and
      // closes the stream. Resuming the await must not add to the closed
      // stream ("Cannot add event after closing").
      final Future<void> sync = localServer.sync();
      localServer.dispose();
      await expectLater(sync, completes);
    });
  });
}
