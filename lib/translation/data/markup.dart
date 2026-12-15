/// Placeholder extraction and restoration for DText markup.
///
/// The translation engine must never see raw DText: `[b]`, `[quote]` and
/// `[url=...]` tags would be mangled or understood as markup; Textile
/// block markers (`h2.`, `* `) can be translated as ordinary words and
/// stop the DText grammar recognizing the block; and bare id links —
/// `pool #50023`, `user #123` — can lose their prefixes (`pool` becomes
/// `池`). The protector swaps those syntax markers for private-use
/// placeholders, which translation engines normally leave alone, and
/// puts them back after the answer returns.
library;

/// Holds the tags of one text across a translation.
///
/// One protector holds one text: [protect] clears its map before it
/// fills it, and [restore] puts the tags back where the placeholders
/// are. The class is plain and mutable, never `const`: a const
/// instance would share one placeholder map across every use.
class MarkupProtector {
  static final RegExp _tag = RegExp(r'\[[^\[\]]+\]');

  /// DText's Textile-style block markers are syntax too: headings start
  /// with `h1.` through `h6.`, and list items start with one or more `*`
  /// followed by a space. Leaving them in the text lets a translator
  /// change `h2.` into `h2。` or split the marker away from its line.
  /// The line anchors ride the multiLine flag: Dart's RegExp speaks the
  /// ECMAScript dialect, which has no inline `(?m)` group.
  static final RegExp _textileBlockMarker = RegExp(
    r'^(?:h[1-6]\.|\*+(?= ))',
    multiLine: true,
    caseSensitive: false,
  );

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
  /// around its index, or with its runes swapped. Group 1 (before the
  /// runes) and group 3 (after them) record whatever whitespace the
  /// engine grew around the whole placeholder, so a restore can drop
  /// it where the source had none.
  static final RegExp _paddedPlaceholder = RegExp(
    r'(\s*)[\uE000\uE001]\s*(\d+)\s*[\uE000\uE001](\s*)',
  );

  /// A placeholder rune escaped into a numeric character reference by
  /// an html-shaped engine.
  static final RegExp _escapedPlaceholder = RegExp('&#(5734[45]);');

  /// The named character references an html-shaped answer carries.
  ///
  /// The primary google endpoint rides `format=html`, and an answer
  /// with an apostrophe came back as `it&apos;s` — the entity landed on
  /// the screen where the character belonged. One pass, no chaining:
  /// an `&amp;apos;` the engine double-escaped decodes to the literal
  /// `&apos;` a reader may have meant, and stops there.
  static final RegExp _namedEntity = RegExp(
    '&(?:apos|quot|lt|gt|nbsp|amp|hellip|mdash|ndash'
    '|#x27|#39|#160|#8217|#x2019|#8212|#x2014|#8211|#x2013|#8230|#x2026);',
  );

  /// What a matched character reference stands for.
  static String _entityOf(String reference) => switch (reference) {
    '&apos;' || '&#39;' || '&#x27;' => "'",
    '&quot;' => '"',
    '&lt;' => '<',
    '&gt;' => '>',
    '&nbsp;' || '&#160;' => ' ',
    '&amp;' => '&',
    '&hellip;' || '&#8230;' || '&#x2026;' => '…',
    '&mdash;' || '&#8212;' || '&#x2014;' => '—',
    '&ndash;' || '&#8211;' || '&#x2013;' => '–',
    '&#8217;' || '&#x2019;' => '’',
    _ => reference,
  };

  /// Whatever an engine may leave of a placeholder after the restore
  /// took its toll: an opening rune with or without its index, or a
  /// lone closing rune.
  // The closing rune never survives the pipeline: the answers carry
  // the opening rune in its place (issue #59 probes), and a stray
  // index digit can hug the rune on either side — both are placeholder
  // debris, never the translation's own text.
  static final RegExp _strayRunes = RegExp(
    '\uE000\\s*\\d*|\\d*\\s*\uE000|\uE001',
  );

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

