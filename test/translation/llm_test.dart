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

  group('parseTranslationAnswer', () {
    test('reads one line per text', () {
      expect(parseTranslationAnswer('eins\nzwei', 2), ['eins', 'zwei']);
    });

    test('strips the numbering a model adds anyway', () {
      expect(parseTranslationAnswer('1. eins\n2. zwei', 2), ['eins', 'zwei']);
      expect(parseTranslationAnswer('1) eins\n2) zwei', 2), ['eins', 'zwei']);
    });

    test('drops the empty lines a model pads with', () {
      expect(parseTranslationAnswer('eins\n\nzwei\n', 2), ['eins', 'zwei']);
    });

    test('keeps a text that begins with a number', () {
      expect(parseTranslationAnswer('1 eins\n2 zwei', 2), ['1 eins', '2 zwei']);
    });

    test('refuses a different number of lines', () {
      expect(
        () => parseTranslationAnswer('eins', 2),
        throwsA(isA<TranslationException>()),
      );
    });
  });
}
