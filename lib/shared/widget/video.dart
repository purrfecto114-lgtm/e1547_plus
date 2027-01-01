import 'dart:async';
import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rxdart/rxdart.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

export 'package:media_kit_video/media_kit_video.dart';

/// Keeps the screen awake while a video plays.
///
/// media_kit's own wakelock wiring swallows every failure silently, so
/// a device with aggressive power management loses the screen flag
/// without a trace. This path does the same job itself and logs what
/// the platform answered, so a phone that dims mid-playback has
/// something to show for it.
class VideoWakelock {
  static final Logger _logger = Logger('VideoWakelock');

  static Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } on Object catch (e) {
      _logger.warn('the screen lock could not be kept on', {'error': '$e'});
    }
  }

  static Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } on Object catch (e) {
      _logger.warn('the screen lock could not be released', {'error': '$e'});
    }
  }
}

/// The aspect the reported [params] display at, or null before the
/// player knows the video's shape.
double? displayAspectOf(VideoParams params) {
  int? width = params.dw ?? params.w;
  int? height = params.dh ?? params.h;
  // The dimensions arrive as the file is stored, not as it plays: a
  // clip recorded sideways is stored wide and the rotation flag
  // names the turn, so the storage shape flips with it.
  if (params.rotate == 90 || params.rotate == 270) {
    final int? swap = width;
    width = height;
    height = swap;
  }
  if (width == null || height == null || width <= 0 || height <= 0) {
    return null;
  }
  return width / height;
}

final Logger _logger = Logger('Videos');

/// Runs a fire-and-forget player command ([name]) and keeps a refusal on record.
///
/// mpv turns down some commands as a matter of course — a volume on a
/// player between medias, a rate on a dead pipeline — so the refusal is
/// a debug event rather than a warning, and never an unhandled error.
void _command(String name, Future<void> future) {
  unawaited(
    future.catchError((Object e) {
      _logger.debug('Player command failed', {'command': name, 'error': '$e'});
    }),
  );
}

class VideoPlayer extends Player {
  VideoPlayer({super.platformPlayer}) {
    // mpv's network stack ignores the android system proxy; behind one,
    // hosts only reachable through it fail to open while every other
    // client in the app routes through it. Apply the current proxy on
    // creation and re-sync it whenever a pooled player is reused.
    applyProxy(systemProxy.value);
    // media_kit's defaults give the network stack five seconds — a
    // first connection through a proxy or a slow handshake often
    // needs more, and the app's own dio budget is thirty. mpv takes
    // the property in plain seconds: a budget written in another
    // unit overflows the microseconds ffmpeg's tcp layer accepts,
    // and every open fails before a socket is even attempted.
    final Object? platformPlayer = platform;
    if (platformPlayer is NativePlayer) {
      unawaited(
        platformPlayer
            .setProperty('network-timeout', '$networkTimeoutSeconds')
            .catchError((Object e) {
              _logger.warn('the network budget could not be applied', {
                'error': '$e',
              });
            }),
      );
    }
    // The error stream drops everything the transport log knows but
    // dio-style wrappers do not recognize — media_kit only forwards
    // an ffmpeg error to it when its text starts with "tcp:", so the
    // TLS layer's words ("a fatal alert was received from the peer")
    // never reach the failure handling, while the log stream carries
    // them all. Keep the last few around so an error log can quote
    // the cause the transport itself named.
    _subscriptions.add(
      stream.log.listen((message) {
        if (message.level != 'error' && message.level != 'fatal') return;
        final String line = '${message.prefix}: ${message.text}'.trim();
        if (line.isEmpty) return;
        _transportCauses.add(line);
        if (_transportCauses.length > _maxTransportCauses) {
          _transportCauses.removeAt(0);
        }
      }),
    );
    _subscriptions.addAll([
      stream.videoParams.listen((event) {
        _hasParams = event.w != null && event.h != null;
        // A pooled controller's one-shot first-frame completer is
        // already decided once it has shown anything, so its re-arm
        // cannot wait for the real first frame again. The params of
        // the new media are then the closest Dart-side signal that
        // the reload is ready to draw.
        if (_everRendered && _hasParams && !_rendered) {
          _rendered = true;
        }
        _update();
      }),
      stream.error.listen((error) {
        final String normalized = error.trim().toLowerCase();
        if (normalized.isEmpty ||
            normalized.contains('warn') ||
            normalized.contains('property')) {
          return;
        }
        // A hardware decoder that refuses to open is mpv falling back
        // to software decoding — the video still plays, and the load
        // must not be declared dead over it.
        if (normalized.contains('could not open codec') ||
            normalized.contains('failed to set codec parameters')) {
          _logger.warn('a decoder fallback error was ignored', {
            'error': error.trim(),
          });
          return;
        }
        _logger.warn('the transport reported an error', {
          'error': error.trim(),
          'media': _media,
          'rendered': '$_rendered',
          if (_transportCauses.isNotEmpty)
            'cause': _transportCauses.join(' | '),
        });
        // A network-class error never heals itself — mpv has no
        // reconnect — so it kills the card even mid-playback. Any
        // other error on a media that is already showing frames is
        // left to the pipeline's own recovery; only a load that never
        // reached its first frame is declared dead.
        final bool networkError =
            normalized.contains('tcp') ||
            normalized.contains('http') ||
            normalized.contains('timed out') ||
            normalized.contains('timeout') ||
            normalized.contains('connection') ||
            normalized.contains('resolve');
        if (_rendered && !networkError) return;
        final bool firstFailure = !_failed;
        _failed = true;
        if (firstFailure && !_rendered) {
          // An open that died before its first frame is the one failure
          // worth a second opinion: the pool's owner can ask the app's
          // own http channel about the url and play through it when
          // the player's transport is the only thing that cannot
          // reach the host.
          onFailedOpen?.call(this);
        }
        _update();
      }),
    ]);
    _command(
      'waitUntilFirstFrameRendered',
      controller.waitUntilFirstFrameRendered.then((_) {
        // Marks this controller as one that has shown something:
        // its completer is one-shot, so [load] must not count on
        // waiting for it a second time.
        _everRendered = true;
        _rendered = true;
        _update();
      }),
    );
  }

