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
  ///
  /// The [contactEmail] rides every request as MyMemory's own `de`
  /// parameter: an anonymous address is capped at five thousand
  /// characters a day, and an address the service can reach lifts the
  /// cap to fifty thousand — the tenfold quota is the difference
  /// between a page that translates and one that runs dry halfway
  /// through.
  MyMemoryTranslationService({Dio? dio, String? contactEmail})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null,
      contactEmail = (contactEmail?.trim().isEmpty ?? true)
          ? null
          : contactEmail!.trim();

  final Dio _dio;
  final bool _ownDio;

  /// Where the service reaches the reader, or null for anonymous use.
  final String? contactEmail;
  ProxyConfig? _lastProxy;

  /// The service's own cap on the q parameter, in UTF-8 bytes on the
  /// wire. The engine sends 480 and keeps the rest of the room for
  /// the langpair and the query's own padding.
  static const int _maxQueryBytes = 480;

  @override
  String get id => 'mymemory';

  @override
  String get cacheKey => id;

  /// MyMemory takes one segment per request.
  @override
  int get maxTextsPerRequest => 1;

  @override
  int get maxCharactersPerRequest => _maxQueryBytes;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (request.texts.length != 1) {
      // Every failure this engine states rides the same exception,
      // whatever shape it came from: the controller shows the message
      // and never learns the engine.
      throw const TranslationException('mymemory takes one text per request');
    }
    final text = request.texts.single;
    if (byteLength(text) > _maxQueryBytes) {
      // A segment the service refuses on its own must fail before the
      // wire: the controller's retry path would otherwise send the
      // same oversized text twice — once in the batch, once on its
      // own — and the daily quota pays for both.
      throw const TranslationException(
        'mymemory takes at most $_maxQueryBytes bytes per text',
      );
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
    // MyMemory demands an explicit source language — the service has
    // no autodetect — so an automatic one rides the detector's verdict
    // on the text itself, not a hardcoded default: a chinese text
    // guessed as english rode sl=en and the service translated nothing
    // worth reading. A mixed-script text the detector refuses to name
    // still reads as a refusal: one source language cannot name two
    // scripts, and a half-translated page reads as broken. But a pure
    // latin text without an english marker word is slang, not a mix —
    // refusing it doomed plain english comments wholesale (issue #41:
    // picking MyMemory errored the whole page at once) — so it rides
    // the english the pages mostly are, the same guess a text too
    // short to judge gets. A wrong guess there costs one refused
    // answer, not a silently wrong one.
    final String source;
    if (request.sourceLanguage != 'auto') {
      source = mymemoryLanguage(request.sourceLanguage);
    } else if (text.length < minimumDetectionLength) {
      source = 'en';
    } else {
      final detected = detectLanguage(text);
      if (detected == null) {
        if (hasNonLatinScript(text)) {
          throw const TranslationException(
            'mymemory cannot name a source language for this text',
          );
        }
        source = 'en';
      } else {
        source = mymemoryLanguage(detected);
      }
    }
    final target = mymemoryLanguage(request.targetLanguage);
    if (source == target) {
      // The english fallback meets an english reader: the service
      // refuses the en|en pair, and nothing needed translating
      // anyway.
      return TranslationResult(texts: [text]);
    }
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.get<Map<String, dynamic>>(
        'https://api.mymemory.translated.net/get',
        cancelToken: cancelToken,
        queryParameters: {
          'q': text,
          'langpair': '$source|$target',
          if (contactEmail != null) 'de': contactEmail,
        },
        // A hanging service must not leave the page's translating
        // state spinning forever.
        options: Options(receiveTimeout: const Duration(seconds: 20)),
      );
    } on DioException catch (error) {
      // A 429 is the daily quota running out, and its body names the
      // allowance; every other transport failure names its own cause.
      // The upstream's own words stay out of the message: they are
      // neither localized nor trusted markup, and a fixed code reads
      // the same in every log.
      if (error.response?.statusCode == 429) {
        throw const TranslationException(
          'mymemory daily quota exhausted (429)',
          exhaustsQuota: true,
        );
      }
      throw TranslationException(
        'mymemory request failed (${error.response?.statusCode ?? 'network'})',
      );
    }
    final data = response.data;
    // The service states its failures twice: as the HTTP status the
    // transport sees, and as a status code plus warning inside a body
    // that can travel under HTTP 200. Reading only the transport's
    // verdict once rendered the warning itself as the translation.
    final responseStatus = data?['responseStatus'];
    if (responseStatus == 429 ||
        (responseStatus is String && int.tryParse(responseStatus) == 429)) {
      throw const TranslationException(
        'mymemory daily quota exhausted (429)',
        exhaustsQuota: true,
      );
    }
    final translated = data?['responseData'] is Map
        ? (data!['responseData'] as Map)['translatedText']
        : null;
    if (translated is! String || translated.isEmpty) {
      throw const TranslationException('mymemory sent no translation');
    }
    if (translated.startsWith('MYMEMORY WARNING')) {
      throw const TranslationException(
        'mymemory daily quota exhausted (429)',
        exhaustsQuota: true,
      );
    }
    // The service states its refusals in the answer's status, and
    // some of them also ride the translated text as a banner — the
    // daily allowance's own words among them. Both must read as a
    // failure, not as the translation: a missing status is no refusal
    // (a shape without one still carries a working answer), but a
    // banner always is, whatever the status says.
    final status = data?['responseStatus'];
    final code = status is num ? status.toInt() : int.tryParse('$status');
    // The daily allowance runs out as a banner in the answer's own
    // text — under a 429 status or a 200 one alike — and it names
    // itself in the same words every time.
    final quotaOut = code == 429 || bannerIsQuotaRefusal(translated);
    if (quotaOut) {
      throw const TranslationException(
        'mymemory daily quota exhausted (429)',
        exhaustsQuota: true,
      );
    }
    final banner = translated.toUpperCase();
    if (banner.contains('MYMEMORY WARNING') ||
        banner.contains('QUERY LENGTH LIMIT') ||
        banner.contains('INVALID LANGUAGE PAIR')) {
      throw const TranslationException('mymemory refused the text');
    }
    if (code != null && code != 200) {
      throw TranslationException('mymemory refused (status $code)');
    }
    final cleaned = cleanMyMemoryTranslation(
      translated,
      targetLanguage: target,
    );
    if (cleaned.trim().isEmpty) {
      throw const TranslationException('mymemory sent no translation');
    }
    return TranslationResult(texts: [cleaned]);
  }
}

