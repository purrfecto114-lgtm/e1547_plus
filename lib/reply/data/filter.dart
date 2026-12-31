import 'package:e1547/client/client.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/reply/reply.dart';

class ReplyFilter extends FilterController<Reply> {
  ReplyFilter(this.client) {
    // invalidate flips the rechunk generation: notifyListeners alone
    // rebuilds the widget but keeps serving the stale filtered list
    // from the QueryFilter cache.
    client.traits.addListener(invalidate);
  }

  final Client client;

  @override
  Object idOf(Reply item) => item.id;

  @override
  bool filter(Reply item) =>
      !client.traits.value.denylist.contains('user:${item.creatorId}');

  @override
  void dispose() {
    client.traits.removeListener(invalidate);
    super.dispose();
  }
}
