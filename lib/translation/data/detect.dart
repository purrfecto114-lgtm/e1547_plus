/// Source-language detection and the script-family table.
///
/// No Dart package on pub.dev provides a language guess, so this ships
/// a small detector: it works on script ranges rather than a table of
/// individual characters, because a per-character table would miss
/// every character outside its first few dozen entries.
library;

/// The script families the skip rule needs.
enum ScriptFamily { latin, cjk, cyrillic, rtl, other }

/// The script family a language code writes in.
ScriptFamily scriptFamilyOf(String languageCode) {
  switch (baseLanguageOf(languageCode)) {
    case 'en':
    case 'de':
    case 'es':
    case 'fr':
    case 'it':
    case 'pl':
    case 'pt':
    case 'vi':
      return ScriptFamily.latin;
    case 'zh':
    case 'ja':
    case 'ko':
      return ScriptFamily.cjk;
    case 'ru':
      return ScriptFamily.cyrillic;
    case 'ar':
    case 'he':
      return ScriptFamily.rtl;
    default:
      return ScriptFamily.other;
  }
}

/// The language code without its region or script suffix.
String baseLanguageOf(String languageCode) {
  final base = languageCode.split('_').first.split('-').first;
  return base.isEmpty ? languageCode : base;
}

/// Below this length a text cannot be classified, and a wrong guess
/// costs a pointless request.
const int minimumDetectionLength = 12;

/// The words that mark a latin text as english.
///
/// Script ranges cannot tell the latin languages apart, but these
/// whole words can: a latin text without any of them is treated as an
/// unknown language and offered a translation, because one needless
/// request costs less than a page left in a language the reader does
/// not read. Every word here is english on its own in the other latin
/// languages the app ships — the french "on" or the italian "i" would
/// claim their own sentences for english, so they stay out.
const Set<String> _englishMarkers = {
  'the',
  'and',
  'is',
  'are',
  'was',
  'were',
  'this',
  'that',
  'with',
  'have',
  'be',
  'been',
  'it',
  'of',
  'to',
  'you',
  'your',
  'my',
  'we',
  'they',
  'them',
  'not',
  'but',
  'just',
  'like',
  'would',
  'should',
  'could',
  'has',
  'had',
  'do',
  'does',
  'did',
  'get',
  'got',
  'very',
  'really',
  'yeah',
};

/// A lowercase ISO 639-1 code for [text], or null when the text is too
/// short to judge.
String? detectLanguage(String text) {
  if (text.length < minimumDetectionLength) return null;
  var kana = false;
  var han = false;
  var cyrillic = false;
  var arabic = false;
  var hebrew = false;
  var latin = false;
  var devanagari = false;
  for (final rune in text.runes) {
    if (rune >= 0x3040 && rune <= 0x30ff) {
      kana = true;
    } else if (rune >= 0x4e00 && rune <= 0x9fff) {
      han = true;
    } else if (rune >= 0x0900 && rune <= 0x097f) {
      devanagari = true;
    } else if (rune >= 0x0400 && rune <= 0x04ff) {
      cyrillic = true;
    } else if (rune >= 0x0600 && rune <= 0x06ff) {
      arabic = true;
    } else if (rune >= 0x0590 && rune <= 0x05ff) {
      hebrew = true;
    } else if (rune >= 0x0041 && rune <= 0x007a) {
      latin = true;
    }
  }
  // One language per script: kana takes han along (japanese writes
  // both) and han takes latin along (a chinese text quotes english
  // words), but no other pair of scripts settles under one language —
  // an english text quoting a sanskrit line rode sl=en and the engine
  // translated its english and left the sanskrit standing, because a
  // single source language cannot name two scripts. Such a text reads
  // as none of its scripts: the batch rides auto, and the engine
  // resolves each part on its own. The two merges are checked before
  // any verdict: han short-circuiting to zh ahead of the check let a
  // chinese post quoting a russian comment ride sl=zh with the
  // russian left standing.
  final scripts = [latin, cyrillic, arabic, hebrew, devanagari, han, kana];
  final present = scripts.where((script) => script).length;
  if (present > 1) {
    final japanese = kana && han && present == 2;
    final chinese = han && latin && present == 2;
    if (!japanese && !chinese) return null;
  }
  if (kana) return 'ja';
  if (han) return 'zh';
  if (cyrillic) return 'ru';
  if (arabic) return 'ar';
  if (hebrew) return 'he';
  if (devanagari) return 'hi';
  if (latin) {
    final words = text.toLowerCase().split(RegExp(r'[^a-z]+')).toSet();
    for (final marker in _englishMarkers) {
      if (words.contains(marker)) return 'en';
    }
  }
  return null;
}

