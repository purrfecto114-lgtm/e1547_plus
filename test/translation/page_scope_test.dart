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

  test('a forced original beats the global switch', () async {
    await page.addTexts(['one first text']);
    await controller.translateAll(['one first text']);
    expect(page.forcedOriginal, isFalse);

    await page.toggle();

    expect(page.forcedOriginal, isTrue);
    expect(page.showsTranslations, isFalse);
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
}
