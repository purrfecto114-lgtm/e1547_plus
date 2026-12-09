import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// A service whose requests hang until their token is cancelled or the
/// service is told to answer, recording the tokens it was asked with.
class _HangingService implements TranslationService {
  final List<CancelToken?> tokens = [];
  final List<void Function()> resolvers = [];

  @override
  String get id => 'hanging';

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
  }) {
    tokens.add(cancelToken);
    final completer = Completer<TranslationResult>();
    resolvers.add(
      () => completer.complete(
        TranslationResult(
          texts: [for (final text in request.texts) 'translated:$text'],
        ),
      ),
    );
    cancelToken?.whenCancel.then((_) {
      if (!completer.isCompleted) {
        completer.completeError(
          DioException(
            requestOptions: RequestOptions(path: '/translate'),
            type: DioExceptionType.cancel,
            error: 'cancelled',
          ),
        );
      }
    });
    return completer.future;
  }

  /// Lets every hanging request answer.
  void answerAll() {
    for (final resolve in resolvers) {
      resolve();
    }
    resolvers.clear();
  }
}

/// The cancellation the translation runs owe their reader: a run that
/// nobody is waiting for anymore must not sit out its engine's full
/// request — the request itself is stopped, not just its successor
/// batches.
void main() {
  late AppDatabase sqlite;
  late TranslationRepository repository;
  late _HangingService service;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TranslationRepository(database: sqlite);
    service = _HangingService();
    controller = TranslationController(
      service: service,
      repository: repository,
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    await sqlite.close();
  });

  test(
    'disable cancels the run in flight, not just its later batches',
    () async {
      final run = controller.translateAll(['this is an english sentence']);
      await Future<void>.delayed(Duration.zero);
      expect(service.tokens, hasLength(1));
      controller.disable();
      // The switch went off mid-request: the request itself must be
      // cancelled — the engine's connection, its quota window and the
      // reader's data plan are all still being spent on it otherwise.
      expect(
        service.tokens.single?.isCancelled,
        isTrue,
        reason: 'disable left the in-flight request running',
      );
      await run;
    },
  );

  test('a language switch cancels the runs it retires', () async {
    final run = controller.translateAll(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    controller.setTargetLanguage('ja');
    expect(
      service.tokens.single?.isCancelled,
      isTrue,
      reason: 'a language change left the old language run running',
    );
    await run;
  });

  test('dispose cancels the runs still in flight', () async {
    final run = controller.translateAll(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    controller.dispose();
    expect(
      service.tokens.single?.isCancelled,
      isTrue,
      reason: 'dispose left the in-flight request running',
    );
    await run;
  });

  test('an answered request needs no cancellation', () async {
    final run = controller.translateAll(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    service.answerAll();
    await run;
    expect(service.tokens.single?.isCancelled, isFalse);
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });
}
