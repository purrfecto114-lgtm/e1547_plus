import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';

/// The one-tap follow table shared by every surface that follows a tag or a
/// `pool:<id>` token: the search prompt's action row and the pool page's
/// app bar button.
extension TagFollowToggling on Client {
  /// Applies a tap on a follow button for [tags].
  ///
  /// No follow becomes one of [type] — and a denylist entry for the same tag
  /// is lifted, since following a tag one also blocks is a contradiction.
  /// A follow of [type] is removed; a notification is removed too when
  /// [type] is an update (the "mute" toggle lives in the notify button).
  /// Any other follow is switched to [type]. [follow] is the follow that
  /// currently matches [tags], if any.
  Future<void> toggleTagFollow({
    required String tags,
    required FollowType type,
    required Follow? follow,
    String? title,
  }) async {
    if (follow == null) {
      await follows.create(tags: tags, type: type, title: title);
      final current = traits.value;
      final String token = tags.trim().toLowerCase();
      if (current.denylist.any((e) => e.trim().toLowerCase() == token)) {
        traits.value = current.copyWith(
          denylist: current.denylist
              .where((e) => e.trim().toLowerCase() != token)
              .toList(),
        );
      }
      return;
    }
    if (follow.type == type ||
        (follow.type == FollowType.notify && type == FollowType.update)) {
      await follows.delete(follow.id);
      return;
    }
    await follows.update(id: follow.id, type: type, title: title);
  }
}
