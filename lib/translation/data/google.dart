import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

final Logger _logger = Logger('Translation');

/// The bundled translation engine.
///
/// It speaks Google's public endpoint with `format=html`, so the engine
/// keeps the markup it is given. Its dio goes through the app's
/// proxy-aware adapter, so a user behind a system proxy reaches it.
///
/// The primary endpoint rate-limits whole network ranges at times —
/// a reader then sees every translation fail with a 429 while the
/// rest of the app works. The dict-chrome-ex client on clients5
/// answers the same translation from a different quota, so a failed
/// primary request retries there before the reader is told the engine
/// is down.
class GoogleTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so a
  /// test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  GoogleTranslationService({Dio? dio})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'google';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 4000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    // The proxy is re-resolved per request: the connection probe reads
    // the android system proxy on a slow cadence, and every other
    // client in the app follows a mid-session switch — this one must
    // too.
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    try {
      final result = await _translate(
        request,
        fallback: false,
        cancelToken: cancelToken,
      );
      return result;
    } on TranslationException catch (error) {
      // A rate-limited or unreachable primary endpoint gets one retry
      // on the fallback, which rides its own quota. A shape error the
      // primary already answered would fail there too, and the first
      // exception is the more honest one to rethrow — so a transport
      // failure is the only one that retries (the marker below names
      // it), and a cancelled run retries nothing.
      if (error is! _GoogleTransportException) rethrow;
      if (cancelToken?.isCancelled ?? false) rethrow;
      // The fallback is the designed path, so the primary's refusal is
      // a debug line: the class and the transport's own words name it
      // — an HTTP status when there is one — and nothing about the
      // texts does.
      _logger.debug('Google primary endpoint failed', {
        'kind': error.kind.name,
        'failure': error.message,
      });
      return _translate(request, fallback: true, cancelToken: cancelToken);
    }
  }

  Future<TranslationResult> _translateIndividually(
    TranslationRequest request, {
    required bool fallback,
    CancelToken? cancelToken,
  }) async {
    final answers = <String>[];
    for (final text in request.texts) {
      if (cancelToken?.isCancelled ?? false) {
        throw const _GoogleTransportException('google request cancelled');
      }
      final single = await _translate(
        TranslationRequest(
          texts: [text],
          sourceLanguage: request.sourceLanguage,
          targetLanguage: request.targetLanguage,
        ),
        fallback: fallback,
        cancelToken: cancelToken,
      );
      answers.addAll(single.texts);
    }
    return TranslationResult(texts: answers);
  }

  Future<TranslationResult> _translate(
    TranslationRequest request, {
    required bool fallback,
    CancelToken? cancelToken,
  }) async {
    if (request.texts.isEmpty) {
      return const TranslationResult(texts: []);
    }
    // translate_a/single (client=gtx) is a single-text endpoint and returns
    // an 8-element single-translation payload even when multiple `q` fields
    // are posted (causing "google sent 8 answers for 2 texts"). Translate
    // multi-text batches one text at a time on the primary endpoint.
    if (!fallback && request.texts.length > 1) {
      return _translateIndividually(
        request,
        fallback: false,
        cancelToken: cancelToken,
      );
    }
    final Response<List<dynamic>> response;
    try {
      response = await _dio.post<List<dynamic>>(
        fallback
            ? 'https://clients5.google.com/translate_a/t'
            : 'https://translate.googleapis.com/translate_a/single',
        cancelToken: cancelToken,
        queryParameters: {
          'client': fallback ? 'dict-chrome-ex' : 'gtx',
          'sl': request.sourceLanguage,
          'tl': googleEngineLanguage(request.targetLanguage),
          'dt': 't',
          if (!fallback) 'format': 'html',
        },
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          // A hanging endpoint must not leave the page's translating
          // state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        // Single text on the primary endpoint; batched `q` on the fallback.
        data: {
          'q': request.texts.length == 1 ? request.texts.first : request.texts,
        },
      );
    } on DioException catch (error) {
      // The fallback retry rides on this marker: a transport failure is
      // the endpoint's own (rate limit, unreachable), while a shape
      // error below means the primary answered and the answer is bad.
      throw _GoogleTransportException(
        'google request failed: ${translationTransportFailure(error)}',
        kind: translationFailureKindOf(error),
      );
    }
    final data = response.data;
    if (data == null) {
      throw const TranslationException('google sent no answer');
    }
    final answers = <String>[];
    if (data.length == request.texts.length) {
      for (var i = 0; i < data.length; i++) {
        final parsed = fallback
            ? _parseFallbackAnswer(data[i])
            : parseGoogleResponse(data[i]);
        if (parsed == null) {
          throw const TranslationException('google sent no translation');
        }
        answers.add(_answer(parsed, request.texts[i]));
      }
    } else if (request.texts.length == 1) {
      final parsed = fallback
          ? _parseFallbackAnswer(data)
          : parseGoogleResponse(data);
      if (parsed == null) {
        throw const TranslationException('google sent no translation');
      }
      answers.add(_answer(parsed, request.texts.first));
    } else {
      // If a batched response ever comes back with an unexpected item count,
      // fall back to translating each text individually instead of failing.
      return _translateIndividually(
        request,
        fallback: fallback,
        cancelToken: cancelToken,
      );
    }
    return TranslationResult(texts: answers);
  }
}

/// A transport-level failure (rate limit, unreachable endpoint) — the
/// only kind of failure the fallback endpoint is allowed to answer.
class _GoogleTransportException extends TranslationException {
  const _GoogleTransportException(super.message, {super.kind});
}

/// The answer a slot carries: the translation, or the source itself
/// when the engine answered nothing.
///
/// The endpoints answer an empty string for inputs they cannot
/// translate — a run of emoji, a lone symbol — and an empty answer
/// that rode into the cache left the text a blank on the screen and a
/// hole in every page that showed it afterwards (issue #57). An empty
/// answer is not a translation: the source echoes back, so the screen
/// keeps the original and the cache holds a row that says exactly
/// that.
String _answer(String parsed, String original) =>
    parsed.trim().isEmpty ? original : parsed;

/// Maps an app language code onto the engine's own.
///
/// The endpoint speaks BCP-47 style codes with dashes, and a bare
/// `zh` leaves the script to the server's own default, which answered
/// traditional chinese to readers who asked for the simplified one —
/// the other engines pin the script explicitly, and so does this one.
String googleEngineLanguage(String language) => switch (language) {
  'zh' => 'zh-CN',
  'zh_Hant' => 'zh-TW',
  _ => language.replaceAll('_', '-'),
};

/// Takes the nested json array of one answer apart and returns the
/// joined segments of its first element; a shape it does not expect is
/// a [TranslationException], not a crash.
String? parseGoogleResponse(dynamic json) {
  if (json is! List || json.isEmpty) return null;
  final segments = json[0];
  if (segments is! List) {
    throw const TranslationException('unexpected translation payload');
  }
  final buffer = StringBuffer();
  for (final segment in segments) {
    if (segment is! List || segment.isEmpty) {
      throw const TranslationException('unexpected translation segment');
    }
    final piece = segment[0];
    if (piece != null) buffer.write(piece);
  }
  return buffer.toString();
}

/// Takes one answer of the fallback endpoint apart.
///
/// The dict-chrome-ex client answers each text as a `[translated,
/// detectedLanguage]` pair, and a plain string when it carries no
/// language verdict.
String? _parseFallbackAnswer(dynamic json) {
  if (json is String) return json;
  if (json is List && json.isNotEmpty && json[0] is String) {
    return json[0] as String;
  }
  return null;
}
