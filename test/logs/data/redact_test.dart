import 'package:e1547/logs/logs.dart';
import 'package:flutter_test/flutter_test.dart';

LogEntry entryWith(Map<String, Object?> attributes) => LogEntry(
  time: DateTime(2026),
  level: LogLevel.info,
  source: 'Test',
  event: 'test.event',
  attributes: attributes,
);

void main() {
  const LogRedactor redactor = LogRedactor();

  group('LogRedactor', () {
    test('redacts secret keys and leaves the rest', () {
      final LogEntry result = redactor.apply(
        entryWith({'authorization': 'Basic abc', 'user': 'tester'}),
      );
      expect(result.attributes['authorization'], '[redacted]');
      expect(result.attributes['user'], 'tester');
    });

    test('redacts credential shapes inside error messages', () {
      final LogEntry result = redactor.apply(
        LogEntry(
          time: DateTime(2026),
          level: LogLevel.error,
          source: 'Test',
          event: 'test.event',
          error: const LogError(
            type: 'DioException',
            message:
                'Authorization: Basic dXNlcjpwYXNz; Bearer eyJhbGciOiJ9; '
                'api_key=abc123; {"password": "hunter2"}',
          ),
        ),
      );
      final String message = result.error!.message;
      expect(message, isNot(contains('dXNlcjpwYXNz')));
      expect(message, isNot(contains('eyJhbGciOiJ9')));
      expect(message, isNot(contains('abc123')));
      expect(message, isNot(contains('hunter2')));
      expect(message, contains('[redacted]'));
    });

    test('leaves ordinary failure text alone', () {
      const String text =
          'expected 3 answers for 2 texts: why? a? (e621.net/posts/1)';
      final LogEntry result = redactor.apply(
        LogEntry(
          time: DateTime(2026),
          level: LogLevel.error,
          source: 'Test',
          event: 'test.event',
          error: const LogError(type: 'FormatException', message: text),
        ),
      );
      expect(result.error!.message, text);
    });

    test('matches keys regardless of case and separators', () {
      for (final String key in [
        'api_key',
        'apiKey',
        'API-KEY',
        'refresh_token',
        'Set-Cookie',
      ]) {
        expect(redactor.isSecret(key), isTrue, reason: key);
      }
      expect(redactor.isSecret('username'), isFalse);
      expect(redactor.isSecret('tags'), isFalse);
    });

    test('reaches into nested maps', () {
      final LogEntry result = redactor.apply(
        entryWith({
          'headers': {'Cookie': 'session=1', 'Accept': 'json'},
        }),
      );
      final Map<Object?, Object?> headers =
          result.attributes['headers']! as Map<Object?, Object?>;
      expect(headers['Cookie'], '[redacted]');
      expect(headers['Accept'], 'json');
    });

    test('scrubs credentials out of urls', () {
      final LogEntry result = redactor.apply(
        entryWith({
          'url':
              'https://e621.net/posts.json?login=tester&api_key=hunter2&tags=cat',
        }),
      );
      final String url = result.attributes['url']! as String;
      expect(url, contains('tags=cat'));
      expect(url, isNot(contains('hunter2')));
      expect(url, isNot(contains('tester')));
    });

    test('scrubs credentials out of relative paths', () {
      final LogEntry result = redactor.apply(
        entryWith({'path': '/posts.json?login=tester&api_key=hunter2&page=1'}),
      );
      final String path = result.attributes['path']! as String;
      expect(path, contains('page=1'));
      expect(path, isNot(contains('hunter2')));
    });

    test('keeps repeated query keys', () {
      final LogEntry result = redactor.apply(
        entryWith({'path': '/posts.json?tags=a&tags=b&api_key=hunter2'}),
      );
      final String path = result.attributes['path']! as String;
      expect(path, contains('tags=a'));
      expect(path, contains('tags=b'));
      expect(path, isNot(contains('hunter2')));
    });

    test('a long url redacts without backtracking', () {
      // The old \S+\?\S+=\S* pattern swallowed the ? with \S+ and
      // backtracked quadratically on urls whose query has no equals
      // sign, hanging the ui thread on long log lines (this runs
      // synchronously in the log sink).
      final url = 'https://example.org/${'a' * 10000}?tags';
      final sw = Stopwatch()..start();
      final result = redactor.redactUrl(url);
      sw.stop();
      expect(result, url);
      expect(sw.elapsedMilliseconds, lessThan(100));
    });

    test('leaves question marks that end a word alone', () {
      expect(redactor.redactUrl('why? a?'), 'why? a?');
    });

    test('scans long text without spaces in linear time', () {
      final String text = 'a?' * 4000;
      final Stopwatch watch = Stopwatch()..start();
      expect(redactor.redactUrl(text), text);
      expect(watch.elapsed, lessThan(const Duration(milliseconds: 200)));
    });

    test('leaves question marks that end a word alone', () {
      expect(redactor.redactUrl('why? a?'), 'why? a?');
    });

    test('scans long text without spaces in linear time', () {
      final String text = 'a?' * 4000;
      final Stopwatch watch = Stopwatch()..start();
      expect(redactor.redactUrl(text), text);
      expect(watch.elapsed, lessThan(const Duration(milliseconds: 200)));
    });

    test('scrubs the error message', () {
      final LogEntry result = redactor.apply(
        LogEntry(
          time: DateTime(2026),
          level: LogLevel.error,
          source: 'Test',
          event: 'test.event',
          error: const LogError(
            type: 'StateError',
            message: 'failed on https://e621.net/x.json?api_key=hunter2',
          ),
        ),
      );
      expect(result.error!.message, isNot(contains('hunter2')));
      expect(result.error!.type, 'StateError');
    });

    test('stringifies values it cannot look inside', () {
      final LogEntry result = redactor.apply(
        entryWith({'thing': Uri.parse('https://e621.net/x.json?login=tester')}),
      );
      expect(result.attributes['thing'], isA<String>());
      expect('${result.attributes['thing']}', isNot(contains('tester')));
    });

    test('leaves numbers and booleans as they are', () {
      final LogEntry result = redactor.apply(
        entryWith({'count': 3, 'ok': true, 'nothing': null}),
      );
      expect(result.attributes['count'], 3);
      expect(result.attributes['ok'], true);
      expect(result.attributes['nothing'], isNull);
    });

    test('replaces unknown objects with placeholder instead of toString', () {
      final LogEntry result = redactor.apply(
        entryWith({'identity': _FakeIdentityWithHeaders()}),
      );
      expect(result.attributes['identity'], '[redacted]');
      expect('${result.attributes['identity']}', isNot(contains('secret-key')));
      expect('${result.attributes['identity']}', isNot(contains('sess-token')));
    });

    test('leaves strings that are not urls alone', () {
      final LogEntry result = redactor.apply(
        entryWith({'note': 'no url here'}),
      );
      expect(result.attributes['note'], 'no url here');
    });
  });
}

class _FakeIdentityWithHeaders {
  @override
  String toString() =>
      'Identity(id: 1, headers: {Authorization: Basic secret-key, Cookie: sess-token})';
}
