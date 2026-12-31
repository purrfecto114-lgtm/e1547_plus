import 'dart:async';

import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';

import '../../_support/video.dart';

/// The failure handling around a transport that cannot open a media:
/// the cause capture, the app-channel probe and fallback, and the
/// cooldown on automatic reloads.
void main() {
  // Creating a VideoPlayer builds a VideoController, which needs a binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  late VideoService videos;
  late List<String> probed;
  late List<bool> probeAnswers;
  late Completer<String> downloadGate;

  setUp(() {
    probed = [];
    probeAnswers = [];
    downloadGate = Completer<String>()..complete('/local/copy');
    videos = VideoService(
      // The player pool is process-global and previous tests leave
      // their leases behind; a roomy pool keeps this file's getVideo
      // calls from being refused outright.
      maxLoaded: 12,
      failedReopenCooldown: const Duration(hours: 1),
      createPlayer: () => VideoPlayer(platformPlayer: FakePlatformPlayer()),
    );
    videos.mediaFallback = VideoMediaFallback(
      probe: (url) async {
        probed.add(url);
        if (probeAnswers.isNotEmpty) return probeAnswers.removeAt(0);
        return true;
      },
      download: (url) => downloadGate.future,
    );
  });

  tearDown(() => videos.dispose());

  FakePlatformPlayer platformOf(VideoPlayer player) =>
      player.platform! as FakePlatformPlayer;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 10));

  List<String> localOpensOf(FakePlatformPlayer platform) => [
    for (final playable in platform.opened)
      if (playable is Media && playable.uri.startsWith('/local/')) playable.uri,
  ];

  test('a failed open is announced once per failure episode', () async {
    probeAnswers = [false];
    final player = videos.getVideo('https://example.invalid/announce')!;
    final platform = platformOf(player);
    platform.fail();
    await settle();
    expect(probed, ['https://example.invalid/announce']);

    // The storm of repeats within one episode must not re-probe.
    platform.fail();
    platform.fail();
    await settle();
    expect(probed, ['https://example.invalid/announce']);
  });

  test('an unreachable app channel keeps the player failed', () async {
    probeAnswers = [false];
    final player = videos.getVideo('https://example.invalid/unreachable')!;
    platformOf(player).fail();
    await settle();

    expect(probed, ['https://example.invalid/unreachable']);
    expect(player.failed, isTrue);
    expect(localOpensOf(platformOf(player)), isEmpty);
  });

  test('a reachable url plays through the app channel', () async {
    final player = videos.getVideo('https://example.invalid/fallback')!;
    final platform = platformOf(player);
    videos.acquire(player);
    platform.fail();
    await settle();

    expect(probed, ['https://example.invalid/fallback']);
    expect(localOpensOf(platform), ['/local/copy']);
    // The local copy plays under the url's identity.
    expect(player.media, 'https://example.invalid/fallback');
    expect(player.failed, isFalse);
    // The surface holding the player sees the video through.
    expect(player.state.playing, isTrue);
  });

  test('a player that moved on does not play the fetched copy', () async {
    downloadGate = Completer<String>();
    final player = videos.getVideo('https://example.invalid/moved-on')!;
    final platform = platformOf(player);
    videos.acquire(player);
    platform.fail();
    await settle();

    // The player picked up another media while the download ran.
    await player.load('https://example.invalid/elsewhere');
    downloadGate.complete('/local/copy');
    await settle();

    expect(localOpensOf(platform), isEmpty);
    expect(player.media, 'https://example.invalid/elsewhere');
  });

  test('a player that recovered on its own is not interrupted', () async {
    downloadGate = Completer<String>();
    final player = videos.getVideo('https://example.invalid/recovered')!;
    final platform = platformOf(player);
    videos.acquire(player);
    platform.fail();
    await settle();

    // The automatic reload after the failure succeeded: the media
    // reports its shape and is on its way to the screen while the
    // download is still running.
    videos.getVideo('https://example.invalid/recovered');
    platform.setVideoParams(width: 1920, height: 1080);
    await settle();

    downloadGate.complete('/local/copy');
    await settle();

    expect(localOpensOf(platform), isEmpty);
    expect(player.failed, isFalse);
    expect(player.hasRecovered, isTrue);
  });

  test('an evicted url serves its cached copy again', () async {
    const url = 'https://example.invalid/evicted';
    final player = videos.getVideo(url)!;
    final platform = platformOf(player);
    videos.acquire(player);
    platform.fail();
    await settle();
    expect(localOpensOf(platform), ['/local/copy']);
    expect(probed, [url]);

    // The pool gave the player away; the url is back with a fresh
    // transport failure. The cached copy answers without another
    // probe.
    videos.unloadVideo(url);
    await settle();
    final second = videos.getVideo(url)!;
    final secondPlatform = platformOf(second);
    // The pool may hand back the very player it just recycled, which
    // already played the cached copy once — count from where it is.
    final int localBefore = localOpensOf(secondPlatform).length;
    secondPlatform.fail();
    await settle();

    expect(probed, [url]);
    expect(localOpensOf(secondPlatform).length, localBefore + 1);
    expect(second.media, url);
  });

  test('the automatic reload of a failed url waits out its cooldown', () async {
    probeAnswers = [false];
    final player = videos.getVideo('https://example.invalid/cooldown')!;
    final platform = platformOf(player);
    final int opensBefore = platform.opened.length;

    platform.fail();
    await settle();

    // The first automatic reload after a failure still happens.
    videos.getVideo('https://example.invalid/cooldown');
    await settle();
    expect(platform.opened.length, opensBefore + 1);

    // It failed again — and the storm of rebuilds that follows must
    // not pay for the transport over and over inside the cooldown.
    platform.fail();
    for (var i = 0; i < 5; i++) {
      videos.getVideo('https://example.invalid/cooldown');
    }
    await settle();
    expect(platform.opened.length, opensBefore + 1);
    expect(player.failed, isTrue);
  });

  test('the transport log lines quote into the failure report', () async {
    final player = VideoPlayer(platformPlayer: FakePlatformPlayer());
    addTearDown(player.dispose);
    final platform = player.platform! as FakePlatformPlayer;

    platform.log('ffmpeg', 'error', 'tls: A fatal alert message was received');
    platform.log('stream', 'error', 'Failed to open https://example.invalid');
    await settle();

    expect(player.transportCauses, [
      'ffmpeg: tls: A fatal alert message was received',
      'stream: Failed to open https://example.invalid',
    ]);

    // The buffer belongs to the load in flight: a pooled player must
    // not quote the video before the one now failing at it.
    await player.load('next-url');
    expect(player.transportCauses, isEmpty);
  });
}
