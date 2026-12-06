import 'dart:ui' show Locale;

import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase sqlite;
  late TagDictionaryRepository repository;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TagDictionaryRepository(database: sqlite);
  });

  tearDown(() async {
    await sqlite.close();
  });

  test('the bundled entry wins over the user entry', () async {
    await repository.putAll('zh', {'canid': '用户写的犬科说法'});
    expect(
      await lookupTagDescription('canid', const Locale('zh'), repository),
      '犬科动物，包括狗、狼、狐狸、豺、郊狼等。',
    );
  });

  test('the user entry answers when the bundled one has nothing', () async {
    await repository.putAll('zh', {'my_own_tag': '我的说法'});
    expect(
      await lookupTagDescription('my_own_tag', const Locale('zh'), repository),
      '我的说法',
    );
  });

  test('a language without a dictionary answers nothing', () async {
    expect(
      await lookupTagDescription('canid', const Locale('de'), repository),
      isNull,
    );
  });

  test('the traditional script gets its own bucket', () {
    expect(dictionaryLanguageOf(const Locale('zh')), 'zh');
    expect(
      dictionaryLanguageOf(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      'zh_Hant',
    );
  });
}
