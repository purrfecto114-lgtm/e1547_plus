import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';

class CommentFilter extends FilterController<Comment> {
  CommentFilter(this.client, {this.settings}) {
    // A plain notify never reaches the list: the caches key on the
    // query's own state, and only an invalidation re-runs the filter
    // over it — the same answer PostFilter gives its own denylist
    // edits. Without it a block from an open comments page left the
    // blocked user's comments on screen until an unrelated rebuild.
    client.traits.addListener(invalidate);
    settings?.denylistEnabled.addListener(invalidate);
  }

  final Client client;

  /// The app settings, when the creator has them: the denylist's
  /// master switch rides here, the same contract PostFilter holds.
  final Settings? settings;

  @override
  Object idOf(Comment item) => item.id;

  @override
  bool filter(Comment item) =>
      !((settings?.denylistEnabled.value ?? true) &&
          client.traits.value.denylist.contains('user:${item.creatorId}'));

  @override
  void dispose() {
    client.traits.removeListener(invalidate);
    settings?.denylistEnabled.removeListener(invalidate);
    super.dispose();
  }
}
