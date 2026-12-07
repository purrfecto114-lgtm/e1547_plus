import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The bundled translation engine.
///
/// It speaks Google's public endpoint with `format=html`, so the engine
/// keeps the markup it is given. Its dio goes through the app's
/// proxy-aware adapter, so a user behind a system proxy reaches it.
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
  Future<TranslationResult> translate(TranslationRequest request) async {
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
    final Response<List<dynamic>> response;
    try {
      response = await _dio.post<List<dynamic>>(
        'https://translate.googleapis.com/translate_a/single',
        queryParameters: {
          'client': 'gtx',
          'sl': request.sourceLanguage,
          'tl': _engineLanguage(request.targetLanguage),
          'dt': 't',
          'format': 'html',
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
        final parsed = parseGoogleResponse(entry);
        if (parsed == null) {
          throw const TranslationException('google sent no translation');
        }
        answers.add(parsed);
      }
    } else if (request.texts.length == 1) {
      final parsed = parseGoogleResponse(data);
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
/// The endpoint speaks BCP-47 style codes with dashes, and the
/// traditional chinese script under the TW country code.
String _engineLanguage(String language) => switch (language) {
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
