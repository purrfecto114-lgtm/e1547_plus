import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// A service that answers an empty string for the texts it cannot
/// translate — what the google endpoints answer for emoji runs — and
/// records every request it was asked.
class _EmptyAnswerService implements TranslationService {
  final List<List<String>> requests = [];

  @override
  String get id => 'empty';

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
  }) async {
    requests.add(request.texts);
    return TranslationResult(
      texts: [
        for (final text in request.texts)
          if (text == '👌') '' else 'translated:$text',
      ],
    );
  }
}

/// A service that refuses every request, recording them.
class _RefusingService implements TranslationService {
  _RefusingService({required this.maxTexts});

  final int maxTexts;
  final List<List<String>> requests = [];

  @override
  String get id => 'refusing';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => maxTexts;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    requests.add(request.texts);
    throw const TranslationException('refused');
  }
}

/// A service whose requests hang until told to answer, one batch at a
/// time: a byte limit small enough that each text is its own batch.
class _HangingBatchesService implements TranslationService {
  final List<List<String>> requests = [];
  final List<Completer<TranslationResult>> _pending = [];

  @override
  String get id => 'hanging-batches';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 10;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) {
    requests.add(request.texts);
    final completer = Completer<TranslationResult>();
    _pending.add(completer);
    return completer.future;
  }

  void answerAll() {
    for (final completer in _pending) {
      if (!completer.isCompleted) {
        completer.complete(const TranslationResult(texts: ['translated']));
      }
    }
    _pending.clear();
  }
}

/// The empty answers the engines sometimes send (issue #57): nothing
/// about them may reach the screen, and nothing about them may stay in
/// the cache — a reader who still carries such rows heals it by
/// opening the page again.
void main() {
  late AppDatabase sqlite;
  late TranslationRepository repository;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TranslationRepository(database: sqlite);
    controller = TranslationController(
      service: _EmptyAnswerService(),
      repository: repository,
      targetLanguage: 'zh',
    );
    controller.enable();
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  test('an empty answer persists nothing and keeps the original', () async {
    await controller.translateAll(['a nice drawing', '👌']);
    expect(
      controller.translated('a nice drawing'),
      'translated:a nice drawing',
    );
    // The emoji came back empty: nothing is served and nothing is
    // stored — the screen keeps the original.
    expect(controller.translated('👌'), isNull);
    expect(await repository.get('empty', 'zh', '👌'), isNull);
  });

  test('a blank row in the cache is re-asked and healed', () async {
    await repository.put('empty', 'zh', 'healed', '');
    await controller.translateAll(['healed']);
    expect(_serviceRequestsOf(controller), [
      ['healed'],
    ]);
    expect(await repository.get('empty', 'zh', 'healed'), 'translated:healed');
    expect(controller.translated('healed'), 'translated:healed');
  });

  group('needsTranslation tells the two han scripts apart', () {
    test('simplified text translates for a traditional reader', () {
      expect(
        needsTranslation('他们都说这个设定很简单很不错', targetLanguage: 'zh_Hant'),
        isTrue,
      );
      expect(needsTranslation('他们都说这个设定很简单很不错', targetLanguage: 'zh'), isFalse);
    });

    test('traditional text translates for a simplified reader', () {
      expect(needsTranslation('他們都說這個設定很簡單很不錯', targetLanguage: 'zh'), isTrue);
      expect(
        needsTranslation('他們都說這個設定很簡單很不錯', targetLanguage: 'zh_Hant'),
        isFalse,
      );
    });

    test('an undecidable text is assumed to already match the target', () {
      expect(needsTranslation('在那看着这一幅画作的作品吧', targetLanguage: 'zh'), isFalse);
    });
  });

  test('a failed batch of one does not retry itself', () async {
    final refusing = _RefusingService(maxTexts: 1);
    final refusingController = TranslationController(
      service: refusing,
      repository: repository,
      targetLanguage: 'zh',
    );
    refusingController.enable();
    await refusingController.translateAll(['a', 'b']);
    // Two single-text batches, two refusals: the per-text retry is
    // for counts, and a count of one sent twice only pays twice.
    expect(refusing.requests.length, 2);
    refusingController.dispose();
  });

  test('disposing the controller retires the run in flight', () async {
    final hanging = _HangingBatchesService();
    final hangingController = TranslationController(
      service: hanging,
      repository: repository,
      targetLanguage: 'zh',
    );
    hangingController.enable();
    final run = hangingController.translateAll(['x' * 30, 'y' * 30]);
    await Future<void>.delayed(Duration.zero);
    expect(hanging.requests.length, 1);
    hangingController.dispose();
    // The held request answers after the disposal: the retired run
    // stops walking, and no later batch leaves.
    hanging.answerAll();
    await run;
    expect(hanging.requests.length, 1);
  });
}

/// The requests the shared controller's own service recorded.
List<List<String>> _serviceRequestsOf(TranslationController controller) =>
    (controller.service as _EmptyAnswerService).requests;