  /// The whitespace the source itself had on each side of a
  /// placeholder, keyed by the placeholder: left then right. The
  /// restore puts it back in place of whatever the engine grew there:
  /// an engine that pads a restored `[u]` with a newline on its inside
  /// turns `[u]text[/u]` into `[u]\ntext [/u]`, and the grammar then
  /// reads the tags as plain text and the style is lost; an engine
  /// that swallows the source's own break instead gets it back.
  final Map<String, (String, String)> _padding = {};

  String _placeholder(int index) => '\uE000$index\uE001';

  static bool _isWs(int codeUnit) =>
      codeUnit == 0x20 ||
      codeUnit == 0x09 ||
      codeUnit == 0x0a ||
      codeUnit == 0x0d;

  /// Returns [dtext] with every DText tag and id link replaced by a
  /// placeholder.
  String protect(String dtext) {
    _placeholders.clear();
    _padding.clear();
    var index = 0;
    // The subject is the string the matches come from: dtext for the
    // tag pass, the already-substituted text for the id link pass. A
    // neighbour that became a placeholder rune was a tag in the
    // source — its padding is what this pass leaves there.
    String placeholderFor(String subject, String text, int start, int end) {
      final placeholder = _placeholder(index++);
      _placeholders[placeholder] = text;
      // Scanned outwards, each run collected in one buffer; the left
      // one is read backwards at the end to face the placeholder.
      final leftBuffer = StringBuffer();
      var i = start - 1;
      while (i >= 0 && _isWs(subject.codeUnitAt(i))) {
        leftBuffer.writeCharCode(subject.codeUnitAt(i));
        i--;
      }
      final left = String.fromCharCodes(
        leftBuffer.toString().codeUnits.reversed,
      );
      final rightBuffer = StringBuffer();
      var j = end;
      while (j < subject.length && _isWs(subject.codeUnitAt(j))) {
        rightBuffer.writeCharCode(subject.codeUnitAt(j));
        j++;
      }
      _padding[placeholder] = (left, rightBuffer.toString());
      return placeholder;
    }

    // The tags go first: a `[url=...]` label may hold an id link, and
    // the placeholder the label becomes leaves the link nothing to
    // match against — the link rides inside the tag's placeholder,
    // safe from the engine with the tag itself.
    final tagged = dtext.replaceAllMapped(_tag, (match) {
      return placeholderFor(dtext, match[0]!, match.start, match.end);
    });
    final linked = tagged.replaceAllMapped(_idLink, (match) {
      return placeholderFor(tagged, match[0]!, match.start, match.end);
    });
    return linked.replaceAllMapped(_textileBlockMarker, (match) {
      return placeholderFor(linked, match[0]!, match.start, match.end);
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
    final unescaped = translated
        .replaceAllMapped(_namedEntity, (match) => _entityOf(match[0]!))
        .replaceAllMapped(
          _escapedPlaceholder,
          (match) => String.fromCharCode(int.parse(match[1]!)),
        );
    final restored = unescaped.replaceAllMapped(_paddedPlaceholder, (match) {
      final placeholder = '\uE000${match[2]}\uE001';
      final tag = _placeholders[placeholder] ?? '';
      // The source's own padding goes back wherever the engine left
      // anything — or nothing — in its place: an invented newline on a
      // tag's inside turns `[u]text[/u]` into `[u]\ntext [/u]`, the
      // grammar reads the tags as plain text and the style is lost,
      // and a source's own break an engine swallowed comes back. What
      // the engine grew is never trusted.
      final (wsBefore, wsAfter) = _padding[placeholder] ?? ('', '');
      var restoredTag = tag;
      if (wsBefore.isEmpty) {
        restoredTag = restoredTag.replaceFirst(RegExp(r'^\s+'), '');
      }
      if (wsAfter.isEmpty) {
        restoredTag = restoredTag.replaceFirst(RegExp(r'\s+$'), '');
      }
      return '$wsBefore$restoredTag$wsAfter';
    });
    final cleaned = restored.replaceAll(_strayRunes, '');
    // An engine that ate both runes of a placeholder leaves its index
    // digit behind — a lone `0` in front of a quote block that no
    // regex above could recognize as a placeholder. The permission to
    // clean such a digit rides the square-bracket tags only: every
    // Textile marker and id link consumes an index too, and a long
    // post of headings and lists fills the index space past the
    // numbers the text itself carries — letting them vouch deleted
    // the translation's own digits ("3 apples" lost its three) and the
    // wrong translation rode into the cache. A marker's residue, if an
    // engine ever leaves one, costs a stray digit on the screen; a
    // tag's residue, the common shape, still sweeps.
    final tagIndices = {
      for (final entry in _placeholders.entries)
        if (entry.value.startsWith('[') && entry.value.endsWith(']')) entry.key,
    };
    final residueCleaned = cleaned.replaceAllMapped(_residualIndex, (match) {
      // Only the digit runs that name a square-bracket tag this text
      // actually had count as residue; anything else is the
      // translation's own number and stays.
      final index = int.tryParse(match[1]!);
      if (index == null) return match[0]!;
      return tagIndices.contains(_placeholder(index)) ? '' : match[0]!;
    });
    // Removing a residue at the text's start or a doubled space it
    // leaves behind would otherwise trade a stray digit for stray
    // whitespace. The sweep is whole-text on purpose: adjacent
    // placeholders share one source space and each reapplication
    // answers it, so a round trip answers doubles the source never
    // had — the id-link round trip pins the collapse.
    final whitespaceTrimmed = residueCleaned
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trimLeft();
    // An answer may only move the tags the source had, never invent
    // them: a translation that grew a `url` tag the original never
    // carried is a crafted link, not a translation. Dropping tags
    // stays allowed — engines eat placeholders despite the prompt, and
    // a lost layout beats a refused translation. The extra tags are
    // stripped so they never reach the screen.
    // Only square-bracket tags count toward the answer's tag budget.
    // Textile block markers are placeholders too, but they are not tags
    // and must not make room for tags an engine invents.
    final sourceTags = _placeholders.values
        .where((value) => value.startsWith('[') && value.endsWith(']'))
        .toList(growable: false);
    final tagPattern = RegExp(r'\[[^\[\]]+\]');
    final answerTags = tagPattern
        .allMatches(whitespaceTrimmed)
        .map((m) => m[0]!)
        .toList();
    if (answerTags.length <= sourceTags.length) {
      return _balancePairs(whitespaceTrimmed);
    }
    final budget = <String, int>{};
    for (final tag in sourceTags) {
      budget[tag] = (budget[tag] ?? 0) + 1;
    }
    var stripped = whitespaceTrimmed;
    for (final tag in answerTags) {
      if ((budget[tag] ?? 0) > 0) {
        budget[tag] = budget[tag]! - 1;
      } else {
        // The excess occurrence is the engine's duplicate: a closer
        // that came back as its opener's index (issue #59 probes)
        // answers the same tag twice, and dropping the LAST keeps the
        // opener the source placed — the balance pass below then
        // re-synthesizes the real closer around the content instead
        // of stranding a pair where the source had none.
        final last = stripped.lastIndexOf(tag);
        stripped =
            stripped.substring(0, last) + stripped.substring(last + tag.length);
      }
    }
    return _balancePairs(stripped);
  }

  /// The tags the DText grammar parses as opening and closing pairs.
  ///
  /// A second copy of the grammar's pair vocabulary, the same price
  /// the id link list pays: the translation layer stays ignorant of
  /// the grammar's parser, and the tests keep the two in step.
  static const List<String> _pairedTags = [
    'quote',
    'section',
    'spoiler',
    'code',
  ];

  /// The openers and closers whose spelling the generic `\[$tag\]`
  /// shape misses.
  ///
  /// The grammar accepts a plural `[spoilers]` open and close (and
  /// renders a stray `[/spoilers]` as literal text, so the plural is a
  /// real spelling), and a `[section,expanded]` open. A pair pass that
  /// reads only the bare spelling leaves the odd one unbalanced: an
  /// eaten partner's survivor then swallows every block after it or
  /// shows as a bare literal tag — exactly what this pass exists to
  /// prevent.
  static final Map<String, RegExp> _openerOverrides = {
    'spoiler': RegExp(r'\[spoilers?(?:=[^\]]*)?\]', caseSensitive: false),
    'section': RegExp(
      r'\[section(?:=[^\]]*|,expanded(?:=[^\]]*)?)?\]',
      caseSensitive: false,
    ),
  };
  static final Map<String, RegExp> _closerOverrides = {
    'spoiler': RegExp(r'\[/spoilers?\]', caseSensitive: false),
  };

  /// Removes container pairs whose opener and closer sit adjacent.
  static String _dropEmptyContainers(String text) {
    var result = text;
    for (final tag in _pairedTags) {
      final opener =
          _openerOverrides[tag] ??
          RegExp('\\[$tag(?:=[^\\]]*)?\\]', caseSensitive: false);
      final closer =
          _closerOverrides[tag] ?? RegExp('\\[/$tag\\]', caseSensitive: false);
      result = result.replaceAllMapped(
        RegExp('${opener.pattern}\\s*${closer.pattern}', caseSensitive: false),
        (match) => '',
      );
    }
    return result;
  }

  /// Drops the tags an engine left without their partner — except a
  /// quote, which gets its partner re-synthesized instead.
  ///
  /// An engine that ate a placeholder's runes takes its tag with it,
  /// and the partner comes back alone: a stray closing tag renders as
  /// literal text — a reader saw a bare `[/quote]` where a quote had
  /// been — and an unclosed opening tag swallows every block after it
  /// into the block it opens. The lost tag is gone for good, and for
  /// most tags the survivor is dropped with it, the content it held
  /// staying inline. A quote's content is different: a reply quoted
  /// someone, and a reader who cannot tell the quote from the reply
  /// reads the comment wrong — so the quote gets its missing partner
  /// back at the paragraph boundary nearest the orphan, and the
  /// content in between is a quote block again (issue #41: the
  /// swallowed quote header left the quoted words indistinguishable
  /// from the reply's own).
  String _balancePairs(String text) {
    // A container whose opener and closer came back adjacent carries
    // nothing: the engine moved the whole pair away from the content
    // it held (issue #59 — a description's quote pair answered at the
    // tail left the translated text outside an empty frame). The bare
    // frame renders as an empty box; dropping it keeps the translated
    // text alone on the screen — sane, if unstyled. A pair an author
    // wrote empty by hand rendered the same empty frame, so nothing
    // of theirs is lost.
    var result = _dropEmptyContainers(text);
    for (final tag in _pairedTags) {
      final opener =
          _openerOverrides[tag] ??
          RegExp('\\[$tag(?:=[^\\]]*)?\\]', caseSensitive: false);
      final closer =
          _closerOverrides[tag] ?? RegExp('\\[/$tag\\]', caseSensitive: false);
      final matches = <(int, int, bool)>[];
      for (final match in opener.allMatches(result)) {
        matches.add((match.start, match.end, true));
      }
      for (final match in closer.allMatches(result)) {
        matches.add((match.start, match.end, false));
      }
      matches.sort((a, b) => a.$1.compareTo(b.$1));
      final openStack = <(int, int)>[];
      final removals = <(int, int)>[];
      final insertions = <(int, String)>[];
      for (final (start, end, isOpener) in matches) {
        if (isOpener) {
          openStack.add((start, end));
        } else if (openStack.isNotEmpty) {
          openStack.removeLast();
        } else if (tag == 'quote' && !_insideCodeBlock(result, start)) {
          // The opener is gone; the content it opened still ends at
          // this closer. The quote re-opens at the start of the
          // paragraph the closer ends in — the nearest boundary a
          // quote plausibly began at.
          final insertAt = _paragraphStartBefore(result, start);
          insertions.add((insertAt, '[quote]'));
        } else if (!_insideCodeBlock(result, start)) {
          removals.add((start, end));
        }
        // An orphan inside a code block stays: the block's content is
        // verbatim, and the source may well have written the tag as
        // content — deleting it rewrites the text the reader asked to
        // see (a tutorial's `syntax: [quote] opens a quote` lost its
        // word for it). The grammar renders the literal harmlessly.
      }
      for (final (start, end) in openStack) {
        if (tag == 'quote' && !_insideCodeBlock(result, start)) {
          // The closer is gone; the content it closed starts at this
          // opener. The quote closes at the end of the paragraph the
          // opener begins in.
          insertions.add((_paragraphEndAfter(result, end), '[/quote]'));
        } else if (!_insideCodeBlock(result, start)) {
          removals.add((start, end));
        }
      }
      if (removals.isEmpty && insertions.isEmpty) continue;
      // Spans never overlap within one family; insertions sit at
      // boundaries, never inside a removed span, so one left-to-right
      // walk applies them all without moving the others' offsets.
      final edits = <(int, int, String)>[
        for (final (start, end) in removals) (start, end, ''),
        for (final (at, text) in insertions) (at, at, text),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      final buffer = StringBuffer();
      var cursor = 0;
      for (final (start, end, replacement) in edits) {
        if (start < cursor) continue;
        buffer.write(result.substring(cursor, start));
        buffer.write(replacement);
        cursor = end;
      }
      buffer.write(result.substring(cursor));
      result = buffer.toString();
    }
    // The balancing itself can pair a survivor with a synthesized
    // partner around no content at all — an opener the source placed
    // at a paragraph's end answers a closer right beside it. The drop
    // runs once more at the exit, so no empty frame the pass itself
    // assembled reaches the screen.
    return _dropEmptyContainers(result);
  }

  /// The tags of [dtext], in order of appearance, opening and closing
  /// alike.
  List<String> extractTags(String dtext) =>
      _tag.allMatches(dtext).map((match) => match[0]!).toList();

  static final RegExp _paragraphBreak = RegExp(r'\r?\n\r?\n');
  static final RegExp _lineBreak = RegExp(r'\r?\n');
  static final RegExp _codeOpener = RegExp(
    r'\[code(?:=[^\]]*)?\]',
    caseSensitive: false,
  );
  static final RegExp _codeCloser = RegExp(r'\[/code\]', caseSensitive: false);

  /// Where the paragraph containing [end] begins.
  ///
  /// The bodies e621 carries end their lines with a carriage return,
  /// so both break shapes count.
  int _paragraphStartBefore(String text, int end) {
    final breaks = _paragraphBreak
        .allMatches(text)
        .where((m) => m.end <= end)
        .toList();
    if (breaks.isNotEmpty) return breaks.last.end;
    final lines = _lineBreak
        .allMatches(text)
        .where((m) => m.end <= end)
        .toList();
    if (lines.isNotEmpty) return lines.last.end;
    return 0;
  }

  /// Where the paragraph beginning at [start] ends.
  int _paragraphEndAfter(String text, int start) {
    final paragraph = _paragraphBreak.firstMatch(text.substring(start));
    if (paragraph != null) return start + paragraph.start;
    final line = _lineBreak.firstMatch(text.substring(start));
    if (line != null) return start + line.start;
    return text.length;
  }

  /// Whether [position] sits inside an unclosed code block.
  ///
  /// A quote tag an engine left orphaned inside verbatim content must
  /// drop, not re-synthesize: its partner would land outside the code
  /// block and misquote everything after it.
  bool _insideCodeBlock(String text, int position) {
    var depth = 0;
    final matches = <(int, int, bool)>[];
    for (final m in _codeOpener.allMatches(text)) {
      matches.add((m.start, m.end, true));
    }
    for (final m in _codeCloser.allMatches(text)) {
      matches.add((m.start, m.end, false));
    }
    matches.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (start, _, isOpener) in matches) {
      if (start >= position) break;
      depth += isOpener ? 1 : (depth > 0 ? -1 : 0);
    }
    return depth > 0;
  }
}
