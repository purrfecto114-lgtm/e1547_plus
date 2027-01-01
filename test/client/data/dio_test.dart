import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_dio_adapter/native_dio_adapter.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

void main() {
  setUpAll(initializeTestApp);

  test('the media client carries no credentials', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final identity = await IdentityRepository(db).add(
      const IdentityRequest(
        host: 'e621.net',
        username: 'tester',
        headers: {
          'authorization': 'Basic dXNlcjprZXk=',
          'cookie': 'session=secret',
        },
      ),
    );

    final api = createDefaultDio(identity);
    final media = createMediaDio();

    // The account's client sends its credentials to its own host.
    final apiKeys = api.options.headers.keys.map((k) => k.toLowerCase());
    expect(apiKeys, containsAll(['authorization', 'cookie']));

    // The media client deliberately travels without them: media URLs
    // come from API responses and may point at any host, so the
    // account's secrets must never reach another origin through them.
    final mediaKeys = media.options.headers.keys.map((k) => k.toLowerCase());
    expect(mediaKeys, isNot(contains('authorization')));
    expect(mediaKeys, isNot(contains('cookie')));
    expect(mediaKeys, contains('user-agent'));

    // The account's client also has a base URL of its own host; the media
    // client has none, so absolute URLs stay absolute.
    expect(api.options.baseUrl, isNotEmpty);
    expect(media.options.baseUrl, isEmpty);
  });

  test('every dio the app creates tracks its in-flight requests', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    const IdentityRequest identity = IdentityRequest(host: 'e621.net');
    final api = createDefaultDio(await IdentityRepository(db).add(identity));
    final media = createMediaDio();

    for (final dio in [api, media]) {
      expect(
        dio.interceptors.whereType<InFlightInterceptor>(),
        isNotEmpty,
        reason:
            'every dio must be able to cancel its in-flight requests '
            'before its engine closes',
      );
    }
  });

  test('disposing a client cancels its in-flight requests', () async {
    final env = await TestEnvironment.start();
    addTearDown(env.dispose);

    // The posts page is the request the follow sync would have running
    // when an identity switch happens; the fake server holds it back,
    // so it is genuinely in flight while the client goes away.
    env.fake.stallFor = const Duration(seconds: 30);

    final Completer<Object?> outcome = Completer<Object?>();
    unawaited(
      env.client.posts.page().then(
        outcome.complete,
        onError: (Object e) => outcome.complete(e),
      ),
    );
    // Let the request start travelling before the client goes away.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(env.client.inFlight.count, greaterThan(0));

    // Disposing the client must cancel the request through its own
    // cancellation path instead of closing the engine under it.
    env.client.dispose();

    final Object? error = await outcome.future;
    expect(error, isA<DioException>());
    expect(CancelToken.isCancel(error! as DioException), isTrue);
    expect(env.client.inFlight.count, 0);
  });

  test('shutting a dio down cancels its in-flight requests', () async {
    final env = await TestEnvironment.start();
    addTearDown(env.dispose);
    env.fake.stallFor = const Duration(seconds: 30);

    // The media dio owns the engine the file cache closes on identity
    // switches: a held-back download must go through its cancellation
    // path before the engine's shutdown, or cronet throws.
    final dio = createMediaDio();
    final Completer<Object?> outcome = Completer<Object?>();
    unawaited(
      dio
          .get('${env.fake.url}/posts.json')
          .then(outcome.complete, onError: (Object e) => outcome.complete(e)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(
      dio.interceptors.whereType<InFlightInterceptor>().first.count,
      greaterThan(0),
    );

    dio.shutdown();

    final Object? error = await outcome.future;
    expect(error, isA<DioException>());
    expect(CancelToken.isCancel(error! as DioException), isTrue);
    expect(dio.interceptors.whereType<InFlightInterceptor>().first.count, 0);
  });

  test(
    'requests sharing a cancel token each count until they finish',
    () async {
      final adapter = _HoldOneAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(InFlightInterceptor());
      final inFlight = dio.interceptors.whereType<InFlightInterceptor>().first;
      final token = CancelToken();
      final plain = Options(responseType: ResponseType.plain);

      final second = dio.get('/held', cancelToken: token, options: plain);
      await dio.get('/quick', cancelToken: token, options: plain);

      // the first request finishing must not retire the one still in flight
      expect(inFlight.count, 1);

      adapter.release.complete();
      await second;
      expect(inFlight.count, 0);
    },
  );

  test('a burst of requests starts inside the server budget', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    dio.interceptors.add(
      PacerInterceptor(minInterval: const Duration(milliseconds: 40)),
    );
    final plain = Options(responseType: ResponseType.plain);

    await Future.wait([
      for (var i = 0; i < 5; i++) dio.get('/$i', options: plain),
    ]);

    // the burst goes out at once; every request after it waits for its
    // own slot
    final starts = adapter.starts..sort();
    expect(starts[1].difference(starts[0]).inMilliseconds, lessThan(30));
    for (var i = 2; i < starts.length; i++) {
      expect(
        starts[i].difference(starts[i - 1]).inMilliseconds,
        greaterThanOrEqualTo(30),
      );
    }
  });

  group('the resolved proxy decides the http adapter', () {
    ({String host, int port})? saved;

    setUp(() {
      saved = systemProxy.value;
      addTearDown(() => systemProxy.value = saved);
    });

    test('the api client honours the proxy it is given', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final identity = await IdentityRepository(
        db,
      ).add(const IdentityRequest(host: 'e621.net'));
      expect(
        createDefaultDio(
          identity,
          proxy: (host: '127.0.0.1', port: 7890),
        ).httpClientAdapter,
        isA<IOHttpClientAdapter>(),
      );
      expect(
        createDefaultDio(identity).httpClientAdapter,
        isA<NativeAdapter>(),
      );
    });

    test('the media client honours the proxy known at creation', () {
      systemProxy.value = (host: '127.0.0.1', port: 7890);
      expect(createMediaDio().httpClientAdapter, isA<IOHttpClientAdapter>());
      // Without a proxy the media path stays on the dart stack too: it
      // validates against the bundled modern roots, which the cdn hosts'
      // authority rotations need on devices whose system store predates
      // them (see mediaAdapter).
      systemProxy.value = null;
      expect(createMediaDio().httpClientAdapter, isA<IOHttpClientAdapter>());
    });
  });
}

/// Answers `/held` only once [release] completes; every other path at once.
class _HoldOneAdapter implements HttpClientAdapter {
  final Completer<void> release = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/held') {
      return ResponseBody(() async* {
        await release.future;
        yield Uint8List(0);
      }(), 200);
    }
    return ResponseBody.fromBytes(const <int>[], 200);
  }

  @override
  void close({bool force = false}) {}
}

/// Notes when each request reached the adapter.
class _RecordingAdapter implements HttpClientAdapter {
  final List<DateTime> starts = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    starts.add(DateTime.now());
    return ResponseBody.fromBytes(const <int>[], 200);
  }

  @override
  void close({bool force = false}) {}
}
