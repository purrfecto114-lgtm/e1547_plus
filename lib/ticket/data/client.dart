import 'package:dio/dio.dart';
import 'package:e1547/ticket/ticket.dart';

class TicketClient {
  TicketClient({required this.dio});

  final Dio dio;

  Future<void> create({
    required TicketType type,
    required int item,
    required String reason,
    PostReportType? postReportType,
  }) {
    return dio.post(
      // The site's session loader accepts account credentials only on
      // API-format paths (.json/.xml/.atom); the bare html path answers
      // every credentialed client with 401 before the ticket is even
      // looked at, so the request must speak the .json route.
      '/tickets.json',
      // The report reason can run to thousands of characters, and a
      // query string that long starts brushing request-line limits on
      // the way there — the form body carries it without one.
      data: FormData.fromMap({
        'ticket[qtype]': type.id,
        'ticket[disp_id]': item,
        'ticket[reason]': reason,
        if (postReportType != null) 'ticket[report_reason]': postReportType.id,
      }),
      // A created ticket answers with a redirect to its page no matter
      // the format. Everything else means it was refused — a validation
      // error answers 406, a permission problem 403, bad credentials
      // 401, a throttle 429 — and following the redirect would blur
      // them together. The raw 302 is the only answer that means
      // "created".
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status == 302,
      ),
    );
  }
}
