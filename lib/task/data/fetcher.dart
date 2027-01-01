import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final Logger _logger = Logger('DownloadFetcher');

/// The part of a download url that may be logged: its host and path,
/// never a query, which can carry a signed token.
String _loggableUrl(String url) {
  final Uri? uri = Uri.tryParse(url);
  return uri == null ? '<invalid>' : '${uri.host}${uri.path}';
}

/// A partial file that is thrown away instead of resumed: its bytes were
/// transferred for nothing and the download restarts from zero.
void _logDiscardedPartial(String url, String reason) {
  _logger.debug('Discarding partial download', {
    'url': _loggableUrl(url),
    'reason': reason,
  });
}

/// A download that the segmented path gave up on; the single stream
/// takes over from whatever the segments left behind.
void _logSegmentedFallback(String url, String reason) {
  _logger.debug('Segmented download unavailable, falling back', {
    'url': _loggableUrl(url),
    'reason': reason,
  });
}

/// Fetches a file over the network into a temporary file.
///
/// Reports raw transfer progress while the download runs: [onProgress]
/// receives the bytes received so far and the total length, or null when
/// the response does not announce one. Supports HTTP Range resumption via
/// deterministic `.part` files: recoverable transfer failures and cancels
/// keep the partial file so the next attempt continues from where it stopped;
/// exceeding the fetch's size cap deletes the partial file immediately.
typedef DownloadFileFetcher =
    Future<File> Function(
      String url,
      CancelToken cancelToken,
      void Function(int count, int? total)? onProgress,
    );

/// Creates the credential-free transfer client the task controller keeps
/// for the lifetime of all its downloads.
Dio createTransferClient() {
  final Dio dio = Dio(
    BaseOptions(
      headers: {HttpHeaders.userAgentHeader: AppInfo.instance.userAgent},
      connectTimeout: const Duration(seconds: 30),
      // for streamed bodies this applies between chunks, not to the whole file
      receiveTimeout: const Duration(seconds: 60),
    ),
  );
  dio.httpClientAdapter = mediaAdapter(systemProxy.value);
  dio.interceptors.add(ClientExceptionInterceptor());
  return dio;
}

/// How often a running transfer refreshes its reported progress at most.
const Duration transferProgressInterval = Duration(milliseconds: 100);

/// The largest transfer [fetchFileToTemp] will accept.
const int maxTransferBytes = 2 * 1024 * 1024 * 1024;

/// Default maximum parallel HTTP Range segments for a single file download.
const int defaultDownloadSegments = 4;

/// Minimum known file size required to enable multi-segment HTTP Range downloads.
const int defaultMinSegmentedBytes = 4 * 1024 * 1024;

/// Parses an HTTP `Content-Range: bytes <start>-<end>/<total|*>` header.
///
/// Returns `null` when missing, malformed, or semantically invalid.
({int start, int end, int? total})? parseContentRange(String? header) {
  if (header == null) return null;
  final Match? match = RegExp(
    r'^bytes\s+(\d+)-(\d+)/(\d+|\*)$',
    caseSensitive: false,
  ).firstMatch(header.trim());
  if (match == null) return null;
  final int? start = int.tryParse(match.group(1)!);
  final int? end = int.tryParse(match.group(2)!);
  final String totalRaw = match.group(3)!;
  final int? total = totalRaw == '*' ? null : int.tryParse(totalRaw);
  if (start == null || end == null || end < start) return null;
  if (totalRaw != '*' && (total == null || end >= total)) return null;
  return (start: start, end: end, total: total);
}

String? _strongEtagOf(Headers headers) {
  final String? etag = headers.value(HttpHeaders.etagHeader)?.trim();
  if (etag == null || etag.isEmpty || etag.startsWith('W/')) return null;
  return etag;
}

/// Computes inclusive `[start, end]` byte ranges splitting [totalBytes] into
/// at most [maxSegments] balanced chunks.
List<({int start, int end})> computeDownloadRanges(
  int totalBytes, {
  int maxSegments = defaultDownloadSegments,
  int minSegmentBytes = 1024 * 1024,
}) {
  if (totalBytes <= 0 || maxSegments <= 1) {
    return totalBytes > 0 ? [(start: 0, end: totalBytes - 1)] : const [];
  }
  final int maxBySize = (totalBytes / minSegmentBytes).floor().clamp(
    1,
    maxSegments,
  );
  if (maxBySize <= 1) {
    return [(start: 0, end: totalBytes - 1)];
  }
  final int baseSize = totalBytes ~/ maxBySize;
  final int remainder = totalBytes % maxBySize;
  final List<({int start, int end})> ranges = [];
  int cursor = 0;
  for (int i = 0; i < maxBySize; i++) {
    final int size = baseSize + (i < remainder ? 1 : 0);
    ranges.add((start: cursor, end: cursor + size - 1));
    cursor += size;
  }
  return ranges;
}

