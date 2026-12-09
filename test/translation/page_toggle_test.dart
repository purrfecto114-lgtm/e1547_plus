import 'package:drift/native.dart';
import 'package:dio/dio.dart';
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

/// The page's own switch answers for every part of the page it wraps:
/// a reader who flips it off sees the description AND the comments in
/// their original language again, not just the part the switch
/// happened to sit next to.
void main() {
  late AppDatabase sqlite;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    controller = TranslationController(
      service: _FakeService(),
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
    controller.enable();
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('the page switch off returns the comments to the original too', (
    tester,
  ) async {
    await controller.translateAll([
      'this is an english description',
      'this is an english comment',
    ]);
    // The page: one description, one comment body — both register
    // with the page's controller, the comment under its own category.
    await tester.pumpWidget(
      wrap(
        TranslationPageProvider(
          controller: controller,
          child: TranslationScope(
            controller: controller,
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
        ),
      ),
    );
    expect(
      find.textContaining('translated:', findRichText: true),
      findsNWidgets(2),
      reason: 'both parts must translate under the global switch',
    );

    // The reader flips the page's own switch off: everything the
    // page shows goes back to the original, the comments included.
    final page = TranslationPageScope.read(
      tester.element(find.byType(DText).first),
    );
    await page!.toggle();
    await tester.pump();

    expect(
      find.textContaining('translated:', findRichText: true),
      findsNothing,
      reason: 'the page switch off left a translated part behind',
    );
    expect(
      find.textContaining('this is an english description', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('this is an english comment', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the page switch off turns the part switches off with it', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        TranslationPageProvider(
          controller: controller,
          child: TranslationScope(
            controller: controller,
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    final element = tester.element(find.byType(SizedBox));
    final page = TranslationPageScope.read(element);
    // Under the global switch every part follows the settings'
    // defaults, which the test controller leaves all on.
    expect(page!.categoryEnabled(TranslationCategory.description), isTrue);
    expect(page.categoryEnabled(TranslationCategory.comment), isTrue);
    expect(page.categoryEnabled(TranslationCategory.label), isTrue);

    // The reader flips the page's main switch off: every part switch
    // reads off with it, so the menu does not tell them a part is
    // still translating on a page showing the original.
    await page.toggle();
    expect(page.forcedOriginal, isTrue);
    expect(page.categoryEnabled(TranslationCategory.description), isFalse);
    expect(page.categoryEnabled(TranslationCategory.comment), isFalse);
    expect(page.categoryEnabled(TranslationCategory.label), isFalse);
  });

  testWidgets(
    'the comments page a post pushes follows the post page switch off',
    (tester) async {
      await controller.translateAll(['this is an english comment']);
      // The detail page's own scope, wrapping the entry that pushes
      // the standalone comments route.
      late BuildContext pageContext;
      await tester.pumpWidget(
        wrap(
          TranslationPageProvider(
            controller: controller,
            child: TranslationScope(
              controller: controller,
              child: Builder(
                builder: (context) {
                  pageContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );

      // The reader flips the post page's switch off, then opens the
      // comments page from it: the comments route must follow the
      // post page's verdict, not the global switch.
      final page = TranslationPageScope.read(pageContext);
      await page!.toggle();
      expect(page.forcedOriginal, isTrue);

      await tester.pumpWidget(
        wrap(
          TranslationPageScope(
            controller: page,
            child: TranslationScope(
              controller: controller,
              child: const DText(
                'this is an english comment',
                translationCategory: TranslationCategory.comment,
              ),
            ),
          ),
        ),
      );
      expect(
        find.textContaining('translated:', findRichText: true),
        findsNothing,
        reason: 'the comments page ignored the post page switch off',
      );
      expect(
        find.textContaining('this is an english comment', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'the page switch off returns the tag labels to the original too',
    (tester) async {
      await controller.translateAll(['this is an english tag label']);
      await tester.pumpWidget(
        wrap(
          TranslationPageProvider(
            controller: controller,
            child: TranslationScope(
              controller: controller,
              child: const TranslatableText('this is an english tag label'),
            ),
          ),
        ),
      );
      expect(
        find.text('translated:this is an english tag label'),
        findsOneWidget,
        reason: 'the label translates under the global switch',
      );

      // The reader flips the page's main switch off. The page shows the
      // original — every part of it, the labels the comments ride next
      // to included.
      final page = TranslationPageScope.read(
        tester.element(find.byType(TranslatableText)),
      );
      await page!.toggle();
      await tester.pump();

      expect(
        find.text('translated:this is an english tag label'),
        findsNothing,
        reason: 'the page switch off left a translated label behind',
      );
      expect(find.text('this is an english tag label'), findsOneWidget);
    },
  );
}
