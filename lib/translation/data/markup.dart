/// Placeholder extraction and restoration for DText markup.
///
/// The translation engine must never see raw DText: `[b]`, `[quote]` and
/// `[url=...]` tags would be mangled or understood as markup by any
/// engine, and the bare id links — `pool #50023`, `user #123` — would
/// have their prefix translated (`pool` becomes `池`), which the
/// grammar's `\bpool\s*#` no longer recognizes. The protector swaps
/// every tag and every id link for a placeholder made of private-use
/// runes — which no engine treats as markup and no translation
/// rewrites — and puts them back after the answer returns.
library;

/// Holds the tags of one text across a translation.
///
/// One protector holds one text: [protect] clears its map before it
/// fills it, and [restore] puts the tags back where the placeholders
/// are. The class is plain and mutable, never `const`: a const
/// instance would share one placeholder map across every use.
class MarkupProtector {
  static final RegExp _tag = RegExp(r'\[[^\[\]]+\]');

  /// The bare id links of DText: `pool #50023`, `topic #99`, and every
  /// other `prefix #number` the grammar turns into a link.
  ///
  /// The prefixes are the grammar's own id-link vocabulary; keeping a
  /// second copy here is the price of the translation layer staying
  /// ignorant of the grammar's parser, and the tests keep the two in
  /// step. The lookbehind keeps a word like `carpool #1` out: its
  /// `pool` is part of a longer word, not a link prefix.
  static final RegExp _idLink = RegExp(
    r'(?<![a-z])(?:post changes|take down request|take down|takedown request'
    r'|takedown|mod action|post|thumb|flag|note|forum|topic|comment|pool'
    r'|user|artist|ban|bur|alias|implication|record|wiki|set|blip|ticket)'
    r'\s+#(\d+)(?!\w)',
    caseSensitive: false,
  );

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

  /// The index digits an engine leaves when it ate both runes of a
  /// placeholder: a digit run at the start of the text, or one that
  /// follows whitespace or an opening bracket — the places a
  /// placeholder could have stood before the engine swallowed its
  /// runes. Digits inside a word are the translation's own numbers and
  /// never match.
  static final RegExp _residualIndex = RegExp(
    r'(?:(?<=^)|(?<=[\s\[]))(\d+)(?=[\s\[,!.\]]|$)',
  );

  final Map<String, String> _placeholders = {};

  String _placeholder(int index) => '\uE000$index\uE001';

  /// Returns [dtext] with every DText tag and id link replaced by a
  /// placeholder.
  String protect(String dtext) {
    _placeholders.clear();
    var index = 0;
    String placeholderFor(String text) {
      final placeholder = _placeholder(index++);
      _placeholders[placeholder] = text;
      return placeholder;
    }

    // The tags go first: a `[url=...]` label may hold an id link, and
    // the placeholder the label becomes leaves the link nothing to
    // match against — the link rides inside the tag's placeholder,
    // safe from the engine with the tag itself.
    final tagged = dtext.replaceAllMapped(_tag, (match) {
      return placeholderFor(match[0]!);
    });
    return tagged.replaceAllMapped(_idLink, (match) {
      return placeholderFor(match[0]!);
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
    // An engine that ate both runes of a placeholder leaves its index
    // digit behind — a lone `0` in front of a quote block that no
    // regex above could recognize as a placeholder. A digit run
    // directly against the start of the text, or wedged between
    // whitespace and punctuation the markup uses, is only ever the
    // residue of this protection: a translation never grows leading
    // digits out of nowhere. Cleaning it costs an engine-padded real
    // digit at worst, which the padded restore above has already
    // handled for the placeholders that survived.
    final residueCleaned = cleaned.replaceAllMapped(_residualIndex, (match) {
      // Only the digit runs that name a placeholder this text actually
      // had count as residue; anything else is the translation's own
      // number and stays.
      final index = int.tryParse(match[1]!);
      if (index == null) return match[0]!;
      final placeholder = _placeholder(index);
      return _placeholders.containsKey(placeholder) ? '' : match[0]!;
    });
    // Removing a residue at the text's start or a doubled space it
    // leaves behind would otherwise trade a stray digit for stray
    // whitespace.
    final whitespaceTrimmed = residueCleaned
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trimLeft();
    // An answer may only move the tags the source had, never invent
    // them: a translation that grew a `url` tag the original never
    // carried is a crafted link, not a translation. Dropping tags
    // stays allowed — engines eat placeholders despite the prompt, and
    // a lost layout beats a refused translation. The extra tags are
    // stripped so they never reach the screen.
    final sourceTags = _placeholders.values.toList(growable: false);
    if (sourceTags.isEmpty) return whitespaceTrimmed;
    final tagPattern = RegExp(r'\[[^\[\]]+\]');
    final answerTags = tagPattern
        .allMatches(whitespaceTrimmed)
        .map((m) => m[0]!)
        .toList();
    if (answerTags.length <= sourceTags.length) return whitespaceTrimmed;
    final budget = <String, int>{};
    for (final tag in sourceTags) {
      budget[tag] = (budget[tag] ?? 0) + 1;
    }
    var stripped = whitespaceTrimmed;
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
