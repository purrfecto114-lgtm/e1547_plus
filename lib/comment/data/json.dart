import 'package:deep_pick/deep_pick.dart';
import 'package:e1547/comment/comment.dart';

abstract final class E621Comment {
  static Comment fromJson(dynamic json) => pick(json).letOrThrow(
    (pick) => Comment(
      id: pick('id').asIntOrThrow(),
      postId: pick('post_id').asIntOrThrow(),
      body: pick('body').asStringOrThrow(),
      createdAt: pick('created_at').asDateTimeOrThrow(),
      updatedAt: pick('updated_at').asDateTimeOrThrow(),
      creatorId: pick('creator_id').asIntOrThrow(),
      creatorName: pick('creator_name').asStringOrThrow(),
      score: pick('score').asIntOrThrow(),
      vote: pick('vote').asIntOrNull(),
      // The warning is display-only, so an enum value the client does not
      // know yet must degrade to none instead of failing the whole page.
      warning: pick(
        'warning_type',
      ).letOrNull((pick) => WarningType.values.asNameMap()[pick.asString()]),
      hidden: pick('is_hidden').asBoolOrThrow(),
    ),
  );
}