/// Deterministic 64-bit FNV-1a hex key for naming resumable `.part` files
/// without adding an extra crypto dependency.
String _stableUrlKey(String url) {
  var hash = BigInt.parse('cbf29ce484222325', radix: 16);
  final prime = BigInt.parse('100000001b3', radix: 16);
  final mask = (BigInt.one << 64) - BigInt.one;
  for (final byte in utf8.encode(url)) {
    hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
  }
  return hash.toRadixString(16).padLeft(16, '0');
}

/// Writes an empty `.nomedia` marker inside [directory] when possible so
/// Android MediaStore and compatible gallery scanners skip the folder.
Future<void> ensureNoMediaMarker(Directory directory) async {
  try {
    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }
    final File marker = File(p.join(directory.path, '.nomedia'));
    if (!marker.existsSync()) {
      await marker.writeAsBytes(const <int>[]);
    }
  } on FileSystemException {
    // Best-effort hint; ignore read-only or ephemeral test directories.
  }
}

/// Dedicated subdirectory used when `hideDownloadsFromGallery` is enabled so
/// `.nomedia` only applies to hidden downloads rather than the whole temp dir.
const String privateDownloadDirectoryName = 'e1547-private';

/// The local cache file a completed download keeps for [url].
///
/// [fetchFileToTemp] writes to this exact path, so a finished task's copy
/// can be found again from the url alone, without extra bookkeeping. With
/// [hideFromGallery] the file lands in a private subdirectory with a
/// `.bin` extension instead, so galleries cannot index it. The system may
/// clear the temporary directory under pressure; a missing file surfaces as
/// an invalidated cache entry in the local tab.
Future<File> cachedDownloadFile(
  String url, {
  bool hideFromGallery = false,
}) async {
  final Directory tempDir = await getTemporaryDirectory();
  final Directory targetDir = hideFromGallery
      ? Directory(p.join(tempDir.path, privateDownloadDirectoryName))
      : tempDir;
  if (hideFromGallery) {
    await ensureNoMediaMarker(targetDir);
  }
  final String ext = hideFromGallery
      ? '.bin'
      : p.extension(Uri.parse(url).path);
  return File(p.join(targetDir.path, 'e1547-task-${_stableUrlKey(url)}$ext'));
}

/// Resolves the existing local cache file for [url], preferring the hidden
/// `.bin` path when [preferPrivate] is true and falling back to the alternate
/// path so list/share/delete remain connected across setting toggles.
Future<File> resolveCachedDownloadFile(
  String url, {
  bool preferPrivate = false,
}) async {
  final File preferred = await cachedDownloadFile(
    url,
    hideFromGallery: preferPrivate,
  );
  if (preferred.existsSync()) {
    return preferred;
  }
  final File alternate = await cachedDownloadFile(
    url,
    hideFromGallery: !preferPrivate,
  );
  if (alternate.existsSync()) {
    return alternate;
  }
  return preferred;
}

String? _resumeValidatorOf(Headers headers) =>
    _strongEtagOf(headers) ?? headers.value(HttpHeaders.lastModifiedHeader);

Map<String, Object?>? _readPartMeta(File metaFile) {
  if (!metaFile.existsSync()) return null;
  try {
    final Object? decoded = jsonDecode(metaFile.readAsStringSync());
    if (decoded is Map<String, Object?>) return decoded;
    if (decoded is Map) return Map<String, Object?>.from(decoded);
  } on Object {
    // Treat corrupt sidecar metadata as absent.
  }
  return null;
}

void _writePartMeta(File metaFile, {String? validator, int? total}) {
  if (validator == null && total == null) return;
  try {
    metaFile.writeAsStringSync(
      jsonEncode({'validator': validator, 'total': total}),
    );
  } on FileSystemException {
    // Best-effort validator sidecar.
  }
}

