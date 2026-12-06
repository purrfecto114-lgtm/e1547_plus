import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('libreLanguage', () {
    test('keeps plain codes', () {
      expect(libreLanguage('en'), 'en');
      expect(libreLanguage('de'), 'de');
    });

    test('maps the traditional script onto the argos code', () {
      expect(libreLanguage('zh'), 'zh');
      expect(libreLanguage('zh_Hant'), 'zt');
    });
  });

  group('parseLibreTranslateResponse', () {
    test('reads one answer per text', () {
      expect(
        parseLibreTranslateResponse({
          'translatedText': ['eins', 'zwei'],
        }, 2),
        ['eins', 'zwei'],
      );
    });

    test('reads a single answer for a single text', () {
      expect(parseLibreTranslateResponse({'translatedText': 'eins'}, 1), [
        'eins',
      ]);
    });

    test('rejects a single answer for many texts', () {
      expect(
        () => parseLibreTranslateResponse({'translatedText': 'eins'}, 2),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a wrong answer count', () {
      expect(
        () => parseLibreTranslateResponse({
          'translatedText': ['eins'],
        }, 2),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a body without answers', () {
      expect(
        () => parseLibreTranslateResponse({}, 1),
        throwsA(isA<TranslationException>()),
      );
    });
  });

  group('LibreTranslateService', () {
    test('exposes its batching limits', () {
      final service = LibreTranslateService(
        endpoint: 'http://localhost:5000/translate',
        apiKey: 'key',
      );
      expect(service.id, 'libretranslate');
      expect(service.maxTextsPerRequest, 50);
      expect(service.maxCharactersPerRequest, 30000);
    });

    test('refuses an endpoint without a scheme', () {
      final service = LibreTranslateService(
        endpoint: 'localhost:5000/translate',
        apiKey: '',
      );
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
