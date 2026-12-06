import 'dart:ui';

import 'package:e1547/l10n/tag_descriptions.dart';
import 'package:e1547/query/query.dart';

/// The description of [rawTag]: the bundled entry, else the user's own,
/// else null.
///
/// The bundled dictionaries are keyed by script, not by language code,
/// so the user's dictionary follows the same split and a traditional
/// reader's own entries do not land in the simplified bucket.
Future<String?> lookupTagDescription(
  String rawTag,
  Locale locale,
  TagDictionaryRepository repository,
) async {
  final bundled = localizedTagDescription(rawTag, locale);
  if (bundled != null) return bundled;
  final entries = await repository.all(dictionaryLanguageOf(locale));
  return entries[rawTag];
}

/// The key the user's dictionary is stored under.
String dictionaryLanguageOf(Locale locale) =>
    locale.scriptCode == 'Hant' ? 'zh_Hant' : locale.languageCode;
