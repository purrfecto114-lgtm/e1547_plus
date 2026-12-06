import 'package:e1547/settings/settings.dart';

import 'package:e1547/translation/translation.dart';

/// Builds the engine the settings select.
///
/// The user's own engine is used when it is selected *and* its endpoint
/// is filled in; otherwise the bundled engine is used, so a
/// half-filled setting never leaves the page without translations.
class TranslationServiceFactory {
  static TranslationService create(Settings settings) {
    final endpoint = settings.translationEndpoint.value;
    if (settings.translationService.value == 'openai-compatible' &&
        endpoint != null &&
        endpoint.isNotEmpty) {
      return OpenAiCompatibleService(
        endpoint: endpoint,
        model: settings.translationModel.value ?? '',
        apiKey: settings.translationApiKey.value ?? '',
      );
    }
    return GoogleTranslationService();
  }
}
