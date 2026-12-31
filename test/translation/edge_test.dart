import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('edgeEngineLanguage', () {
    test('maps app language codes to Edge Translator codes', () {
      expect(edgeEngineLanguage('zh'), 'zh-Hans');
      expect(edgeEngineLanguage('zh_Hant'), 'zh-Hant');
      expect(edgeEngineLanguage('en'), 'en');
      expect(edgeEngineLanguage('pt_BR'), 'pt-BR');
    });
  });

  group('EdgeTranslationService', () {
    test('translates batches natively without any auth dance', () async {
      var translateCalls = 0;
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          expect(options.uri.path, '/translate/translatetext');
          translateCalls++;
          // The tokenless endpoint must not be asked for a bearer.
          expect(options.headers.containsKey('Authorization'), false);
          expect(options.uri.queryParameters['isEnterpriseClient'], 'false');
          expect(options.uri.queryParameters['to'], 'zh-Hans');
          // The body is a plain JSON string array.
          expect(options.data, isA<List<String>>());
          if (translateCalls == 1) {
            expect(options.data, ['hello', 'world']);
          } else {
            expect(options.data, ['again']);
          }
          return ResponseBody.fromString(
            jsonEncode([
              for (final text in options.data as List<String>)
                {
                  'detectedLanguage': {'language': 'en'},
                  'translations': [
                    {'text': 'tr:$text'},
                  ],
                },
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        });

      final service = EdgeTranslationService(dio: dio);
      final first = await service.translate(
        const TranslationRequest(
          texts: ['hello', 'world'],
          targetLanguage: 'zh',
        ),
      );
      final second = await service.translate(
        const TranslationRequest(texts: ['again'], targetLanguage: 'zh'),
      );
      expect(first.texts, ['tr:hello', 'tr:world']);
      expect(first.sourceLanguage, 'en');
      expect(second.texts, ['tr:again']);
      expect(translateCalls, 2);
    });

    test('forwards the source language when it is not auto', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          expect(options.uri.queryParameters['from'], 'en');
          return ResponseBody.fromString(
            jsonEncode([
              {
                'translations': [
                  {'text': 'ok'},
                ],
              },
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        });

      final service = EdgeTranslationService(dio: dio);
      final result = await service.translate(
        const TranslationRequest(
          texts: ['hi'],
          targetLanguage: 'zh',
          sourceLanguage: 'en',
        ),
      );
      expect(result.texts, ['ok']);
    });

    test('a text/plain answer decodes and translates', () async {
      // The endpoint answers its JSON with a text/plain content type,
      // which the transport leaves undecoded — the engine must decode
      // it itself or every request on every network fails.
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (options) => ResponseBody.fromString(
            jsonEncode([
              {
                'detectedLanguage': {'language': 'en'},
                'translations': [
                  {'text': 'tr:hello'},
                ],
              },
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
            },
          ),
        );

      final service = EdgeTranslationService(dio: dio);
      final result = await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['tr:hello']);
      expect(result.sourceLanguage, 'en');
    });

    test('a non-JSON answer says what it is', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (options) => ResponseBody.fromString(
            '<html><body>Blocked by your network</body></html>',
            200,
            headers: {
              Headers.contentTypeHeader: ['text/html; charset=utf-8'],
            },
          ),
        );

      final service = EdgeTranslationService(dio: dio);
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
        ),
        throwsA(
          isA<TranslationException>()
              .having(
                (e) => e.toString(),
                'message',
                allOf(
                  contains('non-JSON'),
                  contains('HTTP 200'),
                  contains('text/html'),
                  contains('Blocked by your network'),
                ),
              )
              .having((e) => e.kind, 'kind', TranslationFailureKind.structure),
        ),
      );
    });

    test('a decoded non-array answer says its shape', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (options) => ResponseBody.fromString(
            jsonEncode({'error': 'quota'}),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          ),
        );

      final service = EdgeTranslationService(dio: dio);
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
        ),
        throwsA(
          isA<TranslationException>().having(
            (e) => e.toString(),
            'message',
            allOf(contains('unexpected answer'), contains('_Map')),
          ),
        ),
      );
    });

    test('an error response surfaces as a translation error', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter(
          (options) => ResponseBody.fromString('Not Found', 404),
        );

      final service = EdgeTranslationService(dio: dio);
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _handler(options);
}
