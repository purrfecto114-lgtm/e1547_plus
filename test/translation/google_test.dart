import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseGoogleResponse', () {
    test('joins the translated segments', () {
      expect(
        parseGoogleResponse([
          [
            ['你好', 'hello'],
            ['世界', 'world'],
          ],
        ]),
        '你好世界',
      );
    });

    test('returns null for an empty payload', () {
      expect(parseGoogleResponse(<dynamic>[]), isNull);
    });
  });

  group('GoogleTranslationService', () {
    test('exposes its batching limits', () {
      final service = GoogleTranslationService();
      expect(service.id, 'google');
      expect(service.maxTextsPerRequest, 20);
      expect(service.maxCharactersPerRequest, 4000);
    });

    test('pins the simplified script for a bare zh target', () {
      // A bare zh left the script to the server's own default, which
      // answered traditional chinese to simplified readers.
      expect(googleEngineLanguage('zh'), 'zh-CN');
      expect(googleEngineLanguage('zh_Hant'), 'zh-TW');
      expect(googleEngineLanguage('en'), 'en');
      expect(googleEngineLanguage('pt_BR'), 'pt-BR');
    });
  });
}