/// Whether the `.seg` manifest on disk vouches that the leftover segment
/// bytes belong to the entity this attempt's HEAD request describes.
bool _segmentManifestMatches(
  Map<String, Object?>? manifest, {
  required String? validator,
  required int total,
  required List<({int start, int end})> ranges,
}) {
  if (manifest == null || validator == null) return false;
  if (manifest['validator'] != validator || manifest['total'] != total) {
    return false;
  }
  final Object? entries = manifest['ranges'];
  if (entries is! List || entries.length != ranges.length) return false;
  for (int i = 0; i < ranges.length; i++) {
    final Object? entry = entries[i];
    if (entry is! List || entry.length != 2) return false;
    if (entry[0] != ranges[i].start || entry[1] != ranges[i].end) {
      return false;
    }
  }
  return true;
}

void _writeSegmentManifest(
  File manifestFile, {
  required String validator,
  required int total,
  required List<({int start, int end})> ranges,
}) {
  try {
    manifestFile.writeAsStringSync(
      jsonEncode({
        'validator': validator,
        'total': total,
        'ranges': [
          for (final ({int start, int end}) range in ranges)
            [range.start, range.end],
        ],
      }),
    );
  } on FileSystemException {
    // Best-effort provenance sidecar; without it the next attempt restarts.
  }
}

void _deleteIfExists(File file) {
  if (!file.existsSync()) return;
  try {
    file.deleteSync();
  } on FileSystemException {
    // Best-effort cleanup.
  }
}

