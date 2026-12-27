import 'package:cached_query/cached_query.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/harness.dart';

/// The comment list answers the denylist master switch the same way
/// the post lists do: off, a denylisted user's comments stay on
/// screen, and flipping the switch re-runs the open list.
void main() {
  late Client client;
  late ValueNotifier<Traits> traits;
  late Settings settings;
  late AppDatabase sqlite;

  setUpAll(() async {
    await initializeTestApp();
    sqlite = AppDatabase(NativeDatabase.memory());
  });

  tearDownAll(() => sqlite.close());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    traits = ValueNotifier(
      const Traits(
        id: 1,
        userId: null,
        denylist: ['user:5'],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    client = Client(
      identity: const Identity(
        id: 1,
        host: 'e621.net',
        username: null,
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
    client.dio.options.connectTimeout = null;
    client.dio.options.receiveTimeout = null;
  });

  tearDown(() => traits.dispose());

  final Comment deniedComment = Comment(
    id: 1,
    postId: 1,
    body: 'a denylisted author',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    creatorId: 5,
    creatorName: 'blocked',
    score: 0,
    vote: null,
    warning: null,
    hidden: false,
  );

  final Comment allowedComment = Comment(
    id: 2,
    postId: 1,
    body: 'an ordinary author',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    creatorId: 6,
    creatorName: 'ordinary',
    score: 0,
    vote: null,
    warning: null,
    hidden: false,
  );

  test('the master switch frees the comment list', () {
    final filter = CommentFilter(client, settings: settings);
    addTearDown(filter.dispose);
    expect(filter.filter(deniedComment), isFalse);
    expect(filter.filter(allowedComment), isTrue);

    settings.denylistEnabled.value = false;
    expect(filter.filter(deniedComment), isTrue);
    expect(filter.filter(allowedComment), isTrue);
  });

  test('a filter without settings keeps enforcing the denylist', () {
    final filter = CommentFilter(client);
    addTearDown(filter.dispose);
    expect(filter.filter(deniedComment), isFalse);
  });

  test('flipping the switch invalidates the tracked verdicts', () {
    final filter = CommentFilter(client, settings: settings);
    addTearDown(filter.dispose);
    expect(filter.generation, 0);
    settings.denylistEnabled.value = false;
    expect(filter.generation, 1);
    settings.denylistEnabled.value = true;
    expect(filter.generation, 2);
  });
}
