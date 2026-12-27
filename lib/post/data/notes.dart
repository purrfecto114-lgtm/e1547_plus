import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:notified_preferences/notified_preferences.dart';

/// Persists per-post user notes locally in [SharedPreferences] (issue #55).
///
/// Mirrors the lightweight store pattern used by `VideoProgressStore` so notes
/// remain zero-codegen and work across all accounts on the device.
class PostNoteStore extends ChangeNotifier {
  PostNoteStore(this._preferences) {
    _load();
  }

  /// Returns a shared [PostNoteStore] bound to [preferences].
  factory PostNoteStore.forPreferences(SharedPreferences preferences) =>
      _instances[preferences] ??= PostNoteStore(preferences);

  static const String storageKey = 'postNotes';

  static final Expando<PostNoteStore> _instances = Expando<PostNoteStore>();

  final SharedPreferences _preferences;
  final Map<int, String> _notes = {};

  Map<int, String> get all => Map.unmodifiable(_notes);

  String? noteFor(int postId) => _notes[postId];

  bool hasNote(int postId) => _notes.containsKey(postId);

  void _load() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      decoded.forEach((key, value) {
        final id = int.tryParse(key.toString());
        final text = value is String ? value.trim() : '';
        if (id != null && text.isNotEmpty) {
          _notes[id] = text;
        }
      });
    } on Object {
      // Ignore malformed legacy payload.
    }
  }

  Future<void> setNote(int postId, String? note) async {
    final trimmed = note?.trim() ?? '';
    final previous = _notes[postId];
    if (trimmed.isEmpty) {
      if (previous == null) return;
      _notes.remove(postId);
    } else {
      if (previous == trimmed) return;
      _notes[postId] = trimmed;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final encoded = jsonEncode({
      for (final entry in _notes.entries) entry.key.toString(): entry.value,
    });
    await _preferences.setString(storageKey, encoded);
  }
}
