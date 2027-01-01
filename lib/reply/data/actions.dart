import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/reply/reply.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Replies');

Future<bool> quoteReply({required BuildContext context, required Reply reply}) {
  String body = reply.body;
  body = body
      .replaceFirstMapped(
        RegExp(
          r'\[quote\]"[\S\s]*?":/user(s|/show)/\d* said:[\S\s]*?\[/quote\]',
        ),
        (match) => '',
      )
      .trim();
  body =
      '[quote]"${reply.creator}":/users/${reply.creatorId} said:\n$body[/quote]\n';
  return writeReply(context: context, topicId: reply.topicId, text: body);
}

Future<bool> editReply({required BuildContext context, required Reply reply}) =>
    writeReply(context: context, topicId: reply.topicId, reply: reply);

Future<bool> writeReply({
  required BuildContext context,
  required int topicId,
  String? text,
  Reply? reply,
}) async {
  final l10n = AppLocalizations.of(context);
  bool sent = false;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => DTextEditor(
        title: Text(l10n.replyEditorTitle(topicId)),
        content: text ?? (reply?.body),
        draftKey: reply == null ? 'topic_$topicId' : 'reply_${reply.id}',
        onSubmitted: (text) async {
          final messenger = ScaffoldMessenger.of(context);
          final client = context.read<Client>();
          if (text.isNotEmpty) {
            // cached_query swallows send failures into the returned state,
            // so the outcome has to be checked instead of caught.
            final state = reply == null
                ? await client.replies.useCreate(topicId: topicId).mutate(text)
                : await client.replies.useUpdate(id: reply.id).mutate(text);
            if (state case MutationError(:final error, :final stackTrace)) {
              _logger.warn(
                'Reply {op} failed',
                {'op': reply == null ? 'create' : 'update', 'topic': topicId},
                error,
                stackTrace,
              );
              return l10n.replySendFailed;
            }
            sent = true;
            messenger.showSnackBar(
              SnackBar(
                duration: shortSnackBarDuration,
                content: Text(l10n.replySent),
              ),
            );
          }
          return null;
        },
        onClosed: Navigator.of(context).maybePop,
      ),
    ),
  );
  return sent;
}

extension Transitioning on Reply {
  String get hero => 'reply_$id';
}