  late final VideoController _controller = VideoController(this);
  VideoController get controller => _controller;

  final List<StreamSubscription> _subscriptions = [];

  final BehaviorSubject<bool> _initialized = BehaviorSubject.seeded(false);
  Stream<bool> get initialized => _initialized.stream;

  bool get isInitialized => _initialized.value;

  /// The aspect a video actually displays at, as the player reports it.
  ///
  /// The display dimensions carry any rotation the file was recorded
  /// with, so a clip stored sideways still answers its upright shape
  /// here — the post's own metadata cannot, which is why the fullscreen
  /// rotation and the video surface both ask the player once it has
  /// these. A recycled player holds the shape of the video before the
  /// one now loading, so the answer stays empty until the new one
  /// arrives.
  double? get displayAspect =>
      _hasParams ? displayAspectOf(state.videoParams) : null;

  /// Emits [displayAspect] as the player reports it.
  Stream<double?> get displayAspectStream =>
      stream.videoParams.map(displayAspectOf).distinct();

  /// Whether the media now loaded carries an audio track, or null while
  /// the player knows too little to say.
  ///
  /// The demuxer does the parsing: the track list it reports after
  /// opening a file is the answer a manual container walk would
  /// produce, without reading the bytes a second time. A player
  /// between medias — whose track list would still describe the file
  /// before — answers null until it is ready about the new one.
  /// Returns whether [tracks] contains at least one real media audio stream,
  /// ignoring media_kit's synthetic `auto` and `no` selector pseudo-tracks.
  static bool hasRealAudioTrack(List<AudioTrack> tracks) =>
      tracks.any((track) => track.id != 'auto' && track.id != 'no');

  /// The network budget the player transport opens with, in seconds.
  ///
  /// mpv takes `network-timeout` in plain seconds and hands the value
  /// to ffmpeg as microseconds capped at int32: a budget written in
  /// another unit cannot be applied at all, and 22.14.2 shipped
  /// exactly that mistake — every remote open failed and took the
  /// fallback channel instead. A test keeps this value in range.
  static const int networkTimeoutSeconds = 30;

  bool? get hasAudio =>
      isInitialized ? hasRealAudioTrack(state.tracks.audio) : null;

  /// Emits [hasAudio] as the player reports readiness and tracks.
  Stream<bool?> get hasAudioStream => Rx.combineLatest2<bool, Tracks, bool?>(
    initialized,
    stream.tracks,
    (ready, tracks) => ready ? hasRealAudioTrack(tracks.audio) : null,
  );

  bool _rendered = false;

  /// Whether this controller has ever rendered a frame.
  ///
  /// `waitUntilFirstFrameRendered` completes exactly once per
  /// controller, so a pooled player cannot lean on it again; this
  /// flag tells [load] when that signal is spent.
  bool _everRendered = false;
  ProxyConfig? _appliedProxy;

