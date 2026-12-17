import 'dart:math' as math;

import 'package:e1547/post/post.dart';

/// Origin of a local user-interest signal (Discussion #34).
enum RecommendationSignalSource {
  liked(3),
  followed(2.2),
  favorited(1.6),
  history(0.8);

  const RecommendationSignalSource(this.baseWeight);

  final double baseWeight;
}

/// A single local interaction item used to build the user's tag profile.
class RecommendationSeed {
  const RecommendationSeed({
    required this.source,
    required this.tagsByCategory,
    this.postId,
    this.interactedAt,
  });

  final RecommendationSignalSource source;
  final Map<String, List<String>> tagsByCategory;
  final int? postId;
  final DateTime? interactedAt;
}

/// Weighted local tag profile computed entirely on-device.
class LocalTagProfile {
  const LocalTagProfile({
    required this.tagWeights,
    required this.authorWeights,
    required this.cooccurrence,
    required this.signalCount,
    required this.seenPostIds,
    required this.isColdStart,
  });

  /// Lowered cold-start threshold (inspired by Pixiv/Shaft) so personalized
  /// recommendations engage promptly instead of waiting for 50 interactions.
  static const int defaultColdStartThreshold = 10;

  final Map<String, double> tagWeights;
  final Map<String, double> authorWeights;
  final Map<String, Map<String, double>> cooccurrence;
  final int signalCount;
  final Set<int> seenPostIds;
  final bool isColdStart;

  /// Top-N non-denylisted seed tags for candidate recall (`~tag1 ~tag2 ...`).
  List<String> topSeedTags({int limit = 12}) {
    final List<MapEntry<String, double>> entries = tagWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => e.key).toList();
  }
}

/// Pure on-device recommendation engine (Discussion #34).
///
/// Builds a weighted tag-cooccurrence profile from local likes, follows,
/// favorites, and browsing history, enforces the user's denylist at highest
/// priority (never seeding from or returning blocked items), and falls back
/// to hot/rank sorting during cold start.
class LocalRecommendationEngine {
  static const Map<String, double> _categoryWeights = {
    'artist': 2.0,
    'character': 1.6,
    'species': 1.3,
    'copyright': 1.2,
    'general': 1.0,
    // Skip meta/lore structural tags as primary recommendation drivers.
    'meta': 0.0,
    'lore': 0.0,
  };

  // High-frequency structural tags that carry little personal taste signal.
  static const Set<String> _genericTags = {
    'anthro',
    'feral',
    'male',
    'female',
    'solo',
    'duo',
    'group',
    'clothed',
    'nude',
    'hi_res',
    'absurd_res',
    'digital_media_(artwork)',
    'simple_background',
    'detailed_background',
    'standing',
    'sitting',
    'looking_at_viewer',
    'conditional_dnp',
    'fur',
    'digital_drawing_(artwork)',
    'portrait',
    'full_body',
    'open_mouth',
    'smile',
    'blue_eyes',
    'eyebrows',
    '5_fingers',
    'white_background',
  };

  static Set<String> _extractBlockedTokens(List<String> denylist) {
    final Set<String> blocked = {};
    for (final String rule in denylist) {
      for (final String token in rule.split(RegExp(r'\s+'))) {
        final String clean = token.trim().toLowerCase();
        if (clean.isEmpty || clean.startsWith('-')) continue;
        blocked.add(clean);
      }
    }
    return blocked;
  }

