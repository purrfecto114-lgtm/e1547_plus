import 'package:e1547/settings/settings.dart';

import 'package:e1547/translation/translation.dart';

/// Builds the engine the settings select.
///
/// Every engine names the fields it needs; a half-filled setting falls
/// back to the bundled engine, so the page is never left without
/// translations.
class TranslationServiceFactory {
  static TranslationService create(Settings settings) {
    final endpoint = settings.translationEndpoint.value;
    final model = settings.translationModel.value;
    final apiKey = settings.translationApiKey.value;
    return switch (settings.translationService.value) {
      'openai-compatible' when endpoint != null && endpoint.isNotEmpty =>
        OpenAiCompatibleService(
          endpoint: endpoint,
          model: model ?? '',
          apiKey: apiKey ?? '',
        ),
      'deepl' when apiKey != null && apiKey.isNotEmpty =>
        DeeplTranslationService(apiKey: apiKey),
      'libretranslate' when endpoint != null && endpoint.isNotEmpty =>
        LibreTranslateService(endpoint: endpoint, apiKey: apiKey ?? ''),
      'gemini' when apiKey != null && apiKey.isNotEmpty =>
        GeminiTranslationService(model: model ?? '', apiKey: apiKey),
      'microsoft' when apiKey != null && apiKey.isNotEmpty =>
        MicrosoftTranslationService(apiKey: apiKey),
      'glm' when apiKey != null && apiKey.isNotEmpty => GlmTranslationService(
        apiKey: apiKey,
      ),
      _ => GoogleTranslationService(),
    };
  }
}

/// Whether two engines are the same one for the controller's purposes.
///
/// The engines are mutable (their dio moves with the proxy), so they
/// do not carry their own equality: the settings fire the holder's
/// engine listener per keystroke, and an engine that only looks new —
/// a rebuilt bundled engine, a half-typed endpoint that still selects
/// the same one — must not clear the translations on the screen.
bool sameTranslationEngine(TranslationService a, TranslationService b) {
  if (identical(a, b)) return true;
  if (a is GoogleTranslationService) {
    return b is GoogleTranslationService;
  }
  if (a is OpenAiCompatibleService && b is OpenAiCompatibleService) {
    return a.endpoint == b.endpoint &&
        a.model == b.model &&
        a.apiKey == b.apiKey;
  }
  if (a is DeeplTranslationService && b is DeeplTranslationService) {
    return a.apiKey == b.apiKey;
  }
  if (a is LibreTranslateService && b is LibreTranslateService) {
    return a.endpoint == b.endpoint && a.apiKey == b.apiKey;
  }
  if (a is GeminiTranslationService && b is GeminiTranslationService) {
    return a.model == b.model && a.apiKey == b.apiKey;
  }
  if (a is MicrosoftTranslationService && b is MicrosoftTranslationService) {
    return a.apiKey == b.apiKey;
  }
  if (a is GlmTranslationService && b is GlmTranslationService) {
    return a.apiKey == b.apiKey;
  }
  return false;
}
