import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';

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
    }) async =>
      TranslationResult(
        texts: [for (final text in request.texts) 'translated:$text'],
      );
}

/// The toggle button rides on the post's own page scope: it answers a
/// tap with a translation of the page it sits on, without the global
/// switch, and its icon and tooltip say which way it flips.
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

  testWidgets('the button says what it does', (tester) async {
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const PostDetailTranslationFab()));

    expect(find.byIcon(Icons.subtitles_outlined), findsOneWidget);
    expect(find.byTooltip('Translate this post'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.subtitles_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Translate this post').last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Show original'), findsOneWidget);
    expect(
      controller.translated('one first text'),
      'translated:one first text',
    );
    expect(controller.enabled, isFalse);
  });

  testWidgets('the button flips back and forth', (tester) async {
    await page.addTexts(['one first text']);
    await tester.pumpWidget(wrap(const PostDetailTranslationFab()));

    await tester.tap(find.byIcon(Icons.subtitles_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Translate this post').last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.subtitles_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Translate this post').last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Translate this post'), findsOneWidget);
    // The translations stay held, so the way back is instant.
    expect(controller.translated('one first text'), isNotNull);
  });

  testWidgets('the button takes the theme color when it translates', (
    tester,
  ) async {
    await page.addTexts(['one first text']);
    late BuildContext captured;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            captured = context;
            return const PostDetailTranslationFab();
          },
        ),
      ),
    );

    final inactive = tester
        .widget<FloatingActionButton>(find.byType(FloatingActionButton))
        .foregroundColor;
    await tester.tap(find.byIcon(Icons.subtitles_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Translate this post').last);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    final active = tester
        .widget<FloatingActionButton>(find.byType(FloatingActionButton))
        .foregroundColor;

    expect(inactive, isNot(Theme.of(captured).colorScheme.primary));
    expect(active, Theme.of(captured).colorScheme.primary);
  });
}
