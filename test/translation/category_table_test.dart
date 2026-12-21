import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every text with a translated: prefix.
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
    addTearDown(page.dispose);
    addTearDown(controller.dispose);
  });
  tearDown(() => sqlite.close());

  /// The priority table of one part's translation verdict.
  ///
  /// 1. the page's own main switch off — every part shows the original,
  ///    whatever the global switch, the part verdicts or the settings say;
  /// 2. the part's own off verdict — original, whatever else says;
  /// 3. the part's own on verdict — translated, whatever else says;
  /// 4. behind no page override, the global switch off — original;
  /// 5. otherwise the settings' default for the part.
  bool table({
    required bool? pageOverride,
    required bool globalEnabled,
    required bool? partOverride,
    required bool settingsDefault,
  }) {
    if (pageOverride == false) return false;
    if (partOverride == false) return false;
    if (partOverride == true) return true;
    if (pageOverride == null && !globalEnabled) return false;
    return settingsDefault;
  }

  test('the page verdict table', () {
    const category = TranslationCategory.comment;
    for (final globalEnabled in [true, false]) {
      for (final pageOverride in [null, true, false]) {
        for (final partOverride in [null, true, false]) {
          for (final settingsDefault in [true, false]) {
            controller.categoryEnabledByDefault = (category) => settingsDefault;
            controller.debugSetEnabled(globalEnabled);
            page.debugSetOverride(pageOverride);
            page.debugSetPart(category, partOverride);

            expect(
              page.categoryEnabled(category),
              table(
                pageOverride: pageOverride,
                globalEnabled: globalEnabled,
                partOverride: partOverride,
                settingsDefault: settingsDefault,
              ),
              reason:
                  'override=$pageOverride global=$globalEnabled '
                  'part=$partOverride default=$settingsDefault',
            );
          }
        }
      }
    }
  });

  test(
    'part-only override fetches late texts while global switch is off',
    () async {
      controller.debugSetEnabled(false);
      page.debugSetOverride(null);
      page.debugSetPart(TranslationCategory.comment, true);

      await page.addTexts(['Such an adorable Ankha!!!']);

      expect(
        controller.translated('Such an adorable Ankha!!!'),
        'translated:Such an adorable Ankha!!!',
      );
    },
  );
}
