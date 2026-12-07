import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MyMemoryTranslationService', () {
    test('exposes its batching limits', () {
      final service = MyMemoryTranslationService();
      expect(service.id, 'mymemory');
      expect(service.cacheKey, 'mymemory');
      // MyMemory takes one segment per request, capped near five
      // hundred bytes.
      expect(service.maxTextsPerRequest, 1);
      expect(service.maxCharactersPerRequest, 450);
    });

    test('maps the app languages onto its own codes', () {
      expect(mymemoryLanguage('zh'), 'zh-CN');
      expect(mymemoryLanguage('zh_Hant'), 'zh-TW');
      expect(mymemoryLanguage('en'), 'en');
      expect(mymemoryLanguage('pt'), 'pt');
    });
  });
}
