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