/// Whether the service's answer text is its quota refusal banner.
///
/// The service words the exhausted allowance in capitals inside the
/// translated text itself; a status-driven check alone misses the
/// answers that carry it under a 200.
bool bannerIsQuotaRefusal(String translated) =>
    translated.toUpperCase().contains('ALL AVAILABLE FREE TRANSLATIONS');

/// Maps an app language code onto MyMemory's own.
String mymemoryLanguage(String language) => switch (language) {
  'zh' => 'zh-CN',
  'zh_Hant' => 'zh-TW',
  _ => language.replaceAll('_', '-'),
};

/// Removes dictionary metadata that MyMemory sometimes appends to a
/// translation-memory answer. This is intentionally narrow: it strips
/// a leading part-of-speech label and a trailing numbered pinyin guide,
/// but leaves the translated words and ordinary bracketed text intact.
String cleanMyMemoryTranslation(
  String translated, {
  required String targetLanguage,
}) {
  // These dictionary annotations are reported in Chinese-target output.
  // Leave every other language pair untouched: a literal `n.` or
  // bracketed text may be part of the translation itself.
  if (!targetLanguage.toLowerCase().startsWith('zh')) return translated;
  var result = translated;
  // The label comes off a dictionary-shaped answer only: the label's
  // dot must be followed by CJK text, or a chinese gloss over latin
  // words (`n. weapons`) loses its own label — and a roman-numeral
  // line reads the same shape as a part-of-speech tag.
  result = result.replaceFirst(
    RegExp(
      r'^(?:vt|vi|adj|adv|pron|prep|conj|interj|aux|art|num|modal|abbr|pl|n|v)'
      r'\.\s*(?=[\u4e00-\u9fff\u3000-\u303f])',
      caseSensitive: false,
    ),
    '',
  );
  // The pinyin guide rides square brackets or their fullwidth cousins.
  result = result.replaceFirst(
    RegExp(
      r'\s*(?:\[|【|［)(?:[a-züv]+[1-5])(?:\s+[a-züv]+[1-5])*(?:\]|】|］)\s*$',
      caseSensitive: false,
    ),
    '',
  );
  return result;
}
