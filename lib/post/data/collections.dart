import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:notified_preferences/notified_preferences.dart';

/// A local user-defined collection grouping posts by purpose (issue #56).
class PostCollection {
  const PostCollection({
    required this.id,
    required this.name,
    required this.postIds,
    required this.createdAt,
    this.lastPostId,
  });

  final String id;
  final String name;
  final List<int> postIds;
  final DateTime createdAt;

  /// Optional last-viewed post id inside [postIds] for resuming reading (issue #67).
  final int? lastPostId;

  PostCollection copyWith({
    String? name,
    List<int>? postIds,
    int? lastPostId,
    bool clearLastPostId = false,
  }) => PostCollection(
    id: id,
    name: name ?? this.name,
    postIds: postIds ?? this.postIds,
    createdAt: createdAt,
    lastPostId: clearLastPostId ? null : (lastPostId ?? this.lastPostId),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'postIds': postIds,
    'createdAt': createdAt.toIso8601String(),
    if (lastPostId != null) 'lastPostId': lastPostId,
  };

  static PostCollection? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id']?.toString() ?? '';
    final name = json['name']?.toString().trim() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    final rawIds = json['postIds'];
    final postIds = <int>[];
    if (rawIds is List) {
      for (final item in rawIds) {
        final parsed = item is int ? item : int.tryParse(item.toString());
        if (parsed != null && !postIds.contains(parsed)) {
          postIds.add(parsed);
        }
      }
    }
    final rawLastPostId = json['lastPostId'];
    final int? parsedLastPostId = rawLastPostId is int
        ? rawLastPostId
        : (rawLastPostId == null
              ? null
              : int.tryParse(rawLastPostId.toString()));
    final int? lastPostId =
        parsedLastPostId != null && postIds.contains(parsedLastPostId)
        ? parsedLastPostId
        : null;
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    return PostCollection(
      id: id,
      name: name,
      postIds: postIds,
      createdAt: createdAt,
      lastPostId: lastPostId,
    );
  }
}

/// Persists local post collections in [SharedPreferences] (issue #56).
class PostCollectionStore extends ChangeNotifier {
  PostCollectionStore(this._preferences) {
    _load();
  }

  /// Returns a shared [PostCollectionStore] bound to [preferences].
  factory PostCollectionStore.forPreferences(SharedPreferences preferences) =>
      _instances[preferences] ??= PostCollectionStore(preferences);

  static const String storageKey = 'postCollections';

  static final Expando<PostCollectionStore> _instances =
      Expando<PostCollectionStore>();

  final SharedPreferences _preferences;
  final List<PostCollection> _collections = [];

  List<PostCollection> get all => List.unmodifiable(_collections);

  PostCollection? byId(String id) {
    for (final c in _collections) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<PostCollection> collectionsContaining(int postId) => [
    for (final c in _collections)
      if (c.postIds.contains(postId)) c,
  ];

  void _load() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        final parsed = PostCollection.fromJson(item);
        if (parsed != null) _collections.add(parsed);
      }
    } on Object {
      // Ignore malformed payload.
    }
  }

  Future<PostCollection> createCollection(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        name,
        'name',
        'Collection name cannot be empty',
      );
    }
    final now = DateTime.now();
    final collection = PostCollection(
      id: '${now.microsecondsSinceEpoch}_${_collections.length}',
      name: trimmed,
      postIds: const [],
      createdAt: now,
    );
    _collections.add(collection);
    notifyListeners();
    await _persist();
    return collection;
  }

  Future<void> renameCollection(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final idx = _collections.indexWhere((c) => c.id == id);
    if (idx == -1 || _collections[idx].name == trimmed) return;
    _collections[idx] = _collections[idx].copyWith(name: trimmed);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteCollection(String id) async {
    final before = _collections.length;
    _collections.removeWhere((c) => c.id == id);
    if (_collections.length == before) return;
    notifyListeners();
    await _persist();
  }

  Future<void> addPosts(String id, Iterable<int> postIds) async {
    final idx = _collections.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final current = _collections[idx];
    final next = List<int>.from(current.postIds);
    var changed = false;
    for (final postId in postIds) {
      if (!next.contains(postId)) {
        next.add(postId);
        changed = true;
      }
    }
    if (!changed) return;
    _collections[idx] = current.copyWith(postIds: next);
    notifyListeners();
    await _persist();
  }

  Future<void> removePost(String id, int postId) async {
    final idx = _collections.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final current = _collections[idx];
    if (!current.postIds.contains(postId)) return;
    _collections[idx] = current.copyWith(
      postIds: current.postIds.where((e) => e != postId).toList(),
      clearLastPostId: current.lastPostId == postId,
    );
    notifyListeners();
    await _persist();
  }

  /// Returns the saved reading index inside [collection], or `0` if none is valid.
  int resumeIndexFor(PostCollection collection) {
    final int? lastId = collection.lastPostId;
    if (lastId == null) return 0;
    final int idx = collection.postIds.indexOf(lastId);
    return idx >= 0 ? idx : 0;
  }

  /// Persists the last-viewed post id for [id] so reading can resume (issue #67).
  Future<void> setLastPostId(String id, int? postId) async {
    final idx = _collections.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final current = _collections[idx];
    if (postId != null && !current.postIds.contains(postId)) return;
    if (current.lastPostId == postId) return;
    _collections[idx] = current.copyWith(
      lastPostId: postId,
      clearLastPostId: postId == null,
    );
    notifyListeners();
    await _persist();
  }

  Future<void> togglePost(String id, int postId) async {
    final c = byId(id);
    if (c == null) return;
    if (c.postIds.contains(postId)) {
      await removePost(id, postId);
    } else {
      await addPosts(id, [postId]);
    }
  }

  Future<void> _persist() async {
    final encoded = jsonEncode([for (final c in _collections) c.toJson()]);
    await _preferences.setString(storageKey, encoded);
  }
}
