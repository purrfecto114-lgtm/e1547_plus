import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;

/// Reproduces the comment report flow against a server that behaves
/// like the site's ticket endpoint pair: the bare html path answers
/// every request that carries account credentials with 401 before
/// the ticket is even looked at, while the .json path is the one the
/// credentials are accepted on — and a POST that succeeds there
/// answers 302 with a Location header, which the client must take
/// without walking.
void main() {
  late HttpServer server;
  late List<String> requests;

  setUp(() async {
    requests = [];
    final handler = const shelf.Pipeline().addHandler((request) {
      requests.add('${request.method} /${request.url.path}');
      if (request.method == 'POST' && request.url.path == 'tickets') {
        return shelf.Response(
          401,
          body:
              'API credentials are only accepted on .json, .xml or '
              '.atom requests',
        );
      }
      if (request.method == 'POST' && request.url.path == 'tickets.json') {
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

  test('report on the credential-bearing path takes the redirect', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:${server.port}'));
    final client = TicketClient(dio: dio);
    await client.create(type: TicketType.comment, item: 123, reason: 'spam');

    expect(requests, ['POST /tickets.json']);
  });
}
