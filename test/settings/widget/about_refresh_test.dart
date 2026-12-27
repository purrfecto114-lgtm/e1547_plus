import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_query/cached_query.dart';
import 'package:dio/dio.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';

/// The about page's refresh must re-run the update check. A debug
/// build's passive entry check stays silent — the local version never
/// matches releases — but an explicit ask, the pull and the tile tap,
/// must reach the network: a completed header over a check that never
/// left the device reads as a check.
Future<void> main() async {
  await AppInfo.initializeMock(
    developer: 'test',
    github: 'purrfecto114-lgtm/e1547_plus',
    discord: null,
    website: null,
    kofi: null,
    email: null,
    forumTopicId: null,
    appName: 'e1547',
    packageName: 'net.e1547',
    version: '22.12.3',
    buildNumber: '279',
  );

  late Dio dio;
  late AppInfoClient client;
  int releasesFetches = 0;

  setUp(() {
    releasesFetches = 0;
    dio = Dio();
    client = AppInfoClient(queryCache: CachedQuery.asNewInstance(), dio: dio);
    // The constructor wires its own proxy-aware adapter; the counting
    // one goes on afterwards so the round trips are observable.
    dio.httpClientAdapter = _CountingAdapter(
      onRequest: () => releasesFetches++,
    );
  });

  test('the passive entry check stays silent in a debug build', () async {
    expect(await client.getVersions(), isEmpty);
    expect(releasesFetches, 0);
  });

  test('an explicit ask reaches the network over the debug guard', () async {
    final versions = await client.getNewVersions(force: true);
    expect(releasesFetches, 1, reason: 'the explicit ask must go out');
    expect(versions.map((v) => v.version.toString()), ['22.13.0+280']);
  });
}

class _CountingAdapter implements HttpClientAdapter {
  _CountingAdapter({required this.onRequest});

  final void Function() onRequest;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    onRequest();
    final String releases = jsonEncode([
      {
        'name': '22.13.0',
        'tag_name': '22.13.0+280',
        'prerelease': false,
        'draft': false,
        'body': 'a change',
        'published_at': '2026-12-15T00:00:00Z',
        'assets': [
          {'name': 'app.apk', 'size': 1024, 'browser_download_url': 'x'},
          {'name': 'app.deb', 'size': 1024, 'browser_download_url': 'x'},
          {'name': 'app.exe', 'size': 1024, 'browser_download_url': 'x'},
        ],
      },
    ]);
    return ResponseBody.fromString(
      releases,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
