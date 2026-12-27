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

  group('Roman, Chinese, and description link fallbacks (#66)', () {
    test('parses Roman and Chinese numeral chapter labels', () {
      final ch2 = parsePoolChapter('不纯的思想_II');
      final ch3 = parsePoolChapter('不纯的思想_III');
      expect(ch2?.chapter, 2);
      expect(ch3?.chapter, 3);
      expect(ch2?.seriesKey, ch3?.seriesKey);

      final cn1 = parsePoolChapter('测试系列_第一章');
      final cn2 = parsePoolChapter('测试系列_第二章');
      expect(cn1?.chapter, 1);
      expect(cn2?.chapter, 2);
      expect(cn1?.seriesKey, cn2?.seriesKey);
    });

    test('extracts previous and next pool IDs from descriptions', () {
      final links = parsePoolDescriptionLinks(
        '上一章: pool #100\n下一章: https://e621.net/pools/102',
        currentPoolId: 101,
      );
      expect(links.previousId, 100);
      expect(links.nextId, 102);
      expect(links.allIds, [100, 102]);
    });

    test('roman branch requires a token boundary inside chapter labels', () {
      // "liv" inside an ordinary trailing word must not read as chapter 54.
      expect(parsePoolChapter('series_ch_live'), isNull);
      expect(parsePoolChapter('series_ch_ivy'), isNull);
      // Real roman labels still parse, in both cases and positions.
      expect(parsePoolChapter('series_ch_iv')?.chapter, 4);
      expect(parsePoolChapter('series_ii')?.chapter, 2);
      expect(parsePoolChapter('不纯的思想_II')?.chapter, 2);
    });

    test('"last" is not a previous keyword and "continued" is a next one', () {
      final links = parsePoolDescriptionLinks(
        'Part 3 of 5. First: pool #1, Last: pool #5. Next: pool #7',
        currentPoolId: 3,
      );
      // "Last" points at the final chapter, not at the previous one.
      expect(links.previousId, isNull);
      expect(links.nextId, 7);
      expect(links.allIds, [1, 5, 7]);

      final continued = parsePoolDescriptionLinks(
        'Continued in pool #200',
        currentPoolId: 199,
      );
      expect(continued.nextId, 200);
    });
  });
}
