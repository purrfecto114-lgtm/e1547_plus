import 'dart:async';

import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';

class FakePlatformPlayer extends PlatformPlayer {
  FakePlatformPlayer() : super(configuration: const PlayerConfiguration());

  /// Durations passed to [seek], in call order.
  final List<Duration> seeks = [];

  /// Playables passed to [open], in call order.
  final List<Playable> opened = [];

  void _setPlaying(bool playing) {
    state = state.copyWith(playing: playing);
    playingController.add(playing);
  }

  /// Simulates the native player reporting a total duration.
  void setDuration(Duration value) {
    state = state.copyWith(duration: value);
    durationController.add(value);
  }

  /// Simulates the native player reporting the playback position.
  void setPosition(Duration value) {
    state = state.copyWith(position: value);
    positionController.add(value);
  }

  /// Simulates the native player reporting the buffered range.
  void setBuffer(Duration value) {
    state = state.copyWith(buffer: value);
    bufferController.add(value);
  }

  /// Frames [screenshot] hands out; the default mimics a tiny JPEG so
  /// scrub-preview tests exercise the real capture path.
  List<Uint8List?> frameResponses = [
    Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]),
  ];

  /// How many times the scrub preview asked for a frame.
  int screenshotCalls = 0;

  @override
  Future<Uint8List?> screenshot({
    String? format,
    bool includeLibassSubtitles = false,
  }) async {
    screenshotCalls++;
    return frameResponses.isEmpty ? null : frameResponses.first;
  }

  /// Playback speeds passed to [setRate], in call order.
  final List<double> rates = [];

  @override
  Future<void> setRate(double rate) async {
    rates.add(rate);
    state = state.copyWith(rate: rate);
    rateController.add(rate);
  }

  /// Simulates the native player reporting the video's own shape.
  ///
  /// The display dimensions are what a rotated file plays at.
  void setVideoParams({
    int? width,
    int? height,
    int? displayWidth,
    int? displayHeight,
    int? rotate,
  }) {
    final VideoParams params = VideoParams(
      w: width,
      h: height,
      dw: displayWidth,
      dh: displayHeight,
      rotate: rotate,
    );
    state = state.copyWith(videoParams: params);
    videoParamsController.add(params);
  }

  /// Simulates the native player toggling its buffering flag.
  void setBuffering(bool value) {
    state = state.copyWith(buffering: value);
    bufferingController.add(value);
  }

  /// Simulates the native player reaching the end of the stream.
  void complete() {
    state = state.copyWith(completed: true);
    completedController.add(true);
  }

  /// Simulates the native player reporting the media's track list.
  void setAudioTracks({bool present = true}) {
    final Tracks tracks = Tracks(
      audio: present ? const [AudioTrack('1', 'audio', null)] : const [],
    );
    state = state.copyWith(tracks: tracks);
    tracksController.add(tracks);
  }

  /// Simulates the transport giving up on the media: the player's
  /// ready flag turns true through its failure path.
  void fail() {
    errorController.add('the media failed');
  }

  /// Simulates the transport logging a message, the way the native
  /// player's log stream would carry it.
  void log(String prefix, String level, String text) {
    logController.add(PlayerLog(prefix: prefix, level: level, text: text));
  }

  /// The native handle, handed out once a test calls [completeHandle].
  ///
  /// There is no native player to ask, so the future never completes on
  /// its own; a test that needs the video controller past its handle
  /// wait completes it explicitly.
  final Completer<int> handleCompleter = Completer<int>();

  /// Simulates the native player reporting its handle.
  void completeHandle([int handle = 0]) {
    if (!handleCompleter.isCompleted) handleCompleter.complete(handle);
  }

  @override
  Future<int> get handle => handleCompleter.future;

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    opened.add(playable);
    _setPlaying(play);
  }

  @override
  Future<void> stop() async => _setPlaying(false);

  @override
  Future<void> play() async => _setPlaying(true);

  @override
  Future<void> pause() async => _setPlaying(false);

  @override
  Future<void> seek(Duration position) async => seeks.add(position);

  @override
  Future<void> setPlaylistMode(PlaylistMode playlistMode) async {}

  @override
  Future<void> setVolume(double volume) async {}
}

VideoService fakeVideoService({
  int? maxLoaded,
  ValueListenable<double>? rateSetting,
}) => VideoService(
  maxLoaded: maxLoaded,
  rateSetting: rateSetting,
  createPlayer: () => VideoPlayer(platformPlayer: FakePlatformPlayer()),
);