/// Whether [text] carries any script outside the latin family.
///
/// This is the detector's own answer to "could this be latin at all":
/// a text without a non-latin script that the detector still refuses
/// to name is latin slang, not a script mix, and an engine that needs
/// an explicit source may fall back to english for it — the same
/// guess a text too short to judge gets.
bool hasNonLatinScript(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x3040 && rune <= 0x30ff) return true;
    if (rune >= 0x4e00 && rune <= 0x9fff) return true;
    if (rune >= 0x0900 && rune <= 0x097f) return true;
    if (rune >= 0x0400 && rune <= 0x04ff) return true;
    if (rune >= 0x0600 && rune <= 0x06ff) return true;
    if (rune >= 0x0590 && rune <= 0x05ff) return true;
  }
  return false;
}

/// Han characters that exist in exactly one of the two chinese
/// scripts.
///
/// Han text detects as `zh` under both scripts — the detector works on
/// script ranges, and the two scripts share their range — so the
/// script a text actually carries needs its own answer. Any hit here
/// names that script; no hit leaves the verdict unknown, and the text
/// translates anyway: a conversion that changes nothing costs one
/// request, a page left in the other script costs the reader
/// everything (issue #57's sibling: the shipped zh_Hant audience never
/// saw a translation at all).
const Set<String> _simplifiedOnlyHan = {
  '门',
  '们',
  '万',
  '发',
  '龙',
  '车',
  '东',
  '见',
  '设',
  '义',
  '简',
  '译',
  '边',
  '论',
  '进',
  '远',
  '运',
  '连',
};
const Set<String> _traditionalOnlyHan = {
  '門',
  '們',
  '萬',
  '發',
  '龍',
  '車',
  '東',
  '見',
  '設',
  '義',
  '簡',
  '譯',
  '邊',
  '論',
  '進',
  '遠',
  '運',
  '連',
};

/// `'s'` or `'t'` when the text carries a script-exclusive han
/// character, else null.
String? _hanScript(String text) {
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (_simplifiedOnlyHan.contains(char)) return 's';
    if (_traditionalOnlyHan.contains(char)) return 't';
  }
  return null;
}

/// Whether [text] is worth a request into [targetLanguage].
///
/// The detected *language* is compared with the target's base language,
/// never the script family: a german reader and an english text share
/// a script but not a language, and comparing families would leave the
/// feature inert for eight of the thirteen shipped languages.
bool needsTranslation(String text, {required String targetLanguage}) {
  final detected = detectLanguage(text);
  if (detected == null) return true;
  final base = baseLanguageOf(targetLanguage);
  if (detected != base) return true;
  // Both chinese targets carry the same detected language — the
  // scripts decide, and the engines perform the conversion (zh-CN,
  // zh-TW). A text whose script already matches the target stays; an
  // undecidable text translates anyway.
  if (base == 'zh') {
    // No script-exclusive character: the text is assumed to already
    // carry the target's script — the common reading is a reader
    // meeting text of their own script, and a conversion that changes
    // nothing spends the engine for it.
    final script = _hanScript(text);
    if (script == null) return false;
    return script != (targetLanguage == 'zh_Hant' ? 't' : 's');
  }
  return false;
}

/// The source language a batch of texts rides an engine with.
///
/// The engines that demand an explicit source get the detector's
/// verdict over the batch's dominant text — the longest one, because
/// a one-word label beside a full sentence must not speak for the
/// sentence. No verdict rides 'auto', which every engine resolves in
/// its own way: the autodetecting ones detect, the explicit ones fall
/// back to the english the pages mostly are.
String batchSourceLanguage(List<String> texts) {
  String? dominant;
  for (final text in texts) {
    if (dominant == null || text.length > dominant.length) {
      dominant = text;
    }
  }
  return detectLanguage(dominant ?? '') ?? 'auto';
}
