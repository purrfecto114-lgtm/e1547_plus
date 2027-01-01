import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The user's own engine.
///
/// This is how a local model reaches the app: the user runs Ollama (or
/// vLLM, or any OpenAI-compatible server) on a machine and points the
/// app at it. No model ships in the APK and no native library is
/// added, so the app keeps its Android 7 and low-memory profile.
class OpenAiCompatibleService implements TranslationService {
  OpenAiCompatibleService({
    required this.endpoint,
    required this.model,
    required this.apiKey,
    Dio? dio,
  }) : _dio = dio ?? Dio(),
       _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  /// The chat completions url of the user's own engine.
  final String endpoint;

  /// The model the user's own engine is asked for.
  final String model;

  /// The key of the user's own engine.
  final String apiKey;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'openai-compatible';

  @override
  String get cacheKey {
    // Do not persist endpoint userinfo or query-string credentials in the
    // database key; host, path and model isolate the providers a reader
    // can point at. The path matters: two engines on the same host and
    // port under different routes are different providers, and answers
    // cached under one must not answer for the other. The v3 marks the
    // refusal filtering, the hardened prompt and the path in the key.
    final uri = Uri.tryParse(endpoint);
    if (uri == null || uri.host.isEmpty) {
      return 'openai-compatible:v3:invalid:$model';
    }
    final port = uri.hasPort ? ':${uri.port}' : '';
    final path = uri.path.isEmpty ? '/' : uri.path;
    return 'openai-compatible:v3:${uri.host}$port$path:$model';
  }

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 8000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme) {
      throw TranslationException('the endpoint has no scheme: $endpoint');
    }
    if (model.isEmpty) {
      throw const TranslationException('the model is empty');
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
          // The key is optional for a local engine; a bare "Bearer "
          // header is not anonymous to a strict gateway, it is a
          // malformed credential.
          headers: {
            if (apiKey.trim().isNotEmpty)
              'Authorization': 'Bearer ${apiKey.trim()}',
          },
          // A hanging local model must not leave the page's
          // translating state spinning forever.
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: {
          'model': model,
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
        'endpoint request failed: ${translationTransportFailure(error)}',
        // 429 from a rate-limited endpoint dooms the run's remaining
        // requests: the retry burst would only feed the limit window.
        kind: translationFailureKindOf(error),
      );
    }
    final data = response.data;
    final choices = data?['choices'];
    if (data == null || choices is! List || choices.isEmpty) {
      throw const TranslationException(
        'the endpoint sent no answer',
        kind: TranslationFailureKind.structure,
      );
    }
    final message = choices.first;
    final content = message is Map ? message['message'] : null;
    final text = content is Map ? content['content'] : null;
    if (text is! String || text.isEmpty) {
      throw const TranslationException(
        'the endpoint sent no translation',
        kind: TranslationFailureKind.structure,
      );
    }
    return TranslationResult(
      texts: parseTranslationAnswer(text, request.texts.length),
    );
  }
}
