import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('translationTransportFailure', () {
    test('an http answer speaks its status', () {
      final error = DioException.badResponse(
        statusCode: 404,
        requestOptions: RequestOptions(path: '/'),
        response: Response<String>(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 404,
        ),
      );

      expect(translationTransportFailure(error), 'HTTP 404');
    });

    test("dio's own words keep their place", () {
      final error = DioException.connectionError(
        requestOptions: RequestOptions(path: '/'),
        reason: 'The connection errored: Failed host lookup',
      );

      // dio wraps the reason in its own sentence — what matters is
      // that the words arrive at all instead of a null.
      expect(
        translationTransportFailure(error),
        contains('Failed host lookup'),
      );
      expect(translationTransportFailure(error), isNot(contains('null')));
    });

    test('a handshake the peer cut is named, not "null"', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/'),
        error: const _HandshakeExceptionFake(
          'Connection terminated during handshake',
        ),
      );

      final String message = translationTransportFailure(error);
      expect(message, contains('Connection terminated during handshake'));
      expect(message, isNot(contains('null')));
    });

    test('a failure with neither words nor cause still says something', () {
      final error = DioException(requestOptions: RequestOptions(path: '/'));

      expect(translationTransportFailure(error), 'connection failed (unknown)');
    });
  });

  group('EdgeTranslationService transport failures', () {
    test('a cut handshake surfaces its cause', () async {
      final dio = Dio()
        ..httpClientAdapter = _ThrowingAdapter(
          const _HandshakeExceptionFake(
            'Connection terminated during handshake',
          ),
        );

      final service = EdgeTranslationService(dio: dio);
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
        ),
        throwsA(
          isA<TranslationException>()
              .having(
                (e) => e.toString(),
                'message',
                contains('Connection terminated during handshake'),
              )
              .having((e) => e.kind, 'kind', TranslationFailureKind.network),
        ),
      );
    });

    test('an http failure speaks its status, not a wall of text', () async {
      final dio = Dio()
        ..httpClientAdapter = _ImmediateAdapter(
          ResponseBody.fromString('Not Found', 404),
        );

      final service = EdgeTranslationService(dio: dio);
      await expectLater(
        service.translate(
          const TranslationRequest(texts: ['hi'], targetLanguage: 'zh'),
        ),
        throwsA(
          isA<TranslationException>().having(
            (e) => e.toString(),
            'message',
            'edge request failed: HTTP 404',
          ),
        ),
      );
    });
  });
}

class _HandshakeExceptionFake implements Exception {
  const _HandshakeExceptionFake(this.message);

  final String message;

  @override
  String toString() => 'HandshakeException: $message';
}

class _ThrowingAdapter implements HttpClientAdapter {
  _ThrowingAdapter(this.error);

  final Exception error;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw error;
  }
}

class _ImmediateAdapter implements HttpClientAdapter {
  _ImmediateAdapter(this.body);

  final ResponseBody body;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => body;
}
