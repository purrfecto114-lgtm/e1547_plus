import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('microsoftLanguage', () {
    test('expands the chinese scripts into full tags', () {
      expect(microsoftLanguage('zh'), 'zh-Hans');
      expect(microsoftLanguage('zh_Hant'), 'zh-Hant');
    });

    test('dashes a country onto its language', () {
      expect(microsoftLanguage('en_US'), 'en-US');
    });

    test('keeps plain codes', () {
      expect(microsoftLanguage('en'), 'en');
      expect(microsoftLanguage('de'), 'de');
    });
  });

  group('parseMicrosoftResponse', () {
    test('reads one answer per text', () {
      expect(
        parseMicrosoftResponse([
          {
            'translations': [
              {'text': 'eins', 'to': 'de'},
            ],
          },
          {
            'translations': [
              {'text': 'zwei', 'to': 'de'},
            ],
          },
        ], 2),
        ['eins', 'zwei'],
      );
    });

    test('rejects a wrong answer count', () {
      expect(
        () => parseMicrosoftResponse([
          {
            'translations': [
              {'text': 'eins', 'to': 'de'},
            ],
          },
        ], 2),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects an answer without translations', () {
      expect(
        () => parseMicrosoftResponse([{}], 1),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a translation without text', () {
      expect(
        () => parseMicrosoftResponse([
          {
            'translations': [
              {'to': 'de'},
            ],
          },
        ], 1),
        throwsA(isA<TranslationException>()),
      );
    });
  });

  test('reads Azure error code and message', () {
    expect(
      microsoftErrorDetails({
        'error': {'code': '401', 'message': 'The subscription key is invalid.'},
      }),
      '401: The subscription key is invalid.',
    );
  });

  group('MicrosoftTranslationService', () {
    test('exposes its batching limits', () {
      final service = MicrosoftTranslationService(apiKey: 'key');
      expect(service.id, 'microsoft');
      expect(service.maxTextsPerRequest, 50);
      expect(service.maxCharactersPerRequest, 30000);
    });

    test('sends the region header when one is configured', () async {
      final dio = Dio();
      Map<String, dynamic>? headers;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            headers = options.headers;
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {
                    'translations': [
                      {'text': 'translated'},
                    ],
                  },
                ],
              ),
            );
          },
        ),
      );
      final service = MicrosoftTranslationService(
        apiKey: 'secret-key',
        region: 'eastus',
        dio: dio,
      );
      await service.translate(
        const TranslationRequest(texts: ['hello'], targetLanguage: 'de'),
      );
      expect(headers?['Ocp-Apim-Subscription-Key'], 'secret-key');
      expect(headers?['Ocp-Apim-Subscription-Region'], 'eastus');
    });

    test('refuses to ask without a key', () {
      final service = MicrosoftTranslationService(apiKey: '');
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(
          isA<TranslationException>().having(
            (error) => error.message,
            'message',
            contains('microsoft'),
          ),
        ),
      );
    });
  });
}
