import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

import '../../../_support/harness.dart';

/// The engine picker must offer every engine, and each engine must ask
/// for exactly its own fields: a DeepL reader must not wonder about an
/// endpoint, a bundled-engine reader must not see any field at all.
void main() {
  late Settings settings;

  setUpAll(() async {
    await initializeTestApp();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
  });

  Future<void> pumpSection(WidgetTester tester) async {
    // The section's engine area is gated behind the master switch; a
    // test that touches engines or part toggles flips it on first.
    settings.translationEnabled.value = true;
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TranslationSection()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the engine picker offers every engine', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.byIcon(Icons.dns_outlined));
    await tester.pumpAndSettle();

    // The picked engine's label sits in the tile's subtitle as well,
    // so the initial one shows twice: once in the subtitle, once in
    // the picker.
    expect(find.text('内置引擎'), findsWidgets);
    expect(find.text('DeepL'), findsOneWidget);
    expect(find.text('LibreTranslate'), findsOneWidget);
    expect(find.text('Gemini'), findsOneWidget);
    expect(find.text('Microsoft Translator'), findsOneWidget);
    expect(find.text('GLM（免费）'), findsOneWidget);
    expect(find.text('MyMemory（免费）'), findsOneWidget);
    expect(find.text('自有引擎（兼容 OpenAI）'), findsOneWidget);

    await tester.tap(find.text('DeepL'));
    await tester.pumpAndSettle();

    expect(settings.translationService.value, 'deepl');
  });

  testWidgets('each engine asks for its own fields', (tester) async {
    final cases = <(String, bool, bool, bool)>[
      // (service, endpoint, model, api key)
      ('google', false, false, false),
      ('deepl', false, false, true),
      ('libretranslate', true, false, true),
      ('gemini', false, true, true),
      ('microsoft', false, false, true),
      ('glm', false, false, true),
      // the keyless engine asks for nothing at all
      ('mymemory', false, false, false),
      ('openai-compatible', true, true, true),
    ];
    for (final (service, endpoint, model, apiKey) in cases) {
      settings.translationService.value = service;
      await pumpSection(tester);
      expect(
        find.text('端点'),
        endpoint ? findsOneWidget : findsNothing,
        reason: service,
      );
      expect(
        find.text('模型'),
        model ? findsOneWidget : findsNothing,
        reason: service,
      );
      expect(
        find.textContaining('API 密钥'),
        apiKey ? findsOneWidget : findsNothing,
        reason: service,
      );
    }
  });

  testWidgets('the subtitle names the picked engine', (tester) async {
    settings.translationService.value = 'deepl';
    await pumpSection(tester);
    expect(find.text('DeepL'), findsOneWidget);
  });

  testWidgets(
    'the master switch dims and locks everything below it while off',
    (tester) async {
      // The engine rows stay visible with the feature off — a reader
      // flipping through settings should still see what the feature
      // is — but nothing below the switch answers a tap, and the
      // whole area reads as inactive.
      settings.translationEnabled.value = false;
      await tester.pumpWidget(
        MultiProvider(
          providers: [Provider<Settings>.value(value: settings)],
          child: const MaterialApp(
            locale: Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: TranslationSection()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The part toggle is off and ignores taps.
      final descriptionTile = find.widgetWithText(SwitchListTile, '描述');
      expect(descriptionTile, findsOneWidget);
      final descriptionSwitch = tester.widget<SwitchListTile>(descriptionTile);
      expect(descriptionSwitch.onChanged, isNotNull);
      // The tile sits below the disclaimer in the list; bring it on
      // screen so the tap lands on it and not on whatever overlaps it.
      await tester.ensureVisible(descriptionTile);
      await tester.pump();
      await tester.tap(descriptionTile);
      await tester.pump();
      // The tap landed on the tile but the gate swallowed it: the
      // part keeps the value it started with.
      expect(settings.translationCategoryDescription.value, isTrue);

      // The engine picker tile ignores taps too.
      await tester.tap(find.byIcon(Icons.dns_outlined));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('DeepL'), findsNothing);

      // Turning the switch back on unlocks the area on the same frame
      // the switch itself lands on. The consent dialog is bypassed here:
      // this test is about the lock, the consent has its own below.
      settings.translationDisclaimerDismissed.value = true;
      await tester.tap(find.text('翻译帖子和评论'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(Icons.dns_outlined));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('DeepL'), findsOneWidget);
    },
  );

  testWidgets('the master switch asks for consent before enabling', (
    tester,
  ) async {
    settings.translationEnabled.value = false;
    settings.translationDisclaimerDismissed.value = false;
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TranslationSection()),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('翻译帖子和评论'));
    await tester.pump(const Duration(milliseconds: 300));
    // The consent dialog gates the switch before it turns on.
    expect(
      find.byKey(const ValueKey('translation-disclaimer-dialog')),
      findsOneWidget,
    );
    expect(settings.translationEnabled.value, isFalse);

    // "Don't show again" enables as well and remembers the choice.
    await tester.tap(
      find.byKey(const ValueKey('translation-disclaimer-dont-show')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(settings.translationEnabled.value, isTrue);
    expect(settings.translationDisclaimerDismissed.value, isTrue);

    // The remembered consent lets the next toggle pass without a dialog.
    settings.translationEnabled.value = false;
    // Let the switch render its off state before the next tap: a tap on
    // a stale-on switch asks to turn translation off, not on.
    await tester.pump();
    await tester.tap(find.text('翻译帖子和评论'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('translation-disclaimer-dialog')),
      findsNothing,
    );
    expect(settings.translationEnabled.value, isTrue);
  });

  testWidgets('the machine translation disclaimer is shown', (tester) async {
    settings.translationEnabled.value = true;
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: const MaterialApp(
          locale: Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TranslationSection()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('翻译由机器生成'), findsOneWidget);
  });

  Future<void> enterEndpoint(WidgetTester tester, String value) async {
    await tester.enterText(find.widgetWithText(TextField, '端点'), value);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('a plain http endpoint off the loopback asks first', (
    tester,
  ) async {
    settings.translationService.value = 'openai-compatible';
    settings.translationEndpoint.value =
        'http://localhost:11434/v1/chat/completions';
    await pumpSection(tester);

    await enterEndpoint(tester, 'http://example.com/v1/chat/completions');

    expect(
      find.byKey(const ValueKey('translation-endpoint-insecure-dialog')),
      findsOneWidget,
    );
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(
      settings.translationEndpoint.value,
      'http://localhost:11434/v1/chat/completions',
    );
  });

  testWidgets('a confirmed plain http endpoint saves', (tester) async {
    settings.translationService.value = 'openai-compatible';
    settings.translationEndpoint.value =
        'http://localhost:11434/v1/chat/completions';
    await pumpSection(tester);

    await enterEndpoint(tester, 'http://example.com/v1/chat/completions');
    await tester.tap(find.text('继续'));
    await tester.pumpAndSettle();

    expect(
      settings.translationEndpoint.value,
      'http://example.com/v1/chat/completions',
    );
  });

  testWidgets('a loopback endpoint saves without asking', (tester) async {
    settings.translationService.value = 'libretranslate';
    settings.translationEndpoint.value = 'http://localhost:5000/translate';
    await pumpSection(tester);

    await enterEndpoint(tester, 'http://localhost:5001/translate');

    expect(
      find.byKey(const ValueKey('translation-endpoint-insecure-dialog')),
      findsNothing,
    );
    expect(
      settings.translationEndpoint.value,
      'http://localhost:5001/translate',
    );
  });
}
