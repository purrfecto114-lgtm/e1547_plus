import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TranslationRequest', () {
    test('defaults the source language to auto', () {
      const request = TranslationRequest(
        texts: ['hello'],
        targetLanguage: 'zh',
      );
      expect(request.sourceLanguage, 'auto');
    });
  });

  group('TranslationResult', () {
    test('carries the translated texts', () {
      const result = TranslationResult(texts: ['你好']);
      expect(result.texts, ['你好']);
    });
  });

  group('TranslationException', () {
    test('carries a message', () {
      const error = TranslationException('boom');
      expect(error.message, 'boom');
    });
  });
}
