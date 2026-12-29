import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;

/// Reproduces the comment report flow against a server that behaves
/// like e621's tickets endpoint: a POST that succeeds answers 302
/// with a Location header, and the redirect target serves the ticket
/// page. The client must take the raw 302 and never walk the redirect.
void main() {
  late HttpServer server;
  late List<String> requests;

  setUp(() async {
    requests = [];
    final handler = const shelf.Pipeline().addHandler((request) {
      requests.add('${request.method} /${request.url.path}');
      if (request.method == 'POST' && request.url.path == 'tickets') {
        return shelf.Response(
          302,
          headers: {HttpHeaders.locationHeader: '/tickets/1'},
        );
      }
      if (request.method == 'GET' && request.url.path == 'tickets/1') {
        return shelf.Response.ok(
          '<html><body>Ticket #1</body></html>',
          headers: {'content-type': 'text/html'},
        );
      }
      return shelf.Response(404);
    });
    server = await shelf_io.serve(handler, 'localhost', 0);
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test('ticket create takes the redirect without following it', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:${server.port}'));
    final client = TicketClient(dio: dio);
    await client.create(type: TicketType.comment, item: 123, reason: 'spam');

    expect(requests, ['POST /tickets']);
  });
}
