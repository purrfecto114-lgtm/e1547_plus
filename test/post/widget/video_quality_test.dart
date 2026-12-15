import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/posts.dart';
import '../../_support/video.dart';

void noopQuality(String url) {}

void main() {
  late Post post;

  setUpAll(() {
    post = samplePost(
      ext: 'webm',
      file: 'source.webm',
      variants: const {'1280x720': 'hi.mp4', '960x540': 'lo.mp4'},
    );
  });

  late Settings settings;
  late VideoService service;

  Future<void> pumpDialog(
    WidgetTester tester, {
    String? quality = 'source.webm',
    ValueChanged<String>? onQualitySelected = noopQuality,
  }) async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    service = fakeVideoService(rateSetting: settings.videoPlaybackSpeed);
    addTearDown(service.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<VideoService>.value(value: service),
          Provider<Settings>.value(value: settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (context) => VideoPlaybackDialog(
                  post: post,
                  quality: quality,
                  onQualitySelected: onQualitySelected,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the panel names the speeds and the qualities in one place', (
    tester,
  ) async {
    await pumpDialog(tester, onQualitySelected: (_) {});
    expect(find.text('Playback speed & quality'), findsOneWidget);
    expect(find.text('Playback speed'), findsOneWidget);
    expect(find.text('Video quality'), findsOneWidget);
    expect(find.text('0.5×'), findsOneWidget);
    expect(find.text('2×'), findsOneWidget);
    expect(find.text('960x540 · mp4'), findsOneWidget);
    expect(find.text('Source'), findsOneWidget);
  });

  testWidgets('lists qualities ascending with the source last', (tester) async {
    await pumpDialog(tester, onQualitySelected: (_) {});
    // ascending order: the 540p entry precedes the 720p entry
    expect(
      tester.getTopLeft(find.text('960x540 · mp4')).dy,
      lessThan(tester.getTopLeft(find.text('1280x720 · mp4')).dy),
    );
    expect(
      tester.getTopLeft(find.text('1280x720 · mp4')).dy,
      lessThan(tester.getTopLeft(find.text('Source')).dy),
    );
  });

  testWidgets('marks the current quality and the current speed', (
    tester,
  ) async {
    await pumpDialog(tester, quality: 'lo.mp4', onQualitySelected: (_) {});
    final loTile = find.ancestor(
      of: find.text('960x540 · mp4'),
      matching: find.byType(ListTile),
    );
    final hiTile = find.ancestor(
      of: find.text('1280x720 · mp4'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: loTile, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: hiTile, matching: find.byIcon(Icons.check)),
      findsNothing,
    );
    final speedTile = find.ancestor(
      of: find.text('1×'),
      matching: find.byType(ListTile),
    );
    expect(
      find.descendant(of: speedTile, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
  });

  testWidgets('a picked speed lands in the settings and closes', (
    tester,
  ) async {
    await pumpDialog(tester, onQualitySelected: (_) {});
    await tester.tap(find.text('1.5×'));
    await tester.pumpAndSettle();
    expect(settings.videoPlaybackSpeed.value, 1.5);
    expect(find.text('Playback speed & quality'), findsNothing);
  });

  testWidgets('reports the picked url and closes', (tester) async {
    String? selected;
    await pumpDialog(tester, onQualitySelected: (url) => selected = url);
    await tester.tap(find.text('1280x720 · mp4'));
    await tester.pumpAndSettle();
    expect(selected, 'hi.mp4');
    expect(find.text('1280x720 · mp4'), findsNothing);
  });

  testWidgets('the source entry reports the source file', (tester) async {
    String? selected;
    await pumpDialog(
      tester,
      quality: 'hi.mp4',
      onQualitySelected: (url) => selected = url,
    );
    await tester.ensureVisible(find.text('Source'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    expect(selected, 'source.webm');
  });

  testWidgets('the quality section hides without a fullscreen scope', (
    tester,
  ) async {
    await pumpDialog(tester, quality: null, onQualitySelected: null);
    expect(find.text('Playback speed'), findsOneWidget);
    expect(find.text('Video quality'), findsNothing);
    expect(find.text('960x540 · mp4'), findsNothing);
  });

  testWidgets('the video settings icon opens the same panel', (tester) async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    service = fakeVideoService(rateSetting: settings.videoPlaybackSpeed);
    addTearDown(service.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<VideoService>.value(value: service),
          Provider<Settings>.value(value: settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(child: VideoSettingsButton(post: post)),
          ),
        ),
      ),
    );
    // The icon the bar always carried: the gear, not the speed label.
    expect(find.byIcon(Icons.video_settings), findsOneWidget);
    await tester.tap(find.byIcon(Icons.video_settings));
    await tester.pumpAndSettle();
    expect(find.text('Playback speed & quality'), findsOneWidget);
    // no fullscreen scope above: the panel names the speeds alone
    expect(find.text('Video quality'), findsNothing);
    await tester.tap(find.text('1.5×'));
    await tester.pumpAndSettle();
    expect(settings.videoPlaybackSpeed.value, 1.5);
    expect(find.text('Playback speed & quality'), findsNothing);
  });

  testWidgets(
    'the bar button carries the speed as its label and opens the panel',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      settings = Settings(await SharedPreferences.getInstance());
      service = fakeVideoService(rateSetting: settings.videoPlaybackSpeed);
      addTearDown(service.dispose);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<VideoService>.value(value: service),
            Provider<Settings>.value(value: settings),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(child: VideoPlaybackButton(post: post)),
            ),
          ),
        ),
      );
      expect(find.text('1×'), findsOneWidget);
      await tester.tap(find.text('1×'));
      await tester.pumpAndSettle();
      expect(find.text('Playback speed & quality'), findsOneWidget);
      // no fullscreen scope above: the panel names the speeds alone
      expect(find.text('Video quality'), findsNothing);
      await tester.tap(find.text('1.5×'));
      await tester.pumpAndSettle();
      expect(settings.videoPlaybackSpeed.value, 1.5);
      expect(find.text('Playback speed & quality'), findsNothing);
      // the label follows the pick
      expect(find.text('1.5×'), findsOneWidget);
    },
  );
}
