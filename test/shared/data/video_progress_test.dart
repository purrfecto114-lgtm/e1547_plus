import 'package:e1547/shared/data/video_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('VideoProgressStore', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('ignores positions shorter than minSavePosition', () async {
      final store = VideoProgressStore(prefs);
      await store.save(
        1,
        position: const Duration(seconds: 2),
        duration: const Duration(minutes: 1),
      );
      expect(store.get(1), isNull);
    });

    test('saves and restores playback position across instances', () async {
      final store = VideoProgressStore(prefs);
      await store.save(
        42,
        position: const Duration(seconds: 25),
        duration: const Duration(minutes: 2),
      );

      final reloaded = VideoProgressStore(prefs);
      expect(reloaded.get(42), const Duration(seconds: 25));
    });

    test('clears saved progress when playback nears completion', () async {
      final store = VideoProgressStore(prefs);
      await store.save(
        42,
        position: const Duration(seconds: 30),
        duration: const Duration(minutes: 2),
      );
      expect(store.get(42), const Duration(seconds: 30));

      await store.save(
        42,
        position: const Duration(seconds: 118),
        duration: const Duration(minutes: 2),
      );
      expect(store.get(42), isNull);
    });

    test('evicts oldest entries beyond maxEntries', () async {
      final store = VideoProgressStore(prefs, maxEntries: 3);
      final base = DateTime(2026);
      for (int i = 1; i <= 4; i++) {
        await store.save(
          i,
          position: const Duration(seconds: 15),
          duration: const Duration(minutes: 2),
          now: base.add(Duration(minutes: i)),
        );
      }

      expect(store.get(1), isNull);
      expect(store.get(2), const Duration(seconds: 15));
      expect(store.get(3), const Duration(seconds: 15));
      expect(store.get(4), const Duration(seconds: 15));
    });
  });
}