/// The default [DownloadFileFetcher] used by the task controller.
///
/// Resumes interrupted downloads using HTTP `Range` requests against a
/// stable `.part` file derived from [url].
Future<File> fetchFileToTemp(
  String url,
  CancelToken cancelToken,
  void Function(int count, int? total)? onProgress, {
  Dio? client,
  int maxBytes = maxTransferBytes,
  int maxSegments = defaultDownloadSegments,
  int minSegmentedBytes = defaultMinSegmentedBytes,
}) async {
  final Dio dio = client ?? createTransferClient();
  final File finalFile = await cachedDownloadFile(url);
  final File partFile = File('${finalFile.path}.part');
  final File metaFile = File('${partFile.path}.meta');

  var discardPartial = false;
  DateTime? lastReport;

  Future<Response<ResponseBody>> openStream(
    int offset, {
    String? ifRangeValidator,
  }) => dio.get<ResponseBody>(
    url,
    cancelToken: cancelToken,
    options: Options(
      responseType: ResponseType.stream,
      headers: offset > 0
          ? {
              HttpHeaders.rangeHeader: 'bytes=$offset-',
              if (ifRangeValidator != null && ifRangeValidator.isNotEmpty)
                HttpHeaders.ifRangeHeader: ifRangeValidator,
            }
          : null,
      validateStatus: (status) =>
          status != null &&
          ((status >= 200 && status < 300) ||
              status == HttpStatus.requestedRangeNotSatisfiable),
    ),
  );

  try {
    var offset = partFile.existsSync() ? partFile.lengthSync() : 0;
    if (offset > maxBytes) {
      discardPartial = true;
      throw DioException(
        requestOptions: RequestOptions(path: url),
        message: 'the partial file passed the transfer size cap',
      );
    }

    if (offset == 0 && maxSegments > 1) {
      final File? segmented = await _trySegmentedDownload(
        dio: dio,
        url: url,
        finalFile: finalFile,
        cancelToken: cancelToken,
        onProgress: onProgress,
        maxBytes: maxBytes,
        maxSegments: maxSegments,
        minSegmentedBytes: minSegmentedBytes,
      );
      if (segmented != null) {
        return segmented;
      }
    }

    final Map<String, Object?>? savedMeta = offset > 0
        ? _readPartMeta(metaFile)
        : null;
    // A sidecar entry written with a drifted type counts as absent: a
    // cast here would fail every resume attempt at the same spot and turn
    // the sidecar into a permanent failure loop for the download.
    String? savedValidator = switch (savedMeta?['validator']) {
      final String value => value,
      _ => null,
    };
    int? savedTotal = switch (savedMeta?['total']) {
      final int value => value,
      _ => null,
    };

    // A partial file without a saved validator cannot prove which entity its
    // bytes belong to: a fresh 206 could be a different version, and appending
    // it would splice two files together. The unproven prefix is discarded
    // instead of resumed.
    if (offset > 0 && (savedValidator == null || savedValidator.isEmpty)) {
      _logDiscardedPartial(url, 'no saved validator');
      _deleteIfExists(partFile);
      _deleteIfExists(metaFile);
      offset = 0;
      savedValidator = null;
      savedTotal = null;
    }

    var response = await openStream(offset, ifRangeValidator: savedValidator);
    if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
        offset > 0) {
      // Stale or oversized partial file: discard and restart from zero once.
      final ResponseBody? staleBody = response.data;
      if (staleBody != null) {
        await staleBody.stream.drain<void>().catchError((Object _) {});
      }
      _logDiscardedPartial(url, 'range not satisfiable');
      _deleteIfExists(partFile);
      _deleteIfExists(metaFile);
      offset = 0;
      // the discarded state is proven wrong; the restart must not adopt it
      savedValidator = null;
      savedTotal = null;
      response = await openStream(0);
    }

    int statusCode = response.statusCode ?? 0;
    bool isPartial = offset > 0 && statusCode == HttpStatus.partialContent;
    ({int start, int end, int? total})? parsedRange;
    if (isPartial) {
      parsedRange = parseContentRange(
        response.headers.value(HttpHeaders.contentRangeHeader),
      );
      final String? responseValidator = _resumeValidatorOf(response.headers);
      final int? responseLength = int.tryParse(
        response.headers.value(HttpHeaders.contentLengthHeader) ?? '',
      );
      // A 206 that carries no validator cannot prove it continues the saved
      // prefix: RFC 9110 asks a 206 to carry the validator a 200 would, so a
      // missing one is a mismatch rather than bytes safe to append.
      final bool validatorMismatch =
          savedValidator != null && responseValidator != savedValidator;
      final bool totalMismatch =
          savedTotal != null &&
          parsedRange?.total != null &&
          parsedRange!.total != savedTotal;
      final bool lengthMismatch =
          parsedRange != null &&
          responseLength != null &&
          responseLength != (parsedRange.end - parsedRange.start + 1);
      if (parsedRange == null ||
          parsedRange.start != offset ||
          validatorMismatch ||
          totalMismatch ||
          lengthMismatch) {
        // Never append bytes when Content-Range, validator, or length disagrees
        // with the saved partial state; discard and restart once from zero.
        final ResponseBody? mismatchBody = response.data;
        if (mismatchBody != null) {
          await mismatchBody.stream.drain<void>().catchError((Object _) {});
        }
        _logDiscardedPartial(url, 'resume state mismatch');
        _deleteIfExists(partFile);
        _deleteIfExists(metaFile);
        offset = 0;
        // the discarded state is proven wrong; the restart must not adopt it
        savedValidator = null;
        savedTotal = null;
        response = await openStream(0);
        statusCode = response.statusCode ?? 0;
        isPartial = false;
        parsedRange = null;
      }
    }
    if (!isPartial) {
      if (offset > 0) _logDiscardedPartial(url, 'range ignored');
      _deleteIfExists(metaFile);
      offset = 0;
    }

    final ResponseBody? body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: RequestOptions(path: url),
        message: 'empty download response body',
      );
    }

    final int? contentLength = int.tryParse(
      response.headers.value(HttpHeaders.contentLengthHeader) ?? '',
    );
    final int? total =
        parsedRange?.total ??
        (contentLength != null && contentLength > 0
            ? offset + contentLength
            : null);
    _writePartMeta(
      metaFile,
      validator: _resumeValidatorOf(response.headers) ?? savedValidator,
      total: total,
    );
    if (total != null && total > maxBytes) {
      discardPartial = true;
      throw DioException(
        requestOptions: RequestOptions(path: url),
        message: 'the file passed the transfer size cap',
      );
    }

    final IOSink sink = partFile.openWrite(
      mode: isPartial ? FileMode.writeOnlyAppend : FileMode.writeOnly,
    );
    var received = offset;
    try {
      await for (final List<int> chunk in body.stream) {
        received += chunk.length;
        if (received > maxBytes) {
          discardPartial = true;
          cancelToken.cancel('the file passed the transfer size cap');
          throw DioException.requestCancelled(
            requestOptions: RequestOptions(path: url),
            reason: 'the file passed the transfer size cap',
          );
        }
        sink.add(chunk);
        final bool finalEvent = total != null && received >= total;
        final DateTime now = DateTime.now();
        if (!finalEvent &&
            lastReport != null &&
            now.difference(lastReport) < transferProgressInterval) {
          continue;
        }
        lastReport = now;
        onProgress?.call(received, total);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }

    if (total != null && received != total) {
      discardPartial = true;
      throw DioException(
        requestOptions: RequestOptions(path: url),
        message:
            'incomplete download response: received $received of $total bytes',
      );
    }

    if (finalFile.existsSync()) {
      try {
        finalFile.deleteSync();
      } on FileSystemException {
        // rename will overwrite on POSIX if cleanup fails
      }
    }
    _deleteIfExists(metaFile);
    return await partFile.rename(finalFile.path);
  } on Object {
    if (discardPartial) {
      _deleteIfExists(partFile);
      _deleteIfExists(metaFile);
    }
    rethrow;
  } finally {
    // a shared client stays open for the next file; a local one does not
    if (client == null) {
      dio.close();
    }
  }
}

