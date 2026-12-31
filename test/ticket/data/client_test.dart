import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:flutter_test/flutter_test.dart';

class CapturingAdapter implements HttpClientAdapter {
  CapturingAdapter({this.status = 302});

  int status;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    // A redirect-following adapter would answer the follow-up GET
    // instead of the 302 itself.
    if (status == 302 && options.followRedirects) {
      return ResponseBody.fromString('', 200);
    }
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late CapturingAdapter adapter;
  late TicketClient client;

  setUp(() {
    adapter = CapturingAdapter();
    client = TicketClient(
      dio: Dio(BaseOptions(baseUrl: 'https://example.invalid'))
        ..httpClientAdapter = adapter,
    );
  });

  Map<String, String> sent() => {
    for (final field in (adapter.captured!.data as FormData).fields)
      field.key: field.value,
  };

  test('speaks the api format the site accepts credentials on', () async {
    await client.create(type: TicketType.forum, item: 123, reason: 'spam');

    expect(adapter.captured!.path, '/tickets.json');
  });

  test('carries the ticket in the form body', () async {
    await client.create(type: TicketType.forum, item: 123, reason: 'spam');

    expect(sent(), {
      'ticket[qtype]': 'forum',
      'ticket[disp_id]': '123',
      'ticket[reason]': 'spam',
    });
    // A long report reason must not have to fit a request line.
    expect(adapter.captured!.queryParameters, isEmpty);
  });

  test('sends the post report reason as its id', () async {
    await client.create(
      type: TicketType.post,
      item: 123,
      reason: 'spam',
      postReportType: PostReportType.rating,
    );

    expect(sent()['ticket[report_reason]'], '6');
  });

  test('treats a redirect as a created ticket', () async {
    adapter.status = 302;

    await expectLater(
      client.create(type: TicketType.post, item: 123, reason: 'spam'),
      completes,
    );
  });

  test('treats a rejected answer as a failed ticket', () async {
    adapter.status = 406;

    await expectLater(
      client.create(type: TicketType.post, item: 123, reason: 'spam'),
      throwsA(isA<DioException>()),
    );
  });

  test('bad credentials still fail the report', () async {
    adapter.status = 401;

    await expectLater(
      client.create(type: TicketType.forum, item: 1, reason: 'spam'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
  });
}
