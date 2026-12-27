import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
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

/// The page's own registration of a late text: the call happens while
/// a widget builds, and its run must answer for that.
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

  test(
    'a late text defers its run off the call and lands translated',
    () async {
      await page.toggle();
      // The registration happens while a widget builds: the run must
      // not leave synchronously — its first notify would mark the scope
      // (an ancestor of the building element) dirty mid-build, which
      // flutter rejects.
      final done = page.addTexts(['the comment that arrived after the toggle']);
      expect(controller.translating, isFalse);
      // The text joins the controller's registry: a later engine or
      // language wipe refetches it instead of stranding it on its
      // original.
      expect(
        controller.texts,
        contains('the comment that arrived after the toggle'),
      );
      await done;
      expect(
        controller.translated('the comment that arrived after the toggle'),
        'translated:the comment that arrived after the toggle',
      );
    },
  );
}
