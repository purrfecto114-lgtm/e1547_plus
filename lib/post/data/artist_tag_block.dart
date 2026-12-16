import 'package:e1547/post/post.dart';
import 'package:e1547/tag/tag.dart';

/// The tag groups only full posts carry; summaries (ghosts included)
/// expose the flat [allTags] view alone, from which no artist can be
/// read, so they contribute nothing.
extension _ArtistTagGroups on PostSummary {
  Map<String, List<String>> get tagGroups =>
      this is Post ? (this as Post).tags : const {};
}

/// Evaluates and tracks artists who have published posts containing
/// user-configured trigger tags (e.g. `ai_generated`, `ai_assisted`).
abstract final class ArtistTagBlocker {
  /// Returns normalized lowercase artist tags from [posts] that contain
  /// at least one tag from [triggerTags].
  static Set<String> findTriggeredArtists(
    Iterable<PostSummary> posts,
    Iterable<String> triggerTags,
  ) {
    final normalizedTriggers = triggerTags
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    if (normalizedTriggers.isEmpty) return const {};

    final result = <String>{};
    for (final post in posts) {
      final hasTrigger = post.allTags.any(
        (tag) => normalizedTriggers.contains(tag.toLowerCase()),
      );
      if (!hasTrigger) continue;
      for (final artist in filterArtists(
        post.tagGroups['artist'] ?? const [],
      )) {
        final normalized = artist.trim().toLowerCase();
        if (normalized.isNotEmpty) {
          result.add(normalized);
        }
      }
    }
    return result;
  }

  /// Returns synthetic denylist entries (`artist_tag:<artist>`) for [post]
  /// when [enabled] is true and one of its artists is in [blockedArtists]
  /// or [post] itself carries a tag from [triggerTags].
  static List<String> matchedEntries(
    PostSummary post, {
    required bool enabled,
    required Set<String> blockedArtists,
    required Set<String> triggerTags,
  }) {
    if (!enabled) return const [];
    final artists = filterArtists(
      post.tagGroups['artist'] ?? const [],
    ).map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty).toList();
    if (artists.isEmpty) return const [];

    final hasTrigger =
        triggerTags.isNotEmpty &&
        post.allTags.any((tag) => triggerTags.contains(tag.toLowerCase()));

    final entries = <String>[];
    for (final artist in artists) {
      if (hasTrigger || blockedArtists.contains(artist)) {
        entries.add('artist_tag:$artist');
      }
    }
    return entries;
  }
}
