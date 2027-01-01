import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';

export 'package:dio/dio.dart' show CancelToken;

final Logger _logger = Logger('Client');

// TODO: Controllers also throw database exceptions; those are a separate
// failure family and still need their own handlers at the call sites.
/// The failure type every request through this app's dio instances
/// throws.
///
/// It subclasses [DioException] so existing `on DioException` handlers
/// keep working, while `on ClientException` names the app's own network
/// failure surface — the [ClientExceptionInterceptor] below rewraps
/// whatever the network stack produced on its way out.
class ClientException extends DioException {
  ClientException({
    required super.requestOptions,
    super.response,
    super.type,
    super.error,
    super.stackTrace,
    super.message,
  });
}

/// Rewraps every [DioException] leaving the network stack into a
/// [ClientException] without touching its fields. Added by every dio
/// factory in the app, after the interceptors that inspect the
/// original exception.
class ClientExceptionInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err is ClientException) {
      handler.next(err);
      return;
    }
    // A request its owner cancelled — an account switch disposes the
    // client and cancels its in-flight requests — unwinds through the
    // native adapter as an unknown error wrapping package:http's
    // RequestAbortedException, whose toString begins with the
    // ClientException family the offline fallbacks key on. Rewriting
    // those as a cancel keeps a disposal from reading as the network
    // being down: CancelToken.isCancel recognizes the type, and the
    // retry policy skips it.
    final bool aborted =
        err.type == DioExceptionType.unknown &&
        err.error?.toString().contains('Request aborted by') == true;
    handler.next(
      ClientException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: aborted ? DioExceptionType.cancel : err.type,
        error: err.error,
        stackTrace: err.stackTrace,
        message: err.message,
      ),
    );
  }
}

bool isCloudflareChallenge(Response? response) {
  if (response == null) return false;
  // Set on managed (403) and legacy JS (503) challenges alike.
  final String? mitigated = response.headers.value('cf-mitigated');
  if (mitigated?.toLowerCase() == 'challenge') return true;
  final String? server = response.headers.value(HttpHeaders.serverHeader);
  if (server != null && server.toLowerCase().contains('cloudflare')) {
    final dynamic data = response.data;
    if (data is String) {
      return const [
        'challenge-platform',
        'cf-chl',
        '_cf_chl_opt',
      ].any(data.contains);
    }
  }
  return false;
}

/// Whether [error] looks like the device could not reach the network,
/// as opposed to a server rejecting or failing a request.
///
/// Used to pick offline fallbacks over failure states in query UIs.
bool isConnectionError(Object? error) => switch (error) {
  DioException e when CancelToken.isCancel(e) => false,
  DioException(:final type, :final error, :final message) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => true,
    DioExceptionType.connectionError =>
      // A retry landing on a dio the account switch already closed
      // fails as a connectionError with this fixed message; the engine
      // being gone is not the network being down, and the retry loop
      // must not chase it. Depending on the dio version and the
      // adapter, the message rides the error object or the plain
      // message field — both are checked.
      !'$error$message'.contains(
        "can't establish a new connection after it was closed",
      ),
    DioExceptionType.unknown =>
      error is SocketException ||
          // The native dio adapter surfaces platform http failures as unknown
          // errors wrapping package:http's ClientException family
          // (CronetClientException, NetworkClientException,
          // NSErrorClientException, ...). That package is not a direct
          // dependency, so the family is recognized by its stable
          // toString format instead of its type. The aborted-request
          // subclass is rewritten to a cancel upstream, so a plain
          // ClientException here stays a real network failure.
          error.toString().startsWith('ClientException:'),
    _ => false,
  },
  SocketException() => true,
  _ => false,
};

Future<bool> validateCall(Future<void> Function() call) async {
  try {
    await call();
    return true;
  } on ClientException catch (e, s) {
    // The screens built on this helper only learn that the request failed;
    // without this line the reason would stay inside the helper.
    _logger.warn(
      'Request validation failed',
      {'status': e.response?.statusCode},
      e,
      s,
    );
    return false;
  }
}

/// Ensures that a call takes at least [duration] time to complete.
/// This allows making API calls in loops while being mindful of the server.
///
/// - [duration] defaults to 500 ms
Future<T> rateLimit<T>(Future<T> call, [Duration? duration]) => Future.wait([
  call,
  Future.delayed(duration ?? const Duration(milliseconds: 500)),
]).then((value) => value[0]);

/// How far apart the api client spaces the starts of its requests, so a
/// burst of page lookups stays inside the server's request budget (see
/// the api client's pacer). Tests narrow it to zero: they drive a fake
/// server and measure behaviour, not pacing.
Duration apiRequestInterval = const Duration(milliseconds: 600);

const String identityKeyTag = 'ident';

extension QueryCacheDioExtension on Dio {
  CachedQuery? get queryCache => options.extra['@query_cache@'] as CachedQuery?;

  set queryCache(CachedQuery? value) {
    options.extra['@query_cache@'] = value;
  }

  int? get queryIdentity => options.extra['@query_identity@'] as int?;

  set queryIdentity(int? value) {
    options.extra['@query_identity@'] = value;
  }

  /// Keys are scoped, so that user-specific fields
  /// like votes and favorites cannot leak between accounts.
  List<Object> identityQueryKey(String domain) => [
    identityKeyTag,
    queryIdentity!,
    domain,
  ];
}
