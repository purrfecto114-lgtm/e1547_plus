import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GlmTranslationService', () {
    test('exposes its batching limits', () {
      final service = GlmTranslationService(apiKey: 'key');
      expect(service.id, 'glm');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 8000);
    });

    test('refuses to ask without a key', () {
      final service = GlmTranslationService(apiKey: '');
      expectLater(
        service.translate(
          const TranslationRequest(texts: ['one'], targetLanguage: 'zh'),
        ),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
