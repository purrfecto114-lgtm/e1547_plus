import 'package:e1547/logs/logs.dart';

class LogRedactor {
  const LogRedactor({
    this.secrets = defaultSecrets,
    this.placeholder = '[redacted]',
  });

  static const Set<String> defaultSecrets = {
    'auth',
    'cookie',
    'credential',
    'key',
    'login',
    'password',
    'secret',
    'session',
    'token',
  };

  final Set<String> secrets;
  final String placeholder;

  LogEntry apply(LogEntry entry) => entry.copyWith(
    attributes: _redactMap(entry.attributes),
    error: entry.error == null
        ? null
        : LogError(
            type: entry.error!.type,
            message: redactSecrets(redactUrl(entry.error!.message)),
          ),
  );

  bool isSecret(String key) {
    final String normalized = key.toLowerCase().replaceAll(
      RegExp(r'[-_\s]'),
      '',
    );
    return secrets.any(normalized.contains);
  }

  Map<String, Object?> _redactMap(Map<String, Object?> value) => value.map(
    (k, v) => MapEntry(k, isSecret(k) ? placeholder : _redactValue(v)),
  );

  Object? _redactValue(Object? value) => switch (value) {
    null || bool() || num() => value,
    Map() => _redactMap(value.map((k, v) => MapEntry(k.toString(), v))),
    List() => value.map(_redactValue).toList(),
    String() => redactSecrets(redactUrl(value)),
    Uri() => redactUrl(value.toString()),
    // Unknown objects (e.g. models whose toString() prints auth headers)
    // must not leak raw fields into logs; replace them with the placeholder.
    _ => placeholder,
  };

  // Credentials that reach the log outside a url query: an authorization
  // header an error echoed, a bare scheme token, a key=value pair or a
  // json body. Each shape is matched whole, so the secret itself never
  // has to be recognised.
  static final List<RegExp> _secretShapes = [
    // Authorization: Basic dXNlcjpwYXNz / Cookie: _e621_session=abc
    RegExp(
      r'\b((?:proxy-)?authorization|cookie|set-cookie)\s*[:=]\s*[^\r\n]+',
      caseSensitive: false,
    ),
    // Bearer eyJhbGciOiJIUzI1NiJ9 / Basic dXNlcjpwYXNz
    RegExp(r'\b(Basic|Bearer)\s+[A-Za-z0-9\-._~+/=]+'),
    // api_key=xxx, "password": "xxx", token: xxx
    RegExp(
      r'["]?\b(api[_-]?key|apikey|password|passwd|secret|token|session|'
      r'credential|auth)["]?\s*[:=]\s*("[^"]*"|[^\s,;&}\]]+)',
      caseSensitive: false,
    ),
  ];

  String redactSecrets(String value) {
    if (!value.contains(':') && !value.contains('=')) return value;
    for (final RegExp shape in _secretShapes) {
      value = value.replaceAllMapped(
        shape,
        (match) => '${match.group(1) ?? ''} $placeholder',
      );
    }
    return value;
  }

  // The scan visits each whitespace delimited token exactly once. The
  // previous query-shaped pattern re-matched inside every long token,
  // sweeping the whole prefix per retry, which is quadratic (measured:
  // 1.2s for a 10k line, in the synchronous log sink on the ui
  // isolate).
  static final RegExp _token = RegExp(r'\S+');

  String redactUrl(String value) {
    if (!value.contains('?')) return value;
    return value.splitMapJoin(
      _token,
      onMatch: (match) {
        final String token = match.group(0)!;
        final int query = token.indexOf('?', 1);
        // A question mark that ends its word ('why? a?') is punctuation,
        // not a query, and a query without a '=' after its '?' carries
        // nothing scrubable.
        if (query == -1 || token.lastIndexOf('=') < query + 2) return token;
        return _scrub(token);
      },
    );
  }

  String _scrub(String value) {
    final Uri? uri = Uri.tryParse(value);
    if (uri == null || !uri.hasQuery) return value;
    final Map<String, List<String>> query = uri.queryParametersAll;
    if (!query.keys.any(isSecret)) return value;
    return uri
        .replace(
          queryParameters: query.map(
            (k, v) => MapEntry(k, isSecret(k) ? [placeholder] : v),
          ),
        )
        .toString();
  }
}
