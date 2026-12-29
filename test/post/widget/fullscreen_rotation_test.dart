import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async {
    env = await TestEnvironment.start();
  });

  tearDown(() => env.dispose());

  /// Records the platform's preferred-orientation asks.
  List<String> orientationAsks() {
    final asks = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            asks.add((call.arguments as List).join(','));
          }
          return null;
        });
    return asks;
  }

  Future<void> pumpFullscreen(
    WidgetTester tester, {
    required Post post,
    bool rotate = true,
  }) async {
    // The fullscreen frame reads the app bar theme's overlay style,
    // which only a configured theme carries.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        env.app(
          Scaffold(
            body: Builder(
              builder: (context) {
                context.read<Settings>().rotateVideosToAspect.value = rotate;
                return PostFullscreen(post: post);
              },
            ),
          ),
          theme: ThemeData(
            appBarTheme: const AppBarTheme(
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: Colors.black26,
              ),
            ),
          ),
        ),
      );
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  displayTest('a landscape video keeps its rotation lock while shown', (
    tester,
  ) async {
    final asks = orientationAsks();
    final landscape = samplePost(ext: 'webm', width: 1920, height: 1080);
    await pumpFullscreen(tester, post: landscape);

    // The landscape lock was asked for...
    expect(asks, [
      'DeviceOrientation.landscapeLeft,DeviceOrientation.landscapeRight',
    ]);
    // ...and the lock outlives the rotation settle: no later ask
    // hands it back while the video is still on screen.
    await tester.pump(const Duration(seconds: 3));
    expect(asks, [
      'DeviceOrientation.landscapeLeft,DeviceOrientation.landscapeRight',
    ]);
  });

  displayTest('the fullscreen hands the lock back when it goes away', (
    tester,
  ) async {
    final asks = orientationAsks();
    final landscape = samplePost(ext: 'webm', width: 1920, height: 1080);
    await pumpFullscreen(tester, post: landscape);
    expect(asks, [
      'DeviceOrientation.landscapeLeft,DeviceOrientation.landscapeRight',
    ]);

    await tester.runAsync(() async {
      await tester.pumpWidget(env.app(const Scaffold()));
    });
    await tester.pump();

    const everyOrientation =
        'DeviceOrientation.portraitUp,DeviceOrientation.landscapeLeft,'
        'DeviceOrientation.portraitDown,DeviceOrientation.landscapeRight';
    expect(asks, [
      'DeviceOrientation.landscapeLeft,DeviceOrientation.landscapeRight',
      everyOrientation,
    ]);
  });

  displayTest('a video page that turns the setting off hands the lock back', (
    tester,
  ) async {
    final asks = orientationAsks();
    final post = samplePost(ext: 'webm', width: 1920, height: 1080);
    await pumpFullscreen(tester, post: post, rotate: false);

    // Images and the setting's off state never ask for anything.
    expect(asks, isEmpty);
    await tester.pump(const Duration(seconds: 3));
    expect(asks, isEmpty);
  });
}
