import 'dart:convert';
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

  test('a canceled segmented download resumes its proven bytes', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;
    fake.dataEtag = 'v1';
    // the drip holds the segments mid-stream for the cancel to land
    fake.dataDrip = const Duration(milliseconds: 20);

    final url = '${fake.url}/data/59/80/resumed-segments.bin';
    final cached = await cachedDownloadFile(url);
    final token = CancelToken();
    final Future<File> first = fetchFileToTemp(url, token, null);
    for (var i = 0; i < 500; i++) {
      final seg = File('${cached.path}.seg.0.part');
      if (seg.existsSync() && seg.lengthSync() > 0) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    token.cancel();
    await expectLater(first, throwsA(isA<DioException>()));
    final int kept = File('${cached.path}.seg.0.part').lengthSync();
    expect(kept, greaterThan(0));

    fake.dataDrip = null;
    final int requestsBefore = fake.requests.length;
    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), payload);
    // the manifest vouches that the leftover bytes belong to this entity,
    // so the first segment continued from where the cancel stopped it
    final resumed = fake.requests
        .skip(requestsBefore)
        .where(
          (r) =>
              r.headers[HttpHeaders.rangeHeader]?.startsWith('bytes=$kept-') ==
              true,
        );
    expect(resumed, isNotEmpty);
  });

  test('a segment left by an older file version is never spliced in', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final v1 = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = v1;
    fake.dataEtag = 'v1';
    fake.dataDrip = const Duration(milliseconds: 20);

    final url = '${fake.url}/data/59/80/spliced-version.bin';
    final cached = await cachedDownloadFile(url);
    final token = CancelToken();
    final Future<File> first = fetchFileToTemp(url, token, null);
    for (var i = 0; i < 500; i++) {
      final seg = File('${cached.path}.seg.0.part');
      if (seg.existsSync() && seg.lengthSync() > 0) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    token.cancel();
    await expectLater(first, throwsA(isA<DioException>()));

    // the same url now serves different content of exactly the same length
    final v2 = Uint8List.fromList([
      for (int i = 0; i < v1.length; i++) (i * 7 + 13) % 251,
    ]);
    fake.dataPayload = v2;
    fake.dataEtag = 'v2';
    fake.dataDrip = null;
    final int requestsBefore = fake.requests.length;
    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), v2);
    // the stale segment was discarded, so the first segment restarted at 0
    // instead of resuming from the old version's offset
    final restartedFromZero = fake.requests
        .skip(requestsBefore)
        .any(
          (r) =>
              r.headers[HttpHeaders.rangeHeader]?.startsWith('bytes=0-') ==
              true,
        );
    expect(restartedFromZero, isTrue);
  });

  test('a refused range falls back to a single-stream download', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(9 * 1024 * 1024);
    fake.dataPayload = payload;
    fake.dataEtag = 'v1';
    // the cdn sheds every range request but still serves plain GETs
    fake.dataRangeFailures = 4;

    final url = '${fake.url}/data/59/80/refused-ranges.bin';
    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), payload);
    final base = file.path.split('/').last;
    expect(
      Directory(file.parent.path).listSync().whereType<File>().where(
        (f) => f.path.split('/').last.startsWith('$base.seg.'),
      ),
      isEmpty,
    );
    expect(
      fake.requests.where(
        (r) => r.method == 'GET' && r.headers[HttpHeaders.rangeHeader] == null,
      ),
      isNotEmpty,
    );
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

  /// A single-stream resume setup: a partial file and its validator
  /// sidecar, as a canceled transfer leaves them behind.
  Future<void> partialState(
    String url,
    List<int> prefix,
    int total,
    String validator,
  ) async {
    final cached = await cachedDownloadFile(url);
    File('${cached.path}.part')
      ..createSync(recursive: true)
      ..writeAsBytesSync(prefix);
    File(
      '${cached.path}.part.meta',
    ).writeAsStringSync(jsonEncode({'validator': validator, 'total': total}));
  }

  test(
    'a resumed single-stream download carries its saved validator',
    () async {
      final fake = await FakeE621.start();
      addTearDown(fake.stop);
      final payload = sizedPayload(8 * 1024);
      fake.dataPayload = payload;
      fake.dataEtag = 'v1';

      final url = '${fake.url}/data/59/80/resume-validator.bin';
      await partialState(url, payload.sublist(0, 4096), payload.length, '"v1"');

      final file = await fetchFileToTemp(url, CancelToken(), null);

      // the resume rode If-Range, and the assembled file is byte-exact
      expect(file.lengthSync(), payload.length);
      expect(file.readAsBytesSync(), payload);
      final headers = fake.requests.last.headers;
      expect(headers[HttpHeaders.ifRangeHeader], '"v1"');
      expect(headers[HttpHeaders.rangeHeader], 'bytes=4096-');
    },
  );

  test('a validator change restarts the download from zero', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(8 * 1024);
    fake.dataPayload = payload;
    fake.dataEtag = 'v2';

    final url = '${fake.url}/data/59/80/resume-stale.bin';
    // the sidecar still names the previous content version
    await partialState(url, payload.sublist(0, 4096), payload.length, '"v1"');

    final file = await fetchFileToTemp(url, CancelToken(), null);

    // the honest cdn answered the stale If-Range with a full body; the
    // client must not append it to the stale prefix
    expect(file.lengthSync(), payload.length);
    expect(file.readAsBytesSync(), payload);
  });

  test('a lying 206 with a different validator is discarded', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(8 * 1024);
    fake.dataPayload = payload;
    fake.dataEtag = 'v2';
    // the server serves 206 regardless of If-Range, with the NEW etag
    fake.dataHonorIfRange = false;

    final url = '${fake.url}/data/59/80/resume-lying.bin';
    await partialState(url, payload.sublist(0, 4096), payload.length, '"v1"');

    final file = await fetchFileToTemp(url, CancelToken(), null);

    // the mismatch was detected, the stale part discarded, and the
    // restart neither appends nor reuses the proven-wrong validator
    expect(file.lengthSync(), payload.length);
    expect(file.readAsBytesSync(), payload);
    expect(fake.requests.last.headers[HttpHeaders.ifRangeHeader], isNull);
    expect(fake.requests.last.headers[HttpHeaders.rangeHeader], isNull);
  });

  test('a partial file without a saved validator is not resumed', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(8 * 1024);
    fake.dataPayload = payload;
    fake.dataEtag = 'v2';

    final url = '${fake.url}/data/59/80/resume-unproven.bin';
    final cached = await cachedDownloadFile(url);
    // bytes of an older version, with no sidecar to vouch for them
    File('${cached.path}.part')
      ..createSync(recursive: true)
      ..writeAsBytesSync(List.filled(4096, 255));

    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), payload);
    // the unproven prefix was dropped before any request, so the whole
    // file came fresh instead of being spliced onto the stale bytes
    final ranged = fake.requests.where(
      (r) => r.headers[HttpHeaders.rangeHeader] != null,
    );
    expect(ranged, isEmpty);
  });

  test('a 206 without a validator does not continue a saved prefix', () async {
    final fake = await FakeE621.start();
    addTearDown(fake.stop);
    final payload = sizedPayload(8 * 1024);
    fake.dataPayload = payload;
    // the server offers no validator on any response
    fake.dataEtag = null;

    final url = '${fake.url}/data/59/80/resume-validatorless.bin';
    await partialState(url, List.filled(4096, 255), payload.length, '"v1"');

    final file = await fetchFileToTemp(url, CancelToken(), null);

    expect(file.readAsBytesSync(), payload);
    // the validator-less 206 was treated as a mismatch and the restart
    // fetched the whole file instead of appending to the saved prefix
    expect(fake.requests.last.headers[HttpHeaders.rangeHeader], isNull);
  });

  test('a body shorter than its claimed length fails the download', () async {
    final dir = Directory(
      (await PathProviderPlatform.instance.getTemporaryPath())!,
    );
    final before = dir.listSync().map((e) => e.path).toSet();

    final dio = Dio()..httpClientAdapter = _ShortBodyAdapter();
    await expectLater(
      fetchFileToTemp(
        'https://cdn.example.org/short.bin',
        CancelToken(),
        null,
        client: dio,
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
}

/// Serves three bytes while claiming ten: a transfer cut off mid-body.
class _ShortBodyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody(
      Stream.value(Uint8List.fromList([1, 2, 3])),
      200,
      headers: {
        HttpHeaders.contentLengthHeader: ['10'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