  /// Announces a load that failed before its first frame, once per
  /// failure episode.
  ///
  /// The pool's owner sets this so it can react to an unreachable
  /// transport — the app-channel probe and fallback below — without
  /// this player learning about services.
  void Function(VideoPlayer player)? onFailedOpen;

  /// How many transport log lines a failure report quotes.
  static const int _maxTransportCauses = 8;

  /// The transport's own words about the load in flight, newest last.
  ///
  /// Cleared by [load], so a pooled player never quotes the video
  /// before the one now failing at it.
  final List<String> _transportCauses = [];

  /// The transport log lines worth quoting in a failure report.
  List<String> get transportCauses => List.unmodifiable(_transportCauses);

  /// Re-applies the Android system proxy when it changes so pooled
  /// players never keep routing through a stale proxy configuration.
  void applyProxy(ProxyConfig? proxy) {
    if (_appliedProxy == proxy) return;
    _appliedProxy = proxy;
    final Object? platformPlayer = platform;
    if (platformPlayer is NativePlayer) {
      final String value = proxy == null
          ? ''
          : 'http://${proxy.host}:${proxy.port}';
      unawaited(
        platformPlayer.setProperty('http-proxy', value).catchError((
          Object e,
          StackTrace s,
        ) {
          _logger.warn(
            'Player proxy could not be applied',
            {'mirror': proxy != null},
            e,
            s,
          );
        }),
      );
    }
  }

  bool _hasParams = false;
  bool _failed = false;

  static final Logger _logger = Logger('Videos');

  /// Whether the transport gave up on the current media: the load
  /// errored and no frame will arrive until a retry opens it again.
  bool get failed => _failed;

  /// Whether a load that once failed is back on its feet.
  ///
  /// A reload that worked reports the media's shape before its first
  /// frame, which is early enough for a pending fallback to stand
  /// down: landing then would interrupt playback instead of rescuing
  /// it.
  bool get hasRecovered => !_failed && _hasParams;

  String? _media;
  String? get media => _media;

  /// The media url this player is deferred to, if any.
  ///
  /// A deferred player holds its slot in the video pool but downloads
  /// nothing; the media is loaded once [play] is called or a later
  /// cache hit asks for an auto load.
  String? defer;

  bool get isDeferred => defer != null;

  int _leases = 0;

  bool get isLeased => _leases > 0;

  void _update() {
    if (_initialized.isClosed) return;
    bool value = _failed || (_rendered && _hasParams);
    if (_initialized.value == value) return;
    _initialized.add(value);
  }

  Map<String, String>? _headers;

  /// Opens [media], optionally starting at [position] and resuming playback.
  Future<void> load(
    String media, {
    Duration? position,
    bool play = false,
    Map<String, String>? headers,
    String? sourceUrl,
  }) async {
    applyProxy(systemProxy.value);
    // A fallback plays a local copy of the url the pool knows: the
    // url stays the identity in [_media] — logs, retries and pool
    // keys keep answering it — while the open takes the local path.
    _media = sourceUrl ?? media;
    defer = null;
    _failed = false;
    _hasParams = false;
    _rendered = false;
    _transportCauses.clear();
    _update();
    // The headers of the last load are reused when a deferred player is
    // started through [play], which has no headers of its own.
    _headers = headers ?? _headers;
    try {
      await open(
        Media(media, start: position, httpHeaders: _headers),
        play: play,
      );
    } on Object catch (e, s) {
      // media_kit's open can fail on the Dart side before any command
      // reaches mpv (a temp file it cannot write, a disposed player).
      // No transport error event will arrive for it, so without this
      // the card would wait forever with _failed already reset. This
      // is not a transport failure, so the app-channel fallback is
      // not asked for a second opinion.
      _logger.warn(
        'the open could not be issued',
        {'media': _media, 'error': '$e'},
        e,
        s,
      );
      _failed = true;
      _update();
      return;
    }
    // The constructor's first-frame answer named the video this pooled
    // player played before: without a re-arm per open, `initialized`
    // flipped true the moment the new media's params arrived — the
    // sample image dropped for a transparent surface and the play
    // arrow replaced the hexagon for the whole pre-first-frame window.
    // A controller that already rendered once has its completer spent:
    // awaiting it again completes immediately and would flip the flag
    // before the new media even opens, swallowing its open failures
    // and keeping the fallback channel from ever arming. The params
    // listener above hands those loads their first-frame signal.
    if (!_everRendered) {
      _command(
        'waitUntilFirstFrameRendered',
        controller.waitUntilFirstFrameRendered.then((_) {
          _everRendered = true;
          _rendered = true;
          _update();
        }),
      );
    }
  }

