import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';

class _EchoService implements TranslationService {
  @override
  String get id => 'echo';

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

/// A plain label must ride the same switch a DText does: it registers
/// itself, shows the translation the moment it arrives, and answers
/// to a page's own toggle.
void main() {
  late AppDatabase sqlite;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    controller = TranslationController(
      service: _EchoService(),
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: TranslationScope(controller: controller, child: child),
    ),
  );

  testWidgets('a label registers itself and shows its translation', (
    tester,
  ) async {
    controller.enable();
    await tester.pumpWidget(wrap(const TranslatableText('Canine')));
    await tester.pumpAndSettle();
    expect(find.text('translated:Canine'), findsOneWidget);
  });

  testWidgets('a label shows the original without a scope', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: TranslatableText('Canine')),
      ),
    );
    expect(find.text('Canine'), findsOneWidget);
  });

  testWidgets('a DText registers itself', (tester) async {
    controller.enable();
    await tester.pumpWidget(wrap(const DText('this is an english sentence')));
    await tester.pumpAndSettle();
    expect(
      find.text('translated:this is an english sentence', findRichText: true),
      findsOneWidget,
    );
    expect(controller.texts, contains('this is an english sentence'));
  });

  testWidgets("an editor's DText never registers", (tester) async {
    await tester.pumpWidget(
      wrap(const DText('this is an english sentence', translate: false)),
    );
    await tester.pumpAndSettle();
    expect(controller.texts, isNot(contains('this is an english sentence')));
    expect(
      find.text('this is an english sentence', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('a label answers to a page toggle', (tester) async {
    final page = TranslationPageController(controller: controller);
    await tester.pumpWidget(
      wrap(
        TranslationPageScope(
          controller: page,
          child: const TranslatableText('Canine'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await page.toggle();
    await tester.pumpAndSettle();
    expect(find.text('translated:Canine'), findsOneWidget);

    await page.toggle();
    await tester.pumpAndSettle();
    expect(find.text('Canine'), findsOneWidget);
    page.dispose();
  });
}
