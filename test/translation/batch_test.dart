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

  group('splitForEngine', () {
    test('returns the text whole when it fits', () {
      const text = 'an ordinary sentence';
      expect(splitForEngine(text, limit: 100), [text]);
    });

    test('splits at sentence boundaries and loses nothing', () {
      const text =
          'Sentence one is here. Sentence two follows it. And a third '
          'one ends the list of sentences.';
      final segments = splitForEngine(text, limit: 40);
      expect(segments.length, greaterThan(1));
      expect(segments.join(), text);
      for (final segment in segments) {
        expect(byteLength(segment), lessThanOrEqualTo(40));
      }
    });

    test('falls back to rune boundaries without whitespace or stops', () {
      final text = 'ab' * 200;
      final segments = splitForEngine(text, limit: 100);
      expect(segments.join(), text);
      for (final segment in segments) {
        expect(byteLength(segment), lessThanOrEqualTo(100));
      }
    });

    test('never cuts a placeholder open', () {
      final protector = MarkupProtector();
      final long = protector.protect(
        'a very long body with [b]bold text[/b] inside it, '
                'repeated over and over ' *
            5,
      );
      final segments = splitForEngine(long, limit: 40);
      expect(segments.join(), long);
      for (final segment in segments) {
        expect(
          '\uE000'.allMatches(segment).length,
          '\uE001'.allMatches(segment).length,
          reason: 'every placeholder rune in a segment is closed in it',
        );
      }
    });

    test('splits a CJK text by its wire bytes', () {
      final text = '汉字内容重复很多遍。' * 20;
      final segments = splitForEngine(text, limit: 100);
      expect(segments.join(), text);
      for (final segment in segments) {
        expect(byteLength(segment), lessThanOrEqualTo(100));
      }
    });

    test('splits a long CJK text without losing a byte', () {
      // A few hundred sentences with a small limit: the remainder's byte
      // count is carried along instead of re-encoded per segment.
      final text = [for (var i = 0; i < 300; i++) '这是第$i句话。'].join();
      const limit = 120;
      final segments = splitForEngine(text, limit: limit);
      expect(segments.length, greaterThan(1));
      expect(segments.join(), text);
      for (final segment in segments) {
        expect(byteLength(segment), lessThanOrEqualTo(limit));
      }
    });
  });
}
