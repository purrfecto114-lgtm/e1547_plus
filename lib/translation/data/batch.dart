import 'dart:convert';

import 'package:e1547/translation/translation.dart';

/// A group of texts that travels in one request.
class TranslationBatch {
  const TranslationBatch({required this.texts, required this.sourceLanguage});

  final List<String> texts;
  final String sourceLanguage;
}

/// The UTF-8 byte length of [text].
///
/// Every engine that caps a request caps it in bytes on the wire, and
/// a code-unit count undersells a CJK text by three to one: a
/// 450-character chinese description rides 1350 bytes. The batcher
/// and the engines therefore count bytes, the unit the services
/// actually enforce.
int byteLength(String text) => utf8.encode(text).length;

/// Groups [texts] into requests that respect both of the [service]'s
/// limits.
///
/// A text joins the open batch while the batch stays under both
/// `maxTextsPerRequest` and `maxCharactersPerRequest` (both counted in
/// UTF-8 bytes); a text that would overflow either limit starts a new
/// batch. A single text longer than the byte limit still gets a batch
/// of its own, so it is never dropped here — the engine below it
/// states its own refusal for it.
List<TranslationBatch> planBatches(
  List<String> texts,
  TranslationService service, {
  String sourceLanguage = 'auto',
}) {
  final batches = <TranslationBatch>[];
  var current = <String>[];
  var characters = 0;
  for (final text in texts) {
    if (current.isNotEmpty &&
        (current.length >= service.maxTextsPerRequest ||
            characters + byteLength(text) > service.maxCharactersPerRequest)) {
      batches.add(
        TranslationBatch(texts: current, sourceLanguage: sourceLanguage),
      );
      current = <String>[];
      characters = 0;
    }
    current.add(text);
    characters += byteLength(text);
  }
  if (current.isNotEmpty) {
    batches.add(
      TranslationBatch(texts: current, sourceLanguage: sourceLanguage),
    );
  }
  return batches;
}

/// The runes a placeholder is made of: an opening private-use rune,
/// its index digits, and the closing one.
final RegExp _placeholder = RegExp('[\uE000\uE001]');

/// Splits a protected [text] into segments the engine's byte [limit]
/// accepts.
///
/// A single text longer than the engine's limit used to ride alone
/// into a request the engine refused, and a long comment stayed in its
/// original language. The splitter walks sentence boundaries first —
/// the break a translation survives best — and falls back to a rune
/// boundary where a single sentence outruns the budget. A placeholder
/// is never cut open: its runes are not a place to break, so a cut
/// that lands inside one moves past its closing rune.
List<String> splitForEngine(String text, {required int limit}) {
  if (byteLength(text) <= limit) return [text];
  // Segments aim below the limit so the engine's own counting never
  // trips over the boundary.
  final target = limit - limit ~/ 5;
  final segments = <String>[];
  var start = 0;
  // The remainder's byte count is carried along instead of re-derived
  // from `text.substring(start)` every iteration: re-encoding the whole
  // tail is quadratic over a long text. The cut helpers never split a
  // surrogate pair, so the segments' byte lengths sum to the whole.
  var remaining = byteLength(text);
  while (start < text.length && remaining > limit) {
    var cut = _sentenceCut(text, start, target);
    if (cut <= start) cut = _hardCut(text, start, target);
    final segment = text.substring(start, cut);
    segments.add(segment);
    remaining -= byteLength(segment);
    start = cut;
  }
  if (start < text.length) segments.add(text.substring(start));
  return segments;
}

/// The sentence ends a break may follow.
final RegExp _sentenceEnd = RegExp('[.!?。！？…\n]');

/// The farthest sentence boundary after [start] that fits [target]
/// bytes, or -1 when none does.
int _sentenceCut(String text, int start, int target) {
  var cut = -1;
  var bytes = 0;
  for (var i = start; i < text.length; i++) {
    bytes += _byteWidth(text.codeUnitAt(i));
    if (bytes > target) break;
    if (_sentenceEnd.hasMatch(text[i])) cut = i + 1;
  }
  return cut;
}

/// A boundary cut as close to [target] bytes after [start] as the
/// text allows: the farthest whitespace first, a rune boundary
/// otherwise, moved past a placeholder it would open.
int _hardCut(String text, int start, int target) {
  var space = -1;
  var bytes = 0;
  var i = start;
  while (i < text.length) {
    final rune = text.codeUnitAt(i);
    bytes += _byteWidth(rune);
    if (bytes > target) break;
    if (rune == 0x20 || rune == 0x09 || rune == 0x0a || rune == 0x0d) {
      space = i + 1;
    }
    i++;
  }
  if (space > start) return space;
  return _runeCut(text, start, target);
}

/// A rune-boundary cut [target] bytes after [start], moved past a
/// placeholder it would open.
int _runeCut(String text, int start, int target) {
  var bytes = 0;
  var i = start;
  while (i < text.length) {
    bytes += _byteWidth(text.codeUnitAt(i));
    if (bytes > target && i > start) break;
    i++;
  }
  // A surrogate pair is one character: the cut may not fall between
  // its halves.
  if (i < text.length && _isLeadSurrogate(text.codeUnitAt(i - 1))) i++;
  // A placeholder is one unit: the cut moves past the one it lands in.
  final head = text.substring(start, i);
  final open = _placeholder.allMatches(head);
  if (open.isNotEmpty && open.length.isOdd) {
    // The last opening rune has no closing partner: the cut moves past
    // the placeholder's digits and closing rune.
    final nextClose = text.indexOf('\uE001', i);
    i = nextClose < 0 ? text.length : nextClose + 1;
  }
  return i;
}

/// The UTF-8 width of [codeUnit] on its own; a surrogate half counts
/// as part of its pair's three bytes.
int _byteWidth(int codeUnit) {
  if (codeUnit < 0x80) return 1;
  if (codeUnit < 0x800) return 2;
  return 3;
}

bool _isLeadSurrogate(int codeUnit) => codeUnit >= 0xd800 && codeUnit <= 0xdbff;
