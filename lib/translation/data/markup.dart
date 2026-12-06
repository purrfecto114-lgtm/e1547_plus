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
  String restore(String translated) {
    var result = translated;
    _placeholders.forEach((placeholder, tag) {
      result = result.replaceAll(placeholder, tag);
    });
    return result;
  }

  /// The tags of [dtext], in order of appearance, opening and closing
  /// alike.
  List<String> extractTags(String dtext) =>
      _tag.allMatches(dtext).map((match) => match[0]!).toList();
}
