import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

Post _makePost({
  required int id,
  Map<String, List<String>> tags = const {},
  int favCount = 10,
  int? vote,
  bool isFavorited = false,
}) => Post(
  id: id,
  file: 'https://example.com/$id.png',
  sample: 'https://example.com/${id}_sample.png',
  preview: 'https://example.com/${id}_preview.png',
  width: 800,
  height: 600,
  ext: 'png',
  size: 1024,
  variants: null,
  tags: tags,
  uploaderId: 1,
  uploaderName: 'uploader',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  score: 10,
  vote: vote,
  isDeleted: false,
  rating: Rating.s,
  favCount: favCount,
  isFavorited: isFavorited,
  commentCount: 0,
  description: '',
  sources: const [],
  pools: const [],
  relationships: const Relationships(
    parentId: null,
    hasChildren: false,
    hasActiveChildren: false,
    children: [],
  ),
);

void main() {
  group('LocalRecommendationEngine', () {
    test('detects cold start when signals are below threshold', () {
      final profile = LocalRecommendationEngine.buildProfile([
        const RecommendationSeed(
          source: RecommendationSignalSource.liked,
          tagsByCategory: {
            'artist': ['alice'],
            'general': ['fox'],
          },
        ),
      ]);
      expect(profile.isColdStart, isTrue);
    });

    test(
      'prioritizes liked > followed > favorited > history and excludes denylist',
      () {
        final profile = LocalRecommendationEngine.buildProfile(
          [
            const RecommendationSeed(
              source: RecommendationSignalSource.liked,
              tagsByCategory: {
                'artist': ['liked_artist'],
                'general': ['blocked_tag'],
              },
            ),
            const RecommendationSeed(
              source: RecommendationSignalSource.followed,
              tagsByCategory: {
                'artist': ['followed_artist'],
              },
            ),
            const RecommendationSeed(
              source: RecommendationSignalSource.favorited,
              tagsByCategory: {
                'artist': ['fav_artist'],
              },
            ),
          ],
          denylist: const ['blocked_tag'],
          coldStartThreshold: 1,
        );

        expect(profile.isColdStart, isFalse);
        expect(profile.tagWeights.containsKey('blocked_tag'), isFalse);
        expect(
          profile.tagWeights['liked_artist']!,
          greaterThan(profile.tagWeights['followed_artist']!),
        );
        expect(
          profile.tagWeights['followed_artist']!,
          greaterThan(profile.tagWeights['fav_artist']!),
        );
      },
    );

    test(
      'rankCandidates filters denylist and seen posts and ranks matching tags higher',
      () {
        final profile = LocalRecommendationEngine.buildProfile(
          [
            const RecommendationSeed(
              postId: 100,
              source: RecommendationSignalSource.liked,
              tagsByCategory: {
                'artist': ['alice'],
                'character': ['hero'],
              },
            ),
          ],
          denylist: const ['banned_tag'],
          coldStartThreshold: 1,
        );

        final seen = _makePost(
          id: 100,
          tags: {
            'artist': ['alice'],
          },
        );
        final denied = _makePost(
          id: 101,
          tags: {
            'artist': ['alice'],
            'general': ['banned_tag'],
          },
        );
        final relevant = _makePost(
          id: 102,
          tags: {
            'artist': ['alice'],
            'character': ['hero'],
          },
          favCount: 5,
        );
        final unrelated = _makePost(
          id: 103,
          tags: {
            'artist': ['bob'],
            'general': ['tree'],
          },
          favCount: 5,
        );

        final ranked = LocalRecommendationEngine.rankCandidates(
          [seen, denied, unrelated, relevant],
          profile: profile,
          denylist: const ['banned_tag'],
        );

        expect(ranked.map((e) => e.id).toList(), [102, 103]);
      },
    );

    test('uses lowered cold-start threshold and boosts followed authors', () {
      expect(LocalTagProfile.defaultColdStartThreshold, 10);
      final profile = LocalRecommendationEngine.buildProfile([
        for (int i = 0; i < 10; i++)
          RecommendationSeed(
            postId: i,
            source: RecommendationSignalSource.followed,
            tagsByCategory: const {
              'artist': ['fav_artist'],
              'general': ['wolf'],
            },
          ),
      ]);
      expect(profile.isColdStart, isFalse);
      expect(profile.authorWeights['fav_artist'], greaterThan(0));
    });

    test('topSeedTags excludes artist tags by default and respects limit', () {
      final profile = LocalRecommendationEngine.buildProfile([
        const RecommendationSeed(
          source: RecommendationSignalSource.liked,
          tagsByCategory: {
            'artist': ['followed_artist'],
            'character': ['hero'],
            'species': ['fox'],
          },
        ),
      ], coldStartThreshold: 1);
      expect(profile.topSeedTags(limit: 5), isNot(contains('followed_artist')));
      expect(
        profile.topSeedTags(limit: 5, maxArtistTags: 1),
        contains('followed_artist'),
      );
    });

    test('rankCandidates applies per-page artist cap and extraSeenPostIds', () {
      final profile = LocalRecommendationEngine.buildProfile(
        [
          const RecommendationSeed(
            source: RecommendationSignalSource.followed,
            tagsByCategory: {
              'artist': ['alice'],
              'general': ['wolf'],
            },
          ),
        ],
        extraSeenPostIds: const {202},
        coldStartThreshold: 1,
      );
      final candidates = [
        _makePost(
          id: 201,
          tags: {
            'artist': ['alice'],
            'general': ['wolf'],
          },
        ),
        _makePost(
          id: 202,
          tags: {
            'artist': ['alice'],
            'general': ['wolf'],
          },
        ),
        _makePost(
          id: 203,
          tags: {
            'artist': ['alice'],
            'general': ['wolf'],
          },
        ),
        _makePost(
          id: 204,
          tags: {
            'artist': ['bob'],
            'general': ['wolf'],
          },
        ),
      ];
      final ranked = LocalRecommendationEngine.rankCandidates(
        candidates,
        profile: profile,
        mode: RecommendationMode.explore,
      );
      expect(ranked.map((e) => e.id).toList(), isNot(contains(202)));
      // Explore caps each artist to 1 primary post per page before overflow.
      final firstTwoArtists = ranked
          .take(2)
          .expand((e) => e.tags['artist'] ?? const [])
          .toSet();
      expect(firstTwoArtists, containsAll(['alice', 'bob']));
    });

    test('blendPools interleaves discovery posts according to mode share', () {
      final personal = [for (int i = 1; i <= 4; i++) _makePost(id: i)];
      final discovery = [for (int i = 101; i <= 104; i++) _makePost(id: i)];
      final balanced = LocalRecommendationEngine.blendPools(
        personal: personal,
        discovery: discovery,
        mode: RecommendationMode.balanced,
      );
      final discoveryInFirstFour = balanced
          .take(4)
          .where((p) => p.id >= 100)
          .length;
      expect(discoveryInFirstFour, 2);
    });
  });
}
