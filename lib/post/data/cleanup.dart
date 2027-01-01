import 'package:e1547/client/client.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';

final Logger _logger = Logger('PostCleanup');

/// Scans and cleans deleted or undisplayable posts from a user's favorites,
/// with support for restoring removed favorites (undo).
abstract final class InvalidFavoritesCleaner {
  /// Returns whether [post] is deleted or otherwise cannot be displayed.
  static bool isInvalid(PostSummary post) =>
      post.isDeleted || !post.isDisplayable;

  /// Filters [posts] down to those considered invalid/deleted.
  static List<Post> findInvalidPosts(Iterable<Post> posts) =>
      posts.where(isInvalid).toList();

  /// Scans up to [maxPages] of the current user's favorites and returns
  /// the invalid/deleted posts discovered plus whether the scan covered
  /// every favorite: a list longer than [maxPages] pages reports
  /// `complete: false` instead of passing silently for a full scan.
  static Future<(List<Post>, bool)> scanInvalidFavorites(
    Client client, {
    int maxPages = 10,
    void Function(int page, int found)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final username = client.identity.username;
    if (username == null || username.isEmpty) return (const <Post>[], true);

    final invalid = <Post>[];
    final seenIds = <int>{};
    var complete = false;
    for (var page = 1; page <= maxPages && !complete; page++) {
      final batch = await client.posts.page(
        page: page,
        limit: maxPageLimit,
        // status:any keeps deleted posts in the scan: the posts index
        // hides them by default, so the favorites cleanup would never
        // see the tombstones the favorites list itself shows.
        query: {'tags': 'fav:$username status:any'},
        cancelToken: cancelToken,
      );
      if (batch.isEmpty) {
        complete = true;
        break;
      }
      for (final post in batch) {
        if (isInvalid(post) && seenIds.add(post.id)) {
          invalid.add(post);
        }
      }
      onProgress?.call(page, invalid.length);
      complete = batch.length < maxPageLimit;
    }
    return (invalid, complete);
  }

  /// Removes [postIds] from the user's favorites and returns the IDs that
  /// were successfully removed.
  static Future<List<int>> removeFavorites(
    Client client,
    Iterable<int> postIds, {
    CancelToken? cancelToken,
  }) async {
    // Three requests at a time: a big batch clears fast without
    // feeding the site's rate limit the burst a full parallel walk
    // would. One bad id costs only its own answer.
    final ids = postIds.toList();
    final answers = await mapBounded<int, bool>(ids, 3, (id) async {
      if (cancelToken?.isCancelled ?? false) return false;
      try {
        await client.posts.removeFavorite(id, cancelToken: cancelToken);
        return true;
      } on Object catch (e) {
        // Keep going for remaining items; caller can inspect returned IDs.
        _logger.warn('Favorite removal failed', {'post_id': id}, e);
        return false;
      }
    });
    return [
      for (final (index, removed) in answers.indexed)
        if (removed) ids[index],
    ];
  }

  /// Restores previously removed favorites (undo support).
  static Future<void> restoreFavorites(
    Client client,
    Iterable<int> postIds,
  ) async {
    for (final id in postIds) {
      try {
        await client.posts.addFavorite(id);
      } on Object catch (e, s) {
        // Best-effort undo for each item: a failure here loses the favorite
        // for good, since the user already removed it and the undo is the
        // only way back.
        _logger.error('Favorite restore failed', {'post_id': id}, e, s);
      }
    }
  }
}
