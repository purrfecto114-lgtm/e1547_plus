import 'dart:math' as math;

import 'package:e1547/post/post.dart';

/// Origin of a local user-interest signal (Discussion #34).
enum RecommendationSignalSource {
  liked(3),
  followed(1.8),
  favorited(1.6),
  history(0.8);

  const RecommendationSignalSource(this.baseWeight);

  final double baseWeight;
}

/// Controls the balance between familiar taste and discovering new artists
/// on the recommended Home feed.
enum RecommendationMode {
  /// ~70% familiar taste, gentle diversity decay, allows up to 4 posts per
  /// artist per page.
  focused(
    authorBonusScale: 0.16,
    authorDecayFactor: 0.7,
    authorDecayFloor: 0.35,
    discoveryLimit: 10,
    maxArtistSeedTags: 3,
    targetDiscoveryShare: 0.3,
    maxPostsPerArtistPerPage: 4,
  ),

  /// ~50/50 balance inspired by X/Instagram feed diversity defaults.
  balanced(
    authorBonusScale: 0.08,
    authorDecayFactor: 0.5,
    authorDecayFloor: 0.25,
    discoveryLimit: 25,
    maxArtistSeedTags: 0,
    targetDiscoveryShare: 0.5,
    maxPostsPerArtistPerPage: 2,
  ),

  /// ~70% discovery of unfollowed artists, strong diversity decay, max 1 post
  /// per artist per page before overflow.
  explore(
    authorBonusScale: 0.03,
    authorDecayFactor: 0.4,
    authorDecayFloor: 0.2,
    discoveryLimit: 40,
    maxArtistSeedTags: 0,
    targetDiscoveryShare: 0.7,
    maxPostsPerArtistPerPage: 1,
  );

  const RecommendationMode({
    required this.authorBonusScale,
    required this.authorDecayFactor,
    required this.authorDecayFloor,
    required this.discoveryLimit,
    required this.maxArtistSeedTags,
    required this.targetDiscoveryShare,
    required this.maxPostsPerArtistPerPage,
  });

  final double authorBonusScale;
  final double authorDecayFactor;
  final double authorDecayFloor;
  final int discoveryLimit;
  final int maxArtistSeedTags;
  final double targetDiscoveryShare;
  final int maxPostsPerArtistPerPage;

  static RecommendationMode fromName(String? value) {
    return RecommendationMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => RecommendationMode.balanced,
    );
  }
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
  ///
  /// Limits or excludes artist tags via [maxArtistTags] so recall pulls
  /// thematically similar works from new artists instead of only followed ones.
  List<String> topSeedTags({int limit = 12, int maxArtistTags = 0}) {
    final List<MapEntry<String, double>> entries = tagWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final List<String> result = [];
    int artistCount = 0;
    for (final entry in entries) {
      if (result.length >= limit) break;
      final bool isArtist = authorWeights.containsKey(entry.key);
      if (isArtist) {
        if (artistCount >= maxArtistTags) continue;
        artistCount++;
      }
      result.add(entry.key);
    }
    return result;
  }
}

