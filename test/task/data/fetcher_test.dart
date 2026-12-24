import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../_support/fake_e621.dart';
import '../../_support/harness.dart';

class _TempPathProvider extends PathProviderPlatform {
  String? _path;

  @override
  Future<String?> getTemporaryPath() async => _path ??=
      (await Directory.systemTemp.createTemp('e1547-fetcher-test')).path;
}

/// Serves a fixed body for every request, as a cdn would.
class _ServingAdapter implements HttpClientAdapter {
  _ServingAdapter(this.body);

  final List<int> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromBytes(body, 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(() async {
    await initializeTestApp();
    PathProviderPlatform.instance = _TempPathProvider();
  });

  test('fetches a remote file into a named temporary file', () async {
    final fake = await FakeE621.start();
    addTearDown(() => fake.stop());

    // A remote url is not a file: uri, and the temp file name is built
    // from the url's extension: fetching from an http origin used to
    // throw before the first byte was ever requested.
    final file = await fetchFileToTemp(
      '${fake.url}/data/59/80/59806192859806192859806192859806.jpg',
      CancelToken(),
      null,
    );

    expect(file.path, endsWith('.jpg'));
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(0));
  });

  test(
    'the cache path a finished download keeps matches the fetch target',
    () async {
      final fake = await FakeE621.start();
      addTearDown(() => fake.stop());

      final url = '${fake.url}/data/59/80/59806192859806192859806192859806.mp4';
      // The fetcher writes to the cache path the url derives, so a finished
      // download's local copy is findable without extra bookkeeping.
      final fetched = await fetchFileToTemp(url, CancelToken(), null);
      final cached = await cachedDownloadFile(url);

      expect(cached.path, fetched.path);
      expect(cached.existsSync(), isTrue);
    },
  );

  test('reports transfer progress of the fetched file', () async {
    final fake = await FakeE621.start();
    addTearDown(() => fake.stop());

    final events = <int>[];
    final file = await fetchFileToTemp(
      '${fake.url}/data/59/80/59806192859806192859806192859806.jpg',
      CancelToken(),
      (count, total) => events.add(count),
    );

    expect(file.existsSync(), isTrue);
    expect(events, isNotEmpty);
    expect(events.last, file.lengthSync());
  });

  test('a transfer past the size cap is aborted and cleaned up', () async {
    final dir = Directory(
      (await PathProviderPlatform.instance.getTemporaryPath())!,
    );
    // Earlier tests leave their finished files behind; only files
    // created after this point matter. FileSystemEntity has no value
    // equality, so the sets compare paths.
    final before = dir.listSync().map((e) => e.path).toSet();

    final dio = Dio()
      ..httpClientAdapter = _ServingAdapter(List.filled(2048, 65));
    await expectLater(
      fetchFileToTemp(
        'https://cdn.example.org/file.bin',
        CancelToken(),
        null,
        client: dio,
        maxBytes: 1024,
      ),
      throwsA(isA<DioException>()),
    );
    final created = dir
        .listSync()
        .map((e) => e.path)
        .toSet()
        .difference(before);
    expect(created, isEmpty);
  });

  test(
    'computeDownloadRanges splits large payloads into contiguous ranges',
    () {
      final ranges = computeDownloadRanges(10 * 1024 * 1024);
      expect(ranges.length, 4);
      expect(ranges.first.start, 0);
      expect(ranges.last.end, 10 * 1024 * 1024 - 1);
      for (int i = 1; i < ranges.length; i++) {
        expect(ranges[i].start, ranges[i - 1].end + 1);
      }

      final small = computeDownloadRanges(512 * 1024);
      expect(small, [(start: 0, end: 512 * 1024 - 1)]);
    },
  );
}
