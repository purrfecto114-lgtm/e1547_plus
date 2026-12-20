import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';

/// Free, API-key-less translation engine backed by Microsoft Edge Translator.
///
/// It fetches a short-lived bearer token from `edge.microsoft.com`, caches it
/// until shortly before its JWT expiry, and posts native multi-text JSON
/// arrays to `api-edge.cognitive.microsofttranslator.com`. On an expired or
/// rejected token (401/403), it refreshes the token and retries once.
class EdgeTranslationService implements TranslationService {
  EdgeTranslationService({Dio? dio, DateTime Function()? clock})
    : _dio = dio ?? Dio(),
      _ownDio = dio == null,
      _clock = clock ?? DateTime.now {
    if (_ownDio) applyTranslationTimeouts(_dio);
  }

  static const String _authUrl = 'https://edge.microsoft.com/translate/auth';
  static const String _translateUrl =
      'https://api-edge.cognitive.microsofttranslator.com/translate';
  static const String _userAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36 Edg/126.0.0.0';

  final Dio _dio;
  final bool _ownDio;
  final DateTime Function() _clock;
  ProxyConfig? _lastProxy;
  String? _cachedToken;
  DateTime? _tokenExpiresAt;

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
    final token = await _getToken(cancelToken: cancelToken);
    try {
      return await _postTranslate(
        request,
        token: token,
        cancelToken: cancelToken,
      );
    } on _EdgeAuthExpiredException {
      if (cancelToken?.isCancelled ?? false) {
        throw const TranslationException('edge request cancelled');
      }
      _cachedToken = null;
      _tokenExpiresAt = null;
      final refreshed = await _getToken(cancelToken: cancelToken);
      try {
        // await is load-bearing: without it the returned future's error
        // skips this catch entirely.
        return await _postTranslate(
          request,
          token: refreshed,
          cancelToken: cancelToken,
        );
      } on _EdgeAuthExpiredException {
        // A token the server keeps rejecting is a dead engine, not a
        // retryable one: surface it as a translation error instead of
        // letting this private type escape past the controller's catch.
        throw const TranslationException(
          'edge auth rejected the refreshed token',
          kind: TranslationFailureKind.auth,
        );
      }
    }
  }

  Future<String> _getToken({CancelToken? cancelToken}) async {
    final now = _clock();
    final existing = _cachedToken;
    final expiresAt = _tokenExpiresAt;
    if (existing != null &&
        existing.isNotEmpty &&
        expiresAt != null &&
        now.isBefore(expiresAt)) {
      return existing;
    }
    final Response<String> response;
    try {
      response = await _dio.get<String>(
        _authUrl,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.plain,
          headers: const {'User-Agent': _userAgent},
          receiveTimeout: defaultTranslationReceiveTimeout,
        ),
      );
    } on DioException catch (error) {
      throw TranslationException('edge auth failed: ${error.message}');
    }
    final token = response.data?.trim();
    if (token == null || token.isEmpty) {
      throw const TranslationException('edge auth returned empty token');
    }
    _cachedToken = token;
    _tokenExpiresAt =
        _parseJwtExpiry(token) ?? now.add(const Duration(minutes: 9));
    return token;
  }

  Future<TranslationResult> _postTranslate(
    TranslationRequest request, {
    required String token,
    CancelToken? cancelToken,
  }) async {
    final Response<List<dynamic>> response;
    try {
      response = await _dio.post<List<dynamic>>(
        _translateUrl,
        cancelToken: cancelToken,
        queryParameters: {
          'api-version': '3.0',
          'to': edgeEngineLanguage(request.targetLanguage),
          if (request.sourceLanguage != 'auto')
            'from': edgeEngineLanguage(request.sourceLanguage),
        },
        options: Options(
          contentType: 'application/json',
          headers: {'Authorization': 'Bearer $token', 'User-Agent': _userAgent},
          receiveTimeout: defaultTranslationReceiveTimeout,
        ),
        data: [
          for (final text in request.texts) {'Text': text},
        ],
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) {
        throw const _EdgeAuthExpiredException();
      }
      throw TranslationException(
        'edge request failed: ${error.message}',
        kind: translationFailureKindOf(error),
      );
    }
    final data = response.data;
    if (data == null || data.length != request.texts.length) {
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

  /// Extracts the JWT `exp` timestamp minus a 60s safety buffer.
  DateTime? _parseJwtExpiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is Map && payload['exp'] is num) {
        final expSeconds = (payload['exp'] as num).toInt();
        return DateTime.fromMillisecondsSinceEpoch(
          expSeconds * 1000,
          isUtc: true,
        ).toLocal().subtract(const Duration(seconds: 60));
      }
    } on Object {
      return null;
    }
    return null;
  }
}

class _EdgeAuthExpiredException implements Exception {
  const _EdgeAuthExpiredException();
}

/// Maps an app language code onto Edge Translator's code.
String edgeEngineLanguage(String language) => switch (language) {
  'zh' => 'zh-Hans',
  'zh_Hant' => 'zh-Hant',
  _ => language.replaceAll('_', '-'),
};
