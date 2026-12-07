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