  /// Builds a [LocalTagProfile] from local [seeds], excluding any tags in [denylist].
  static LocalTagProfile buildProfile(
    Iterable<RecommendationSeed> seeds, {
    List<String> denylist = const [],
    int coldStartThreshold = LocalTagProfile.defaultColdStartThreshold,
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final Set<String> blockedTokens = _extractBlockedTokens(denylist);
    final Map<String, double> weights = {};
    final Map<String, double> authorWeights = {};
    final Map<String, Map<String, double>> cooccur = {};
    final Set<int> seenPostIds = {};
    int signalCount = 0;

    for (final RecommendationSeed seed in seeds) {
      signalCount++;
      if (seed.postId != null) {
        seenPostIds.add(seed.postId!);
      }

      double recencyMultiplier = 1;
      if (seed.interactedAt case final DateTime ts) {
        final int days = math.max(0, reference.difference(ts).inDays);
        // Smooth half-life decay (~45 days) so recent taste leads.
        recencyMultiplier = 1.0 / (1.0 + days / 45.0);
      }

      final List<({String tag, double weight})> seedTags = [];
      for (final entry in seed.tagsByCategory.entries) {
        final double catWeight = _categoryWeights[entry.key] ?? 1.0;
        if (catWeight <= 0) continue;
        for (final String rawTag in entry.value) {
          final String tag = rawTag.trim().toLowerCase();
          if (tag.isEmpty || tag.contains(':') || tag.contains(' ')) continue;
          if (blockedTokens.contains(tag)) continue;

          final double genericPenalty = _genericTags.contains(tag) ? 0.2 : 1.0;
          final double w =
              seed.source.baseWeight *
              catWeight *
              genericPenalty *
              recencyMultiplier;
          weights[tag] = (weights[tag] ?? 0) + w;
          if (entry.key == 'artist') {
            authorWeights[tag] = (authorWeights[tag] ?? 0) + w * 1.25;
          }
          seedTags.add((tag: tag, weight: w));
        }
      }

      // Lightweight local co-occurrence graph across top tags of the seed.
      final List<({String tag, double weight})> topLocal = seedTags
          .take(15)
          .toList();
      for (int i = 0; i < topLocal.length; i++) {
        for (int j = i + 1; j < topLocal.length; j++) {
          final String a = topLocal[i].tag;
          final String b = topLocal[j].tag;
          if (a == b) continue;
          final double pairWeight = math.sqrt(
            topLocal[i].weight * topLocal[j].weight,
          );
          (cooccur[a] ??= {})[b] = ((cooccur[a] ??= {})[b] ?? 0) + pairWeight;
          (cooccur[b] ??= {})[a] = ((cooccur[b] ??= {})[a] ?? 0) + pairWeight;
        }
      }
    }

    return LocalTagProfile(
      tagWeights: weights,
      authorWeights: authorWeights,
      cooccurrence: cooccur,
      signalCount: signalCount,
      seenPostIds: seenPostIds,
      isColdStart: signalCount < coldStartThreshold || weights.isEmpty,
    );
  }

  /// Scores and ranks [candidates] against [profile], enforcing [denylist]
  /// with highest priority and applying artist diversity & seen-item penalties.
  static List<Post> rankCandidates(
    Iterable<Post> candidates, {
    required LocalTagProfile profile,
    List<String> denylist = const [],
    bool excludeSeen = true,
  }) {
    final List<({Post post, double score})> scored = [];

    // Compute L2 norm of profile for normalized similarity.
    double profileNormSq = 0;
    for (final double w in profile.tagWeights.values) {
      profileNormSq += w * w;
    }
    final double profileNorm = profileNormSq > 0
        ? math.sqrt(profileNormSq)
        : 1.0;

    for (final Post post in candidates) {
      if (!post.isDisplayable) continue;
      // Highest-priority denylist enforcement.
      if (denylist.isNotEmpty && post.getDeniers(denylist).isNotEmpty) {
        continue;
      }
      if (excludeSeen && profile.seenPostIds.contains(post.id)) {
        continue;
      }

      double dot = 0;
      double cooccurBonus = 0;
      double authorBonus = 0;
      final List<String> postTags = post.allTags
          .map((e) => e.toLowerCase())
          .toList();
      for (final String tag in postTags) {
        final double w = profile.tagWeights[tag] ?? 0;
        if (w > 0) {
          // Mild log damping prevents a single dominant tag from crowding out
          // multi-tag relevance (mirrors Shaft's ProfileManager scoring).
          dot += w * (1.0 / (1.0 + math.log(1 + math.max(0, w)) * 0.2));
        }
        final Map<String, double>? neighbors = profile.cooccurrence[tag];
        if (neighbors != null) {
          for (final String other in postTags) {
            if (other != tag) {
              cooccurBonus += (neighbors[other] ?? 0) * 0.05;
            }
          }
        }
      }
      for (final String artist in post.tags['artist'] ?? const <String>[]) {
        final double aw = profile.authorWeights[artist.toLowerCase()] ?? 0;
        if (aw > 0) authorBonus += math.log(1 + aw) * 0.4;
      }

      final double tagSim = dot / profileNorm;
      final double affinity = tagSim + authorBonus + cooccurBonus;
      // Shaft-style quality floor: only penalize low-affinity candidates,
      // letting high-affinity niche artworks surface freely.
      if (affinity < 0.35 && post.favCount < 5 && post.score < 3) {
        continue;
      }
      final double popPrior = math.log(1 + math.max(0, post.favCount)) * 0.15;
      final double total = affinity + popPrior;
      scored.add((post: post, score: total));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));

    // Apply mild artist diversity penalty so one artist does not dominate a page.
    final Map<String, int> artistHits = {};
    final List<({Post post, double score})> diversified = [];
    for (final item in scored) {
      final List<String> artists = item.post.tags['artist'] ?? const [];
      double penalty = 0;
      for (final String artist in artists) {
        final int hits = artistHits[artist] ?? 0;
        penalty += hits * 0.35;
        artistHits[artist] = hits + 1;
      }
      diversified.add((post: item.post, score: item.score - penalty));
    }
    diversified.sort((a, b) => b.score.compareTo(a.score));

    return diversified.map((e) => e.post).toList();
  }
}
