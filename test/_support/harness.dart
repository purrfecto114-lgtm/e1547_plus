import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:relative_time/relative_time.dart';

/// Establishes the globals that `AppInit` sets up in production, and restores
/// real networking so tests can reach a local server.
Future<void> initializeTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The keyboard dismisser listens to the platform's keyboard
  // visibility stream; the test binding carries no plugin for it, and
  // a listen that errors would fail every test that surfaces it.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('flutter_keyboard_visibility'),
        (call) async => call.method == 'listen' ? 1 : null,
      );
  // The test binding's HttpOverrides fails every request, loopback included.
  HttpOverrides.global = null;
  // The api client spaces request starts for the live server's budget;
  // tests drive the fake server and measure behaviour, not pacing.
  apiRequestInterval = Duration.zero;
  PackageInfo.setMockInitialValues(
    appName: 'e1547',
    packageName: 'net.clynamic.e1547',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  await AppInfo.initializePlatform(
    developer: 'test',
    github: null,
    discord: null,
    website: null,
    kofi: null,
    email: null,
    forumTopicId: null,
  );
}

const List<LocalizationsDelegate<dynamic>> testLocalizations = [
  ...AppLocalizations.localizationsDelegates,
  DefaultMaterialLocalizations.delegate,
  DefaultWidgetsLocalizations.delegate,
  RelativeTimeLocalizations.delegate,
];

/// Query builders schedule their cache entry for deletion as they unmount, and
/// that timer has to run out while the test still owns the clock.
void displayTest(
  String description,
  WidgetTesterCallback body, {
  String? skip,
}) => testWidgets(description, skip: skip != null, (tester) async {
  try {
    await body(tester);
  } finally {
    // A test can leave an isolate round-trip in flight — a follow
    // badge asking the database about its artist, a query the fake
    // clock parked mid-flight. The zone is still alive here, so the
    // real loop gets a moment to let those answers land before the
    // tree unmounts; once the zone dies the answer has nowhere to run
    // to, and a database closed later would wait on it forever.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }
});

Finder skeletons(Finder matching) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is Skeletonizer && widget.enabled,
  ),
  matching: matching,
);
