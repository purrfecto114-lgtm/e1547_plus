import 'dart:async';

import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers like the fake of the controller tests, but holds every
/// request on a gate the test opens, so a run can be caught in flight.
class _GatedFakeService implements TranslationService {
  final List<TranslationRequest> requests = [];
  Completer<void>? gate;

  @override
  String get id => 'gate';

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(TranslationRequest request) async {
    requests.add(request);
    await gate?.future;
    return TranslationResult(
      texts: [for (final text in request.texts) 'translated:$text'],
    );
  }
}

void main() {
  late AppDatabase sqlite;
  late TranslationRepository repository;
  late _GatedFakeService service;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TranslationRepository(database: sqlite);
    service = _GatedFakeService();
    controller = TranslationController(
      service: service,
      repository: repository,
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    await sqlite.close();
  });

  test('a disable during an in-flight request drops its answers', () async {
    service.gate = Completer<void>();
    final run = controller.translateAll(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    controller.disable();
    service.gate!.complete();
    await run;
    expect(controller.translated('this is an english sentence'), isNull);
  });

  test(
    'a language switch during an in-flight request does not poison the cache',
    () async {
      service.gate = Completer<void>();
      final run = controller.translateAll(['this is an english sentence']);
      await Future<void>.delayed(Duration.zero);
      controller.setTargetLanguage('ja');
      service.gate!.complete();
      await run;
      // The run was asked for chinese; its answer may land in the
      // chinese bucket, never in the japanese one the user switched to.
      expect(
        await repository.get('gate', 'ja', 'this is an english sentence'),
        isNull,
      );
      expect(
        await repository.get('gate', 'zh', 'this is an english sentence'),
        'translated:this is an english sentence',
      );
    },
  );

  test('an engine switch during an in-flight request drops its answers', () {
    service.gate = Completer<void>();
    final run = controller.translateAll(['this is an english sentence']);
    return Future<void>.delayed(Duration.zero).then((_) async {
      controller.setService(_GatedFakeService());
      service.gate!.complete();
      await run;
      expect(controller.translated('this is an english sentence'), isNull);
    });
  });
}
