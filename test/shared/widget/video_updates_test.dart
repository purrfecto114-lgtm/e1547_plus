import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';

import '../../_support/video.dart';

/// The player's own answer about a video's shape, and the pool's
/// restraint about who it wakes up for a lease.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('displayAspect', () {
    test('a clip recorded sideways answers its upright shape', () {
      // The dimensions arrive as the file is stored — wide — and the
      // rotation flag names the turn the player gives it.
      expect(
        displayAspectOf(
          const VideoParams(w: 1920, h: 1080, dw: 1920, dh: 1080, rotate: 90),
        ),
        1080 / 1920,
      );
      expect(
        displayAspectOf(const VideoParams(w: 1920, h: 1080, rotate: 270)),
        1080 / 1920,
      );
    });

    test('the display dimensions answer over the stored ones', () {
      expect(
        displayAspectOf(
          const VideoParams(w: 1920, h: 1080, dw: 1080, dh: 1920),
        ),
        1080 / 1920,
      );
    });

    test('the stored dimensions answer until display ones exist', () {
      expect(displayAspectOf(const VideoParams(w: 1920, h: 1080)), 16 / 9);
    });

    test('a shape the player does not know yet answers nothing', () {
      expect(displayAspectOf(const VideoParams()), isNull);
      expect(displayAspectOf(const VideoParams(w: 0, h: 0)), isNull);
      expect(displayAspectOf(const VideoParams(w: 100, h: 0)), isNull);
    });

    testWidgets('the player answers its stream as the shape arrives', (
      tester,
    ) async {
      final platform = FakePlatformPlayer();
      final player = VideoPlayer(platformPlayer: platform);
      addTearDown(() => player.dispose());

      expect(player.displayAspect, isNull);

      final aspects = <double?>[];
      final subscription = player.displayAspectStream.listen(aspects.add);
      addTearDown(subscription.cancel);

      platform.setVideoParams(width: 1920, height: 1080);
      await tester.pump();
      expect(player.displayAspect, 16 / 9);

      platform.setVideoParams(
        width: 1920,
        height: 1080,
        displayWidth: 1080,
        displayHeight: 1920,
      );
      await tester.pump();
      expect(player.displayAspect, 1080 / 1920);
      // distinct: the null the params never held does not arrive
      expect(aspects, everyElement(isNotNull));
      expect(aspects.last, 1080 / 1920);
    });

    testWidgets('a recycled player serves no stale shape', (tester) async {
      final platform = FakePlatformPlayer();
      final player = VideoPlayer(platformPlayer: platform);
      addTearDown(() => player.dispose());

      platform.setVideoParams(width: 1920, height: 1080);
      await tester.pump();
      expect(player.displayAspect, 16 / 9);

      // The pool hands this player to another video: its params still
      // name the old one until the new one reports, and the answer
      // stays empty rather than turning the screen the wrong way.
      await player.load('next-url');
      expect(player.displayAspect, isNull);

      platform.setVideoParams(width: 1920, height: 1080, rotate: 90);
      await tester.pump();
      expect(player.displayAspect, 1080 / 1920);
    });
  });

  group('hasAudio', () {
    testWidgets('the stream reports whether the media carries audio', (
      tester,
    ) async {
      final platform = FakePlatformPlayer();
      final player = VideoPlayer(platformPlayer: platform);
      addTearDown(() => player.dispose());

      final answers = <bool?>[];
      final subscription = player.hasAudioStream.listen(answers.add);
      addTearDown(subscription.cancel);
      expect(player.hasAudio, isNull);

      // The transport gave up on the media, so the player counts as
      // ready about what it opened — and that media has no audio track
      // at all: a silent video is a fact, not a mute choice.
      platform.fail();
      platform.setAudioTracks(present: false);
      await tester.pump();
      expect(player.hasAudio, isFalse);

      platform.setAudioTracks();
      await tester.pump();
      expect(player.hasAudio, isTrue);

      // A recycled player holds nothing: the media it answered for is
      // gone, and its track list must not describe the next one.
      await player.load('next-url');
      expect(player.hasAudio, isNull);
    });
  });

  group('VideoService notifies', () {
    late VideoService videos;

    setUp(() {
      videos = fakeVideoService();
    });

    tearDown(() => videos.dispose());

    test('a lease release alone wakes nobody', () async {
      final player = videos.getVideo('quiet-release-url')!;
      videos.acquire(player);
      var notified = false;
      videos.addListener(() => notified = true);
      videos.release(player);
      await Future<void>.delayed(Duration.zero);
      expect(notified, isFalse);
    });

    test('a refused video retries once a lease frees', () async {
      final pool = fakeVideoService(maxLoaded: 1);
      addTearDown(pool.dispose);

      final busy = pool.getVideo('busy-url')!;
      pool.acquire(busy);
      expect(pool.getVideo('refused-url'), isNull);
      // The static pool still holds other tests' players; their
      // evictions owe notifies of their own. Drain those before the
      // verdict this test measures.
      await Future<void>.delayed(Duration.zero);

      var notified = 0;
      pool.addListener(() => notified++);
      pool.release(busy);
      await Future<void>.delayed(Duration.zero);
      expect(notified, 1);
    });

    test('an eviction wakes the pages that watched the player', () async {
      var notified = 0;
      videos.addListener(() => notified++);
      videos.getVideo('evicted-url');
      videos.unloadVideo('evicted-url');
      await Future<void>.delayed(Duration.zero);
      expect(notified, 1);
    });
    test(
      'a failed player re-leased with autoLoad reloads instead of seeking',
      () async {
        final player = videos.getVideo('flash-url')!;
        videos.acquire(player);
        addTearDown(() => videos.release(player));
        addTearDown(() => videos.release(player));
        await Future<void>.delayed(Duration.zero);

        // The fullscreen route's session killed the pipeline.
        final platform = player.platform! as FakePlatformPlayer;
        platform.setDuration(const Duration(seconds: 30));
        platform.setPosition(const Duration(seconds: 7));
        platform.fail();
        await Future<void>.delayed(Duration.zero);
        expect(player.failed, isTrue);

        // Returning to the detail page re-runs route dependencies with the
        // carried position. The pool reloads the failed pipeline — which
        // resets the failed flag before the returning surface paints —
        // instead of seeking or playing against a dead decoder and flashing
        // the failure card over the exit transition.
        final again = videos.getVideo(
          'flash-url',
          seekTo: const Duration(seconds: 7),
        );
        expect(again, same(player));
        expect(player.failed, isFalse);
        expect((platform.opened.last as Media).uri, 'flash-url');
        expect(platform.seeks, isEmpty);
      },
    );
  });

  group('VideoService rate', () {
    late ValueNotifier<double> rate;
    late VideoService videos;

    setUp(() {
      rate = ValueNotifier<double>(1.5);
      videos = fakeVideoService(rateSetting: rate);
    });

    tearDown(() {
      videos.dispose();
      rate.dispose();
    });

    FakePlatformPlayer platformOf(VideoPlayer player) =>
        player.platform! as FakePlatformPlayer;

    test('a handed out player takes the setting\'s speed', () {
      final player = videos.getVideo('rate-url')!;
      expect(platformOf(player).rates, contains(1.5));
      expect(player.state.rate, 1.5);
    });

    test('a speed change reaches the players already playing', () async {
      final player = videos.getVideo('rate-live-url')!;
      platformOf(player).rates.clear();
      rate.value = 2;
      await Future<void>.delayed(Duration.zero);
      expect(platformOf(player).rates, [2]);
      expect(player.state.rate, 2);
    });
  });
}
