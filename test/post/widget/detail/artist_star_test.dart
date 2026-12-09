import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/post/widget/detail/widget/artist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../_support/environment.dart';
import '../../../_support/harness.dart';
import '../../../_support/posts.dart';

Future<void> main() async {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());

  tearDown(() => env.dispose());

  Post postWithArtist(String artist) => samplePost(
    id: 1,
    tags: {
      'artist': [artist],
    },
  );

  Widget artistName(Post post) => MaterialApp(
    key: UniqueKey(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Provider<Client>.value(
        value: env.client,
        child: ArtistName(post: post),
      ),
    ),
  );

  displayTest('a followed artist wears a star beside its name', (tester) async {
    await tester.runAsync(
      () => env.client.follows.create(
        tags: 'someartist',
        type: FollowType.update,
      ),
    );
    await tester.runAsync(
      () => tester.pumpWidget(artistName(postWithArtist('someartist'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byIcon(Icons.star), findsOneWidget);
  });

  displayTest('an unfollowed artist wears none', (tester) async {
    await tester.pumpWidget(artistName(postWithArtist('otherartist')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byIcon(Icons.star), findsNothing);
  });

  displayTest('unfollowing drops the star on the next build', (tester) async {
    await tester.runAsync(
      () => env.client.follows.create(
        tags: 'someartist',
        type: FollowType.update,
      ),
    );
    await tester.runAsync(
      () => tester.pumpWidget(artistName(postWithArtist('someartist'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byIcon(Icons.star), findsOneWidget);
    // Writes through drift's stream fan-out need the real event loop the
    // fake clock starves them of, the same way the follow connector test
    // wraps its own writes.
    await tester.runAsync(() async {
      final follow = await env.client.follows.getByTags(tags: 'someartist');
      await env.client.follows.delete(follow!.id);
    });
    await tester.runAsync(
      () => tester.pumpWidget(artistName(postWithArtist('someartist'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byIcon(Icons.star), findsNothing);
  });
}
