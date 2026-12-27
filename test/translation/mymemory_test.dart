import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// An adapter that answers every request with the canned [body] and
/// [statusCode], so the engine's parsing rides a real dio without a
/// network.
class _CannedAdapter implements HttpClientAdapter {
  _CannedAdapter({this.body, this.statusCode = 200});

  final Map<String, dynamic>? body;
  final int statusCode;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = utf8.encode(jsonEncode(body ?? {}));
    return ResponseBody.fromBytes(
      bytes,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

/// A dio whose every answer is the canned [body], so the engine's
/// parsing rides a real client without a network.
Dio _dio(Map<String, dynamic>? body, {int statusCode = 200}) {
  final dio = Dio();
  dio.httpClientAdapter = _CannedAdapter(body: body, statusCode: statusCode);
  return dio;
}

/// An adapter that records the query it was asked and answers with a
/// working translation.
class _RecordingAdapter implements HttpClientAdapter {
  Map<String, dynamic>? lastQuery;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastQuery = options.queryParameters;
    final bytes = utf8.encode(
      jsonEncode({
        'responseData': {'translatedText': 'ok'},
        'responseStatus': 200,
      }),
    );
    return ResponseBody.fromBytes(
      bytes,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  group('cleanMyMemoryTranslation', () {
    test('drops a leading part-of-speech label', () {
      expect(
        cleanMyMemoryTranslation('n.武器，凶器', targetLanguage: 'zh-CN'),
        '武器，凶器',
      );
      expect(
        cleanMyMemoryTranslation('Adj. 怀孕的', targetLanguage: 'zh-CN'),
        '怀孕的',
      );
      expect(cleanMyMemoryTranslation('vt.挣扎', targetLanguage: 'zh-CN'), '挣扎');
    });

    test('keeps a label whose answer rides latin text', () {
      // The label only comes off a dictionary-shaped answer: a label
      // followed by latin words is the text's own sentence, and a
      // roman-numeral line (V. 仇杀队) reads the same shape — the
      // characters after the dot decide.
      expect(
        cleanMyMemoryTranslation('n. weapons', targetLanguage: 'zh-CN'),
        'n. weapons',
      );
    });

    test('drops a trailing numbered pinyin annotation', () {
      expect(
        cleanMyMemoryTranslation('音符 [yin1 fu2]', targetLanguage: 'zh-TW'),
        '音符',
      );
      expect(
        cleanMyMemoryTranslation('音符【yin1 fu2】', targetLanguage: 'zh-CN'),
        '音符',
      );
    });

    test('leaves ordinary text and non-pinyin brackets alone', () {
      expect(
        cleanMyMemoryTranslation('3D [3D]', targetLanguage: 'zh-CN'),
        '3D [3D]',
      );
      expect(
        cleanMyMemoryTranslation('第 3 页', targetLanguage: 'zh-CN'),
        '第 3 页',
      );
      expect(
        cleanMyMemoryTranslation('pregnant', targetLanguage: 'zh-CN'),
        'pregnant',
      );
    });

    test('does not change non-Chinese language pairs', () {
      expect(
        cleanMyMemoryTranslation('n. weapon [yin1 fu2]', targetLanguage: 'en'),
        'n. weapon [yin1 fu2]',
      );
    });
  });

  group('MyMemoryTranslationService', () {
    test('exposes its batching limits', () {
      final service = MyMemoryTranslationService();
      expect(service.id, 'mymemory');
      expect(service.cacheKey, 'mymemory');
      // One segment per request, capped in UTF-8 bytes on the wire.
      expect(service.maxTextsPerRequest, 1);
      expect(service.maxCharactersPerRequest, 480);
    });

    test('maps the app languages onto its own codes', () {
      expect(mymemoryLanguage('zh'), 'zh-CN');
      expect(mymemoryLanguage('zh_Hant'), 'zh-TW');
      expect(mymemoryLanguage('en'), 'en');
      expect(mymemoryLanguage('pt'), 'pt');
    });

    test('refuses an empty or multi-text request', () {
      final service = MyMemoryTranslationService();
      expectLater(
        service.translate(
          const TranslationRequest(texts: [], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['a', 'b'], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });

    test('refuses an oversized text before the wire', () {
      final service = MyMemoryTranslationService();
      // 200 chinese characters ride 600 bytes, over the 480 cap.
      final oversized = '汉' * 200;
      expectLater(
        service.translate(
          TranslationRequest(texts: [oversized], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rides the contact email as the de parameter', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(
        dio: dio,
        contactEmail: ' reader@example.org ',
      );
      await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      // The address rides trimmed — the service's own field, not the
      // app's whitespace.
      expect(adapter.lastQuery?['de'], 'reader@example.org');
    });

    test('asks anonymously without a contact email', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(dio: dio);
      await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(adapter.lastQuery?.containsKey('de'), isFalse);
    });

    test('names the detected language instead of guessing english', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(dio: dio);
      // An automatic source rides the detector's verdict on the text
      // itself: a chinese text guessed as english rode sl=en and the
      // service translated nothing worth reading.
      await service.translate(
        const TranslationRequest(
          texts: ['这是一段中文的说明文字内容'],
          targetLanguage: 'en',
        ),
      );
      expect(adapter.lastQuery?['langpair'], startsWith('zh-CN|'));
    });

    test('refuses a mixed-script text it cannot name a source for', () {
      final service = MyMemoryTranslationService();
      // An automatic source over a text the detector refuses to name
      // (two scripts, one language impossible) used to fall back to
      // english — the engine translated the english half and left the
      // rest standing as if translated. Refusing out loud beats half a
      // translation.
      expectLater(
        service.translate(
          const TranslationRequest(
            texts: [
              'this artist also writes in sanskrit here: यह एक लंबा वाक्य है',
            ],
            targetLanguage: 'zh',
          ),
        ),
        throwsA(
          isA<TranslationException>().having(
            (error) => error.message,
            'message',
            contains('cannot name a source language'),
          ),
        ),
      );
    });

    test('keeps the english fallback for a text too short to judge', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(dio: dio);
      // A short text gives the detector nothing; the english the pages
      // mostly are stays the honest guess there.
      await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(adapter.lastQuery?['langpair'], startsWith('en|'));
    });

    test('keeps the english fallback for pure latin slang', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(dio: dio);
      // A long enough latin text without any english marker word used
      // to throw and doom the whole page with it (issue #41: switching
      // the engine to MyMemory surfaced the error at once). The english
      // guess costs one refused answer on the rare wrong language, not
      // a page of errors on plain english slang.
      await service.translate(
        const TranslationRequest(
          texts: ['yall gators gators smh'],
          targetLanguage: 'zh',
        ),
      );
      expect(adapter.lastQuery?['langpair'], startsWith('en|'));
    });

    test('answers a source that matches the target as itself', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio();
      dio.httpClientAdapter = adapter;
      final service = MyMemoryTranslationService(dio: dio);
      // The english fallback meets an english reader: MyMemory refuses
      // the en|en pair, and nothing needed translating anyway.
      final result = await service.translate(
        const TranslationRequest(
          texts: ['yall gators gators smh'],
          targetLanguage: 'en',
        ),
      );
      expect(result.texts, ['yall gators gators smh']);
      expect(adapter.lastQuery, isNull);
    });

    test('names the daily quota when the service answers 429', () {
      final service = MyMemoryTranslationService(
        dio: _dio(null, statusCode: 429),
      );
      expectLater(
        service.translate(
          const TranslationRequest(
            texts: ['hello world'],
            targetLanguage: 'zh',
          ),
        ),
        throwsA(
          isA<TranslationException>().having(
            (e) => e.message,
            'message',
            contains('quota'),
          ),
        ),
      );
    });

    test('cleans dictionary metadata from a MyMemory answer', () async {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {'translatedText': 'n.武器，凶器'},
          'responseStatus': 200,
        }),
      );
      final result = await service.translate(
        const TranslationRequest(texts: ['weapon'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['武器，凶器']);
    });

    test('reads a working answer', () async {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {'translatedText': '你好'},
          'responseStatus': 200,
        }),
      );
      final result = await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['你好']);
    });

    test('a missing responseStatus still accepts a working answer', () async {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {'translatedText': '你好'},
        }),
      );
      final result = await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['你好']);
    });

    test('a refusal banner reads as a failure', () {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {
            'translatedText':
                'MYMEMORY WARNING: YOU USED ALL AVAILABLE FREE TRANSLATIONS',
          },
          'responseStatus': 403,
        }),
      );
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });

    test('a numeric-string status answers as its number', () async {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {'translatedText': '你好'},
          'responseStatus': '200',
        }),
      );
      final result = await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['你好']);
    });

    test('a non-200 status reads as a refusal', () {
      final service = MyMemoryTranslationService(
        dio: _dio({
          'responseData': {'translatedText': 'something'},
          'responseStatus': 403,
        }),
      );
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
        ),
        throwsA(
          isA<TranslationException>().having(
            (e) => e.message,
            'message',
            contains('403'),
          ),
        ),
      );
    });
  });
}
