import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

import '../../_support/harness.dart';

void main() {
  late FakeEnvironmentResources env;

  setUpAll(() async {
    await initializeTestApp();
  });

  setUp(() async {
    env = await FakeEnvironmentResources.start();
  });

  tearDown(() => env.dispose());

  /// Pumps the [FollowUnseenDot] with the real clock running, so the
  /// database query behind it can finish; the test binding's fake clock
  /// would leave the query's isolate round trip pending forever.
  Future<void> showDot(WidgetTester tester, {Color? color}) =>
      tester.runAsync(() async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [Provider<Client>.value(value: env.client)],
            child: MaterialApp(
              home: Scaffold(
                body: Center(
                  child: FollowUnseenDot(
                    color: color,
                    child: const Icon(Icons.person_add),
                  ),
                ),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });

  /// The dot's fill, so the color assertions read what the reader sees.
  Color? badgeColor(WidgetTester tester) {
    final Container badge = tester.widget<Container>(
      find.byKey(const Key('FollowUnseenDot/Badge')),
    );
    return (badge.decoration! as BoxDecoration).color;
  }

  displayTest('wears the dot while a follow counts unseen posts', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final follows = env.client.follows.repository;
      await follows.add(const FollowRequest(tags: 'canine'), env.identity.id);
      final follow = (await follows.getByTags('canine', env.identity.id))!;
      await follows.replace(follow.copyWith(unseen: (follow.unseen ?? 0) + 3));
    });

    await showDot(tester);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('FollowUnseenDot/Badge')), findsOneWidget);
  });

  displayTest('keeps the dot off while nothing is unseen', (tester) async {
    await tester.runAsync(() async {
      final follows = env.client.follows.repository;
      await follows.add(const FollowRequest(tags: 'canine'), env.identity.id);
    });

    await showDot(tester);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('FollowUnseenDot/Badge')), findsNothing);
  });

  displayTest('the unseen dot is yellow, not the update red', (tester) async {
    await tester.runAsync(() async {
      final follows = env.client.follows.repository;
      await follows.add(const FollowRequest(tags: 'canine'), env.identity.id);
      final follow = (await follows.getByTags('canine', env.identity.id))!;
      await follows.replace(follow.copyWith(unseen: (follow.unseen ?? 0) + 3));
    });

    await showDot(tester);
    await tester.pump(const Duration(milliseconds: 100));

    // The subscriptions' news keeps its own color: a red dot would read
    // as the update the about entry wears instead.
    expect(badgeColor(tester), Colors.amber);
  });

  displayTest('the update red outranks the unseen yellow', (tester) async {
    await tester.runAsync(() async {
      final follows = env.client.follows.repository;
      await follows.add(const FollowRequest(tags: 'canine'), env.identity.id);
      final follow = (await follows.getByTags('canine', env.identity.id))!;
      await follows.replace(follow.copyWith(unseen: (follow.unseen ?? 0) + 3));
    });

    // The drawer button passes the update's red when both news are
    // live: with both dotted, the button names the rarer one.
    await showDot(tester, color: Colors.red);
    await tester.pump(const Duration(milliseconds: 100));

    expect(badgeColor(tester), Colors.red);
  });

  displayTest('the drawer button opens the drawer', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [Provider<Client>.value(value: env.client)],
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                title: const Text('title'),
                // The leading slot the home page hands to the button.
                leading: const FollowUnseenDrawerButton(),
              ),
              drawer: const Drawer(child: Text('drawer content')),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    expect(find.text('drawer content'), findsNothing);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('drawer content'), findsOneWidget);
  });
}

/// The resources the badge needs: a client over a throwaway database.
class FakeEnvironmentResources {
  FakeEnvironmentResources._({
    required this.client,
    required this.identity,
    required this.traits,
    required this.sqlite,
  });

  final Client client;
  final Identity identity;
  final ValueNotifier<Traits> traits;
  final AppDatabase sqlite;

  static Future<FakeEnvironmentResources> start() async {
    SharedPreferences.setMockInitialValues({});
    final sqlite = AppDatabase(NativeDatabase.memory());
    final traits = ValueNotifier(
      const Traits(
        id: 1,
        userId: null,
        denylist: [],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    final identity = await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net', username: 'tester'));
    final client = Client(
      identity: identity,
      traits: traits,
      storage: AppStorage(
        preferences: await SharedPreferences.getInstance(),
        temporaryFiles: '.',
        // A one millisecond cache duration: the badge's query keeps a
        // deletion timer that must run out while the test still owns
        // the clock (displayTest pumps five seconds).
        queryCache: CachedQuery.asNewInstance()
          ..config(
            config: const GlobalQueryConfig(
              cacheDuration: Duration(milliseconds: 1),
            ),
          ),
        sqlite: sqlite,
      ),
    );
    // The fake clock would otherwise leave dio's timeout timers pending
    // on requests that are still in flight when the test ends.
    client.dio.options.connectTimeout = null;
    client.dio.options.receiveTimeout = null;
    return FakeEnvironmentResources._(
      client: client,
      identity: identity,
      traits: traits,
      sqlite: sqlite,
    );
  }

  Future<void> dispose() async {
    traits.dispose();
    await sqlite.close();
  }
}
