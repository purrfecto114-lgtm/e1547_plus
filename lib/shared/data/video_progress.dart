import 'dart:collection';
import 'dart:convert';

import 'package:e1547/logs/logs.dart';
import 'package:notified_preferences/notified_preferences.dart';

final Logger _logger = Logger('Shared');

/// A persisted playback position for a single video post.
class VideoProgressEntry {
  const VideoProgressEntry({
    required this.postId,
    required this.position,
    required this.duration,
    required this.updatedAt,
  });

  factory VideoProgressEntry.fromJson(int postId, Map<String, dynamic> json) {
    return VideoProgressEntry(
      postId: postId,
      position: Duration(milliseconds: (json['p'] as num?)?.toInt() ?? 0),
      duration: Duration(milliseconds: (json['d'] as num?)?.toInt() ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['t'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  final int postId;
  final Duration position;
  final Duration duration;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'p': position.inMilliseconds,
    'd': duration.inMilliseconds,
    't': updatedAt.millisecondsSinceEpoch,
  };
}

/// Persists per-post video playback positions in [SharedPreferences] so
/// users can resume long videos where they left off (issue #46).
///
/// Entries are bounded by [maxEntries] using LRU eviction to keep preference
/// storage and memory usage minimal on low-memory devices.
class VideoProgressStore {
  VideoProgressStore(this._preferences, {this.maxEntries = 200}) {
    _load();
  }

  static const String storageKey = 'videoPlaybackProgress';
  static const Duration minSavePosition = Duration(seconds: 3);
  static const Duration completionMargin = Duration(seconds: 3);

  final SharedPreferences _preferences;
  final int maxEntries;

  // Ordered from oldest to most recently updated for O(1) LRU eviction.
  final LinkedHashMap<int, VideoProgressEntry> _entries = LinkedHashMap();

  void _load() {
    final String? raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final List<VideoProgressEntry> loaded = [];
      for (final entry in decoded.entries) {
        final int? postId = int.tryParse(entry.key);
        final Object? value = entry.value;
        if (postId == null || value is! Map<String, dynamic>) continue;
        loaded.add(VideoProgressEntry.fromJson(postId, value));
      }
      loaded.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
      for (final item in loaded) {
        _entries[item.postId] = item;
      }
      while (_entries.length > maxEntries) {
        _entries.remove(_entries.keys.first);
      }
    } on Object catch (e, s) {
      // Ignore corrupt preference data rather than crashing startup.
      _logger.warn('Video progress discarded', null, e, s);
    }
  }

  Future<void> _persist() async {
    final Map<String, dynamic> payload = {
      for (final entry in _entries.entries)
        entry.key.toString(): entry.value.toJson(),
    };
    await _preferences.setString(storageKey, jsonEncode(payload));
  }

  /// Whether [position] within [duration] counts as finished playback.
  static bool isCompleted(Duration position, Duration duration) {
    if (duration <= Duration.zero) return false;
    if (position >= duration - completionMargin) return true;
    if (duration > const Duration(seconds: 10) &&
        position.inMilliseconds / duration.inMilliseconds >= 0.95) {
      return true;
    }
    return false;
  }

  /// Returns the saved resume position for [postId], or null when none exists
  /// or the position is too close to the start/end to be worth resuming.
  Duration? get(int postId) {
    final VideoProgressEntry? entry = _entries[postId];
    if (entry == null) return null;
    if (entry.position < minSavePosition) return null;
    if (isCompleted(entry.position, entry.duration)) return null;
    return entry.position;
  }

  /// Saves [position] for [postId], or clears any saved entry when playback
  /// has reached the end. Positions below [minSavePosition] are ignored.
  Future<void> save(
    int postId, {
    required Duration position,
    required Duration duration,
    DateTime? now,
  }) async {
    if (isCompleted(position, duration)) {
      if (_entries.remove(postId) != null) {
        await _persist();
      }
      return;
    }
    if (position < minSavePosition) return;

    _entries.remove(postId);
    _entries[postId] = VideoProgressEntry(
      postId: postId,
      position: position,
      duration: duration,
      updatedAt: now ?? DateTime.now(),
    );
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    await _persist();
  }

  Future<void> clear(int postId) async {
    if (_entries.remove(postId) != null) {
      await _persist();
    }
  }

  Future<void> clearAll() async {
    if (_entries.isEmpty) return;
    _entries.clear();
    await _preferences.remove(storageKey);
  }
}
