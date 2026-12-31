import 'dart:async';

import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

/// The incognito switch and the password-keyboard coercion are
/// separate words: LineageOS's LatinIME chokes on the coercion, so it
/// needs the reader's own strict mode.
void main() {
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
  });

  Future<void> show(WidgetTester tester, {bool private = true}) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider<Settings>.value(value: settings)],
        child: PrivateTextFields(
          child: MaterialApp(
            home: Scaffold(
              body: AutocompleteTextField<String>(
                private: private,
                onSelected: _nopSelected,
                suggestionsCallback: _emptySuggestions,
                itemBuilder: _plainItem,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('incognito alone no longer forces a password keyboard', (
    tester,
  ) async {
    settings.incognitoKeyboard.value = true;
    await show(tester);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, isNot(TextInputType.visiblePassword));
    expect(field.enableIMEPersonalizedLearning, isFalse);
  });

  testWidgets(
    'the strict mode restores the password keyboard',
    (tester) async {
      settings.incognitoKeyboard.value = true;
      settings.incognitoKeyboardStrict.value = true;
      await show(tester);

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType, TextInputType.visiblePassword);
      expect(field.enableIMEPersonalizedLearning, isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('strict without a private field leaves the keyboard alone', (
    tester,
  ) async {
    settings.incognitoKeyboardStrict.value = true;
    await show(tester, private: false);

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, isNot(TextInputType.visiblePassword));
    expect(field.enableIMEPersonalizedLearning, isTrue);
  });
}

void _nopSelected(String value) {}

FutureOr<List<String>?> _emptySuggestions(String search) async => const [];

Widget _plainItem(BuildContext context, String value) => Text(value);
