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

    test('detects a devanagari text as hindi', () {
      expect(detectLanguage('यह एक हिंदी वाक्य है जो लंबा है'), 'hi');
    });

    test('leaves a latin text quoting a devanagari line unclassified', () {
      // One source language cannot name two scripts: an english text
      // quoting a sanskrit line rode sl=en and the engine left the
      // sanskrit standing. No verdict rides auto, and the engine
      // resolves each part on its own.
      expect(
        detectLanguage(
          'this artist also writes in sanskrit here: यह एक लंबा वाक्य है',
        ),
        isNull,
      );
    });

    test('leaves russian quoting english unclassified', () {
      expect(
        detectLanguage('это русский текст with english words inside it'),
        isNull,
      );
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
