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
      '/tickets',
      queryParameters: {
        'ticket[qtype]': type.id,
        'ticket[disp_id]': item,
        'ticket[reason]': reason,
        if (postReportType != null) 'ticket[report_reason]': postReportType.id,
      },
      // A created ticket answers with a redirect to its page, and the
      // ticket form re-renders with 200 on a rejected one — following
      // the redirect would blur the two into the same 200. The raw
      // 302 is the only answer that means "created".
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status == 302,
      ),
    );
  }
}
