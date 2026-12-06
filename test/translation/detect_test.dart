import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('scriptFamilyOf', () {
    test('maps the shipped ui languages onto families', () {
      expect(scriptFamilyOf('en'), ScriptFamily.latin);
      expect(scriptFamilyOf('de'), ScriptFamily.latin);
      expect(scriptFamilyOf('zh'), ScriptFamily.cjk);
      expect(scriptFamilyOf('zh_Hant'), ScriptFamily.cjk);
      expect(scriptFamilyOf('ja'), ScriptFamily.cjk);
      expect(scriptFamilyOf('ko'), ScriptFamily.cjk);
      expect(scriptFamilyOf('ru'), ScriptFamily.cyrillic);
    });
  });

  group('detectLanguage', () {
    test('returns null for text that is too short to judge', () {
      expect(detectLanguage('ok'), isNull);
    });

    test('detects japanese from kana', () {
      expect(detectLanguage('これは日本語のテキストです'), 'ja');
    });

    test('detects chinese from han characters', () {
      expect(detectLanguage('这是一段中文的说明文字内容'), 'zh');
    });

    test('detects english from latin script', () {
      expect(detectLanguage('this is a plain english sentence'), 'en');
    });

    test('detects english from its marker words', () {
      expect(detectLanguage('the cat is on the table'), 'en');
    });

    test('leaves a latin text without english words unclassified', () {
      expect(detectLanguage('le renard est dans la forêt'), isNull);
    });
  });

  group('needsTranslation', () {
    test('skips text already in the target language', () {
      expect(needsTranslation('这是一段中文的说明文字内容', targetLanguage: 'zh'), isFalse);
    });

    test('translates text from another language', () {
      expect(
        needsTranslation(
          'this is a plain english sentence',
          targetLanguage: 'zh',
        ),
        isTrue,
      );
    });

    test('translates text it cannot classify', () {
      expect(needsTranslation('ok', targetLanguage: 'zh'), isTrue);
    });

    test('translates a latin text without english words into english', () {
      expect(
        needsTranslation('le renard est dans la forêt', targetLanguage: 'en'),
        isTrue,
      );
    });
  });
}
