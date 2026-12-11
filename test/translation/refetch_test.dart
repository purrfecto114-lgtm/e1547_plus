import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingService implements TranslationService {
  _CountingService(this.id, this.key);

  @override
  final String id;
  final String key;
  int calls = 0;

  @override
  String get cacheKey => key;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    calls++;
    return TranslationResult(
      texts: [
        for (final text in request.texts) '$id:${request.targetLanguage}:$text',
      ],
    );
  }
}

/// A configuration change must re-run what the pages still show: the
/// texts already registered when the switch, the language or the
/// engine changed, because a page that already showed them re-registers
/// nothing fresh — and its readers are left holding originals until the
/// route is opened again (issue #41).
void main() {
  late AppDatabase sqlite;
  late _CountingService first;
  late _CountingService second;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    first = _CountingService('first', 'first');
    second = _CountingService('second', 'second');
    controller = TranslationController(
      service: first,
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  Widget host() => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: TranslationPageProvider(
        controller: controller,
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

  testWidgets(
    'a disabled switch that turns on translates the texts already registered',
    (tester) async {
      // The page shows its comment while the global switch is off.
      await tester.pumpWidget(host());
      await tester.pump();
      expect(
        find.textContaining('this is an english comment', findRichText: true),
        findsOneWidget,
      );

      // The reader turns the global switch on. The page rebuilds, the
      // comment re-registers — and already registered texts is not fresh,
      // so the registration alone must not be the end of it.
      controller.enable();
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'first:zh:this is an english comment',
          findRichText: true,
        ),
        findsOneWidget,
        reason: 'the switch turning on never re-ran the registered text',
      );
    },
  );

  testWidgets('an engine change re-translates the texts already registered', (
    tester,
  ) async {
    controller.enable();
    await controller.translateAll(['this is an english comment']);
    await tester.pumpWidget(host());
    await tester.pump();
    expect(
      find.textContaining(
        'first:zh:this is an english comment',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // The reader picks another engine in the settings.
    controller.setService(second);
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'second:zh:this is an english comment',
        findRichText: true,
      ),
      findsOneWidget,
      reason: 'the engine change never re-ran the registered text',
    );
    expect(second.calls, greaterThan(0));
  });

  testWidgets('a language change re-translates the texts already registered', (
    tester,
  ) async {
    controller.enable();
    await controller.translateAll(['this is an english comment']);
    await tester.pumpWidget(host());
    await tester.pump();
    expect(
      find.textContaining(
        'first:zh:this is an english comment',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // The reader switches the app's language.
    controller.setTargetLanguage('de');
    await tester.pumpAndSettle();

    expect(
      find.textContaining('first:zh:', findRichText: true),
      findsNothing,
      reason: 'the language change left the old language on screen',
    );
    expect(
      find.textContaining(
        'first:de:this is an english comment',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('turning the switch off returns the comments to the original', (
    tester,
  ) async {
    controller.enable();
    await controller.translateAll(['this is an english comment']);
    await tester.pumpWidget(host());
    await tester.pump();
    expect(
      find.textContaining(
        'first:zh:this is an english comment',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // The reader turns the global switch off.
    controller.disable();
    await tester.pumpAndSettle();

    expect(
      find.textContaining('first:', findRichText: true),
      findsNothing,
      reason: 'the switch off left a translation on screen',
    );
    expect(
      find.textContaining('this is an english comment', findRichText: true),
      findsOneWidget,
    );
  });
}
