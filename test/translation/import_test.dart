import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the import screen offers the picker', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TranslationImportPage(),
      ),
    );
    expect(find.byType(FilledButton), findsOneWidget);
  });

  group('parseTagDictionary', () {
    test('reads a flat json object', () {
      expect(
        parseTagDictionary('{"wolf": "狼", "fox": "狐狸"}'),
        {'wolf': '狼', 'fox': '狐狸'},
      );
    });

    test('skips the malformed entries', () {
      expect(parseTagDictionary('{"wolf": "狼", "fox": 3}'), {'wolf': '狼'});
    });

    test('returns nothing for broken json', () {
      expect(parseTagDictionary('not json'), isEmpty);
    });
  });
}
