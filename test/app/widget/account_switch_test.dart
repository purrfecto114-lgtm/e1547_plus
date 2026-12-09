import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/fake_e621.dart';
import '../../_support/harness.dart';

/// Locks in the account-switch verdict: switching identities must not
/// leave the switched-to account's list reading as offline with no way
/// to refresh. The dispose of the switched-away client cancels its
/// requests and closes its dio; a query whose listener survives the
/// switch must not latch an error that reads as a connection failure.
void main() {
  late AppStorage storage;
  late Settings settings;
  late FakeE621 server;

  setUpAll(() async {
    await initializeTestApp();
  });

  setUp(() async {
    server = await FakeE621.start();
    SharedPreferences.setMockInitialValues({});
    storage = AppStorage(
      preferences: await SharedPreferences.getInstance(),
      temporaryFiles: '.',
      // The one-millisecond cache duration lets the queries' delete
      // timers expire inside displayTest's settling pumps instead of
      // leaving a five-minute timer pending when the test ends.
      queryCache: CachedQuery.asNewInstance()
        ..config(
          config: const GlobalQueryConfig(
            cacheDuration: Duration(milliseconds: 1),
          ),
        ),
      sqlite: AppDatabase(NativeDatabase.memory()),
    );
    settings = Settings(storage.preferences);
  });

  tearDown(() async {
    await storage.close();
    await server.stop();
  });

  Widget accountTree(List<Client> built) => MaterialApp(
    localizationsDelegates: testLocalizations,
    home: LoadingShell(
      child: LoadingCore(
        child: MultiProvider(
          providers: [
            Provider<AppStorage>.value(value: storage),
            Provider<Settings>.value(value: settings),
            Provider<ClientFactory>.value(value: ClientFactory()),
            IdentityClientProvider(),
            TraitsClientProvider(),
            ValueListenableProvider<ProxyConfig?>.value(value: systemProxy),
            ClientProvider(),
          ],
          child: Consumer<Client>(
            builder: (context, client, _) {
              built.add(client);
              // One identity-scoped query with an active listener: the
              // posts search of the active identity. Its queryFn holds
              // the client it was built with, like every real screen.
              final query = client.posts.usePage(query: const {'tags': 'test'});
              return QueryBuilder<InfiniteQueryStatus<List<int>, Object>>(
                query: query,
                builder: (context, state) => switch (state) {
                  InfiniteQuerySuccess<List<int>, Object>() => Text(
                    'posts:${state.data?.pages.length ?? 0}',
                  ),
                  InfiniteQueryError<List<int>, Object>() => Text(
                    'error:${isConnectionError(state.error) ? 'offline' : 'other'}',
                  ),
                  _ => const Text('loading'),
                },
              );
            },
          ),
        ),
      ),
    ),
  );

  String? verdictOf(WidgetTester tester) {
    final matches = tester
        .widgetList<Text>(find.byType(Text))
        .map((e) => e.data)
        .whereType<String>()
        .where(
          (text) => text.startsWith('posts:') || text.startsWith('error:'),
        );
    return matches.isEmpty ? null : matches.first;
  }

  /// Lets the boot's database roundtrips and the fake server's answers
  /// land on the widget clock, then pumps the frames they need.
  Future<void> settle(WidgetTester tester) async {
    for (var round = 0; round < 10; round++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump(const Duration(milliseconds: 100));
      final verdict = verdictOf(tester);
      // debugDumpApp见 built
      if (round == 9) {
        final texts = tester
            .widgetList<Text>(find.byType(Text))
            .map((e) => e.data)
            .whereType<String>()
            .toList();
      }
      if (verdict != null && verdict.startsWith('posts:')) return;
    }
  }

  displayTest('switching accounts does not read as offline', (tester) async {
    final List<Client> built = [];

    // Two identities on the same fake host: a logged-in one and an
    // anonymous one.
    final IdentityRepository identities = IdentityRepository(storage.sqlite);
    final Identity first = await identities.add(
      IdentityRequest(host: server.url, username: 'user1'),
    );
    final Identity second = await identities.add(
      IdentityRequest(host: server.url, username: null),
    );

    // Boot with the first identity active, like a logged-in session.
    settings.identity.value = first.id;
    await tester.pumpWidget(accountTree(built));
    await settle(tester);
    expect(
      verdictOf(tester),
      startsWith('posts:'),
      reason: 'the first account never loaded its list',
    );

    // Switch to the second identity the way the identities screen
    // does: through the IdentityClient, which swaps the client the
    // providers build with and disposes the switched-away one. Its
    // queries must not latch an offline verdict.
    final IdentityClient identityClient = tester
        .element(find.byType(Consumer<Client>))
        .read<IdentityClient>();
    await tester.runAsync(() async {
      await identityClient.activate(second.id);
    });
    await settle(tester);

    final String? verdict = verdictOf(tester);
    expect(
      verdict,
      startsWith('posts:'),
      reason: 'the switched-to account reads as offline: $verdict',
    );
    expect(built.last.identity.id, second.id);
  });
}
