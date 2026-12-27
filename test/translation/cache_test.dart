import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase sqlite;
  late TranslationRepository repository;
  late TagDictionaryRepository tags;

  setUp(() async {
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TranslationRepository(database: sqlite);
    tags = TagDictionaryRepository(database: sqlite);
  });

  tearDown(() async {
    await sqlite.close();
  });

  test('stores and reads a translation', () async {
    await repository.put('google', 'zh', 'hello', '你好');
    expect(await repository.get('google', 'zh', 'hello'), '你好');
  });

  test('a re-put of the same answer replaces the row', () async {
    // Two runs that fetch the same text in flight both put the same
    // answer; the second must replace the first instead of dying on
    // the unique index.
    await repository.put('google', 'zh', 'hello', '你好');
    await repository.put('google', 'zh', 'hello', '你好');
    expect(await repository.get('google', 'zh', 'hello'), '你好');
  });

  test('keeps the target language apart', () async {
    await repository.put('google', 'zh', 'hello', '你好');
    expect(await repository.get('google', 'ja', 'hello'), isNull);
  });

  test('keeps the service apart', () async {
    await repository.put('google', 'zh', 'hello', '你好');
    expect(await repository.get('openai-compatible', 'zh', 'hello'), isNull);
  });

  test('prunes the rows older than a cutoff', () async {
    await repository.put('google', 'zh', 'hello', '你好');
    await repository.prune(DateTime.now().add(const Duration(days: 1)));
    expect(await repository.get('google', 'zh', 'hello'), isNull);
  });

  test('stores the user tag dictionary apart per language', () async {
    await tags.putAll('zh', {'wolf': '狼'});
    expect(await tags.all('zh'), {'wolf': '狼'});
    expect(await tags.all('zh_Hant'), isEmpty);
    await tags.remove('zh', 'wolf');
    expect(await tags.all('zh'), isEmpty);
  });
}