  @override
  Future<void> play() async {
    if (defer case String media) {
      await load(media, play: true, headers: _headers);
      return;
    }
    await super.play();
  }

  /// Resets the decoder pipeline and reloads the current media at its
  /// last known playback position.
  Future<void> retry() async {
    final String? url = _media;
    if (url == null) return;
    final Duration lastPosition = state.position;
    try {
      await stop();
    } on Object {
      // ignore stop errors on an already failed pipeline
    }
    await load(
      url,
      position: lastPosition > Duration.zero ? lastPosition : null,
      play: true,
      headers: _headers,
    );
  }

  Future<void> unload() async {
    _media = null;
    defer = null;
    _failed = false;
    _hasParams = false;
    _update();
    await stop();
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _initialized.close();
    await super.dispose();
  }
}

/// The app's own http channel for media, handed to the video pool from
/// the layer that owns the file cache.
///
/// The player carries its own network stack, separate from the one
/// every other request in the app rides, and on some networks only one
/// of the two can reach a host. [probe] asks whether the channel can,
/// cheaply; [download] pulls the media through it and answers the local
/// file path — riding the shared cache, so a video played through the
/// fallback is a video cached for next time.
class VideoMediaFallback {
  const VideoMediaFallback({required this.probe, required this.download});

  /// Whether a url answers over the app's own channel.
  final Future<bool> Function(String url) probe;

  /// Downloads a url over the app's own channel, answering the local
  /// path it lands at.
  ///
  /// Throws on failure; the pool logs the throw and stays failed.
  final Future<String> Function(String url) download;
}

class VideoService extends ChangeNotifier {
  VideoService({
    bool muteVideos = false,
    VideoPlayer Function()? createPlayer,
    ValueListenable<bool>? muteSetting,
    ValueListenable<double>? rateSetting,
    ValueListenable<bool>? resumeSetting,
    VideoProgressStore? progressStore,
    Map<String, String> Function()? headers,
    int? maxLoaded,
    Duration? failedReopenCooldown,
  }) : _muteVideos = muteVideos,
       _createPlayer = createPlayer ?? VideoPlayer.new,
       _muteSetting = muteSetting,
       _rateSetting = rateSetting,
       _resumeSetting = resumeSetting,
       _progressStore = progressStore,
       _headers = headers,
       maxLoaded = maxLoaded ?? _defaultMaxLoaded,
       failedReopenCooldown =
           failedReopenCooldown ?? _defaultFailedReopenCooldown {
    _muteSetting?.addListener(_onMuteSettingChanged);
    _rateSetting?.addListener(_onRateSettingChanged);
  }

  static void ensureInitialized() => MediaKit.ensureInitialized();

  /// How long the automatic reload of a failed url waits before trying
  /// again on its own.
  static const Duration _defaultFailedReopenCooldown = Duration(seconds: 5);

  /// The cooldown every automatic reload of a failed url honors.
  ///
  /// The manual retry button never waits: a press is a person asking.
  final Duration failedReopenCooldown;

  /// The app's own http channel for media, wired where the app's file
  /// cache exists.
  ///
  /// A player whose own transport cannot reach a host — the player
  /// carries its own network stack, one that differs from everything
  /// else in the app — probes this channel once per url, and plays the
  /// media through it when it answers. Until the app wires it (and in
  /// tests, which never do) a failed open stays failed the way it
  /// always was.
  VideoMediaFallback? mediaFallback;

  /// The urls whose failed opens were already answered, this session.
  ///
  /// One probe per url keeps a reopen storm from paying for a
  /// diagnosis twenty-six times over.
  final Set<String> _probedMediaUrls = {};

  /// The urls already played through [mediaFallback], this session.
  final Set<String> _fallbackMediaUrls = {};

  /// When each url last reloaded itself after a failure, for the
  /// [failedReopenCooldown].
  final Map<String, DateTime> _failedReopenAt = {};

  /// Pauses every loaded player.
  ///
  /// Used when the app locks: the lock screen hides the content but does
  /// not stop it, so whatever plays would keep playing underneath.
  static void pauseAll() {
    for (final VideoPlayer player in _videos.values) {
      _command('pause', player.pause());
    }
  }

