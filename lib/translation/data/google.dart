import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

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
      _ownDio = dio == null;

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
      final proxy = systemProxy.value;
      if (proxy != _lastProxy) {
        _dio.httpClientAdapter = proxyAwareAdapter(proxy);
        _lastProxy = proxy;
      }
    }
    try {
      final result = await _translate(
        request,
        fallback: false,
        cancelToken: cancelToken,
      );
      return result;
    } on TranslationException {
      // A rate-limited or unreachable primary endpoint gets one retry
      // on the fallback, which rides its own quota; a shape error the
      // primary already answered correctly would fail there too, and
      // the first exception is the more honest one to rethrow.
      return _translate(request, fallback: true, cancelToken: cancelToken);
    }
  }

  Future<TranslationResult> _translate(
    TranslationRequest request, {
    required bool fallback,
    CancelToken? cancelToken,
  }) async {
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
        // One request carries every text of the batch, in order, so the
        // answers map back one to one.
        data: {'q': request.texts},
      );
    } on DioException catch (error) {
      throw TranslationException('google request failed: ${error.message}');
    }
    final data = response.data;
    if (data == null) {
      throw const TranslationException('google sent no answer');
    }
    final answers = <String>[];
    if (data.length == request.texts.length) {
      for (final entry in data) {
        final parsed = fallback
            ? _parseFallbackAnswer(entry)
            : parseGoogleResponse(entry);
        if (parsed == null) {
          throw const TranslationException('google sent no translation');
        }
        answers.add(parsed);
      }
    } else if (request.texts.length == 1) {
      final parsed = fallback
          ? _parseFallbackAnswer(data)
          : parseGoogleResponse(data);
      if (parsed == null) {
        throw const TranslationException('google sent no translation');
      }
      answers.add(parsed);
    } else {
      throw TranslationException(
        'google sent ${data.length} answers '
        'for ${request.texts.length} texts',
      );
    }
    return TranslationResult(texts: answers);
  }
}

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
    buffer.write('${segment[0]}');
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
