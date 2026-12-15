import 'package:e1547/pool/pool.dart';
import 'package:flutter_test/flutter_test.dart';

Pool _pool(int id, String name) => Pool(
  id: id,
  name: name,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  description: '',
  postIds: const [1, 2],
  postCount: 2,
  active: true,
);

void main() {
  group('parsePoolChapter', () {
    test('parses English chapter/part/episode patterns', () {
      expect(parsePoolChapter('my_comic_chapter_1')?.chapter, 1);
      expect(parsePoolChapter('my_comic_ch._2')?.chapter, 2);
      expect(parsePoolChapter('my_comic_part_03')?.chapter, 3);
      expect(parsePoolChapter('my_comic_ep4')?.chapter, 4);
      expect(
        parsePoolChapter('my_comic_chapter_1')?.seriesKey,
        parsePoolChapter('my_comic_ch._2')?.seriesKey,
      );
    });

    test('parses Chinese chapter patterns', () {
      final ch1 = parsePoolChapter('测试漫画_第1章');
      final ch2 = parsePoolChapter('测试漫画_第2章');
      expect(ch1?.chapter, 1);
      expect(ch2?.chapter, 2);
      expect(ch1?.seriesKey, ch2?.seriesKey);
    });

    test('returns null when no chapter number is present', () {
      expect(parsePoolChapter('standalone_art_pack'), isNull);
    });
  });

  group('findAdjacentChapters', () {
    test('identifies immediate previous and next chapters', () {
      final p1 = _pool(1, 'story_chapter_1');
      final p2 = _pool(2, 'story_chapter_2');
      final p3 = _pool(3, 'story_chapter_3');
      final unrelated = _pool(4, 'other_chapter_3');

      final adj = findAdjacentChapters(p2, [p3, unrelated, p1]);
      expect(adj.previous?.id, 1);
      expect(adj.next?.id, 3);
    });

    test('handles first and last chapters cleanly', () {
      final p1 = _pool(1, 'story_chapter_1');
      final p2 = _pool(2, 'story_chapter_2');

      expect(findAdjacentChapters(p1, [p2]).previous, isNull);
      expect(findAdjacentChapters(p1, [p2]).next?.id, 2);
      expect(findAdjacentChapters(p2, [p1]).previous?.id, 1);
      expect(findAdjacentChapters(p2, [p1]).next, isNull);
    });
  });
}
