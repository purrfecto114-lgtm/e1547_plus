import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every text with a translated: prefix.
class _FakeService implements TranslationService {
  final List<TranslationRequest> requests = [];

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
  }) async {
    requests.add(request);
    return TranslationResult(
      texts: [for (final text in request.texts) 'translated:$text'],
    );
  }
}

void main() {
  late AppDatabase sqlite;
  late _FakeService service;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    service = _FakeService();
  });
  tearDown(() => sqlite.close());

  TranslationController controller({
    int cacheLimit = defaultTranslationCacheLimit,
  }) => TranslationController(
    service: service,
    repository: TranslationRepository(database: sqlite),
    targetLanguage: 'zh',
    cacheLimit: cacheLimit,
  );

  group('TranslationController text leases', () {
    test('a lease releases its texts when the page goes away', () async {
      final c = controller();
      addTearDown(c.dispose);

      // A permanent registration: a label on its own route.
      await c.addTexts(['permanent']);
      // A page's own registration.
      final lease = TranslationLease(c);
      await c.addTexts(['page text'], lease: lease);

      expect(c.texts, containsAll(['permanent', 'page text']));

      lease.release();
      expect(c.texts, ['permanent']);
    });

    test('two pages sharing a text keep it until both go away', () async {
      final c = controller();
      addTearDown(c.dispose);

      final first = TranslationLease(c);
      final second = TranslationLease(c);
      await c.addTexts(['shared'], lease: first);
      await c.addTexts(['shared'], lease: second);

      first.release();
      expect(c.texts, contains('shared'));

      second.release();
      expect(c.texts, isEmpty);
    });

    test(
      "a released page's answers survive until the cache cap evicts them",
      () async {
        final c = controller(cacheLimit: 2);
        addTearDown(c.dispose);

        final lease = TranslationLease(c);
        await c.addTexts(['first', 'second'], lease: lease);
        await c.translateAll(['first', 'second']);
        expect(c.translated('first'), 'translated:first');

        lease.release();
        expect(c.texts, isEmpty);
        // The answer stays readable: another page showing the same
        // text reads the run that already landed.
        expect(c.translated('first'), 'translated:first');
      },
    );

    test('a language change refetches only the registered texts', () async {
      final c = controller();
      addTearDown(c.dispose);

      final lease = TranslationLease(c);
      await c.addTexts(['kept', 'released'], lease: lease);
      lease.release();
      await c.addTexts(['kept']);

      c.enable();
      // Both runs below are asynchronous: drain the enable refetch
      // before clearing, and the language refetch before asserting —
      // the request leaves only after the cache read settled.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      service.requests.clear();
      c.setTargetLanguage('ja');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(service.requests, hasLength(1));
      expect(service.requests.single.texts, ['kept']);
    });
  });

  group('TranslationController cache limit', () {
    test('evicts the least recently read answer at the cap', () async {
      final c = controller(cacheLimit: 2);
      addTearDown(c.dispose);

      await c.translateAll(['first', 'second']);
      expect(c.translated('first'), 'translated:first');

      await c.translateAll(['third']);
      // first was read after second, so second is the stale one.
      expect(c.translated('second'), isNull);
      expect(c.translated('first'), 'translated:first');
      expect(c.translated('third'), 'translated:third');
    });
  });
}