/// Pure on-device recommendation engine (Discussion #34).
///
/// Builds a weighted tag-cooccurrence profile from local likes, follows,
/// favorites, and browsing history, enforces the user's denylist at highest
/// priority (never seeding from or returning blocked items), balances
/// familiarity vs. discovery via [RecommendationMode], and falls back to
/// hot/rank sorting during cold start.
class LocalRecommendationEngine {
  static const Map<String, double> _categoryWeights = {
    'artist': 1.0,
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
    Set<int> extraSeenPostIds = const {},
    int coldStartThreshold = LocalTagProfile.defaultColdStartThreshold,
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final Set<String> blockedTokens = _extractBlockedTokens(denylist);
    final Map<String, double> weights = {};
    final Map<String, double> authorWeights = {};
    final Map<String, Map<String, double>> cooccur = {};
    final Set<int> seenPostIds = Set<int>.from(extraSeenPostIds);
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
            authorWeights[tag] =
                (authorWeights[tag] ?? 0) +
                seed.source.baseWeight * recencyMultiplier;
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
  /// with highest priority and applying exponential author diversity decay
  /// and per-page capping according to [mode].
  static List<Post> rankCandidates(
    Iterable<Post> candidates, {
    required LocalTagProfile profile,
    List<String> denylist = const [],
    bool excludeSeen = true,
    RecommendationMode mode = RecommendationMode.balanced,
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
        if (aw > 0) {
          authorBonus += math.log(1 + aw) * mode.authorBonusScale;
        }
      }
      // Cap author bonus so followed creators never drown out tag relevance.
      authorBonus = math.min(authorBonus, mode.authorBonusScale * 3.0);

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

    // Exponential author diversity decay (modeled after X's listwise rescorer).
    final Map<String, int> artistHits = {};
    final List<({Post post, double score})> diversified = [];
    for (final item in scored) {
      final List<String> artists = item.post.tags['artist'] ?? const [];
      double multiplier = 1;
      for (final String artist in artists) {
        final String key = artist.toLowerCase();
        final int hits = artistHits[key] ?? 0;
        final double decay = math.max(
          mode.authorDecayFloor,
          math.pow(mode.authorDecayFactor, hits).toDouble(),
        );
        multiplier = math.min(multiplier, decay);
        artistHits[key] = hits + 1;
      }
      diversified.add((post: item.post, score: item.score * multiplier));
    }
    diversified.sort((a, b) => b.score.compareTo(a.score));

    return _applyArtistPageCap(diversified.map((e) => e.post).toList(), mode);
  }

  /// Applies the mode's soft per-page artist cap: the first
  /// [RecommendationMode.maxPostsPerArtistPerPage] posts of each artist keep
  /// their position, extras are deferred behind the capped ones.
  static List<Post> _applyArtistPageCap(
    List<Post> posts,
    RecommendationMode mode,
  ) {
    final Map<String, int> pageCounts = {};
    final List<Post> primary = [];
    final List<Post> overflow = [];
    for (final Post post in posts) {
      final List<String> artists = post.tags['artist'] ?? const [];
      final bool exceedsCap = artists.any(
        (artist) =>
            (pageCounts[artist.toLowerCase()] ?? 0) >=
            mode.maxPostsPerArtistPerPage,
      );
      if (exceedsCap) {
        overflow.add(post);
      } else {
        primary.add(post);
        for (final String artist in artists) {
          final String key = artist.toLowerCase();
          pageCounts[key] = (pageCounts[key] ?? 0) + 1;
        }
      }
    }
    return [...primary, ...overflow];
  }

  /// Interleaves ranked [personal] and [discovery] pools according to
  /// the mode's target discovery share so discovery posts are not
  /// starved by personalized affinity scores.
  static List<Post> blendPools({
    required List<Post> personal,
    required List<Post> discovery,
    required RecommendationMode mode,
  }) {
    final List<Post> result = [];
    final Set<int> emitted = {};
    int pIdx = 0;
    int dIdx = 0;
    int discoveryCount = 0;

    while (pIdx < personal.length || dIdx < discovery.length) {
      final int totalEmitted = result.length;
      final double currentShare = totalEmitted == 0
          ? 0
          : discoveryCount / totalEmitted;
      final bool wantDiscovery =
          dIdx < discovery.length &&
          (pIdx >= personal.length || currentShare < mode.targetDiscoveryShare);

      if (wantDiscovery) {
        final Post candidate = discovery[dIdx++];
        if (emitted.add(candidate.id)) {
          result.add(candidate);
          discoveryCount++;
        }
      } else if (pIdx < personal.length) {
        final Post candidate = personal[pIdx++];
        if (emitted.add(candidate.id)) {
          result.add(candidate);
        }
      }
    }

    // The cap must hold over the blended page, not just each pool alone:
    // discovery posts by an artist already capped in the personal pool
    // defer behind the diverse ones too.
    return _applyArtistPageCap(result, mode);
  }
}
