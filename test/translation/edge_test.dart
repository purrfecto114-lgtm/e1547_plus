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
    test('caches auth token and translates batches natively', () async {
      var authCalls = 0;
      var translateCalls = 0;
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          if (options.uri.path == '/translate/auth') {
            authCalls++;
            return ResponseBody.fromString(
              'fake-token',
              200,
              headers: {
                Headers.contentTypeHeader: ['text/plain'],
              },
            );
          }
          translateCalls++;
          expect(options.headers['Authorization'], 'Bearer fake-token');
          final body = options.data as List<dynamic>;
          return ResponseBody.fromString(
            jsonEncode([
              for (final item in body)
                {
                  'detectedLanguage': {'language': 'en'},
                  'translations': [
                    {'text': 'tr:${(item as Map)['Text']}'},
                  ],
                },
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        });

      final service = EdgeTranslationService(
        dio: dio,
        clock: () => DateTime.utc(2026, 12, 18, 12),
      );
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
      expect(authCalls, 1);
      expect(translateCalls, 2);
    });

    test('refreshes token once on 401 and retries', () async {
      var authCalls = 0;
      var translateCalls = 0;
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          if (options.uri.path == '/translate/auth') {
            authCalls++;
            return ResponseBody.fromString(
              'token-$authCalls',
              200,
              headers: {
                Headers.contentTypeHeader: ['text/plain'],
              },
            );
          }
          translateCalls++;
          if (options.headers['Authorization'] == 'Bearer token-1') {
            return ResponseBody.fromString('Unauthorized', 401);
          }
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
        const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
      );
      expect(result.texts, ['ok']);
      expect(authCalls, 2);
      expect(translateCalls, 2);
    });

    test('a second rejection after the refresh surfaces as an error', () async {
      final dio = Dio()
        ..httpClientAdapter = _FakeAdapter((options) {
          if (options.uri.path == '/translate/auth') {
            return ResponseBody.fromString(
              'token',
              200,
              headers: {
                Headers.contentTypeHeader: ['text/plain'],
              },
            );
          }
          return ResponseBody.fromString('Unauthorized', 401);
        });

      final service = EdgeTranslationService(dio: dio);
      // The refreshed token is rejected too: the engine must report a
      // translation error, not let a private exception type escape.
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
