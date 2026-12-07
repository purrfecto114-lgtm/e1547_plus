import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('byteLength', () {
    test('counts ascii one byte per character', () {
      expect(byteLength('hello'), 5);
    });

    test('counts a CJK character as its three wire bytes', () {
      expect(byteLength('汉'), 3);
    });

    test('counts a mixed text by its wire length', () {
      expect(byteLength('a汉b'), 5);
    });

    test('counts an emoji as its four wire bytes', () {
      expect(byteLength('😀'), 4);
    });
  });

  group('planBatches', () {
    test('puts everything into one batch when it fits', () {
      final batches = planBatches([
        'one',
        'two',
        'three',
      ], GoogleTranslationService());
      expect(batches, hasLength(1));
      expect(batches.first.texts, ['one', 'two', 'three']);
    });

    test('splits when the text count limit is reached', () {
      final texts = [for (var i = 0; i < 25; i++) 'text $i'];
      final batches = planBatches(texts, GoogleTranslationService());
      expect(batches, hasLength(2));
      expect(batches.first.texts, hasLength(20));
      expect(batches.last.texts, hasLength(5));
    });

    test('splits when the character limit is reached', () {
      final long = 'x' * 2500;
      final batches = planBatches([long, long], GoogleTranslationService());
      expect(batches.length, greaterThan(1));
    });

    test('splits CJK texts by their byte length, not their characters', () {
      // 750 chinese characters ride 2250 bytes: two of them together
      // ride 4500 and split, while 1500 characters would have fit a
      // character-counted promise.
      final cjk = '汉' * 750;
      final batches = planBatches([cjk, cjk], GoogleTranslationService());
      expect(batches, hasLength(2));
    });

    test('returns nothing for no texts', () {
      expect(planBatches([], GoogleTranslationService()), isEmpty);
    });

    test('a single oversized text still gets its own batch', () {
      final oversized = '汉' * 200;
      final batches = planBatches([oversized], MyMemoryTranslationService());
      expect(batches, hasLength(1));
      expect(batches.first.texts, [oversized]);
    });
  });
}
