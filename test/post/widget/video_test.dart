import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/images.dart';
import '../../_support/posts.dart';
import '../../_support/video.dart';

void main() {
  const duration = Duration(minutes: 1);
  const step = Duration(seconds: 10);

  Duration seek(Duration position, Duration offset, {Duration? total}) =>
      videoSeekTarget(
        position: position,
        duration: total ?? duration,
        offset: offset,
      );

  group('videoSeekTarget', () {
    test('holds at the start when the offset reaches past it', () {
      expect(seek(step - const Duration(seconds: 1), -step), Duration.zero);
    });

    test('holds at the end when the offset reaches past it', () {
      expect(
        seek(duration - step + const Duration(seconds: 1), step),
        duration,
      );
    });

    test('holds where it is when there is nowhere left to go', () {
      expect(seek(Duration.zero, -step), Duration.zero);
      expect(seek(duration, step), duration);
    });

    test('moves by the offset while both ends are clear', () {
      const middle = Duration(seconds: 30);
      expect(seek(middle, -step), middle - step);
      expect(seek(middle, step), middle + step);
    });

    test('moves forward while the duration is still unknown', () {
      expect(seek(step, step, total: Duration.zero), step * 2);
    });
  });

  late VideoService videos;
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    videos = VideoService();
  });

  tearDown(() => videos.dispose());

  Widget wrap(Widget child) => MultiProvider(
    providers: [
      ChangeNotifierProvider<VideoService>.value(value: videos),
      Provider<Settings>.value(value: settings),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  Future<void> pumpVideoGesture(
    WidgetTester tester, {
    required FakePlatformPlayer platform,
    bool forward = true,
  }) async {
    await tester.pumpWidget(
      wrap(
        SizedBox.expand(
          child: VideoGesture(
            forward: forward,
            player: VideoPlayer(platformPlayer: platform),
          ),
        ),
      ),
    );
  }

  Future<void> doubleTap(WidgetTester tester) async {
    await tester.tap(find.byType(VideoGesture));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(VideoGesture));
    await tester.pump();
  }

  group('VideoButton', () {
    testWidgets('keeps the play button at its own size inside a video', (
      tester,
    ) async {
      // The icon slot of an IconButton is not tightly constrained, so
      // the button's content must size itself: a Center there used to
      // expand to the whole video area and drag the circle's Material
      // along, drawing a giant translucent disc over the frame.
      final platform = FakePlatformPlayer()..setDuration(duration);
      await tester.pumpWidget(
        wrap(
          // A Center hands the button the loose constraints of a video
          // frame; tight ones would force any child to the full size
          // and hide the difference the test is after.
          Center(
            child: VideoButton(player: VideoPlayer(platformPlayer: platform)),
          ),
        ),
      );
      // Fixed pumps instead of pumpAndSettle: the player above is a
      // placeholder (media never opened), which now shows the repeating
      // loading hexagon, and a repeating animation never settles.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final RenderBox button = tester.renderObject(find.byType(IconButton));
      // The test surface is 800x600; the button must stay near its
      // 54dp icon plus padding instead of claiming the whole frame.
      expect(button.size.width, lessThan(120));
      expect(button.size.height, lessThan(120));
      expect(button.size.width, greaterThan(48));
      expect(button.size.height, greaterThan(48));
    });

    testWidgets('shows the loading hexagon while the first frame is out', (
      tester,
    ) async {
      // A player whose media is opening must not advertise itself as
      // ready: the play arrow over the not-yet-started video read as a
      // stalled player. The hexagon is the button's own loading state.
      final platform = FakePlatformPlayer()..setDuration(duration);
      await tester.pumpWidget(
        wrap(
          Center(
            child: VideoButton(player: VideoPlayer(platformPlayer: platform)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(HexagonalLoadingIndicator), findsOneWidget);
      expect(find.byType(AnimatedIcon), findsNothing);
    });

    testWidgets('keeps the play arrow on a deferred player', (tester) async {
      // A deferred player has opened nothing and loads nothing: showing
      // a spinner would promise progress that is not happening.
      final platform = FakePlatformPlayer()..setDuration(duration);
      final player = VideoPlayer(platformPlayer: platform)..defer = 'url';
      await tester.pumpWidget(wrap(Center(child: VideoButton(player: player))));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AnimatedIcon), findsOneWidget);
      expect(find.byType(HexagonalLoadingIndicator), findsNothing);
    });

    testWidgets('shows the hexagon again while playback buffers', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setBuffering(true)
        ..open(Media('https://example.com/buffering.webm'));
      await tester.pumpWidget(
        wrap(
          Center(
            child: VideoButton(player: VideoPlayer(platformPlayer: platform)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(HexagonalLoadingIndicator), findsOneWidget);
      expect(find.byType(AnimatedIcon), findsNothing);
    });
  });

  group('VideoGesture', () {
    testWidgets('seeks by ten seconds per double tap', (tester) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(step);
      await pumpVideoGesture(tester, platform: platform);

      await doubleTap(tester);
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      // let the combo reset timer elapse while the gesture is still mounted
      await tester.pump(const Duration(milliseconds: 500));

      expect(platform.seeks, [step * 2]);
    });

    testWidgets('does nothing when the offset cannot move the position', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(Duration.zero);
      await pumpVideoGesture(tester, platform: platform, forward: false);

      await doubleTap(tester);
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      // let any pending gesture recognizer timers elapse
      await tester.pump(const Duration(milliseconds: 500));

      expect(platform.seeks, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('releases its animation when unmounted mid-flight', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(step);
      await pumpVideoGesture(tester, platform: platform);

      await doubleTap(tester);
      // the forward animation is now running
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(wrap(const SizedBox()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(platform.seeks, [step * 2]);
    });

    testWidgets('cancels its combo timer when unmounted after the animation', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(step);
      await pumpVideoGesture(tester, platform: platform);

      await doubleTap(tester);
      // the 400ms forward and reverse animations settle inside the 900ms
      // combo window, which leaves the combo timer armed
      await tester.pumpAndSettle(const Duration(milliseconds: 16));

      await tester.pumpWidget(wrap(const SizedBox()));
      await tester.pump(const Duration(seconds: 2));

      expect(tester.takeException(), isNull);
    });
  });

  group('VideoBar', () {
    Future<void> pumpVideoBar(
      WidgetTester tester, {
      required FakePlatformPlayer platform,
    }) async {
      await tester.pumpWidget(
        wrap(VideoBar(player: VideoPlayer(platformPlayer: platform))),
      );
      await tester.pump();
    }

    testWidgets('routes slider seeks to its player', (tester) async {
      final platform = FakePlatformPlayer()..setDuration(duration);
      await pumpVideoBar(tester, platform: platform);

      // the slider stays disabled until a position arrives
      platform.setPosition(step);
      await tester.pump();
      await tester.pump();

      await tester.drag(find.byType(Slider), const Offset(100, 0));
      await tester.pump();

      // The debounce holds captures back while the finger moves, and a
      // drag never pauses long enough for one to fire: only the slider's
      // own release seek lands.
      expect(platform.seeks, hasLength(1));
      expect(
        platform.seeks.last,
        allOf(greaterThanOrEqualTo(step), lessThanOrEqualTo(duration)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('syncs with a replaced player in the same slot', (
      tester,
    ) async {
      final first = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(const Duration(seconds: 30));
      await pumpVideoBar(tester, platform: first);
      expect(find.text('00:30'), findsOneWidget);
      expect(find.text('01:00'), findsOneWidget);

      final second = FakePlatformPlayer()
        ..setDuration(const Duration(minutes: 2))
        ..setPosition(const Duration(seconds: 90));
      await pumpVideoBar(tester, platform: second);

      expect(find.text('01:30'), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ignores events from a replaced player', (tester) async {
      final first = FakePlatformPlayer()..setDuration(duration);
      final second = FakePlatformPlayer()
        ..setDuration(const Duration(minutes: 2))
        ..setPosition(const Duration(seconds: 90));
      await pumpVideoBar(tester, platform: first);
      await pumpVideoBar(tester, platform: second);

      // the old player keeps reporting positions
      first.setPosition(const Duration(seconds: 30));
      await tester.pump();
      await tester.pump();

      expect(find.text('00:30'), findsNothing);
      expect(find.text('01:30'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('resets its position when the player completes', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()..setDuration(duration);
      await pumpVideoBar(tester, platform: platform);

      platform.setPosition(step);
      await tester.pump();
      await tester.pump();
      expect(find.text('00:10'), findsOneWidget);

      platform.complete();
      await tester.pump();
      await tester.pump();

      expect(find.text('00:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the hour in durations beyond an hour', (tester) async {
      // [Duration.toString] starts at the hours digit past an hour, which
      // the old string-slicing time display silently dropped.
      final platform = FakePlatformPlayer()
        ..setDuration(const Duration(hours: 1, minutes: 2, seconds: 3))
        ..setPosition(const Duration(hours: 1, minutes: 2, seconds: 3));
      await pumpVideoBar(tester, platform: platform);

      expect(find.text('1:02:03'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tracks the buffered range of its player', (tester) async {
      final platform = FakePlatformPlayer()..setDuration(duration);
      await pumpVideoBar(tester, platform: platform);

      platform.setBuffer(step);
      await tester.pump();
      await tester.pump();

      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.secondaryTrackValue, step.inMilliseconds.toDouble());
      expect(tester.takeException(), isNull);
    });
  });

  group('PostVideoRoute', () {
    late Settings settings;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      settings = Settings(await SharedPreferences.getInstance());
      // the groups above use the real player factory; this one needs fakes
      // so the pool never touches a native player
      videos = fakeVideoService();
    });

    Widget wrapRoute(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<VideoService>.value(value: videos),
        Provider<Settings>.value(value: settings),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );

    testWidgets('releases its player when recycled for another post', (
      tester,
    ) async {
      late PostVideoRouteState state;
      Widget route(Post post) => wrapRoute(
        PostVideoRoute(
          post: post,
          child: Builder(
            builder: (context) {
              state = PostVideoRoute.of(context);
              return const SizedBox.expand();
            },
          ),
        ),
      );

      final first = samplePost(
        id: 11,
        ext: 'webm',
        file: 'https://example.com/route-a.webm',
      );
      await tester.pumpWidget(route(first));
      await tester.pump();
      expect(state.player, isNotNull);
      final VideoPlayer previous = state.player!;
      expect(previous.isLeased, isTrue);

      // the page element is recycled for the next post
      final second = samplePost(
        id: 22,
        ext: 'webm',
        file: 'https://example.com/route-b.webm',
      );
      await tester.pumpWidget(route(second));
      await tester.pump();
      await tester.pump();

      // the previous player must not stay leased, and the route must hold
      // the new post's player instead
      expect(previous.isLeased, isFalse);
      expect(state.player, isNot(same(previous)));
      expect(tester.takeException(), isNull);
    });
  });

  group('PostVideoWidget', () {
    late Settings settings;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      settings = Settings(await SharedPreferences.getInstance());
      videos = fakeVideoService();
    });

    Widget wrapEmbed(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<VideoService>.value(value: videos),
        Provider<Settings>.value(value: settings),
        Provider<BaseCacheManager>.value(value: const NoImageCacheManager()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );

    testWidgets('draws one loading indicator while the video opens', (
      tester,
    ) async {
      // The fullscreen embed is the placeholder sample with the VideoButton
      // stacked over it. While the player exists but has not rendered its
      // first frame, exactly the button shows the loading hexagon: the
      // placeholder's own circular spinner used to layer under the play
      // arrow, and two indicators fighting over one spot read as the
      // stacked-spinners bug this replaces.
      final post = samplePost(
        id: 11,
        ext: 'webm',
        file: 'https://example.com/embed-loading.webm',
      );
      final player = videos.getVideo('https://example.com/embed-loading.webm')!;
      videos.acquire(player);
      addTearDown(() => videos.release(player));

      await tester.pumpWidget(
        wrapEmbed(
          Stack(
            alignment: Alignment.center,
            children: [
              PostVideoWidget(post: post),
              VideoButton(player: player),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(HexagonalLoadingIndicator), findsExactly(1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a deferred embed draws no spinner at all', (tester) async {
      // The detail embed holds a deferred player under the play button.
      // Nothing is loading, so neither layer may draw a spinner: the
      // placeholder's circular spinner used to sit under the arrow here
      // as well, stacked on every detail page of a video post.
      final post = samplePost(
        id: 12,
        ext: 'webm',
        file: 'https://example.com/embed-deferred.webm',
      );
      await tester.pumpWidget(wrapEmbed(PostVideoWidget(post: post)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(HexagonalLoadingIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('an embed without a player keeps the placeholder hexagon', (
      tester,
    ) async {
      // When the embed gets no player at all (a video post whose file is
      // gone, or a pool that refused the request), the placeholder is the
      // only surface left to show the wait on, and the old circular
      // spinner there is the one leftover of the spinners the hexagon
      // replaced. A post without a file is the deterministic way to hold
      // no player: the process-global pool makes a refusal
      // order-dependent.
      final post = samplePost(id: 13, ext: 'webm');
      await tester.pumpWidget(wrapEmbed(PostVideoWidget(post: post)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(HexagonalLoadingIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('VideoGestures', () {
    testWidgets('center double tap toggles play and pause', (tester) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..open(Media('https://example.com/center.webm'));
      final player = VideoPlayer(platformPlayer: platform);
      await tester.pumpWidget(
        wrap(
          SizedBox.expand(
            child: VideoGestures(
              player: player,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final Offset center = tester.getCenter(find.byType(VideoGestures));
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(center);
      await tester.pump();
      expect(player.state.playing, isFalse);

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(center);
      await tester.pump();
      expect(player.state.playing, isTrue);

      // The double-tap recognizer holds a countdown timer past the last
      // tap; the test ends only when it has run out.
      await tester.pump(const Duration(milliseconds: 350));
    });

    testWidgets('long press temporarily boosts playback speed to 2x', (
      tester,
    ) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..open(Media('https://example.com/boost.webm'));
      final player = VideoPlayer(platformPlayer: platform);
      await tester.pumpWidget(
        wrap(
          SizedBox.expand(
            child: VideoGestures(
              player: player,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(VideoGestures)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(platform.rates.last, 2.0);
      expect(find.text('2×'), findsOneWidget);

      await gesture.up();
      await tester.pump();
      expect(platform.rates.last, 1.0);
    });
  });

  group('VideoBar', () {
    testWidgets('shows seekbar preview while scrubbing', (tester) async {
      final platform = FakePlatformPlayer()
        ..setDuration(duration)
        ..setPosition(const Duration(seconds: 10));
      final player = VideoPlayer(platformPlayer: platform);
      await tester.pumpWidget(wrap(VideoBar(player: player)));

      final Slider slider = tester.widget(find.byType(Slider));
      slider.onChangeStart?.call(10000);
      slider.onChanged?.call(30000);
      await tester.pump();

      expect(find.text('00:30'), findsWidgets);

      // The debounce coalesces a drag into one seek+screenshot once the
      // finger pauses for 260ms.
      await tester.pump(const Duration(milliseconds: 260));
      expect(platform.screenshotCalls, 1);
      expect(platform.seeks, contains(const Duration(seconds: 30)));

      slider.onChangeEnd?.call(30000);
      await tester.pump();
      expect(platform.seeks.last, const Duration(seconds: 30));
    });
  });
}
