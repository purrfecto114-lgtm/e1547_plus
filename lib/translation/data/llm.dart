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
    'Translate each of the following ${texts.length} texts into the language '
    'with the ISO code "$targetLanguage". '
    'Answer with exactly one translated line per input text, in the same '
    'order, and nothing else.\n'
    '${[for (final (index, text) in texts.indexed) '${index + 1}. $text'].join('\n')}';

/// Splits a chat model's answer back onto the texts it was asked about.
///
/// Models number their lines even though the prompt numbers its texts,
/// so the numbering is stripped first; a model that pads its answer
/// with empty lines loses them. An answer with a different number of
/// lines than texts is a [TranslationException], not a misaligned
/// screen.
List<String> parseTranslationAnswer(String text, int count) {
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
