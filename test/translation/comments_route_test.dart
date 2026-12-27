import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/traits/traits.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

import '../_support/client.dart';
import '../_support/fake_e621.dart';
import '../_support/harness.dart';

/// The comments route of the real app, wired the way the real app
/// wires it: the holder above the navigator, a fake client serving
/// the comments, and a seeded engine answering their bodies without a
/// network. This reproduces the reader's flow from issue #41: a
/// comments page shows its translations, the reader flips the
/// settings' switch, and the page must answer.
void main() {
  late AppDatabase sqlite;
  late FakeE621 fake;
  late Settings settings;

  setUpAll(() => initializeTestApp());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    settings.translationEnabled.value = true;
    settings.language.value = 'zh';
    sqlite = AppDatabase(NativeDatabase.memory());
    fake = await FakeE621.start();
    // The engine never runs: the answer waits in the repository, so
    // the page shows it the moment it asks.
    final repository = TranslationRepository(database: sqlite);
    for (final body in [
      'Recorded text with "a link":/posts/1000.',
      'Reply text with [quote]user[/quote] inside.',
    ]) {
      await repository.put('google', 'zh', body, '已翻译的评论');
    }
  });

  tearDown(() async {
    await fake.stop();
    await sqlite.close();
  });

  Future<void> pumpCommentsPage(
    WidgetTester tester, {
    TranslationPageController? pageController,
    Widget? home,
  }) async {
    final client = Client(
      identity: Identity(id: 1, host: fake.url, username: null, headers: null),
      traits: ValueNotifier(
        const Traits(
          id: 1,
          userId: null,
          denylist: [],
          homeTags: '',
          avatar: null,
          perPage: null,
        ),
      ),
      storage: AppStorage(
        preferences: await SharedPreferences.getInstance(),
        temporaryFiles: '.',
        queryCache: CachedQuery.asNewInstance()
          ..config(
            config: const GlobalQueryConfig(
              cacheDuration: Duration(milliseconds: 1),
            ),
          ),
        sqlite: sqlite,
      ),
    );
    tuneTestClientDio(client);
    // The comments route and the translation run both speak to servers
    // through real time: the comments come from the fake, the answers
    // from the seeded cache behind one sqlite hop. runAsync lets those
    // round-trips land while the page settles.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Client>.value(value: client),
            Provider<Settings>.value(value: settings),
            Provider<AppStorage>.value(value: client.storage),
          ],
          child: MaterialApp(
            localizationsDelegates: testLocalizations,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => TranslationHolder(child: child!),
            home: home ?? const PostCommentsPage(postId: 1084),
          ),
        ),
      );
      for (var i = 0; i < 4; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pump(const Duration(milliseconds: 100));
  }

  displayTest('the comments route follows the global switch off', (
    tester,
  ) async {
    await pumpCommentsPage(tester);
    expect(
      find.textContaining('已翻译的评论', findRichText: true),
      findsWidgets,
      reason: 'the comments arrived and the engine answered',
    );

    // The exact write the settings page performs.
    settings.translationEnabled.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('已翻译的评论', findRichText: true),
      findsNothing,
      reason: 'the global off left a translated comment on the page',
    );
    expect(
      find.textContaining('Recorded text with', findRichText: true),
      findsWidgets,
      reason: 'the original bodies are back',
    );
  });

  displayTest('the settings category switch off returns the comments', (
    tester,
  ) async {
    await pumpCommentsPage(tester);
    expect(find.textContaining('已翻译的评论', findRichText: true), findsWidgets);

    // The exact write the settings page performs for the comment part.
    settings.translationCategoryComment.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('已翻译的评论', findRichText: true),
      findsNothing,
      reason: 'the category off left a translated comment on the page',
    );
    expect(
      find.textContaining('Recorded text with', findRichText: true),
      findsWidgets,
    );
  });

  displayTest('the global switch on translates the comments already shown', (
    tester,
  ) async {
    // The reader opens the page behind a global off, then turns the
    // switch on from the settings — the reverse flow from the issue.
    // The flip refetches every registered text, the comment skeleton's
    // ghost bodies included — no seed can cover those. An engine with
    // an empty endpoint answers the misses synchronously with an
    // error instead of a real request, so the refetch cannot leave a
    // pending connect-timeout timer behind.
    settings.translationService.value = 'libretranslate';
    await TranslationRepository(database: sqlite).put(
      'libretranslate:invalid',
      'zh',
      'Recorded text with "a link":/posts/1000.',
      '已翻译的评论',
    );
    settings.translationEnabled.value = false;
    await pumpCommentsPage(tester);
    expect(
      find.textContaining('Recorded text with', findRichText: true),
      findsWidgets,
      reason: 'the originals are showing behind the global off',
    );

    settings.translationEnabled.value = true;
    // The refetch reads the seeded answers through sqlite's own
    // isolate: the round-trip needs real time, the same way the
    // mount's own answers did.
    await tester.runAsync(() async {
      for (var i = 0; i < 4; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('已翻译的评论', findRichText: true),
      findsWidgets,
      reason: 'the switch on never translated the comments it held',
    );
  });

  displayTest('an engine switch re-translates a self-translated page', (
    tester,
  ) async {
    // The reader runs behind a global off, turns this page's own
    // translation on, then picks another engine in the settings: the
    // page's answers were wiped for the new engine, and nothing but a
    // page re-toggle would bring any back (issue #52).
    settings.translationEnabled.value = false;
    final repository = TranslationRepository(database: sqlite);
    for (final body in [
      'Recorded text with "a link":/posts/1000.',
      'Reply text with [quote]user[/quote] inside.',
    ]) {
      await repository.put('google', 'zh', body, '谷歌的评论');
      await repository.put('mymemory', 'zh', body, '记忆的评论');
    }
    TranslationPageController? pageController;
    final home = Builder(
      builder: (context) {
        pageController ??= TranslationPageController(
          controller: TranslationScope.read(context),
        );
        return PostCommentsPage(postId: 1084, pageController: pageController);
      },
    );
    await pumpCommentsPage(tester, home: home);
    expect(
      find.textContaining('Recorded text with', findRichText: true),
      findsWidgets,
      reason: 'the global off leaves the originals showing',
    );

    // The toggle runs its own translation run, and the run reads the
    // seeded answers through sqlite's own isolate: the round-trip
    // needs real time.
    await tester.runAsync(() async {
      await pageController!.toggle();
    });
    await tester.pump();
    expect(
      find.textContaining('谷歌的评论', findRichText: true),
      findsWidgets,
      reason: 'the page translates on its own behind the global off',
    );

    // The exact write the settings page performs for the engine.
    settings.translationService.value = 'mymemory';
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() async {
      for (var i = 0; i < 3; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.textContaining('记忆的评论', findRichText: true),
      findsWidgets,
      reason:
          'the engine switch left the self-translated page on its '
          'originals with its switch still on',
    );
  });

  displayTest('the comments route follows its own page switch off', (
    tester,
  ) async {
    // The page's own controller must sit on the holder's real one:
    // a null one leaves its comments forever untranslated.
    TranslationPageController? pageController;
    final home = Builder(
      builder: (context) {
        pageController ??= TranslationPageController(
          controller: TranslationScope.read(context),
        );
        return PostCommentsPage(postId: 1084, pageController: pageController);
      },
    );
    await pumpCommentsPage(tester, home: home);
    expect(find.textContaining('已翻译的评论', findRichText: true), findsWidgets);

    await pageController!.toggle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('已翻译的评论', findRichText: true),
      findsNothing,
      reason: 'the page switch off left a translated comment on the page',
    );
    expect(
      find.textContaining('Recorded text with', findRichText: true),
      findsWidgets,
    );
  });
}
