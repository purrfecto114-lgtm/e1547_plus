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

  Uint8List sizedPayload(int bytes) =>
      Uint8List.fromList([for (int i = 0; i < bytes; i++) i % 251]);

  test('a range-capable server downloads large files in segments', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;

    final url = '${fake.url}/data/59/80/segmented.bin';
    final file = await fetchFileToTemp(url, CancelToken(), null);

    // the merged file is byte-identical to what the server serves
    expect(file.lengthSync(), payload.length);
    expect(file.readAsBytesSync(), payload);
    // the segment files are merged and cleaned up
    final base = file.path.split('/').last;
    expect(
      Directory(file.parent.path)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.split('/').last.startsWith('$base.seg.'))
          .isEmpty,
      isTrue,
    );
  });

  test('a server that ignores ranges still completes the download', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;
    fake.ignoreRange = true;

    final url = '${fake.url}/data/59/80/ignored-ranges.bin';
    final file = await fetchFileToTemp(url, CancelToken(), null);

    // the single-stream fallback carries the whole file
    expect(file.readAsBytesSync(), payload);
    final base = file.path.split('/').last;
    expect(
      Directory(file.parent.path)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.split('/').last.startsWith('$base.seg.'))
          .isEmpty,
      isTrue,
    );
  });

  test('a truncated segment file resumes instead of restarting', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;

    final url = '${fake.url}/data/59/80/truncated-segment.bin';
    final cached = await cachedDownloadFile(url);
    // half of the first segment's bytes are already on disk, exactly as a
    // canceled earlier attempt left them
    final int firstSegmentBytes = payload.length ~/ 4;
    File('${cached.path}.seg.0.part').createSync(recursive: true);
    File(
      '${cached.path}.seg.0.part',
    ).writeAsBytesSync(payload.sublist(0, firstSegmentBytes ~/ 2));

    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), payload);
  });

  test('a canceled segmented download keeps its segment files', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;
    // localhost transfers a 9 MiB body faster than a cancel can race it;
    // the drip holds the segments mid-stream for the cancel to land
    fake.dataDrip = const Duration(milliseconds: 20);

    final url = '${fake.url}/data/59/80/canceled-segments.bin';
    final cached = await cachedDownloadFile(url);
    final token = CancelToken();
    final Future<File> done = fetchFileToTemp(url, token, null);
    for (var i = 0; i < 500; i++) {
      final seg = File('${cached.path}.seg.0.part');
      if (seg.existsSync() && seg.lengthSync() > 0) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    token.cancel();
    await expectLater(done, throwsA(isA<DioException>()));
    // the segments stay on disk for the next attempt to resume from
    expect(File('${cached.path}.seg.0.part').existsSync(), isTrue);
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

  test('parseContentRange accepts valid ranges and rejects mismatches', () {
    expect(parseContentRange('bytes 0-99/100'), (
      start: 0,
      end: 99,
      total: 100,
    ));
    expect(parseContentRange('bytes 10-19/*'), (
      start: 10,
      end: 19,
      total: null,
    ));
    expect(parseContentRange(null), isNull);
    expect(parseContentRange('items 0-99/100'), isNull);
    expect(parseContentRange('bytes 50-10/100'), isNull);
    expect(parseContentRange('bytes 0-100/100'), isNull);
  });
}
