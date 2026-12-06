import 'package:e1547/settings/settings.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

void main() {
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
    expect(
      TranslationServiceFactory.create(settings).id,
      'openai-compatible',
    );
  });

  test('the factory falls back to the bundled engine without an endpoint', () {
    settings.translationService.value = 'openai-compatible';
    expect(TranslationServiceFactory.create(settings).id, 'google');
  });

  test('the translation switch starts off for the beta', () async {
    expect(settings.translationEnabled.value, isFalse);
  });
}