  /// Whether any loaded player is still leased and playing.
  ///
  /// The wakelock flag is global, so a route dropping its claim must not
  /// clear it while another route keeps a video running: the surviving
  /// route's playing subscription only fires on state changes, and a
  /// state that did not change never fires again.
  static bool get hasActivePlayer =>
      _videos.values.any((player) => player.isLeased && player.state.playing);

  // To prevent the app from crashing due to OutOfMemoryErrors,
  // the list of all loaded videos is global.
  static final Map<String, VideoPlayer> _videos = {};

  // Disposing a Player closes the mpv wakeup callback,
  // which mpv can still invoke afterwards, aborting the process.
  static final List<VideoPlayer> _idle = [];

  final Logger _logger = Logger('Videos');

  /// The number of players the pool holds at most.
  ///
  /// Every player owns a full mpv instance, which low-memory devices
  /// cannot spare many of; the default scales with the device memory,
  /// see [_defaultMaxLoaded].
  final int maxLoaded;

  /// Derives the pool size from the device's total memory.
  ///
  /// Android exposes it via /proc/meminfo. Other platforms see little
  /// memory variance across devices and always use the full pool.
  static int get _defaultMaxLoaded {
    if (!Platform.isAndroid) return 3;
    try {
      final match = RegExp(
        r'MemTotal:\s+(\d+)\s+kB',
      ).firstMatch(File('/proc/meminfo').readAsStringSync());
      final int? totalKb = match == null ? null : int.parse(match.group(1)!);
      if (totalKb == null) return 3;
      if (totalKb < 2 * 1024 * 1024) return 1; // below 2 GiB
      if (totalKb < 4 * 1024 * 1024) return 2; // below 4 GiB
      return 3;
    } on Object {
      return 3;
    }
  }

  final VideoPlayer Function() _createPlayer;

  final ValueListenable<bool>? _muteSetting;

  final ValueListenable<double>? _rateSetting;

  final ValueListenable<bool>? _resumeSetting;

  final VideoProgressStore? _progressStore;

  /// Returns the saved resume position for [postId] when resume is enabled.
  Duration? savedPositionFor(int postId) {
    if (!(_resumeSetting?.value ?? true)) return null;
    return _progressStore?.get(postId);
  }

  /// Persists the playback position for [postId] (or clears it when finished).
  Future<void> saveProgress(
    int postId, {
    required Duration position,
    required Duration duration,
  }) async {
    if (!(_resumeSetting?.value ?? true)) return;
    await _progressStore?.save(postId, position: position, duration: duration);
  }

  /// Resolves the headers video requests are sent with, e.g. the app's
  /// user agent. Evaluated per load, so identity switches apply.
  final Map<String, String> Function()? _headers;

  bool _muteVideos;

  /// The urls a getVideo call could not answer because the pool was
  /// full of leased players. Only their widgets wait for the notify
  /// a release owes them — nobody else's page changes with a lease.
  final Set<String> _refused = {};

  bool _disposed = false;

  /// Announces a change the callers still building must not hear.
  ///
  /// The notify leaves with the next microtask, which can outlive the
  /// service itself; a listener gone with it is owed nothing.
  void _deferredNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  /// The playback speed videos play at, as the settings hold it.
  ///
  /// Every player the pool hands out takes this speed, and a change
  /// reaches the ones already playing — the same hand-off the mute
  /// toggle rides.
  double get videoRate => _rateSetting?.value ?? 1;

  void _onRateSettingChanged() {
    final double rate = videoRate;
    for (final VideoPlayer player in _videos.values) {
      if (player.isDeferred || player.failed) continue;
      _command('setRate', player.setRate(rate));
    }
    notifyListeners();
  }

  void _onMuteSettingChanged() {
    if (_muteSetting case ValueListenable<bool> setting) {
      if (setting.value != _muteVideos) muteVideos = setting.value;
    }
  }

  bool get muteVideos => _muteVideos;

  set muteVideos(bool value) {
    _muteVideos = value;
    _videos.values.forEach(
      (e) => _command('setVolume', e.setVolume(muteVideos ? 0 : 100)),
    );
    notifyListeners();
    _logger.debug('Videos muted: {muted}', {'muted': _muteVideos});
  }

