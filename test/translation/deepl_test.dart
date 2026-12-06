import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('deeplHost', () {
    test('sends a free key to the api-free host', () {
      expect(deeplHost('abc:fx'), 'api-free.deepl.com');
    });

    test('sends a pro key to the api host', () {
      expect(deeplHost('abc'), 'api.deepl.com');
    });
  });

  group('deeplLanguage', () {
    test('upper-cases plain codes', () {
      expect(deeplLanguage('en'), 'EN');
      expect(deeplLanguage('de'), 'DE');
    });

    test('keeps a country on a dashed code', () {
      expect(deeplLanguage('en_US'), 'EN-US');
    });

    test('has no traditional chinese, so both scripts land on one', () {
      expect(deeplLanguage('zh'), 'ZH');
      expect(deeplLanguage('zh_Hant'), 'ZH');
    });
  });

  group('parseDeeplResponse', () {
    test('reads one answer per text', () {
      expect(
        parseDeeplResponse({
          'translations': [
            {'detected_source_language': 'EN', 'text': 'eins'},
            {'detected_source_language': 'EN', 'text': 'zwei'},
          ],
        }, 2),
        ['eins', 'zwei'],
      );
    });

    test('rejects a wrong answer count', () {
      expect(
        () => parseDeeplResponse({
          'translations': [
            {'text': 'eins'},
          ],
        }, 2),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects an answer without text', () {
      expect(
        () => parseDeeplResponse({
          'translations': [
            {'detected_source_language': 'EN'},
          ],
        }, 1),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a body without answers', () {
      expect(
        () => parseDeeplResponse({}, 1),
        throwsA(isA<TranslationException>()),
      );
    });
  });

  group('DeeplTranslationService', () {
    test('exposes its batching limits', () {
      final service = DeeplTranslationService(apiKey: 'key');
      expect(service.id, 'deepl');
      expect(service.maxTextsPerRequest, 50);
      expect(service.maxCharactersPerRequest, 30000);
    });

    test('refuses to ask without a key', () {
      final service = DeeplTranslationService(apiKey: '');
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
