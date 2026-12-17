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

/// Extracted pool navigation links from a pool description (issue #66).
class PoolDescriptionLinks {
  const PoolDescriptionLinks({
    this.previousId,
    this.nextId,
    this.allIds = const [],
  });

  final int? previousId;
  final int? nextId;
  final List<int> allIds;

  bool get hasAny => previousId != null || nextId != null || allIds.isNotEmpty;
}

const Map<String, int> _romanValues = {
  'I': 1,
  'V': 5,
  'X': 10,
  'L': 50,
  'C': 100,
};

const Map<String, int> _chineseDigits = {
  '零': 0,
  '〇': 0,
  '一': 1,
  '二': 2,
  '两': 2,
  '三': 3,
  '四': 4,
  '五': 5,
  '六': 6,
  '七': 7,
  '八': 8,
  '九': 9,
};

int? _parseRoman(String raw) {
  final upper = raw.toUpperCase();
  if (upper.isEmpty) return null;
  if (!RegExp(r'^[IVXLC]+$').hasMatch(upper)) return null;
  int total = 0;
  int prev = 0;
  for (int i = upper.length - 1; i >= 0; i--) {
    final val = _romanValues[upper[i]] ?? 0;
    if (val < prev) {
      total -= val;
    } else {
      total += val;
      prev = val;
    }
  }
  return total > 0 && total <= 100 ? total : null;
}

int? _parseChineseNumber(String raw) {
  if (raw.isEmpty) return null;
  if (raw == '十') return 10;
  if (raw.contains('十')) {
    final parts = raw.split('十');
    if (parts.length != 2) return null;
    final tens = parts[0].isEmpty ? 1 : _chineseDigits[parts[0]];
    final ones = parts[1].isEmpty ? 0 : _chineseDigits[parts[1]];
    if (tens == null || ones == null) return null;
    return tens * 10 + ones;
  }
  return _chineseDigits[raw];
}

int? _parseChapterNumber(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final arabic = int.tryParse(trimmed);
  if (arabic != null && arabic > 0) return arabic;
  final chinese = _parseChineseNumber(trimmed);
  if (chinese != null && chinese > 0) return chinese;
  return _parseRoman(trimmed);
}

final List<RegExp> _chapterPatterns = [
  // e.g. series_chapter_2, series_ch._II, series_part_03, series_ep2, series_vol_1
  // The roman branch needs a trailing boundary so "series_ch_live" does
  // not read the "liv" inside an ordinary word as chapter 54.
  RegExp(
    r'^(.*?)[_\s\-\.:]*(?:chapter|chap|ch\.?|part|pt\.?|episode|ep\.?|vol\.?)[_\s\-\.:]*(\d+|[ivxlc]+(?=[_\s\-\.:]|$))(?:[_\s\-\.:]*.*)?$',
    caseSensitive: false,
  ),
  // e.g. series_第2章 / series_第02话 / series_第二章
  RegExp(r'^(.*?)[_\s\-]*第\s*([0-9零〇一二两三四五六七八九十]+)\s*[章节话回卷].*$'),
  // e.g. series_(2) or series_(II)
  RegExp(r'^(.*?)[_\s\-]*\((\d+|[ivxlc]+)\)\s*$', caseSensitive: false),
  // e.g. series_02 or series_II (roman case-insensitive: series_ii too)
  RegExp(r'^(.*?)[_\s\-]+(\d{1,4}|[ivxlc]{1,5})$', caseSensitive: false),
];

/// Attempts to extract a series name and chapter number from [poolName].
PoolChapterInfo? parsePoolChapter(String poolName) {
  final String trimmed = poolName.trim();
  if (trimmed.isEmpty) return null;
  for (final RegExp pattern in _chapterPatterns) {
    final Match? match = pattern.firstMatch(trimmed);
    if (match == null) continue;
    final String rawPrefix = match.group(1)?.trim() ?? '';
    final int? number = _parseChapterNumber(match.group(2) ?? '');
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

final RegExp _descriptionPoolLinkPattern = RegExp(
  r'(?:pool\s*[:#]\s*(\d+)|https?://(?:e621|e926)\.net/pools/(\d+)|/pools/(\d+))',
  caseSensitive: false,
);

// "last" is deliberately NOT a previous-keyword: "Last: pool #5" in a
// series index points at the final chapter, not the previous one.
final RegExp _prevKeywordPattern = RegExp(
  r'\b(?:prev|previous|back)\b|上一|前一|上篇|上章|上集',
  caseSensitive: false,
);

// continu\w* also catches "continued"/"continues" before a pool link.
final RegExp _nextKeywordPattern = RegExp(
  r'\b(?:next|continu\w*)\b|下一|后一|下篇|下章|下集|续篇|续章',
  caseSensitive: false,
);

/// Extracts adjacent pool links from [description] as a fallback when pool
/// naming conventions are irregular (issue #66).
PoolDescriptionLinks parsePoolDescriptionLinks(
  String description, {
  int? currentPoolId,
}) {
  if (description.trim().isEmpty) return const PoolDescriptionLinks();
  int? previousId;
  int? nextId;
  final List<int> allIds = [];

  for (final Match match in _descriptionPoolLinkPattern.allMatches(
    description,
  )) {
    final String? rawId = match.group(1) ?? match.group(2) ?? match.group(3);
    final int? id = int.tryParse(rawId ?? '');
    if (id == null || id <= 0 || id == currentPoolId) continue;
    if (!allIds.contains(id)) allIds.add(id);

    final int lineStart = description.lastIndexOf('\n', match.start);
    final String contextBefore = description
        .substring(
          (match.start - 32).clamp(
            lineStart == -1 ? 0 : lineStart + 1,
            match.start,
          ),
          match.start,
        )
        .toLowerCase();

    if (previousId == null && _prevKeywordPattern.hasMatch(contextBefore)) {
      previousId = id;
    } else if (nextId == null && _nextKeywordPattern.hasMatch(contextBefore)) {
      nextId = id;
    }
  }

  return PoolDescriptionLinks(
    previousId: previousId,
    nextId: nextId,
    allIds: allIds,
  );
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
