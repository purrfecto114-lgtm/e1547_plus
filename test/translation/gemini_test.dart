import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseGeminiResponse', () {
    test('joins every part of the first candidate', () {
      expect(
        parseGeminiResponse({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'one first'},
                  {'text': ' answer'},
                ],
              },
            },
          ],
        }),
        'one first answer',
      );
    });

    test('rejects a body without candidates', () {
      expect(
        () => parseGeminiResponse({}),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a candidate without parts', () {
      expect(
        () => parseGeminiResponse({
          'candidates': [
            {'content': {}},
          ],
        }),
        throwsA(isA<TranslationException>()),
      );
    });

    test('rejects a part without text', () {
      expect(
        () => parseGeminiResponse({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'other': 'no text'},
                ],
              },
            },
          ],
        }),
        throwsA(isA<TranslationException>()),
      );
    });
  });

  group('GeminiTranslationService', () {
    test('exposes its batching limits', () {
      final service = GeminiTranslationService(model: 'gemini', apiKey: 'key');
      expect(service.id, 'gemini');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 8000);
    });

    test('refuses to ask without a key', () {
      final service = GeminiTranslationService(model: 'gemini', apiKey: '');
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });

    test('refuses to ask without a model', () {
      final service = GeminiTranslationService(model: '', apiKey: 'key');
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'de'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
