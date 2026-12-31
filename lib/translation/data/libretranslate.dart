import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The user's own LibreTranslate instance.
///
/// This is how a self-hosted translator reaches the app: the user runs
/// LibreTranslate (or anything speaking its api) on a machine and
/// points the app at it. The key is optional, because an instance in
/// the open mode takes none. The instance's own language set decides
/// what it can answer, so a script it lacks fails as the engine's own
/// error.
class LibreTranslateService implements TranslationService {
  LibreTranslateService({
    required this.endpoint,
    required this.apiKey,
    Dio? dio,
  }) : _dio = dio ?? Dio(),
       _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  /// The translate url of the user's own instance.
  final String endpoint;

  /// The key of the user's own instance, or none.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'libretranslate';

  @override
  String get cacheKey {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || uri.host.isEmpty) return 'libretranslate:invalid';
    final port = uri.hasPort ? ':${uri.port}' : '';
    // The path isolates providers on one host: two LibreTranslate
    // routes on the same machine are different engines.
    final path = uri.path.isEmpty ? '/' : uri.path;
    return 'libretranslate:${uri.host}$port$path';
  }

  @override
  int get maxTextsPerRequest => 50;

  @override
  int get maxCharactersPerRequest => 30000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme) {
      throw TranslationException('the endpoint has no scheme: $endpoint');
    }
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        cancelToken: cancelToken,
        options: Options(
          // A hanging local instance must not leave the page's
          // translating state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: {
          'q': request.texts,
          'source': request.sourceLanguage == 'auto'
              ? 'auto'
              : libreLanguage(request.sourceLanguage),
          'target': libreLanguage(request.targetLanguage),
          'format': 'html',
          if (apiKey.isNotEmpty) 'api_key': apiKey,
        },
      );
    } on DioException catch (error) {
      throw TranslationException(
        'endpoint request failed: ${translationTransportFailure(error)}',
        kind: translationFailureKindOf(error),
      );
    }
    final answers = parseLibreTranslateResponse(
      response.data,
      request.texts.length,
    );
    return TranslationResult(texts: answers);
  }
}

/// Maps an app language code onto LibreTranslate's own.
///
/// Argos models name the traditional script of chinese "zt".
String libreLanguage(String language) =>
    language == 'zh_Hant' ? 'zt' : language;

/// Takes a response body apart and returns one answer per text; a
/// shape it does not expect is a [TranslationException], not a crash.
///
/// An instance answers an array of texts with an array, but some answer
/// a single text with a bare string, so both are read.
List<String> parseLibreTranslateResponse(dynamic json, int count) {
  if (json is! Map) {
    throw const TranslationException('the endpoint sent no answer');
  }
  final translatedText = json['translatedText'];
  if (translatedText is String) {
    if (count != 1) {
      throw TranslationException('the endpoint sent 1 answer for $count texts');
    }
    if (translatedText.isEmpty) {
      throw const TranslationException('the endpoint sent no translation');
    }
    return [translatedText];
  }
  if (translatedText is! List || translatedText.length != count) {
    throw TranslationException(
      'the endpoint sent '
      '${translatedText is List ? translatedText.length : 0} '
      'answers for $count texts',
    );
  }
  final answers = <String>[];
  for (final entry in translatedText) {
    if (entry is! String || entry.isEmpty) {
      throw const TranslationException('the endpoint sent no translation');
    }
    answers.add(entry);
  }
  return answers;
}
