import 'package:dio/dio.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/harness.dart';

/// Reproduces what a query's refetch sees when it unwinds through a
/// dio that an account switch already closed: the error must not read
/// as a connection failure, or the list under it says "offline".
void main() {
  setUpAll(() async {
    await initializeTestApp();
  });

  test('a request against a closed dio does not read as offline', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:1'));
    dio.interceptors.add(InFlightInterceptor());
    await dio.shutdown();

    Object? caught;
    try {
      await dio.get('/posts.json');
    } on Object catch (e) {
      caught = e;
    }

    expect(
      caught,
      isNotNull,
      reason: 'a request against a closed dio must fail',
    );
    expect(
      isConnectionError(caught),
      isFalse,
      reason: 'the closed dio\'s failure reads as a connection error: $caught',
    );
  });
}
