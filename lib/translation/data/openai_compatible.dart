import 'package:dio/dio.dart';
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
  }) : _dio = dio ?? Dio();

  /// The chat completions url of the user's own engine.
  final String endpoint;

  /// The model the user's own engine is asked for.
  final String model;

  /// The key of the user's own engine.
  final String apiKey;

  final Dio _dio;

  @override
  String get id => 'openai-compatible';

  @override
  int get maxTextsPerRequest => 20;

  @override
  int get maxCharactersPerRequest => 8000;

  @override
  Future<TranslationResult> translate(TranslationRequest request) async {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme) {
      throw TranslationException('the endpoint has no scheme: $endpoint');
    }
    if (model.isEmpty) {
      throw const TranslationException('the model is empty');
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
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
      throw TranslationException('endpoint request failed: ${error.message}');
    }
    final data = response.data;
    final choices = data?['choices'];
    if (data == null || choices is! List || choices.isEmpty) {
      throw const TranslationException('the endpoint sent no answer');
    }
    final message = choices.first;
    final content = message is Map ? message['message'] : null;
    final text = content is Map ? content['content'] : null;
    if (text is! String || text.isEmpty) {
      throw const TranslationException('the endpoint sent no translation');
    }
    final lines = text
        .trim()
        .split('\n')
        .map((line) => line.trim())
        .map((line) => line.replaceFirst(RegExp(r'^\d+[.)]\s*'), ''))
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length != request.texts.length) {
      throw TranslationException(
        'the endpoint sent ${lines.length} answers '
        'for ${request.texts.length} texts',
      );
    }
    return TranslationResult(texts: lines);
  }
}

/// The prompt the user's own engine is asked with.
///
/// It asks for one translated line per input text, in order, so the
/// answers can be split back onto the texts, and it names the target
/// language.
String buildTranslationPrompt(List<String> texts, String targetLanguage) =>
    'Translate each of the following ${texts.length} texts into the language '
    'with the ISO code "$targetLanguage". '
    'Answer with exactly one translated line per input text, in the same '
    'order, and nothing else.\n'
    '${[for (final (index, text) in texts.indexed) '${index + 1}. $text'].join('\n')}';
