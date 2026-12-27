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

    test('detects english slang from its function words', () {
      // The markers must carry a comment the table's first ten words
      // miss: "shoulda been a lion smh" is a plain english sentence
      // to a reader, and a detector that cannot name it left
      // MyMemory refusing the whole page (issue #41).
      expect(detectLanguage('shoulda been a lion smh'), 'en');
      expect(detectLanguage('yall gators gators smh'), isNull);
    });

    test('leaves other latin languages unclaimed', () {
      // The added markers must stay english-only: a word a french,
      // german, spanish or italian sentence uses as often as english
      // does would claim the whole text for english and leave its
      // reader a wrong-source translation.
      expect(detectLanguage('le renard est dans la forêt'), isNull);
      expect(detectLanguage('ich habe eine kleine katze hier'), isNull);
      expect(detectLanguage('vamos a la playa todos los dias'), isNull);
      expect(detectLanguage('questo è un gatto molto grande qui'), isNull);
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

    test('leaves chinese quoting russian unclassified', () {
      // The merge exception must not swallow this: han short-circuited
      // to zh before the mixing check ever ran, and a chinese post
      // quoting a russian comment rode sl=zh with the russian left
      // standing — the same failure an english text had quoting a
      // sanskrit line.
      expect(
        detectLanguage('这是一段中文的说明文字引用了一段外语 это русский текст здесь'),
        isNull,
      );
    });

    test('leaves japanese quoting russian unclassified', () {
      expect(detectLanguage('これは日本語のテキストです это русский текст здесь'), isNull);
    });

    test('leaves japanese quoting english unclassified', () {
      // Kana and latin do not settle under one language either: the
      // english words a japanese post quotes deserve their own pass
      // under auto, not to be left standing by sl=ja.
      expect(detectLanguage('これは日本語のテキストです with english words inside'), isNull);
    });

    test('keeps japanese for kana with han', () {
      // Japanese writes kana and han together — that pair settles
      // under one language by the writing system itself.
      expect(detectLanguage('これは日本語のテキスト、漢字も混ざっています'), 'ja');
    });

    test('keeps chinese for han quoting english words', () {
      // A chinese text quoting english words is a writing fact, not a
      // mix the engine must split: the words ride along with zh.
      expect(detectLanguage('这是一段中文的说明文字 with english words'), 'zh');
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
