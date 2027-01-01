import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/client.dart';
import '../../_support/fake_e621.dart';
import '../../_support/harness.dart';

void main() {
  late FakeE621 fake;
  late Client client;
  late ValueNotifier<Traits> traits;
  late AppDatabase sqlite;

  setUpAll(() async {
    await initializeTestApp();
    sqlite = AppDatabase(NativeDatabase.memory());
  });

  tearDownAll(() => sqlite.close());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    fake = await FakeE621.start();
    traits = ValueNotifier(
      const Traits(
        id: 1,
        userId: null,
        denylist: ['spoiler'],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    client = Client(
      identity: Identity(
        id: 1,
        host: fake.url,
        username: 'user_34',
        headers: null,
      ),
      traits: traits,
      storage: AppStorage(
        preferences: await SharedPreferences.getInstance(),
        temporaryFiles: '.',
        queryCache: CachedQuery.asNewInstance(),
        sqlite: sqlite,
      ),
    );
    tuneTestClientDio(client);
  });

  tearDown(() async {
    traits.dispose();
    await fake.stop();
  });

  group('AccountClient denylist', () {
    test('keeps the local denylist when the payload omits the field', () async {
      // Since the november 2026 server update the user payload carries
      // no blacklisted_tags at all; an absent field must not read as an
      // empty blacklist, or every pull would wipe the local denylist.
      await client.accounts.get();

      expect(traits.value.denylist, ['spoiler']);
    });

    test('applies the server denylist when the payload has one', () async {
      fake.state.user['blacklisted_tags'] = 'vore\nscat';

      await client.accounts.get();

      expect(traits.value.denylist, ['vore', 'scat']);
    });

    test('keeps the local edit when the sync is refused', () async {
      // The fake serves no PUT route for users, so the sync answers
      // with a client error: the edit still stands locally.
      final edited = traits.value.copyWith(denylist: ['gore']);

      await client.accounts.push(traits: edited);

      expect(traits.value.denylist, ['gore']);
    });

    test('a queued push keeps a field a pull wrote while it waited', () async {
      // Holds the first push's request so the second push queues behind
      // it, the way a slow connection makes it wait.
      final gate = Completer<void>();
      final held = Completer<void>();
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.method == 'PUT' && !held.isCompleted) {
              held.complete();
              gate.future.whenComplete(() => handler.next(options));
              return;
            }
            handler.next(options);
          },
        ),
      );
      final first = client.accounts.push(
        traits: traits.value.copyWith(denylist: ['gore']),
      );
      await held.future;
      final second = client.accounts.push(
        traits: traits.value.copyWith(denylist: ['gore', 'scat']),
      );
      // A pull lands on the notifier while the second push waits.
      const avatar = 'https://example.com/avatar.png';
      traits.value = traits.value.copyWith(avatar: avatar);

      gate.complete();
      await Future.wait([first, second]);

      expect(traits.value.avatar, avatar);
      final puts = fake.requests.where((e) => e.method == 'PUT').toList();
      expect(puts, hasLength(2));
      expect(puts.last.body['user[blacklisted_tags]'], 'gore\nscat');
    });
  });
}
