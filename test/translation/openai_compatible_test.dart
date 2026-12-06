import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildTranslationPrompt', () {
    test('names the target language and lists the texts', () {
      final prompt = buildTranslationPrompt([
        'one first text',
        'two second text',
      ], 'zh');
      expect(prompt, contains('zh'));
      expect(prompt, contains('one first text'));
      expect(prompt, contains('two second text'));
    });
  });

  group('OpenAiCompatibleService', () {
    test('exposes its batching limits', () {
      final service = OpenAiCompatibleService(
        endpoint: 'http://localhost:11434/v1/chat/completions',
        model: 'llama3',
        apiKey: 'key',
      );
      expect(service.id, 'openai-compatible');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 8000);
    });
  });
}
