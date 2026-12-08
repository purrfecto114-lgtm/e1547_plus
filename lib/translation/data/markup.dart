/// Placeholder extraction and restoration for DText markup.
///
/// The translation engine must never see raw DText: `[b]`, `[quote]` and
/// `[url=...]` tags would be mangled or misunderstood by any engine. The
/// protector swaps every tag for a placeholder made of private-use
/// runes — which no engine treats as markup and no translation rewrites
/// — and puts the tags back after the answer returns.
library;

/// Holds the tags of one text across a translation.
///
/// One protector holds one text: [protect] clears its map before it
/// fills it, and [restore] puts the tags back where the placeholders
/// are. The class is plain and mutable, never `const`: a const
/// instance would share one placeholder map across every use.
class MarkupProtector {
  static final RegExp _tag = RegExp(r'\[[^\[\]]+\]');

  /// A placeholder as an engine may leave it: padded with spaces
  /// around its index, or with its runes swapped.
  static final RegExp _paddedPlaceholder = RegExp(
    '[\uE000\uE001]\\s*(\\d+)\\s*[\uE000\uE001]',
  );

  /// A placeholder rune escaped into a numeric character reference by
  /// an html-shaped engine.
  static final RegExp _escapedPlaceholder = RegExp('&#(5734[45]);');

  /// Whatever an engine may leave of a placeholder after the restore
  /// took its toll: an opening rune with or without its index, or a
  /// lone closing rune.
  static final RegExp _strayRunes = RegExp('\uE000\\s*\\d*|\uE001');

  final Map<String, String> _placeholders = {};

  String _placeholder(int index) => '\uE000$index\uE001';

  /// Returns [dtext] with every DText tag replaced by a placeholder.
  String protect(String dtext) {
    _placeholders.clear();
    var index = 0;
    return dtext.replaceAllMapped(_tag, (match) {
      final placeholder = _placeholder(index++);
      _placeholders[placeholder] = match[0]!;
      return placeholder;
    });
  }

  /// Puts the placeholders of the protected text back into
  /// [translated].
  ///
  /// The answer may not carry the placeholders intact: an engine pads
  /// them with spaces, escapes their runes into numeric character
  /// references, or eats a rune altogether. The restore unescapes and
  /// matches what it can, and drops what is beyond repair — a dropped
  /// tag is a lost layout, but a private-use rune on the screen is
  /// tofu no reader should ever see.
  String restore(String translated) {
    final unescaped = translated.replaceAllMapped(
      _escapedPlaceholder,
      (match) => String.fromCharCode(int.parse(match[1]!)),
    );
    final restored = unescaped.replaceAllMapped(_paddedPlaceholder, (match) {
      final placeholder = '\uE000${match[1]}\uE001';
      return _placeholders[placeholder] ?? '';
    });
    final cleaned = restored.replaceAll(_strayRunes, '');
    // An answer may only move the tags the source had, never invent
    // them: a translation that grew a `url` tag the original never
    // carried is a crafted link, not a translation. Dropping tags
    // stays allowed — engines eat placeholders despite the prompt, and
    // a lost layout beats a refused translation. The extra tags are
    // stripped so they never reach the screen.
    final sourceTags = _placeholders.values.toList(growable: false);
    if (sourceTags.isEmpty) return cleaned;
    final tagPattern = RegExp(r'\[[^\[\]]+\]');
    final answerTags = tagPattern
        .allMatches(cleaned)
        .map((m) => m[0]!)
        .toList();
    if (answerTags.length <= sourceTags.length) return cleaned;
    final budget = <String, int>{};
    for (final tag in sourceTags) {
      budget[tag] = (budget[tag] ?? 0) + 1;
    }
    var stripped = cleaned;
    for (final tag in answerTags) {
      if ((budget[tag] ?? 0) > 0) {
        budget[tag] = budget[tag]! - 1;
      } else {
        stripped = stripped.replaceFirst(tag, '');
      }
    }
    return stripped;
  }

  /// The tags of [dtext], in order of appearance, opening and closing
  /// alike.
  List<String> extractTags(String dtext) =>
      _tag.allMatches(dtext).map((match) => match[0]!).toList();
}
