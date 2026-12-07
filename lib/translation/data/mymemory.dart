import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// The free MyMemory engine.
///
/// MyMemory is the translation memory behind translated.net; it
/// answers anonymous requests for free — no account, no key — with a
/// daily quota per ip address, so it is the engine a reader picks
/// when they cannot register anywhere at all. Its answers land under
/// their own cache key, the way every engine's do.
class MyMemoryTranslationService implements TranslationService {
  /// Builds the engine. A caller-provided [dio] keeps its adapter, so
  /// a test can hand in its own; the engine's own dio rides the app's
  /// proxy-aware adapter.
  MyMemoryTranslationService({Dio? dio})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null;

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'mymemory';

  @override
  String get cacheKey => id;

  /// MyMemory takes one segment per request and caps it near five
  /// hundred bytes; the batcher keeps both promises for it.
  @override
  int get maxTextsPerRequest => 1;

  @override
  int get maxCharactersPerRequest => 450;

  @override
  Future<TranslationResult> translate(TranslationRequest request) async {
    // The proxy is re-resolved per request, the way every public
    // endpoint in the app follows a mid-session proxy switch.
    if (_ownDio) {
      final proxy = systemProxy.value;
      if (proxy != _lastProxy) {
        _dio.httpClientAdapter = proxyAwareAdapter(proxy);
        _lastProxy = proxy;
      }
    }
    // MyMemory demands an explicit source language — the service has
    // no autodetect — and the app's pages are english posts with the
    // app's own language behind them, so an automatic source rides
    // english.
    final source = request.sourceLanguage == 'auto'
        ? 'en'
        : mymemoryLanguage(request.sourceLanguage);
    final target = mymemoryLanguage(request.targetLanguage);
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.get<Map<String, dynamic>>(
        'https://api.mymemory.translated.net/get',
        queryParameters: {
          'q': request.texts.single,
          'langpair': '$source|$target',
        },
        // A hanging service must not leave the page's translating
        // state spinning forever.
        options: Options(receiveTimeout: const Duration(seconds: 20)),
      );
    } on DioException catch (error) {
      throw TranslationException('mymemory request failed: ${error.message}');
    }
    final data = response.data;
    final translated = data?['responseData'] is Map
        ? (data!['responseData'] as Map)['translatedText']
        : null;
    if (translated is! String || translated.isEmpty) {
      throw const TranslationException('mymemory sent no translation');
    }
    // The service states its refusals in the answer's status — the
    // daily free allowance runs out as 429 — and some of them also
    // ride the translated text as a warning banner; both must read as
    // an error, not as the translation.
    final status = data?['responseStatus'];
    final code = status is num ? status.toInt() : int.tryParse('$status');
    if (translated.startsWith('MYMEMORY WARNING')) {
      throw TranslationException('mymemory: $translated');
    }
    if (code != 200) {
      throw TranslationException('mymemory refused: $translated');
    }
    return TranslationResult(texts: [translated]);
  }
}

/// Maps an app language code onto MyMemory's own.
String mymemoryLanguage(String language) => switch (language) {
  'zh' => 'zh-CN',
  'zh_Hant' => 'zh-TW',
  _ => language.replaceAll('_', '-'),
};
