import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

/// The local cache file a completed download keeps for [url].
///
/// [fetchFileToTemp] writes to this exact path, so a finished task's copy
/// can be found again from the url alone, without extra bookkeeping. The
/// system may clear the temporary directory under pressure; a missing
/// file surfaces as an invalidated cache entry in the local tab.
Future<File> cachedDownloadFile(String url) async {
  final Directory tempDir = await getTemporaryDirectory();
  final String ext = p.extension(Uri.parse(url).path);
  return File(p.join(tempDir.path, 'e1547-task-${_stableUrlKey(url)}$ext'));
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
}) async {
  final Dio dio = client ?? createTransferClient();
  final Directory tempDir = await getTemporaryDirectory();
  final String ext = p.extension(Uri.parse(url).path);
  final String baseName = 'e1547-task-${_stableUrlKey(url)}$ext';
  final File partFile = File(p.join(tempDir.path, '$baseName.part'));
  final File finalFile = File(p.join(tempDir.path, baseName));

  var discardPartial = false;
  DateTime? lastReport;

  Future<Response<ResponseBody>> openStream(int offset) =>
      dio.get<ResponseBody>(
        url,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          headers: offset > 0
              ? {HttpHeaders.rangeHeader: 'bytes=$offset-'}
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

    var response = await openStream(offset);
    if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
        offset > 0) {
      // Stale or oversized partial file: discard and restart from zero once.
      if (partFile.existsSync()) {
        try {
          partFile.deleteSync();
        } on FileSystemException {
          // best-effort cleanup
        }
      }
      offset = 0;
      response = await openStream(0);
    }

    final int statusCode = response.statusCode ?? 0;
    final bool isPartial =
        offset > 0 && statusCode == HttpStatus.partialContent;
    if (!isPartial) {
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
    final int? total = contentLength != null && contentLength > 0
        ? offset + contentLength
        : null;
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

    if (finalFile.existsSync()) {
      try {
        finalFile.deleteSync();
      } on FileSystemException {
        // rename will overwrite on POSIX if cleanup fails
      }
    }
    return await partFile.rename(finalFile.path);
  } on Object {
    if (discardPartial && partFile.existsSync()) {
      try {
        partFile.deleteSync();
      } on FileSystemException {
        // best-effort cleanup of oversized/invalid partial download
      }
    }
    rethrow;
  } finally {
    // a shared client stays open for the next file; a local one does not
    if (client == null) {
      dio.close();
    }
  }
}
