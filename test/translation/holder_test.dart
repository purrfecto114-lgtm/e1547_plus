import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:provider/provider.dart';

void main() {
  late AppDatabase sqlite;
  late AppStorage storage;
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    sqlite = AppDatabase(NativeDatabase.memory());
    storage = AppStorage(
      preferences: await SharedPreferences.getInstance(),
      temporaryFiles: '.',
      queryCache: CachedQuery.asNewInstance(),
      sqlite: sqlite,
    );
  });

  tearDown(() async {
    await sqlite.close();
  });

  Widget mountApp({
    required Locale locale,
    void Function(BuildContext context)? capture,
  }) => MultiProvider(
    providers: [
      Provider<Settings>.value(value: settings),
      Provider<AppStorage>.value(value: storage),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => TranslationHolder(child: child!),
      home: Builder(
        builder: (context) {
          capture?.call(context);
          return const Scaffold(body: SizedBox());
        },
      ),
    ),
  );

  testWidgets('the holder mounts the way the app does', (tester) async {
    await tester.pumpWidget(mountApp(locale: const Locale('en')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a traditional system locale resolves its own bucket', (
    tester,
  ) async {
    TranslationController? captured;
    await tester.pumpWidget(
      mountApp(
        locale: const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
        ),
        capture: (context) => captured = TranslationScope.read(context),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(captured?.targetLanguage, 'zh_Hant');
  });
}
