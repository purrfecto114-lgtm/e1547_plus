import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';

/// Returns whether [pool] should be hidden by the active denylist or [postFilter].
bool isPoolDenied(
  Pool pool, {
  required List<String> denylist,
  PostFilter? postFilter,
}) {
  if (postFilter != null && !postFilter.denying) return false;
  final poolToken = 'pool:${pool.id}';
  for (final raw in denylist) {
    final normalized = raw
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r' #.*$'), '')
        .trim();
    if (normalized == poolToken) {
      return true;
    }
  }
  if (postFilter != null && pool.postIds.isNotEmpty) {
    final coverPost = postFilter.client.posts.postCache.get(pool.postIds.first);
    if (coverPost != null && !postFilter.filter(coverPost)) {
      return true;
    }
  }
  return false;
}