Future<File?> _trySegmentedDownload({
  required Dio dio,
  required String url,
  required File finalFile,
  required CancelToken cancelToken,
  required void Function(int count, int? total)? onProgress,
  required int maxBytes,
  required int maxSegments,
  required int minSegmentedBytes,
}) async {
  int? total;
  String? strongEtag;
  String? ifRangeValidator;
  try {
    final Response<void> head = await dio.head<void>(
      url,
      cancelToken: cancelToken,
      options: Options(
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );
    final String acceptRanges =
        (head.headers.value(HttpHeaders.acceptRangesHeader) ?? '')
            .toLowerCase();
    if (!acceptRanges.contains('bytes')) {
      _logSegmentedFallback(url, 'no range support');
      return null;
    }
    total = int.tryParse(
      head.headers.value(HttpHeaders.contentLengthHeader) ?? '',
    );
    strongEtag = _strongEtagOf(head.headers);
    ifRangeValidator =
        strongEtag ??
        head.headers.value(HttpHeaders.lastModifiedHeader)?.trim();
  } on DioException catch (e) {
    if (CancelToken.isCancel(e)) rethrow;
    _logSegmentedFallback(url, 'head failed (${e.response?.statusCode})');
    return null;
  } on Object {
    _logSegmentedFallback(url, 'head threw');
    return null;
  }

  if (total == null || total < minSegmentedBytes || total > maxBytes) {
    return null;
  }

  final List<({int start, int end})> ranges = computeDownloadRanges(
    total,
    maxSegments: maxSegments,
  );
  if (ranges.length <= 1) return null;

  final List<File> segFiles = [
    for (int i = 0; i < ranges.length; i++)
      File('${finalFile.path}.seg.$i.part'),
  ];
  final File manifestFile = File('${finalFile.path}.seg.manifest');
  // Leftover segments are only bytes of this entity when a manifest recorded
  // which validator, length, and boundaries produced them; without that
  // proof a retry could splice an old version into a new one, so the
  // leftovers are wiped and the download starts over.
  if (!_segmentManifestMatches(
    _readPartMeta(manifestFile),
    validator: ifRangeValidator,
    total: total,
    ranges: ranges,
  )) {
    for (final segFile in segFiles) {
      _deleteIfExists(segFile);
    }
  }
  if (ifRangeValidator != null) {
    _writeSegmentManifest(
      manifestFile,
      validator: ifRangeValidator,
      total: total,
      ranges: ranges,
    );
  }
  final List<int> segReceived = [
    for (final file in segFiles)
      if (file.existsSync()) file.lengthSync() else 0,
  ];
  DateTime? lastReport;

  void reportProgress({bool force = false}) {
    final int sum = segReceived.fold<int>(0, (acc, v) => acc + v);
    final DateTime now = DateTime.now();
    final DateTime? previous = lastReport;
    if (!force &&
        previous != null &&
        now.difference(previous) < transferProgressInterval) {
      return;
    }
    lastReport = now;
    onProgress?.call(sum, total);
  }

  Future<bool> fetchSegment(int index) async {
    final range = ranges[index];
    final int expected = range.end - range.start + 1;
    final File segFile = segFiles[index];
    var existing = segReceived[index];
    if (existing == expected) return true;
    if (existing > expected) {
      existing = 0;
      segReceived[index] = 0;
      if (segFile.existsSync()) segFile.deleteSync();
    }

    final int requestStart = range.start + existing;
    final Map<String, Object> reqHeaders = {
      HttpHeaders.rangeHeader: 'bytes=$requestStart-${range.end}',
      if (ifRangeValidator != null && ifRangeValidator.isNotEmpty)
        HttpHeaders.ifRangeHeader: ifRangeValidator,
    };
    final Response<ResponseBody> response;
    try {
      response = await dio.get<ResponseBody>(
        url,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: reqHeaders,
          validateStatus: (status) =>
              status != null &&
              (status == HttpStatus.partialContent || status == HttpStatus.ok),
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      // A range the server refuses (503, 429, 403, 416) must reach the
      // single-stream fallback below exactly like a refused range does.
      // Transport failures keep propagating so finished segments stay
      // resumable.
      if (e.type == DioExceptionType.badResponse) {
        _logSegmentedFallback(
          url,
          'segment $index rejected (${e.response?.statusCode})',
        );
        return false;
      }
      rethrow;
    }
    if (response.statusCode != HttpStatus.partialContent) {
      // Server ignored Range mid-flight; drain the unwanted body so the
      // connection is released, then fall back to single-stream safely.
      final ResponseBody? ignored = response.data;
      if (ignored != null) {
        await ignored.stream.drain<void>().catchError((Object _) {});
      }
      return false;
    }
    final parsedRange = parseContentRange(
      response.headers.value(HttpHeaders.contentRangeHeader),
    );
    final bool badRange =
        parsedRange == null ||
        parsedRange.start != requestStart ||
        parsedRange.end != range.end ||
        (parsedRange.total != null && parsedRange.total != total);
    // The slice must come from the entity the HEAD request identified,
    // whichever validator kind the server offers.
    final String? segValidator = _resumeValidatorOf(response.headers);
    final bool badValidator =
        ifRangeValidator != null &&
        segValidator != null &&
        segValidator != ifRangeValidator;
    if (badRange || badValidator) {
      final ResponseBody? invalidBody = response.data;
      if (invalidBody != null) {
        await invalidBody.stream.drain<void>().catchError((Object _) {});
      }
      return false;
    }
    final ResponseBody? body = response.data;
    if (body == null) return false;

    final IOSink sink = segFile.openWrite(
      mode: existing > 0 ? FileMode.writeOnlyAppend : FileMode.writeOnly,
    );
    var received = existing;
    try {
      await for (final List<int> chunk in body.stream) {
        received += chunk.length;
        segReceived[index] = received;
        sink.add(chunk);
        reportProgress(force: received >= expected);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    return received == expected;
  }

  final List<bool> results = await Future.wait<bool>([
    for (int i = 0; i < ranges.length; i++) fetchSegment(i),
  ]);
  if (results.any((ok) => !ok)) {
    _logSegmentedFallback(url, 'a segment failed');
    _deleteIfExists(manifestFile);
    for (final segFile in segFiles) {
      if (segFile.existsSync()) {
        try {
          segFile.deleteSync();
        } on FileSystemException {
          // best-effort cleanup before single-stream fallback
        }
      }
    }
    return null;
  }

  final File assembled = File('${finalFile.path}.part');
  final IOSink out = assembled.openWrite(mode: FileMode.writeOnly);
  try {
    for (final segFile in segFiles) {
      await out.addStream(segFile.openRead());
    }
    await out.flush();
  } finally {
    await out.close();
  }

  // Each segment proved its own byte count; the merged file must also add
  // up to the entity length the manifest recorded before it may replace the
  // cache copy.
  final bool assembledCompletely = assembled.lengthSync() == total;
  for (final segFile in segFiles) {
    if (segFile.existsSync()) {
      try {
        segFile.deleteSync();
      } on FileSystemException {
        // best-effort cleanup after merge
      }
    }
  }
  _deleteIfExists(manifestFile);
  if (!assembledCompletely) {
    _logSegmentedFallback(url, 'assembled length mismatch');
    _deleteIfExists(assembled);
    return null;
  }
  if (finalFile.existsSync()) {
    try {
      finalFile.deleteSync();
    } on FileSystemException {
      // rename will overwrite on POSIX
    }
  }
  reportProgress(force: true);
  return assembled.rename(finalFile.path);
}
