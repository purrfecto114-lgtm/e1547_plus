import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/markup/markup.dart';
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

  testWidgets('DText shows the translation when the scope has one', (
    tester,
  ) async {
    await controller.translateAll(['this is an english sentence']);
    await tester.pumpWidget(
      wrap(
        TranslationScope(
          controller: controller,
          child: const DText('this is an english sentence'),
        ),
      ),
    );
    expect(
      find.textContaining(
        'translated:this is an english sentence',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('DText shows the original without a scope', (tester) async {
    await tester.pumpWidget(wrap(const DText('this is an english sentence')));
    expect(
      find.textContaining('this is an english sentence', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('DText leaves the text alone when translate is false', (
    tester,
  ) async {
    await controller.translateAll(['this is an english sentence']);
    await tester.pumpWidget(
      wrap(
        TranslationScope(
          controller: controller,
          child: const DText('this is an english sentence', translate: false),
        ),
      ),
    );
    expect(
      find.textContaining('this is an english sentence', findRichText: true),
      findsOneWidget,
    );
  });
}
