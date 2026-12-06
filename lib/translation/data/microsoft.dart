import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The Microsoft Translator engine.
///
/// The user's own Azure key carries it. The texts arrive as the array
/// the endpoint expects, one object per text, so one request carries a
/// whole batch.
class MicrosoftTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so a
  /// test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  MicrosoftTranslationService({required this.apiKey, Dio? dio})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null;

  /// The key of the user's own Azure account.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'microsoft';

  @override
  int get maxTextsPerRequest => 50;

  @override
  int get maxCharactersPerRequest => 30000;

  @override
  Future<TranslationResult> translate(TranslationRequest request) async {
    if (apiKey.isEmpty) {
      throw const TranslationException('the api key is empty');
    }
    // The proxy is re-resolved per request, the way every public
    // endpoint in the app follows a mid-session proxy switch.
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
        'https://api.cognitive.microsofttranslator.com/translate',
        queryParameters: {
          'api-version': '3.0',
          'to': microsoftLanguage(request.targetLanguage),
        },
        options: Options(
          headers: {'Ocp-Apim-Subscription-Key': apiKey},
          // A hanging endpoint must not leave the page's translating
          // state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: [
          for (final text in request.texts) {'Text': text},
        ],
      );
    } on DioException catch (error) {
      throw TranslationException('microsoft request failed: ${error.message}');
    }
    final answers = parseMicrosoftResponse(response.data, request.texts.length);
    return TranslationResult(texts: answers);
  }
}

/// Maps an app language code onto Microsoft's own BCP-47 tag.
///
/// Microsoft splits the chinese scripts into full tags; the rest of
/// the app's codes are its tags with a dash for the underscore.
String microsoftLanguage(String language) => switch (language) {
  'zh' => 'zh-Hans',
  'zh_Hant' => 'zh-Hant',
  _ => language.replaceAll('_', '-'),
};

/// Takes a response body apart and returns one answer per text; a
/// shape it does not expect is a [TranslationException], not a crash.
List<String> parseMicrosoftResponse(dynamic json, int count) {
  if (json is! List || json.length != count) {
    throw TranslationException(
      'microsoft sent ${json is List ? json.length : 0} '
      'answers for $count texts',
    );
  }
  final answers = <String>[];
  for (final entry in json) {
    final translations = entry is Map ? entry['translations'] : null;
    if (translations is! List || translations.isEmpty) {
      throw const TranslationException('microsoft sent no translation');
    }
    final translation = translations.first;
    final text = translation is Map ? translation['text'] : null;
    if (text is! String || text.isEmpty) {
      throw const TranslationException('microsoft sent no translation');
    }
    answers.add(text);
  }
  return answers;
}
