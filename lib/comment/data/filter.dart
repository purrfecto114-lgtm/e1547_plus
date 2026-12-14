import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/query/query.dart';

class CommentFilter extends FilterController<Comment> {
  CommentFilter(this.client) {
    // A plain notify never reaches the list: the caches key on the
    // query's own state, and only an invalidation re-runs the filter
    // over it — the same answer PostFilter gives its own denylist
    // edits. Without it a block from an open comments page left the
    // blocked user's comments on screen until an unrelated rebuild.
    client.traits.addListener(invalidate);
  }

  final Client client;

  @override
  Object idOf(Comment item) => item.id;

  @override
  bool filter(Comment item) =>
      !client.traits.value.denylist.contains('user:${item.creatorId}');

  @override
  void dispose() {
    client.traits.removeListener(notifyListeners);
    super.dispose();
  }
}
