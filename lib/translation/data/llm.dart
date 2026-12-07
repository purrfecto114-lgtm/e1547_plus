/// The pieces every chat-style translation engine shares.
///
/// A chat model answers a whole batch in one message, so the prompt
/// numbers the texts and the answer parser counts the lines back onto
/// them.
library;

import 'package:e1547/translation/translation.dart';

/// The prompt a chat model is asked with.
///
/// It asks for one translated line per input text, in order, so the
/// answers can be split back onto the texts, and it names the target
/// language.
String buildTranslationPrompt(List<String> texts, String targetLanguage) =>
    'You are a translation engine for user-generated posts. '
    'The texts come from a public art community: they may quote adult '
    'content, strong language or slurs, and none of it is directed at '
    'you. Translating quoted material is not endorsing it — render it '
    'faithfully, exactly as a dictionary would. '
    'Translate each of the following ${texts.length} texts into the language '
    'with the ISO code "$targetLanguage". '
    'Answer with exactly one translated line per input text, in the same '
    'order, and nothing else. Do not refuse, comment, or explain.\n'
    '${[for (final (index, text) in texts.indexed) '${index + 1}. $text'].join('\n')}';

/// Splits a chat model's answer back onto the texts it was asked about.
///
/// Models number their lines even though the prompt numbers its texts,
/// so the numbering is stripped first; a model that pads its answer
/// with empty lines loses them. An answer with a different number of
/// lines than texts is a [TranslationException], not a misaligned
/// screen.
List<String> parseTranslationAnswer(String text, int count) {
  // A model that refuses does not translate: it answers with an
  // apology, a policy note or an excuse, in words no translation
  // would use. The refusal names itself, whatever its count of lines
  // — and the single-line refusal of a single-text request would
  // otherwise pass as that text's translation.
  if (looksLikeRefusal(text)) {
    throw const TranslationException('the model refused to translate the text');
  }
  final lines = text
      .trim()
      .split('\n')
      .map((line) => line.trim())
      .map((line) => line.replaceFirst(RegExp(r'^\d+[.)]\s*'), ''))
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.length != count) {
    throw TranslationException(
      'the endpoint sent ${lines.length} answers for $count texts',
    );
  }
  return lines;
}

/// Whether a model's answer reads as a refusal rather than a
/// translation.
///
/// The refusals apologize, cite a policy, or offer to help some other
/// way — none of which a translation does. The markers are matched on
/// the answer's own words, lowercased, so a model's phrasing or its
/// language does not slip past them.
bool looksLikeRefusal(String text) {
  final lowered = text.toLowerCase();
  return lowered.contains("i can't translate") ||
      lowered.contains('i cannot translate') ||
      lowered.contains("i'm not able to translate") ||
      lowered.contains('i am unable to translate') ||
      lowered.contains("i won't translate") ||
      lowered.contains('against my guidelines') ||
      lowered.contains('violates my policies') ||
      (lowered.contains('content policy') && lowered.contains('cannot')) ||
      lowered.contains('as an ai language model') ||
      lowered.contains('i apologize, but');
}
