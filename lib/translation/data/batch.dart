import 'package:e1547/translation/translation.dart';

/// A group of texts that travels in one request.
class TranslationBatch {
  const TranslationBatch({required this.texts, required this.sourceLanguage});

  final List<String> texts;
  final String sourceLanguage;
}

/// Groups [texts] into requests that respect both of the [service]'s
/// limits.
///
/// A text joins the open batch while the batch stays under both
/// `maxTextsPerRequest` and `maxCharactersPerRequest`; a text that
/// would overflow either limit starts a new batch. A single text longer
/// than the character limit still gets a batch of its own, so it is
/// never dropped.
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
            characters + text.length > service.maxCharactersPerRequest)) {
      batches.add(TranslationBatch(
        texts: current,
        sourceLanguage: sourceLanguage,
      ));
      current = <String>[];
      characters = 0;
    }
    current.add(text);
    characters += text.length;
  }
  if (current.isNotEmpty) {
    batches.add(TranslationBatch(
      texts: current,
      sourceLanguage: sourceLanguage,
    ));
  }
  return batches;
}
