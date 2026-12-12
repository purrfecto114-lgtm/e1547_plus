import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

/// The global switch and the page it governs, wired the way the real
/// app wires them: the settings flip runs through the holder's
/// listener into the controller, the pages sit under the holder's
/// scope, and a page that turned itself on carries its own override.
///
/// These reproduce the flows the rc.10 fix claimed (issue #41): a
/// reader flips the settings' switch off and every page that was
/// following it — and every page that had turned itself on — returns
/// to the original text on the spot.
void main() {
  late AppDatabase sqlite;
  late AppStorage storage;
  late Settings settings;
  TranslationController? controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    settings.translationEnabled.value = true;
    settings.language.value = 'zh';
    sqlite = AppDatabase(NativeDatabase.memory());
    storage = AppStorage(
      preferences: await SharedPreferences.getInstance(),
      temporaryFiles: '.',
      queryCache: CachedQuery.asNewInstance(),
      sqlite: sqlite,
    );
    // The engine never runs: the answers wait in the repository, so
    // the page shows them the moment it asks.
    final repository = TranslationRepository(database: sqlite);
    await repository.put(
      'google',
      'zh',
      'this is an english comment',
      '已翻译的评论',
    );
    await repository.put(
      'google',
      'zh',
      'this is an english description',
      '已翻译的简介',
    );
  });

  tearDown(() async {
    // The holder owns the controller: it disposes it with its own
    // state when the tree unmounts.
    controller = null;
    await sqlite.close();
  });

  Widget mountApp() => MultiProvider(
    providers: [
      Provider<Settings>.value(value: settings),
      Provider<AppStorage>.value(value: storage),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => TranslationHolder(child: child!),
      home: Builder(
        builder: (context) {
          // The page a reader is looking at when they flip the
          // settings: a page scope over the holder's own controller.
          controller ??= TranslationScope.read(context);
          return Scaffold(
            body: TranslationPageProvider(
              controller: TranslationScope.read(context),
              child: const Column(
                children: [
                  DText('this is an english description'),
                  DText(
                    'this is an english comment',
                    translationCategory: TranslationCategory.comment,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  testWidgets('the settings switch off returns the page to the original', (
    tester,
  ) async {
    await tester.pumpWidget(mountApp());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('已翻译', findRichText: true),
      findsNWidgets(2),
      reason: 'the page follows the global switch and shows both answers',
    );

    // The reader flips the settings' own switch — the exact write the
    // settings page performs.
    settings.translationEnabled.value = false;
    await tester.pumpAndSettle();

    expect(
      find.textContaining('已翻译', findRichText: true),
      findsNothing,
      reason: 'the global off left a translated part on the page',
    );
    expect(
      find.textContaining('this is an english comment', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('this is an english description', findRichText: true),
      findsOneWidget,
    );

    // And back on: the answers are still held, so the page shows them
    // the moment the switch returns.
    settings.translationEnabled.value = true;
    await tester.pumpAndSettle();
    expect(find.textContaining('已翻译', findRichText: true), findsNWidgets(2));
  });

  testWidgets('the settings switch off retires a self-translated page', (
    tester,
  ) async {
    // A reader behind a global off turns this page on by itself.
    settings.translationEnabled.value = false;
    await tester.pumpWidget(mountApp());
    await tester.pumpAndSettle();

    final page = TranslationPageScope.read(
      tester.element(find.byType(DText).first),
    );
    await page!.toggle();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('已翻译', findRichText: true),
      findsNWidgets(2),
      reason: 'the page translates on its own behind the global off',
    );

    // The settings turn the global switch on and then off again — the
    // reader's flow from the issue report.
    settings.translationEnabled.value = true;
    await tester.pumpAndSettle();
    settings.translationEnabled.value = false;
    await tester.pumpAndSettle();

    expect(
      find.textContaining('已翻译', findRichText: true),
      findsNothing,
      reason: 'the global off must retire the page\'s own translation',
    );
    expect(
      find.textContaining('this is an english comment', findRichText: true),
      findsOneWidget,
    );
  });
}