  VideoPlayer? getVideo(
    String key, {
    bool autoLoad = true,
    Duration? seekTo,
    bool resume = false,
  }) {
    final Map<String, String>? requestHeaders = _headers?.call();
    // Re-inserting moves the key to the back of the map,
    // so that eviction walks from least to most recently used.
    VideoPlayer? player = _videos.remove(key);
    if (player != null) {
      // The pool is global, so a player may outlive the service that
      // created it: re-wire the failure hook every time one is handed
      // out, and the current owner stays the one that hears it.
      player.onFailedOpen = _handleFailedOpen;
      // A deferred player is backfilled when a caller requests an auto
      // load for its url: the fullscreen route, an explicit quality
      // pick, or the neighbour prefetch hitting the same url.
      if (autoLoad && player.isDeferred) {
        player.applyProxy(systemProxy.value);
        unawaited(
          player.load(
            key,
            position: seekTo,
            play: resume,
            headers: requestHeaders,
          ),
        );
        _logger.debug('Backfilled {video}', {'video': key});
      } else if (player.media != null &&
          (player.failed ? autoLoad : (seekTo != null || resume))) {
        // Returning to an already loaded video, e.g. when switching video
        // quality back, restores the requested position and playback state.
        // A video service that notifies — a refusal answered, an eviction —
        // re-runs route dependencies with the player's own position;
        // those pass through without seeking or replaying here.
        if (player.failed) {
          // The pipeline died under another route — a seek or a play
          // would poke a dead decoder back to life while the returning
          // surface painted the failure card over it. Reload instead:
          // this resets the failed flag before the surface builds, so
          // exiting the fullscreen comes back to the loading state and
          // the card returns only if this attempt fails too.
          //
          // A failed url draws rebuilds like a magnet — every notify
          // re-runs a route dependency that lands here — and each
          // reload costs a full transport attempt that was just
          // proven dead. The automatic one waits out its cooldown; the
          // retry button stays free because its press is a person
          // asking, not a widget rebuilding.
          final DateTime? lastReopen = _failedReopenAt[key];
          final DateTime now = DateTime.now();
          if (lastReopen == null ||
              now.difference(lastReopen) >= failedReopenCooldown) {
            _failedReopenAt[key] = now;
            unawaited(
              player.load(
                key,
                position: seekTo,
                play: resume,
                headers: requestHeaders,
              ),
            );
          }
        } else {
          if (seekTo case Duration position) {
            if (position != player.state.position) {
              _command('seek', player.seek(position));
            }
          }
          if (resume && !player.state.playing) {
            _command('play', player.play());
          }
        }
      }
      // A pooled player keeps the speed of its last video; the
      // setting speaks for every one of them.
      if (player.state.rate != videoRate) {
        _command('setRate', player.setRate(videoRate));
      }
      _refused.remove(key);
      return _videos[key] = player;
    }
    while (_videos.length >= maxLoaded) {
      String? spare;
      for (final MapEntry(:key, :value) in _videos.entries) {
        if (value.isLeased) continue;
        spare = key;
        break;
      }
      if (spare == null) break;
      _logger.debug('Evicting {spare}, {loaded} of {max} videos loaded', {
        'spare': spare,
        'loaded': _videos.length,
        'max': maxLoaded,
      });
      unloadVideo(spare);
    }
    if (_videos.length >= maxLoaded && _idle.isEmpty) {
      // Every player is leased and none can be evicted. Creating
      // another one would grow the pool past maxLoaded forever,
      // since players are never disposed (see above). Return no
      // player instead; callers show a placeholder and retry once
      // VideoService notifies them of a released lease.
      _logger.debug('Refusing {video}, all {max} videos in use', {
        'video': key,
        'max': maxLoaded,
      });
      _refused.add(key);
      return null;
    }
    player = _idle.isNotEmpty ? _idle.removeAt(0) : _createPlayer();
    player.onFailedOpen = _handleFailedOpen;
    player.applyProxy(systemProxy.value);
    _videos[key] = player;
    _command('setPlaylistMode', player.setPlaylistMode(PlaylistMode.single));
    _command('setVolume', player.setVolume(_muteVideos ? 0 : 100));
    if (autoLoad || resume) {
      unawaited(
        player.load(
          key,
          position: seekTo,
          play: resume,
          headers: requestHeaders,
        ),
      );
      _logger.debug('Loaded {video}', {'video': key});
    } else {
      // The player is parked on its url without downloading anything;
      // a later cache hit that asks for an auto load backfills it.
      player.defer = key;
      _logger.debug('Deferred {video}', {'video': key});
    }
    if (player.state.rate != videoRate) {
      _command('setRate', player.setRate(videoRate));
    }
    return player;
  }

