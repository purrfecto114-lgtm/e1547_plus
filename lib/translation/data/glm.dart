import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The free GLM engine.
///
/// This is how a reader in mainland China reaches the app: Zhipu's
/// open platform hosts the flash model free of charge behind an
/// OpenAI-compatible api, so the key of a free account is all the
/// engine needs — the endpoint and the model are its own, and the
/// answers land under their own cache key.
class GlmTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so a
  /// test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  GlmTranslationService({required this.apiKey, Dio? dio})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  /// The key of the user's own Zhipu account.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'glm';

  @override
  // The refusal filtering and the hardened prompt changed what the
  // model's answers mean, so the rows the earlier caches hold must
  // not answer under the new prompt's name.
  String get cacheKey => 'glm:v2';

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
      throw const TranslationException(
        'the glm engine needs an api key: register a free account at '
        'open.bigmodel.cn and paste its key into the translation settings',
      );
    }
    // The proxy is re-resolved per request, the way every public
    // endpoint in the app follows a mid-session proxy switch.
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        'https://open.bigmodel.cn/api/paas/v4/chat/completions',
        cancelToken: cancelToken,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
          // A hanging model must not leave the page's translating
          // state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: {
          'model': 'glm-4.7-flash',
          'messages': [
            {
              'role': 'user',
              'content': buildTranslationPrompt(
                request.texts,
                request.targetLanguage,
              ),
            },
          ],
        },
      );
    } on DioException catch (error) {
      throw TranslationException(
        'glm request failed: ${translationTransportFailure(error)}',
        // The allowance's refusal answers 429 and dooms the run's
        // remaining requests the same way gemini's does.
        exhaustsQuota: error.response?.statusCode == 429,
        kind: translationFailureKindOf(error),
      );
    }
    final data = response.data;
    final choices = data?['choices'];
    if (data == null || choices is! List || choices.isEmpty) {
      throw const TranslationException('glm sent no answer');
    }
    final message = choices.first;
    final content = message is Map ? message['message'] : null;
    final text = content is Map ? content['content'] : null;
    if (text is! String || text.isEmpty) {
      throw const TranslationException('glm sent no translation');
    }
    return TranslationResult(
      texts: parseTranslationAnswer(text, request.texts.length),
    );
  }
}
