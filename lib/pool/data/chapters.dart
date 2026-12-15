import 'package:e1547/pool/pool.dart';

/// Parsed series & chapter index from a pool's name (issue #50).
class PoolChapterInfo {
  const PoolChapterInfo({
    required this.seriesKey,
    required this.chapter,
    required this.searchPrefix,
  });

  /// Normalized series identifier used to match sibling chapters.
  final String seriesKey;

  /// Extracted chapter / part number.
  final int chapter;

  /// Prefix suitable for `/pools.json?search[name_matches]=<prefix>*`.
  final String searchPrefix;
}

final List<RegExp> _chapterPatterns = [
  // e.g. series_chapter_2, series_ch._2, series_part_03, series_ep2, series_vol_1
  RegExp(
    r'^(.*?)[_\s\-\.:]*\b(?:chapter|chap|ch\.?|part|pt\.?|episode|ep\.?|vol\.?)[_\s\-\.:]*(\d+)(?:[_\s\-\.:]*.*)?$',
    caseSensitive: false,
  ),
  // e.g. series_第2章 / series_第02话 / series_第3回
  RegExp(r'^(.*?)[_\s\-]*第\s*(\d+)\s*[章节话回卷].*$'),
  // e.g. series_(2) or trailing _02
  RegExp(r'^(.*?)[_\s\-]*\((\d+)\)\s*$'),
  RegExp(r'^(.*?)[_\s\-]+(\d{1,4})$'),
];

/// Attempts to extract a series name and chapter number from [poolName].
PoolChapterInfo? parsePoolChapter(String poolName) {
  final String trimmed = poolName.trim();
  if (trimmed.isEmpty) return null;
  for (final RegExp pattern in _chapterPatterns) {
    final Match? match = pattern.firstMatch(trimmed);
    if (match == null) continue;
    final String rawPrefix = match.group(1)?.trim() ?? '';
    final int? number = int.tryParse(match.group(2) ?? '');
    if (rawPrefix.isEmpty || number == null) continue;
    final String normalized = rawPrefix
        .toLowerCase()
        .replaceAll(RegExp(r'[_\s\-\.:]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (normalized.isEmpty) continue;
    final String searchPrefix = rawPrefix.replaceAll(RegExp(r'[_\s\-]+$'), '');
    return PoolChapterInfo(
      seriesKey: normalized,
      chapter: number,
      searchPrefix: searchPrefix.isEmpty ? rawPrefix : searchPrefix,
    );
  }
  return null;
}

/// Finds the immediate previous and next chapters for [current] among [candidates].
({Pool? previous, Pool? next}) findAdjacentChapters(
  Pool current,
  Iterable<Pool> candidates,
) {
  final PoolChapterInfo? currentInfo = parsePoolChapter(current.name);
  if (currentInfo == null) return (previous: null, next: null);

  final List<({Pool pool, int chapter})> siblings = [];
  for (final Pool candidate in candidates) {
    if (candidate.id == current.id) continue;
    final PoolChapterInfo? info = parsePoolChapter(candidate.name);
    if (info == null) continue;
    if (info.seriesKey == currentInfo.seriesKey) {
      siblings.add((pool: candidate, chapter: info.chapter));
    }
  }
  siblings.sort((a, b) => a.chapter.compareTo(b.chapter));

  Pool? previous;
  Pool? next;
  for (final item in siblings) {
    if (item.chapter < currentInfo.chapter) {
      previous = item.pool;
    } else if (item.chapter > currentInfo.chapter && next == null) {
      next = item.pool;
    }
  }
  return (previous: previous, next: next);
}
