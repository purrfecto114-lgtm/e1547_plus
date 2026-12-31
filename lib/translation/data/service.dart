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

/// The classes of failure a translation run distinguishes.
///
/// The class decides what a failed batch costs the texts it carried:
/// a [structure] or plain [engine] failure may be an answer a
/// smaller request can still recover, so the batch falls back to
/// asking text by text — but every [network], [timeout], [auth] and
/// [quota] failure answers the same for each text of the batch, so
/// the run stops instead of paying the same refusal once per text.
enum TranslationFailureKind { network, timeout, auth, quota, structure, engine }

extension TranslationFailureKindX on TranslationFailureKind {
  /// Whether a failed batch of texts is worth asking again text by
  /// text: only a shape failure can recover that way.
  bool get perTextRetryable =>
      this == TranslationFailureKind.structure ||
      this == TranslationFailureKind.engine;
}

/// The failure the UI shows, whatever the engine.
class TranslationException implements Exception {
  const TranslationException(
    this.message, {
    bool exhaustsQuota = false,
    this.kind = TranslationFailureKind.engine,
  }) : _exhaustsQuota = exhaustsQuota;

  final String message;

  /// Whether the failure means the engine's allowance ran out.
  ///
  /// A quota refusal dooms every request that follows it — the same
  /// allowance answers them all — so the caller stops the whole run
  /// instead of retrying into the same wall.
  final bool _exhaustsQuota;

  /// The class of the failure, for the callers that act on it.
  final TranslationFailureKind kind;

  /// The allowance verdict, from the flag the engines set or from
  /// the failure's own class.
  bool get exhaustsQuota =>
      _exhaustsQuota || kind == TranslationFailureKind.quota;

  @override
  String toString() => message;
}

/// Classifies a transport failure the way every engine sees it.
TranslationFailureKind translationFailureKindOf(DioException error) {
  final code = error.response?.statusCode;
  if (code == 429) return TranslationFailureKind.quota;
  if (code == 401 || code == 403) return TranslationFailureKind.auth;
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => TranslationFailureKind.timeout,
    _ => TranslationFailureKind.network,
  };
}

/// Says what a translation engine's transport actually failed with.
///
/// dio's [DioException.message] is null for every failure that arrives
/// without one of dio's own wrappers — a TLS handshake the peer cut
/// (the common shape of a filtered network), a connection reset after
/// the request left, a native adapter's client error — and an engine
/// that prints it prints "null". Those failures carry their cause in
/// [DioException.error] instead; dio's own words keep their place when
/// it has any, and a status code speaks for an HTTP answer without
/// the default text's wall of words.
String translationTransportFailure(DioException error) {
  final status = error.response?.statusCode;
  if (status != null) return 'HTTP $status';
  final message = error.message;
  if (message != null && message.isNotEmpty) return message;
  return switch (error.error) {
    null => 'connection failed (${error.type.name})',
    final cause => '$cause',
  };
}

/// Says what a translation engine's answer actually was, for the
/// failure it throws when the answer is not the shape it speaks.
///
/// The words name what arrived — nothing, a short text, or a decoded
/// value's own type — beside the status and the content type, so a
/// failure on someone's network says whether the endpoint answered an
/// error page, a bare message or nothing at all, instead of the type
/// the answer failed to be.
String describeTranslationAnswer(Response<dynamic> response) {
  final status = response.statusCode ?? 'no status';
  final contentType =
      response.headers.value(Headers.contentTypeHeader) ?? 'no content type';
  final Object? data = response.data;
  final String body;
  if (data == null) {
    body = 'an empty body';
  } else if (data is String) {
    final String text = data.trim();
    body = text.isEmpty
        ? 'an empty body'
        : text.length > 80
        ? 'a text body starting "${text.substring(0, 80)}"'
        : 'a text body "$text"';
  } else {
    body = 'a ${data.runtimeType} body';
  }
  return '(HTTP $status, $contentType, $body)';
}

/// How many answers the controller holds in memory at most.
///
/// The pages keep coming and their answers never expire on their
/// own, so the held map needs a ceiling: past it, the least recently
/// read answer goes and the text it served asks the engine again.
const int defaultTranslationCacheLimit = 1000;

/// Whether an endpoint url may carry requests without a warning.
///
/// https is private wherever it points, and plain http is private on
/// the user's own machine: anywhere else the api key and the texts
/// travel the network unencrypted, and the settings section asks for
/// the reader's word before it saves such an endpoint.
bool endpointTransportIsPrivate(Uri uri) =>
    uri.scheme == 'https' ||
    (uri.scheme == 'http' && _isLoopbackHost(uri.host));

bool _isLoopbackHost(String host) =>
    host == 'localhost' || host == '127.0.0.1' || host == '::1';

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
