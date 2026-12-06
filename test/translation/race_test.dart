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

  /// One gate per request, in request order, for tests that hold one
  /// run back while another finishes.
  final List<Completer<void>> gates = [];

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
    await (gates.isEmpty ? null : gates.removeAt(0))?.future;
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

  test('a second run of the same texts does not ask twice', () async {
    service.gate = Completer<void>();
    final first = controller.translateAll(['this is an english sentence']);
    final second = controller.translateAll(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    service.gate!.complete();
    await first;
    await second;
    // The text was already in flight on the first run: its answer
    // reaches the screen through the same scope, and a second
    // request would only pay the engine twice.
    expect(service.requests, hasLength(1));
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });

  test('the translating state outlives the first of two runs', () async {
    // Each request takes the next gate in line, so the test holds
    // its own references to them.
    final firstGate = Completer<void>();
    final secondGate = Completer<void>();
    service.gates
      ..add(firstGate)
      ..add(secondGate);
    final first = controller.translateAll(['this is a first sentence']);
    final second = controller.translateAll(['this is a second sentence']);
    await Future<void>.delayed(Duration.zero);
    expect(controller.translating, isTrue);

    firstGate.complete();
    await first;
    // The second run is still waiting on the engine: the state says
    // so, instead of dropping with the first answer.
    expect(controller.translating, isTrue);

    secondGate.complete();
    await second;
    expect(controller.translating, isFalse);
    expect(controller.translated('this is a first sentence'), isNotNull);
    expect(controller.translated('this is a second sentence'), isNotNull);
  });
}
