import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/data/client.dart';
import 'package:e1547/settings/data/installer.dart';
import 'package:e1547/settings/widget/about.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relative_time/relative_time.dart';

import '../_support/harness.dart';

/// Renders the updater's dialogs at a phone sized surface and stores
/// golden images, so the feedback the dialogs give — the download
/// progress line, the error mapping with its technical footnote, the
/// retry and install buttons — can be eyeballed before a release
/// carries them.
void main() {
  setUpAll(() => initializeTestApp());

  Future<void> pumpDialog(
    WidgetTester tester,
    WidgetBuilder builder,
    String name,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          GlobalCupertinoLocalizations.delegate,
          RelativeTimeLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(child: Builder(builder: builder)),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      // The dead network's answer takes a real round trip to land:
      // give the dns failure time to become the mapped error, so the
      // golden holds the state a reader on a broken connection sees.
      await Future<void>.delayed(const Duration(seconds: 3));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('_goldens/$name.png'),
    );
  }

  testWidgets('the update flow dialog reports a dead network in words', (
    tester,
  ) async {
    await pumpDialog(
      tester,
      (context) => UpdateFlowDialog(
        // No dio override: the download meets the test shell's dead
        // network and lands in the mapped error, which is the state a
        // reader on a broken connection sees.
        installer: UpdateInstaller(),
        asset: const AppAsset(
          name: 'e1547-arm64.apk',
          url: 'https://example.invalid/e1547-arm64.apk',
          size: 53400000,
          digest: 'aa',
        ),
      ),
      'update_dialog_error_zh_1080x1920_dpr3',
    );
  });
}
