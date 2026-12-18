/// The translation service abstraction.
///
/// Both engines speak the same interface, so the rest of the app never
/// learns which one is in use. Every engine throws [TranslationException]
/// for a transport, a status and a shape failure alike, so the caller
/// never has to know which engine failed.
library;

import 'package:dio/dio.dart';
import 'package:e1547/shared/shared.dart';

/// One batch of texts, bound for one target language.
class TranslationRequest {
  const TranslationRequest({
    required this.texts,
    required this.targetLanguage,
    this.sourceLanguage = 'auto',
  });

  final List<String> texts;
  final String targetLanguage;
  final String sourceLanguage;
}

/// The answers of one request, in the order of its texts.
class TranslationResult {
  const TranslationResult({required this.texts, this.sourceLanguage});

  final List<String> texts;
  final String? sourceLanguage;
}

/// An engine that translates texts.
abstract class TranslationService {
  /// The id this service is cached under.
  String get id;

  /// Persistent cache namespace for this exact engine configuration.
  /// Engines with selectable models or endpoints override this to avoid
  /// reusing results produced by a different configuration.
  String get cacheKey => id;

  /// How many texts one request may carry.
  int get maxTextsPerRequest;

  /// How many UTF-8 bytes one request may carry.
  ///
  /// The unit is bytes because the public engines cap the payload on
  /// the wire: a CJK text carries three bytes per character, and a
  /// character-counted promise would oversell it threefold.
  int get maxCharactersPerRequest;

  /// Translates one request's texts.
  ///
  /// The [cancelToken] stops the request itself — its connection, its
  /// quota window, its reader's data plan — when the run that asked for
  /// it is retired by a switch flip, a language change, an engine
  /// change or the controller's own disposal. Engines answer a
  /// cancelled token with whatever their transport's cancellation
  /// raises; the caller already stopped caring.
  Future<TranslationResult> translate(
    TranslationRequest request, {
    CancelToken? cancelToken,
  });
}

/// The failure the UI shows, whatever the engine.
class TranslationException implements Exception {
  const TranslationException(this.message, {this.exhaustsQuota = false});

  final String message;

  /// Whether the failure means the engine's allowance ran out.
  ///
  /// A quota refusal dooms every request that follows it — the same
  /// allowance answers them all — so the caller stops the whole run
  /// instead of retrying into the same wall.
  final bool exhaustsQuota;

  @override
  String toString() => message;
}

/// Shared connect timeout for all translation engines so unreachable hosts
/// fail cleanly instead of hanging for the OS TCP timeout.
const Duration defaultTranslationConnectTimeout = Duration(seconds: 15);

/// Shared send timeout for all translation engines.
const Duration defaultTranslationSendTimeout = Duration(seconds: 15);

/// Shared receive timeout for all translation engines.
const Duration defaultTranslationReceiveTimeout = Duration(seconds: 30);

/// Re-resolves the Android system proxy onto [dio] whenever it changes
/// mid-session, returning the latest proxy configuration.
ProxyConfig? syncTranslationProxy(Dio dio, ProxyConfig? lastProxy) {
  final proxy = systemProxy.value;
  if (proxy != lastProxy) {
    dio.httpClientAdapter = proxyAwareAdapter(proxy);
    return proxy;
  }
  return lastProxy;
}

/// Applies shared connect/send/receive timeouts to a [Dio] instance owned
/// by a translation engine.
void applyTranslationTimeouts(
  Dio dio, {
  Duration receiveTimeout = defaultTranslationReceiveTimeout,
}) {
  dio.options.connectTimeout ??= defaultTranslationConnectTimeout;
  dio.options.sendTimeout ??= defaultTranslationSendTimeout;
  dio.options.receiveTimeout ??= receiveTimeout;
}
