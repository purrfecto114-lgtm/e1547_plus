import 'dart:async';

import 'package:e1547/logs/logs.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final Logger _logger = Logger('SecureSettings');

/// A [ValueNotifier] backed by the platform's secure storage.
///
/// The translation API key used to live in shared preferences, which are
/// plain files in the app sandbox — readable by anything that can read
/// the sandbox, and users tend to reuse valuable keys across services.
/// Keystore/Keychain storage keeps the same string for the app while
/// making that extraction surface smaller.
///
/// Writes fire the notifier immediately and flush to secure storage in
/// the background; reads at boot pull the stored value before the first
/// listener ever sees the notifier. On platforms where secure storage is
/// unavailable (tests, some desktops), every operation degrades to an
/// in-memory value so the translation settings keep working.
class SecureStringSetting extends ValueNotifier<String?> {
  SecureStringSetting({
    required String key,
    String? initialValue,
    FlutterSecureStorage? storage,
  }) : _key = key,
       _storage = storage ?? const FlutterSecureStorage(),
       super(initialValue) {
    _load();
  }

  final String _key;
  final FlutterSecureStorage _storage;

  bool _loaded = false;
  bool _hasPendingWrite = false;
  String? _pendingValue;

  /// Completes once the initial value arrived from secure storage (or
  /// its absence was established). Tests await this before asserting.
  @visibleForTesting
  final Completer<void> loaded = Completer<void>();

  Future<void> _load() async {
    try {
      final stored = await _storage.read(key: _key);
      // A write that raced the load wins: only apply the stored value
      // when nothing was set in the meantime - and that includes a
      // clear, whose pending null write must not be revived here by the
      // stored value from the previous boot.
      if (!_loaded && value == null && !_hasPendingWrite) {
        value = stored;
      }
    } on Object catch (e, s) {
      // Unavailable storage degrades to the in-memory value. Only the
      // setting's name is logged: its value is the secret itself.
      _logger.warn('Secure setting load failed', {'setting': _key}, e, s);
    } finally {
      _loaded = true;
      // A write that raced the load never reached the storage: the
      // setter skips persisting until the load settles. Flushing it
      // here keeps a racing clear from being revived by the stored
      // value on the next boot.
      if (_hasPendingWrite) {
        _hasPendingWrite = false;
        final pending = _pendingValue;
        _pendingValue = null;
        unawaited(_persist(pending));
      }
      if (!loaded.isCompleted) loaded.complete();
    }
  }

  @override
  set value(String? newValue) {
    super.value = newValue;
    if (!_loaded) {
      // Remember the racing write so it can be flushed once the load
      // settles; the stored value read later must not win over it.
      _hasPendingWrite = true;
      _pendingValue = newValue;
      return;
    }
    unawaited(_persist(newValue));
  }

  Future<void> _persist(String? newValue) async {
    try {
      if (newValue == null || newValue.isEmpty) {
        await _storage.delete(key: _key);
      } else {
        await _storage.write(key: _key, value: newValue);
      }
    } on Object catch (e, s) {
      // A failed flush keeps the in-memory value; the next write or the
      // next boot retries. The translation settings keep working when
      // secure storage misbehaves; the log names the setting, never
      // its value.
      _logger.warn('Secure setting persist failed', {'setting': _key}, e, s);
    }
  }

  /// The marker the preference migration stamps once the copy ran.
  static const String migrationMarker =
      'translationApiKeyMigratedToSecureStorage';
}
