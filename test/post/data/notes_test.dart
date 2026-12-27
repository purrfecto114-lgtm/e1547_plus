import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
  group('PostNoteStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('saves, reads, updates, and deletes notes with persistence', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = PostNoteStore(prefs);

      expect(store.noteFor(101), isNull);
      expect(store.hasNote(101), isFalse);

      await store.setNote(101, '  bug check #41  ');
      expect(store.noteFor(101), 'bug check #41');
      expect(store.hasNote(101), isTrue);

      final reloaded = PostNoteStore(prefs);
      expect(reloaded.noteFor(101), 'bug check #41');

      await store.setNote(101, '   ');
      expect(store.noteFor(101), isNull);
      expect(store.hasNote(101), isFalse);
    });
  });
}
