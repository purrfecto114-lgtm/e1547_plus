import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('planBatches', () {
    test('puts everything into one batch when it fits', () {
      final batches = planBatches(
        ['one', 'two', 'three'],
        GoogleTranslationService(),
      );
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
      final batches = planBatches(
        [long, long],
        GoogleTranslationService(),
      );
      expect(batches.length, greaterThan(1));
    });

    test('returns nothing for no texts', () {
      expect(planBatches([], GoogleTranslationService()), isEmpty);
    });
  });
}
