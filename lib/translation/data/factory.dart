import 'package:e1547/settings/settings.dart';
import 'package:e1547/translation/translation.dart';

/// Builds the engine the settings select.
///
/// Every engine names the fields it needs. An incomplete configuration
/// remains on the selected provider so its own validation/error is visible;
/// it never silently sends text to a different translation vendor.
class TranslationServiceFactory {
  /// Ordered with the built-in default engine pinned to the top — a
  /// picker must never bury the engine that works with zero
  /// configuration — followed by the other zero-config free engines,
  /// self-hosted/API-key engines, then LLM engines.
  static const List<String> engineIds = [
    'google',
    'edge',
    'mymemory',
    'libretranslate',
    'deepl',
    'microsoft',
    'gemini',
    'glm',
    'openai-compatible',
  ];

  static TranslationService create(Settings settings) =>
      createForEngine(settings, settings.translationService.value);

  /// Builds a translation service for a specific [engineId] using the stored
  /// credentials/endpoints from [settings] without mutating global settings.
  static TranslationService createForEngine(
    Settings settings,
    String engineId,
  ) {
    final endpoint = settings.translationEndpoint.value;
    final model = settings.translationModel.value;
    // Keys arrive from a text field; one pasted with trailing whitespace
    // must still reach the right host and header on every engine.
    final apiKey = settings.translationApiKey.value?.trim();
    final region = settings.translationRegion.value ?? '';
    return switch (engineId) {
      'openai-compatible' => OpenAiCompatibleService(
        endpoint: endpoint ?? '',
        model: model ?? '',
        apiKey: apiKey ?? '',
      ),
      'edge' => EdgeTranslationService(),
      'deepl' => DeeplTranslationService(apiKey: apiKey ?? ''),
      'libretranslate' => LibreTranslateService(
        endpoint: endpoint ?? '',
        apiKey: apiKey ?? '',
      ),
      'gemini' => GeminiTranslationService(
        model: model ?? '',
        apiKey: apiKey ?? '',
      ),
      'microsoft' => MicrosoftTranslationService(
        apiKey: apiKey ?? '',
        region: region,
      ),
      'glm' => GlmTranslationService(apiKey: apiKey ?? ''),
      'mymemory' => MyMemoryTranslationService(
        contactEmail: settings.translationContactEmail.value,
      ),
      _ => GoogleTranslationService(),
    };
  }

  /// Returns the canonical engine identifier for [service].
  static String engineIdOf(TranslationService service) => switch (service) {
    OpenAiCompatibleService() => 'openai-compatible',
    EdgeTranslationService() => 'edge',
    DeeplTranslationService() => 'deepl',
    LibreTranslateService() => 'libretranslate',
    GeminiTranslationService() => 'gemini',
    MicrosoftTranslationService() => 'microsoft',
    GlmTranslationService() => 'glm',
    MyMemoryTranslationService() => 'mymemory',
    _ => 'google',
  };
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
  if (a is EdgeTranslationService) {
    return b is EdgeTranslationService;
  }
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
    return a.apiKey == b.apiKey && a.region == b.region;
  }
  if (a is GlmTranslationService && b is GlmTranslationService) {
    return a.apiKey == b.apiKey;
  }
  if (a is MyMemoryTranslationService) {
    return b is MyMemoryTranslationService && a.contactEmail == b.contactEmail;
  }
  return false;
}
