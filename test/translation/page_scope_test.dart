import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeService implements TranslationService {
  @override
  String get id => 'fake';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async => TranslationResult(
    texts: [for (final text in request.texts) 'translated:$text'],
  );
}

/// The page's own switch must beat the global one in both directions:
/// a forced translation translates the page on its own while the
/// global switch stays off, and a forced original hides the
/// translations the global switch still holds.
void main() {
  late AppDatabase sqlite;
  late TranslationController controller;
  late TranslationPageController page;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    controller = TranslationController(
      service: _FakeService(),
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
    page = TranslationPageController(controller: controller);
  });

  tearDown(() async {
    page.dispose();
    controller.dispose();
    await sqlite.close();
  });

  test('follows the global switch while it has no override', () async {
    expect(page.showsTranslations, isFalse);
    await page.addTexts(['one first text']);
    await controller.translateAll(['one first text']);
    // The translations stay held, but the button answers what the
    // page shows, and behind a global off that is the original: a
    // button that read the page's cache claimed a history the reader
    // could not see (issue #41's double-tap switch).
    expect(page.showsTranslations, isFalse);
    controller.enable();
    expect(page.showsTranslations, isTrue);
  });

  test('a page part answers over the settings default beside a global off', () {
    // The global switch is off, so a part the page never touched
    // shows its original whatever the settings say. The page's own
    // part switches answer on their own — and behind the page's own
    // forced-on switch, the settings' defaults speak again.
    controller.categoryEnabledByDefault = (category) =>
        category != TranslationCategory.label;
    expect(page.categoryEnabled(TranslationCategory.label), isFalse);
    expect(page.categoryEnabled(TranslationCategory.description), isFalse);
    page.toggle();
    expect(page.categoryEnabled(TranslationCategory.description), isTrue);
    expect(page.categoryEnabled(TranslationCategory.label), isFalse);
    // The page flips its own label on: its verdict wins over the
    // settings' default.
    page.toggleCategory(TranslationCategory.label);
    expect(page.categoryEnabled(TranslationCategory.label), isTrue);
    // And back off again.
    page.toggleCategory(TranslationCategory.label);
    expect(page.categoryEnabled(TranslationCategory.label), isFalse);
  });

  test('a single toggle under a global off turns the page on', () async {
    await page.addTexts(['one first text']);
    await controller.translateAll(['one first text']);
    // The reader behind a global off taps the page's own switch once
    // and the page translates on its own: the button used to read the
    // page's cached history instead, answer "already on", and spend
    // the first tap flipping to a forced original nothing showed
    // (issue #41: the page stayed english after the reader turned it
    // on).
    await page.toggle();

    expect(page.showsTranslations, isTrue);
    expect(controller.enabled, isFalse);
    expect(
      controller.translated('one first text'),
      'translated:one first text',
    );

    await page.toggle();

    expect(page.forcedOriginal, isTrue);
    // The translations stay held, so a toggle back is instant.
    expect(controller.translated('one first text'), isNotNull);
  });

  test('a toggle back and forth keeps the translations', () async {
    await page.addTexts(['one first text']);
    // The seed lands before the switch turns on: the flip re-runs the
    // registered texts fire-and-forget, and the re-run holds the text
    // in flight, so a direct call after the flip would skip it and
    // the await would settle before any answer.
    await controller.translateAll(['one first text']);
    controller.enable();
    expect(controller.translated('one first text'), isNotNull);
    await page.toggle();
    await page.toggle();
    expect(page.showsTranslations, isTrue);
    expect(controller.enabled, isTrue);
  });

  test('a forced translation runs while the global stays off', () async {
    await page.addTexts(['one first text', 'two second text']);

    await page.toggle();

    expect(page.showsTranslations, isTrue);
    expect(controller.enabled, isFalse);
    expect(
      controller.translated('one first text'),
      'translated:one first text',
    );
    expect(
      controller.translated('two second text'),
      'translated:two second text',
    );
  });

  test('a global off returns a self-translating page to the global', () async {
    // A page the reader turned on translates on its own — but the
    // global switch turning off names the whole app, and a page stuck
    // in its own mode kept its translations on screen after the
    // reader flipped the global switch off (issue #41: the comments
    // stayed translated whatever the settings said).
    controller.categoryEnabledByDefault = (category) =>
        category != TranslationCategory.label;
    controller.enable();
    await page.addTexts(['one first text']);
    await controller.translateAll(['one first text']);
    await page.toggle();
    await page.toggle();
    // The page translates on its own now, over the global switch.
    page.toggleCategory(TranslationCategory.label);
    expect(page.showsTranslations, isTrue);
    expect(page.categoryEnabled(TranslationCategory.label), isTrue);

    controller.disable();

    expect(page.showsTranslations, isFalse);
    expect(page.categoryEnabled(TranslationCategory.description), isFalse);
    // The part the page turned on over the settings follows the
    // global off too — no part verdict may out-translate the
    // reader's own global "off".
    expect(page.categoryEnabled(TranslationCategory.label), isFalse);
    expect(page.forcedOriginal, isFalse);
    // The reset returns the page to a follower of the global switch,
    // not to a wipe: nothing here stays forced, and a reader who
    // turns the global switch back on finds the page translating
    // under the settings' own defaults again.
  });

  test('a global off keeps a forced original page forced', () async {
    // The reader turned this page off on its own; the global switch
    // coming off behind it changes nothing — both verdicts say
    // original.
    await page.addTexts(['one first text']);
    await page.toggle();
    await page.toggle();
    expect(page.forcedOriginal, isTrue);

    controller.enable();
    await controller.translateAll(['one first text']);
    controller.disable();

    expect(page.forcedOriginal, isTrue);
    expect(page.showsTranslations, isFalse);
  });

  test('texts that arrive after a forced translation follow it', () async {
    await page.toggle();

    await page.addTexts(['a late text']);

    expect(controller.translated('a late text'), 'translated:a late text');
  });

  test('a following page registers without translating', () async {
    await page.addTexts(['one first text']);
    expect(controller.texts, contains('one first text'));
    expect(controller.translated('one first text'), isNull);
  });

  test(
    'toggles cycle between forced original and forced translation',
    () async {
      await page.addTexts(['one first text']);
      await page.toggle();
      await page.toggle();
      // Still off after two toggles? No: back to following the global.
      expect(page.showsTranslations, isFalse);
      await page.toggle();
      expect(page.showsTranslations, isTrue);
    },
  );

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: TranslationScope(
        controller: controller,
        child: TranslationPageScope(controller: page, child: child),
      ),
    ),
  );

  testWidgets('DText shows the original under a forced original page', (
    tester,
  ) async {
    // The page translates on its own first: a forced translation
    // while the global switch stays off.
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const DText('one first text')));
    await page.toggle();
    await tester.pumpAndSettle();
    expect(
      find.text('translated:one first text', findRichText: true),
      findsOneWidget,
    );

    await page.toggle();
    await tester.pumpAndSettle();

    expect(find.text('one first text', findRichText: true), findsOneWidget);
    expect(
      find.text('translated:one first text', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('DText shows the page translation without the global switch', (
    tester,
  ) async {
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const DText('one first text')));

    await page.toggle();
    await tester.pumpAndSettle();

    expect(
      find.text('translated:one first text', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('an engine switch re-runs a self-translated page (issue #52)', (
    tester,
  ) async {
    // The page translates on its own while the global switch stays
    // off, and the reader switches the engine from the settings.
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const DText('one first text')));
    await page.toggle();
    await tester.pumpAndSettle();
    expect(
      find.text('translated:one first text', findRichText: true),
      findsOneWidget,
    );

    controller.setService(_OtherFakeService());
    await tester.pumpAndSettle();

    // The wipe reached this page's answers, and its own switch still
    // reads on — so the new engine's words must arrive on their own:
    // the reader should not have to tap the switch a second time.
    expect(page.showsTranslations, isTrue);
    expect(
      find.text('other:one first text', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('translated:one first text', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('a language change re-runs a self-translated page', (
    tester,
  ) async {
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const DText('one first text')));
    await page.toggle();
    await tester.pumpAndSettle();
    expect(
      find.text('translated:one first text', findRichText: true),
      findsOneWidget,
    );

    controller.setTargetLanguage('ja');
    await tester.pumpAndSettle();

    expect(page.showsTranslations, isTrue);
    expect(
      find.text('translated:one first text', findRichText: true),
      findsOneWidget,
    );
  });
}

class _OtherFakeService implements TranslationService {
  @override
  String get id => 'other';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async => TranslationResult(
    texts: [for (final text in request.texts) 'other:$text'],
  );
}
