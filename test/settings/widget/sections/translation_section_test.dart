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
}
