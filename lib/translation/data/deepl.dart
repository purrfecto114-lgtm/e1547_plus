import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The DeepL engine.
///
/// The user's own key carries it: a free key — one that ends in ":fx" —
/// rides the api-free host, a pro one the api host. The key is trimmed
/// first, so one pasted with trailing whitespace still lands on its own
/// host. The texts arrive plain, because the protector has already
/// taken the markup out of them.
class DeeplTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so a
  /// test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  DeeplTranslationService({required String apiKey, Dio? dio})
    : apiKey = apiKey.trim(),
      _dio = dio ?? Dio(),
      _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  /// The key of the user's own DeepL account.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'deepl';

  @override
  String get cacheKey => 'deepl:${deeplHost(apiKey)}';

  @override
  int get maxTextsPerRequest => 50;

  @override
  int get maxCharactersPerRequest => 30000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (apiKey.isEmpty) {
      throw const TranslationException('the api key is empty');
    }
    // The proxy is re-resolved per request, the way every public
    // endpoint in the app follows a mid-session proxy switch.
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        'https://${deeplHost(apiKey)}/v2/translate',
        cancelToken: cancelToken,
        options: Options(
          headers: {'Authorization': 'DeepL-Auth-Key $apiKey'},
          // A hanging endpoint must not leave the page's translating
          // state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: {
          'text': request.texts,
          'target_lang': deeplLanguage(request.targetLanguage),
          if (request.sourceLanguage != 'auto')
            'source_lang': deeplSourceLanguage(request.sourceLanguage),
        },
      );
    } on DioException catch (error) {
      throw TranslationException(
        'deepl request failed: ${translationTransportFailure(error)}',
        // 456 is the free tier's own "allowance ran out": every request
        // behind it answers the same, so the run stops instead of
        // walking the remaining batches into the same wall.
        exhaustsQuota: error.response?.statusCode == 456,
        kind: translationFailureKindOf(error),
      );
    }
    final answers = parseDeeplResponse(response.data, request.texts.length);
    return TranslationResult(texts: answers);
  }
}

/// The host a key belongs to: a free key rides the api-free host.
String deeplHost(String apiKey) =>
    apiKey.endsWith(':fx') ? 'api-free.deepl.com' : 'api.deepl.com';

/// Maps an app language code onto the DeepL code a translation is asked
/// for.
///
/// DeepL speaks upper-case ISO codes and distinguishes the Chinese
/// scripts by target code: `ZH` is the unspecified legacy variant that
/// usually answers in simplified, so the traditional script asks for
/// `ZH-HANT` and the simplified one for `ZH-HANS`.
String deeplLanguage(String language) => switch (language) {
  'zh' => 'ZH-HANS',
  'zh_Hant' => 'ZH-HANT',
  _ => language.replaceAll('_', '-').toUpperCase(),
};

/// Maps an app language code onto the DeepL code for the source side,
/// where the service takes the unspecified Chinese variant for both
/// scripts.
String deeplSourceLanguage(String language) => switch (language) {
  'zh' || 'zh_Hant' => 'ZH',
  _ => deeplLanguage(language),
};

/// Takes a response body apart and returns one answer per text; a
/// shape it does not expect is a [TranslationException], not a crash.
List<String> parseDeeplResponse(dynamic json, int count) {
  if (json is! Map) {
    throw const TranslationException('deepl sent no answer');
  }
  final translations = json['translations'];
  if (translations is! List || translations.length != count) {
    throw TranslationException(
      'deepl sent ${translations is List ? translations.length : 0} '
      'answers for $count texts',
    );
  }
  final answers = <String>[];
  for (final entry in translations) {
    final text = entry is Map ? entry['text'] : null;
    if (text is! String || text.isEmpty) {
      throw const TranslationException('deepl sent no translation');
    }
    answers.add(text);
  }
  return answers;
}
