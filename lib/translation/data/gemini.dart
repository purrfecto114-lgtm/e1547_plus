import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// Google's Gemini engine.
///
/// The user's own AI Studio key carries it. The engine asks the model
/// the way every chat-style one does — one translated line per input
/// text — so the answers split back onto the texts.
class GeminiTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so a
  /// test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  GeminiTranslationService({
    required this.model,
    required this.apiKey,
    Dio? dio,
  }) : _dio = dio ?? Dio(),
       _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  /// The model the user's own key is asked for.
  final String model;

  /// The key of the user's own AI Studio account.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'gemini';

  @override
  // The refusal filtering and the hardened prompt changed what the
  // model's answers mean, so the rows the earlier caches hold must
  // not answer under the new prompt's name.
  String get cacheKey => 'gemini:v2:$model';

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 8000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (apiKey.isEmpty) {
      throw const TranslationException('the api key is empty');
    }
    if (model.isEmpty) {
      throw const TranslationException('the model is empty');
    }
    // The proxy is re-resolved per request, the way every public
    // endpoint in the app follows a mid-session proxy switch.
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
        cancelToken: cancelToken,
        options: Options(
          headers: {'x-goog-api-key': apiKey},
          // A hanging model must not leave the page's translating
          // state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text': buildTranslationPrompt(
                    request.texts,
                    request.targetLanguage,
                  ),
                },
              ],
            },
          ],
        },
      );
    } on DioException catch (error) {
      throw TranslationException(
        'gemini request failed: ${translationTransportFailure(error)}',
        // The free tier's spent allowance answers 429
        // (RESOURCE_EXHAUSTED): the run stops instead of feeding the
        // limit window with retries it will refuse.
        exhaustsQuota: error.response?.statusCode == 429,
        kind: translationFailureKindOf(error),
      );
    }
    final text = parseGeminiResponse(response.data);
    return TranslationResult(
      texts: parseTranslationAnswer(text, request.texts.length),
    );
  }
}

/// Takes a response body apart and returns the answer text of its
/// first candidate, with every part joined; a shape it does not expect
/// is a [TranslationException], not a crash.
String parseGeminiResponse(dynamic json) {
  if (json is! Map) {
    throw const TranslationException('gemini sent no answer');
  }
  final candidates = json['candidates'];
  if (candidates is! List || candidates.isEmpty) {
    throw const TranslationException('gemini sent no answer');
  }
  final content = candidates.first;
  final parts = content is Map ? content['content'] : null;
  if (parts is! Map) {
    throw const TranslationException('gemini sent no answer');
  }
  final pieces = parts['parts'];
  if (pieces is! List || pieces.isEmpty) {
    throw const TranslationException('gemini sent no translation');
  }
  final buffer = StringBuffer();
  for (final piece in pieces) {
    final text = piece is Map ? piece['text'] : null;
    if (text is! String) {
      throw const TranslationException('gemini sent no translation');
    }
    buffer.write(text);
  }
  return buffer.toString();
}
