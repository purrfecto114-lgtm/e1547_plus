import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// Free, API-key-less translation engine backed by Microsoft Edge
/// Translator.
///
/// The old flow — a short-lived bearer token from
/// `edge.microsoft.com/translate/auth` plus posts to
/// `api-edge.cognitive.microsofttranslator.com` — stopped working in
/// late July 2026, when Microsoft retired the auth endpoint (it
/// answers 404 now). Edge's own browser frontend moved to a tokenless
/// endpoint: native string-array JSON posts to
/// `edge.microsoft.com/translate/translatetext`, which this engine
/// speaks since that change.
class EdgeTranslationService implements TranslationService {
  EdgeTranslationService({Dio? dio})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  static const String _translateUrl =
      'https://edge.microsoft.com/translate/translatetext';
  static const String _userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36 Edg/126.0.0.0';

  final Dio _dio;
  final bool _ownDio;
  ProxyConfig? _lastProxy;

  @override
  String get id => 'edge';

  @override
  String get cacheKey => id;

  @override
  int get maxTextsPerRequest => 50;

  @override
  int get maxCharactersPerRequest => 30000;

  @override
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  }) async {
    if (request.texts.isEmpty) {
      return const TranslationResult(texts: []);
    }
    if (_ownDio) {
      _lastProxy = syncTranslationProxy(_dio, _lastProxy);
    }
    final Response<dynamic> response;
    try {
      response = await _dio.post<dynamic>(
        _translateUrl,
        cancelToken: cancelToken,
        queryParameters: {
          'isEnterpriseClient': false,
          'to': edgeEngineLanguage(request.targetLanguage),
          if (request.sourceLanguage != 'auto')
            'from': edgeEngineLanguage(request.sourceLanguage),
        },
        options: Options(
          contentType: 'application/json',
          headers: {'User-Agent': _userAgent},
          receiveTimeout: defaultTranslationReceiveTimeout,
        ),
        // The endpoint speaks plain JSON strings, not the old
        // translator API's `[{\"Text\": ...}]` objects.
        data: request.texts,
      );
    } on DioException catch (error) {
      throw TranslationException(
        'edge request failed: ${translationTransportFailure(error)}',
        kind: translationFailureKindOf(error),
      );
    }
    // The endpoint answers its JSON with a `text/plain` content type,
    // and the transport only decodes answers that say `json` — so the
    // body arrives as the raw string it was sent as. The engine
    // decodes it itself. A body that is not JSON at all — a block page
    // a network put in the answer's place, a bare error message —
    // says what it is instead of crashing on a cast nobody can read.
    Object? data = response.data;
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        throw TranslationException(
          'edge sent a non-JSON answer ${describeTranslationAnswer(response)}',
          kind: TranslationFailureKind.structure,
        );
      }
    }
    if (data is! List) {
      throw TranslationException(
        'edge sent an unexpected answer ${describeTranslationAnswer(response)}',
        kind: TranslationFailureKind.structure,
      );
    }
    if (data.length != request.texts.length) {
      throw const TranslationException(
        'edge sent a wrong number of answers',
        kind: TranslationFailureKind.structure,
      );
    }
    final answers = <String>[];
    String? detected;
    for (var i = 0; i < data.length; i++) {
      final entry = data[i];
      if (entry is! Map) {
        throw const TranslationException(
          'unexpected edge translation payload',
          kind: TranslationFailureKind.structure,
        );
      }
      final translations = entry['translations'];
      if (translations is! List || translations.isEmpty) {
        throw const TranslationException(
          'edge sent no translation',
          kind: TranslationFailureKind.structure,
        );
      }
      final first = translations.first;
      if (first is! Map || first['text'] is! String) {
        throw const TranslationException('unexpected edge translation entry');
      }
      final text = first['text'] as String;
      answers.add(text.trim().isEmpty ? request.texts[i] : text);
      if (detected == null) {
        final lang = entry['detectedLanguage'];
        if (lang is Map && lang['language'] is String) {
          detected = lang['language'] as String;
        }
      }
    }
    return TranslationResult(texts: answers, sourceLanguage: detected);
  }
}

/// Maps an app language code onto Edge Translator's code.
String edgeEngineLanguage(String language) => switch (language) {
  'zh' => 'zh-Hans',
  'zh_Hant' => 'zh-Hant',
  _ => language.replaceAll('_', '-'),
};