  /// Answers a load that failed before its first frame.
  ///
  /// The player's own transport could not open the url, but the app
  /// has a second channel — the one every other download rides. Ask
  /// it once per url: when it cannot reach the host either, the
  /// network is the problem and the player stays failed as before;
  /// when it answers, the failure lived in the player's own stack,
  /// and the media can be pulled through the app's channel and
  /// played from the local copy instead.
  Future<void> _handleFailedOpen(VideoPlayer player) async {
    final String? url = player.media;
    final VideoMediaFallback? fallback = mediaFallback;
    if (url == null || fallback == null) return;
    if (!url.startsWith('http')) return;
    final bool cached = _fallbackMediaUrls.contains(url);
    if (cached) {
      // This url already played through the app channel once, and its
      // copy sits in the shared cache. A pool eviction that took the
      // player away must not strand it there — the next failure serves
      // the cached copy without paying for another probe.
      _logger.warn('serving the media from the app channel again', {
        'media': url,
        'cause': 'the cached copy answers without another probe',
      });
    } else {
      if (_probedMediaUrls.contains(url)) return;
      _probedMediaUrls.add(url);
      final Stopwatch watch = Stopwatch()..start();
      bool reachable;
      try {
        reachable = await fallback.probe(url);
      } on Object catch (error) {
        _logger.warn('the media probe failed', {
          'media': url,
          'error': error.toString(),
        });
        return;
      }
      if (!reachable) {
        _logger.warn('the media probe failed', {
          'media': url,
          'cause': 'the app channel cannot reach the host',
        });
        return;
      }
      _logger.warn('the media probe answered', {
        'media': url,
        'duration': '${watch.elapsedMilliseconds}ms',
        'cause': 'only the player transport cannot reach the host',
      });
    }
    _fallbackMediaUrls.add(url);
    try {
      final String local = await fallback.download(url);
      // The player moved on while the download ran — evicted to
      // another url, unloaded outright, or back on its feet with a
      // reload that now shows the media. Its local copy stays in the
      // cache for whoever asks for the url next.
      if (player.media != url || player.hasRecovered) {
        _logger.warn('the media was fetched but not played', {
          'media': url,
          'cause': player.media == url
              ? 'the player recovered on its own'
              : 'the player moved on',
        });
        return;
      }
      _logger.warn('played the media through the app channel', {
        'media': url,
        'file': local,
      });
      // The fallback plays only when a surface is still holding this
      // player — audio out of nowhere is the worse surprise. An
      // unheld player loads quietly and answers the next arrival with
      // its first frame ready.
      await player.load(local, sourceUrl: url, play: player.isLeased);
    } on Object catch (error) {
      _logger.warn('the media download failed', {
        'media': url,
        'error': error.toString(),
      });
    }
  }

  /// Keeps the player out of recycling until a matching [release].
  void acquire(VideoPlayer player) => player._leases++;

  void release(VideoPlayer player) {
    if (player._leases == 0) return;
    player._leases--;
    // Lets widgets that were refused a player in getVideo retry once
    // this build is over, now that this player can be evicted for them.
    // They are the only ones waiting: a lease change alone changes no
    // page, and notifying every watcher on every one of them rebuilt
    // each fullscreen frame of the gallery on every page turn.
    if (_refused.isEmpty) return;
    _refused.clear();
    // Deferred: notifyListeners here could mark a widget that is
    // currently building as needing rebuild, which asserts.
    scheduleMicrotask(_deferredNotify);
  }

  void unloadVideo(String key) {
    VideoPlayer? player = _videos.remove(key);
    if (player == null) return;
    _idle.add(player);
    _command('unload', player.unload());
    _logger.debug('Unloaded {video}', {'video': key});
    // A page that watched this key still holds the player it lost;
    // the next notify re-runs its getVideo. Deferred for the same
    // build-phase reason as release.
    scheduleMicrotask(_deferredNotify);
  }

  @override
  void dispose() {
    _disposed = true;
    _muteSetting?.removeListener(_onMuteSettingChanged);
    _rateSetting?.removeListener(_onRateSettingChanged);
    super.dispose();
  }
}

class VideoServiceProvider
    extends SubChangeNotifierProvider<Settings, VideoService> {
  VideoServiceProvider({super.child, super.builder})
    : super(
        create: (context, settings) => VideoService(
          muteVideos: settings.muteVideos.value,
          muteSetting: settings.muteVideos,
          rateSetting: settings.videoPlaybackSpeed,
          resumeSetting: settings.resumeVideoPlayback,
          progressStore: VideoProgressStore(settings.preferences),
          headers: () => {
            HttpHeaders.userAgentHeader: AppInfo.instance.userAgent,
          },
        ),
      );
}

