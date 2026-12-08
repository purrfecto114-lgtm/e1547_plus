import 'package:e1547/settings/settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The secure storage plugin has no test backend: channel calls are
  // mocked at the method channel level, so the in-memory map below is
  // what the setting actually reads and writes through.
  final Map<String, String> store = {};
  void mockChannel() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            switch (call.method) {
              case 'read':
                return store[call.arguments['key'] as String];
              case 'write':
                store[call.arguments['key'] as String] =
                    call.arguments['value'] as String;
                return null;
              case 'delete':
                store.remove(call.arguments['key'] as String);
                return null;
              case 'readAll':
                return Map<String, String>.of(store);
              case 'deleteAll':
                store.clear();
                return null;
              case 'containsKey':
                return store.containsKey(call.arguments['key'] as String);
            }
            return null;
          },
        );
  }

  setUp(() {
    store.clear();
    mockChannel();
    SharedPreferences.setMockInitialValues({});
  });

  group('SecureStringSetting', () {
    test('loads the stored value at construction', () async {
      store['translationApiKey'] = 'secret';
      final setting = SecureStringSetting(key: 'translationApiKey');
      await setting.loaded.future;
      expect(setting.value, 'secret');
    });

    test('persists writes and clears', () async {
      final setting = SecureStringSetting(key: 'translationApiKey');
      await setting.loaded.future;
      setting.value = 'secret';
      // The flush is unawaited; pump the microtask queue until it lands.
      await Future.delayed(Duration.zero);
      expect(store['translationApiKey'], 'secret');
      setting.value = '';
      await Future.delayed(Duration.zero);
      expect(store.containsKey('translationApiKey'), isFalse);
    });

    test('a write before the load completes wins over the stored value', () async {
      store['translationApiKey'] = 'stale';
      final setting = SecureStringSetting(key: 'translationApiKey');
      setting.value = 'fresh';
      await setting.loaded.future;
      expect(setting.value, 'fresh');
    });
  });

  group('migration from plain preferences', () {
    test('copies the plain key into secure storage once', () async {
      SharedPreferences.setMockInitialValues({
        'translationApiKey': 'plain-secret',
      });
      final prefs = await SharedPreferences.getInstance();
      await Settings.migratePreferences(prefs);
      expect(store['translationApiKey'], 'plain-secret');
      expect(prefs.getString('translationApiKey'), isNull);
      expect(
        prefs.getBool(SecureStringSetting.migrationMarker),
        isTrue,
      );
    });

    test('stamps the marker without a stored key', () async {
      final prefs = await SharedPreferences.getInstance();
      await Settings.migratePreferences(prefs);
      expect(store.isEmpty, isTrue);
      expect(
        prefs.getBool(SecureStringSetting.migrationMarker),
        isTrue,
      );
    });

    test('never resurrects a key the user replaced', () async {
      // The marker from an earlier run means the copy must not run
      // again — the user may have cleared the key since.
      SharedPreferences.setMockInitialValues({
        'translationApiKeyMigratedToSecureStorage': true,
        'translationApiKey': 'stale',
      });
      final prefs = await SharedPreferences.getInstance();
      await Settings.migratePreferences(prefs);
      expect(store.isEmpty, isTrue);
      expect(prefs.getString('translationApiKey'), 'stale');
    });
  });
}
