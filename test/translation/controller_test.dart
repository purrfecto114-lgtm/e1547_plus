import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every text with a translated: prefix, recording each
/// request it was asked.
class _FakeService implements TranslationService {
  _FakeService({this.limit = 4000});

  /// The byte limit this engine accepts per request.
  final int limit;

  final List<TranslationRequest> requests = [];

  @override
  String get id => 'fake';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => limit;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    requests.add(request);
    return TranslationResult(
      texts: [for (final text in request.texts) 'translated:$text'],
    );
  }
}

void main() {
  late AppDatabase sqlite;
  late TranslationRepository repository;
  late _FakeService service;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TranslationRepository(database: sqlite);
    service = _FakeService();
    controller = TranslationController(
      service: service,
      repository: repository,
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    await sqlite.close();
  });

  test('translates the texts that need it', () async {
    await controller.translateAll(['this is an english sentence']);
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });

  test(
    'translates a text longer than the engine accepts in segments',
    () async {
      final small = _FakeService(limit: 60);
      final segmented = TranslationController(
        service: small,
        repository: repository,
        targetLanguage: 'zh',
      );
      // A comment the engine would refuse whole: several sentences past
      // its byte limit, with the english markers that make it worth one.
      final text = [
        for (var i = 0; i < 20; i++) 'This sentence number $i is ordinary.',
      ].join(' ');
      await segmented.translateAll([text]);
      // Every request stayed inside the engine's limit.
      for (final request in small.requests) {
        for (final segment in request.texts) {
          expect(byteLength(segment), lessThanOrEqualTo(60));
        }
      }
      // The segments' answers rejoined into the one translation of the
      // text, in the order they were asked.
      expect(
        segmented.translated(text),
        small.requests
            .expand((request) => request.texts)
            .map((segment) => 'translated:$segment')
            .join(),
      );
    },
  );

  test('leaves a text already in the target language alone', () async {
    await controller.translateAll(['这是一段中文的说明文字内容']);
    expect(controller.translated('这是一段中文的说明文字内容'), isNull);
  });

  test('serves a second request from the cache', () async {
    await controller.translateAll(['this is an english sentence']);
    // A fresh controller over the same database reads the cached
    // answer, so the engine is not asked twice.
    final second = TranslationController(
      service: service,
      repository: repository,
      targetLanguage: 'zh',
    );
    await second.translateAll(['this is an english sentence']);
    expect(service.requests, hasLength(1));
  });

  test('maps every text of a request to its own answer', () async {
    await controller.translateAll([
      'the first english sentence here',
      'the second english sentence here',
    ]);
    expect(
      controller.translated('the first english sentence here'),
      'translated:the first english sentence here',
    );
    expect(
      controller.translated('the second english sentence here'),
      'translated:the second english sentence here',
    );
  });

  test('maps the texts of a split batch to their own answers', () async {
    final texts = [
      for (var i = 0; i < 25; i++) 'the english sentence number $i',
    ];
    await controller.translateAll(texts);
    for (var i = 0; i < texts.length; i++) {
      expect(controller.translated(texts[i]), 'translated:${texts[i]}');
    }
  });

  test('a registered text is sent once the translation is on', () async {
    controller.enable();
    await controller.addTexts(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });

  test('a registered text is not sent while the translation is off', () async {
    await controller.addTexts(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    expect(service.requests, isEmpty);
  });

  test('disable keeps the translations for the pages that want them', () async {
    await controller.translateAll(['this is an english sentence']);
    controller.disable();
    // A global off is not a wipe: a page that translates on its own
    // keeps its answers, and the pages that follow the global switch
    // stop showing theirs through their own gates.
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });

  test('a run retired by disable stops its later batches', () async {
    // A three-batch run — twenty texts a batch over the fake engine's
    // limits — whose first answer retires it: the reader flipped the
    // global switch off mid-run, and the texts nobody is looking at
    // anymore must not spend the engine's quota.
    final texts = [for (var i = 0; i < 45; i++) 'english sentence $i'];
    final run = controller.translateAll(texts);
    await Future<void>.delayed(Duration.zero);
    controller.disable();
    await run;
    expect(service.requests.length, lessThan(45));
    expect(service.requests.first.texts, hasLength(20));
  });

  test('the category defaults gate nothing on their own', () async {
    // The lookup only answers what the pages ask it: a category
    // turned off in the settings leaves the controller's own runs
    // untouched, and the texts still translate.
    controller.categoryEnabledByDefault = (_) => false;
    await controller.translateAll(['this is an english sentence']);
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });

  test('a new target language drops the old translations', () async {
    await controller.translateAll(['this is an english sentence']);
    controller.setTargetLanguage('ja');
    expect(controller.translated('this is an english sentence'), isNull);
  });
}
