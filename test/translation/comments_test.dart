import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';

/// A comment body is an ordinary string: it rides the same controller
/// path the description does, and this pins that the comment flow
/// needs no special handling of its own.
void main() {
  late AppDatabase sqlite;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    controller = TranslationController(
      service: _EchoService(),
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  test('a comment body is translated like any other text', () async {
    controller.enable();
    await controller.addTexts(['this is an english sentence']);
    await Future<void>.delayed(Duration.zero);
    expect(
      controller.translated('this is an english sentence'),
      'translated:this is an english sentence',
    );
  });
}

class _EchoService implements TranslationService {
  @override
  String get id => 'echo';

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
    }) async =>
      TranslationResult(
        texts: [for (final text in request.texts) 'translated:$text'],
      );
}
