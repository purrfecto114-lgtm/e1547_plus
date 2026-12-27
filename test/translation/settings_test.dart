import 'package:e1547/settings/settings.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
  });

  test('the factory returns the bundled engine by default', () {
    expect(TranslationServiceFactory.create(settings).id, 'google');
  });

  test('the factory returns the users engine when it is configured', () {
    settings.translationService.value = 'openai-compatible';
    settings.translationEndpoint.value =
        'http://localhost:11434/v1/chat/completions';
    settings.translationModel.value = 'llama3';
    settings.translationApiKey.value = 'key';
    expect(TranslationServiceFactory.create(settings).id, 'openai-compatible');
  });

  test('the factory keeps the selected engine without an endpoint', () {
    settings.translationService.value = 'openai-compatible';
    expect(TranslationServiceFactory.create(settings).id, 'openai-compatible');
  });

  test('the factory returns the deepl engine with a key', () {
    settings.translationService.value = 'deepl';
    settings.translationApiKey.value = 'key';
    expect(TranslationServiceFactory.create(settings).id, 'deepl');
  });

  test('the factory keeps deepl selected without a key', () {
    settings.translationService.value = 'deepl';
    expect(TranslationServiceFactory.create(settings).id, 'deepl');
  });

  test('the factory returns the libretranslate engine with an endpoint', () {
    settings.translationService.value = 'libretranslate';
    settings.translationEndpoint.value = 'http://localhost:5000/translate';
    expect(TranslationServiceFactory.create(settings).id, 'libretranslate');
  });

  test('the factory keeps libretranslate selected without an endpoint', () {
    settings.translationService.value = 'libretranslate';
    expect(TranslationServiceFactory.create(settings).id, 'libretranslate');
  });

  test('the factory returns the gemini engine with a key', () {
    settings.translationService.value = 'gemini';
    settings.translationApiKey.value = 'key';
    settings.translationModel.value = 'gemini-2.5-flash';
    expect(TranslationServiceFactory.create(settings).id, 'gemini');
  });

  test('the factory keeps gemini selected without a key', () {
    settings.translationService.value = 'gemini';
    settings.translationModel.value = 'gemini-2.5-flash';
    expect(TranslationServiceFactory.create(settings).id, 'gemini');
  });

  test('the factory returns the microsoft engine with a key', () {
    settings.translationService.value = 'microsoft';
    settings.translationApiKey.value = 'key';
    settings.translationRegion.value = 'eastus';
    final service = TranslationServiceFactory.create(settings);
    expect(service.id, 'microsoft');
    expect((service as MicrosoftTranslationService).region, 'eastus');
  });

  test('the factory returns the glm engine with a key', () {
    settings.translationService.value = 'glm';
    settings.translationApiKey.value = 'key';
    expect(TranslationServiceFactory.create(settings).id, 'glm');
  });

  test('the factory keeps glm selected without a key', () {
    settings.translationService.value = 'glm';
    expect(TranslationServiceFactory.create(settings).id, 'glm');
  });

  test('the factory returns the keyless mymemory engine', () {
    settings.translationService.value = 'mymemory';
    expect(TranslationServiceFactory.create(settings).id, 'mymemory');
  });

  test('the factory keeps microsoft selected without a key', () {
    settings.translationService.value = 'microsoft';
    expect(TranslationServiceFactory.create(settings).id, 'microsoft');
  });

  test('equal engines stay equal and different ones do not', () {
    bool same(TranslationService a, TranslationService b) =>
        sameTranslationEngine(a, b);
    final google = GoogleTranslationService();
    final deepl = DeeplTranslationService(apiKey: 'key');
    final deeplAgain = DeeplTranslationService(apiKey: 'key');
    final otherDeepl = DeeplTranslationService(apiKey: 'other');
    final libre = LibreTranslateService(
      endpoint: 'http://localhost:5000/translate',
      apiKey: 'key',
    );
    final libreAgain = LibreTranslateService(
      endpoint: 'http://localhost:5000/translate',
      apiKey: 'key',
    );
    final otherLibre = LibreTranslateService(
      endpoint: 'http://other:5000/translate',
      apiKey: 'key',
    );
    final gemini = GeminiTranslationService(model: 'gemini', apiKey: 'key');
    final geminiAgain = GeminiTranslationService(
      model: 'gemini',
      apiKey: 'key',
    );
    final otherGemini = GeminiTranslationService(model: 'other', apiKey: 'key');
    final microsoft = MicrosoftTranslationService(apiKey: 'key');
    final microsoftAgain = MicrosoftTranslationService(apiKey: 'key');
    final otherMicrosoft = MicrosoftTranslationService(apiKey: 'other');
    final regionalMicrosoft = MicrosoftTranslationService(
      apiKey: 'key',
      region: 'eastus',
    );
    final glm = GlmTranslationService(apiKey: 'key');
    final glmAgain = GlmTranslationService(apiKey: 'key');
    final otherGlm = GlmTranslationService(apiKey: 'other');
    expect(same(google, GoogleTranslationService()), isTrue);
    final mymemory = MyMemoryTranslationService();
    expect(same(mymemory, MyMemoryTranslationService()), isTrue);
    expect(same(mymemory, google), isFalse);
    expect(same(deepl, deeplAgain), isTrue);
    expect(same(deepl, otherDeepl), isFalse);
    expect(same(libre, libreAgain), isTrue);
    expect(same(libre, otherLibre), isFalse);
    expect(same(gemini, geminiAgain), isTrue);
    expect(same(gemini, otherGemini), isFalse);
    expect(same(microsoft, microsoftAgain), isTrue);
    expect(same(microsoft, otherMicrosoft), isFalse);
    expect(same(microsoft, regionalMicrosoft), isFalse);
    expect(same(glm, glmAgain), isTrue);
    expect(same(glm, otherGlm), isFalse);
    expect(same(glm, microsoft), isFalse);
    expect(same(deepl, google), isFalse);
    expect(same(libre, gemini), isFalse);
    expect(same(gemini, microsoft), isFalse);
  });

  test('the translation switch starts off for the beta', () async {
    expect(settings.translationEnabled.value, isFalse);
  });
}
