import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/posts.dart';

void main() {
  group('ArtistTagBlocker', () {
    test('discovers artists from posts containing trigger tags', () {
      final base = samplePost(id: 100);
      final aiPost = base.copyWith(
        tags: {
          ...base.tags,
          'artist': ['ai_maker', 'conditional_dnp'],
          'general': [...(base.tags['general'] ?? const []), 'ai_generated'],
        },
      );
      final cleanPost = base.copyWith(
        id: 101,
        tags: {
          ...base.tags,
          'artist': ['normal_artist'],
          'general': ['wolf'],
        },
      );

      final triggered = ArtistTagBlocker.findTriggeredArtists(
        [aiPost, cleanPost],
        ['ai_generated'],
      );
      expect(triggered, {'ai_maker'});
    });

    test('matches posts by already blocked artists when enabled', () {
      final base = samplePost(id: 102);
      final cleanPostByBlockedArtist = base.copyWith(
        tags: {
          ...base.tags,
          'artist': ['ai_maker'],
          'general': ['wolf'],
        },
      );

      expect(
        ArtistTagBlocker.matchedEntries(
          cleanPostByBlockedArtist,
          enabled: true,
          blockedArtists: {'ai_maker'},
          triggerTags: {'ai_generated'},
        ),
        ['artist_tag:ai_maker'],
      );

      expect(
        ArtistTagBlocker.matchedEntries(
          cleanPostByBlockedArtist,
          enabled: false,
          blockedArtists: {'ai_maker'},
          triggerTags: {'ai_generated'},
        ),
        isEmpty,
      );
    });
  });
}