/// A fullscreen-scoped video quality override.
///
/// While one is provided, [url] is played instead of the resolution-based
/// selection and the video is loaded immediately: the user just picked it,
/// so deferring it again would only stall their player.
class PostVideoQuality {
  const PostVideoQuality({required this.url});

  /// The video url to play.
  final String url;
}

class VideoServiceVolumeControl extends StatelessWidget {
  const VideoServiceVolumeControl({super.key, this.player});

  /// The player whose media the button reports on, when known. Without
  /// one the button falls back to the plain mute toggle.
  final VideoPlayer? player;

  @override
  Widget build(BuildContext context) {
    VideoService service = context.watch<VideoService>();
    bool muted = service.muteVideos;
    final VideoPlayer? player = this.player;
    if (player == null) return _toggle(context, muted);
    return StreamBuilder<bool?>(
      initialData: player.hasAudio,
      stream: player.hasAudioStream,
      builder: (context, hasAudio) {
        // A video without an audio track is a fact, not a choice: the
        // button dims into a state nothing can change, clearly apart
        // from the mute toggle's crossed-out speaker — and its tooltip
        // says why.
        if (hasAudio.data == false) {
          return Tooltip(
            message: AppLocalizations.of(context).videoSilent,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.volume_mute, size: 24, color: Colors.white38),
            ),
          );
        }
        return _toggle(context, muted);
      },
    );
  }

  Widget _toggle(BuildContext context, bool muted) {
    return Tooltip(
      message: muted
          ? AppLocalizations.of(context).videoWithSound
          : AppLocalizations.of(context).videoMuted,
      child: InkWell(
        // Writing the setting instead of the service lets the service
        // mirror it through its listener, keeping player state and
        // preferences in sync in both directions.
        onTap: () => context.read<Settings>().muteVideos.value = !muted,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            muted ? Icons.volume_off : Icons.volume_up,
            size: 24,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// The default quality tier of streamed videos.
///
/// A tier is a pixel target, not a hard requirement: e621 re-encodes
/// videos into whatever sizes it sees fit, so the variant closest to
/// the target in pixel count is played. The high tier targets source
/// resolutions, which makes it pick the best variant a post offers.
enum VideoResolution {
  low,
  medium,
  high;

  /// Localized display name for pickers.
  String localizedTitle(BuildContext context) => switch (this) {
    VideoResolution.low => AppLocalizations.of(context).qualityLow,
    VideoResolution.medium => AppLocalizations.of(context).qualityMedium,
    VideoResolution.high => AppLocalizations.of(context).qualityHigh,
  };

  int get pixels => switch (this) {
    VideoResolution.low => 640 * 480,
    VideoResolution.medium => 1280 * 720,
    VideoResolution.high => 4096 * 2160,
  };

  /// The resolution whose pixel budget is closest to a "WIDTHxHEIGHT"
  /// variant key, the form the server spells its video variants in.
  ///
  /// A malformed key has no size to compare and reads as the best tier:
  /// callers serving the pick then hand out the best variant available
  /// instead of failing on a server quirk.
  static VideoResolution fromVariantKey(String key) {
    final List<int?> parts = key.split('x').map(int.tryParse).toList();
    if (parts.length != 2 || parts[0] == null || parts[1] == null) {
      return VideoResolution.high;
    }
    final int pixels = parts[0]! * parts[1]!;
    return VideoResolution.values.fold(
      VideoResolution.values.first,
      (best, resolution) =>
          (pixels - resolution.pixels).abs() < (pixels - best.pixels).abs()
          ? resolution
          : best,
    );
  }
}

/// The extension a media url serves, without its query string.
///
/// The dot must sit in the path's last segment: a host name carries
/// dots too, and an extension-less url serves nothing to read.
String videoUrlExtension(String url) {
  final String clean = url.split('?').first;
  final int dot = clean.lastIndexOf('.');
  final int slash = clean.lastIndexOf('/');
  return dot == -1 || dot < slash ? '' : clean.substring(dot + 1);
}

/// The picker row of a video variant: its "WIDTHxHEIGHT" key plus the
/// file type the row serves.
///
/// The server lists a same-size re-encode next to a webm source under
/// one size, so a bare size would read as a resolution pick that does
/// nothing; the type tells the codec choice apart from the original.
String videoVariantLabel(String key, String url) =>
    '$key · ${videoUrlExtension(url)}';
