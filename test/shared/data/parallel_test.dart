import 'dart:async';

import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mapBounded', () {
    test('answers in the input order, whatever order tasks finish', () async {
      final answers = await mapBounded<int, int>([1, 2, 3, 4, 5], 2, (
        item,
      ) async {
        // The later items answer first.
        await Future<void>.delayed(Duration(milliseconds: 60 - item * 10));
        return item * 10;
      });

      expect(answers, [10, 20, 30, 40, 50]);
    });

    test('keeps at most the limit tasks in flight', () async {
      var inFlight = 0;
      var peak = 0;
      final answers = await mapBounded<int, int>(
        List.generate(20, (i) => i),
        3,
        (item) async {
          inFlight++;
          peak = peak > inFlight ? peak : inFlight;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          inFlight--;
          return item;
        },
      );

      expect(peak, 3);
      expect(answers, List.generate(20, (i) => i));
    });

    test('an empty walk answers empty', () async {
      expect(await mapBounded<int, int>([], 3, (item) async => item), isEmpty);
    });

    test('a failed task rethrows after all its siblings settle', () async {
      final landed = <int>[];
      await expectLater(
        mapBounded<int, int>([1, 2, 3], 1, (item) async {
          await Future<void>.delayed(const Duration(milliseconds: 5));
          if (item == 1) throw StateError('boom');
          landed.add(item);
          return item;
        }),
        throwsStateError,
      );
      // Every item got its turn: one failure does not abandon the
      // rest of the batch, and the caller learns the first one.
      expect(landed, [2, 3]);
    });

    test('a task that catches its own failure keeps the rest going', () async {
      // The pool itself rethrows the first failure; a caller who wants
      // a soft landing — like the favorites cleanup — catches inside
      // its own task and answers with a fallback.
      final answers = await mapBounded<int, bool>(
        List.generate(5, (i) => i),
        2,
        (item) async {
          try {
            if (item == 2) throw StateError('one bad egg');
            return true;
          } on Object {
            return false;
          }
        },
      );

      expect(answers, [true, true, false, true, true]);
    });
  });
}
