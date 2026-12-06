import 'dart:async';

import 'package:e1547/query/query.dart';
import 'package:flutter/foundation.dart';

import 'package:e1547/translation/translation.dart';

/// The page-level orchestrator of a translation.
///
/// It holds the texts the pages register, drops the ones that need no
/// translation, serves the rest from the cache, sends the remainder to
/// the engine, and writes the answers back. It lives above the
/// navigator, so it outlives every route: a page registers the texts
/// it shows and reads the answers back, and the same controller
/// answers for every route.
class TranslationController extends ChangeNotifier {
  TranslationController({
    required this.service,
    required this.repository,
    required this.targetLanguage,
  });

  /// The engine. Mutable: the user picks the engine in the settings, and
  /// the controller was built long before that.
  TranslationService service;

  /// Where the fetched translations are kept.
  final TranslationRepository repository;

  /// The language the texts are translated into. Mutable: the app
  /// language can change while the controller lives.
  String targetLanguage;

  bool _enabled = false;
  bool _translating = false;
  String? _error;
  final Set<String> _texts = {};
  final Map<String, String> _translations = {};

  /// Whether the translation is on.
  bool get enabled => _enabled;

  /// True while a request is in flight.
  bool get translating => _translating;

  /// True once at least one translation is in.
  bool get hasTranslations => _translations.isNotEmpty;

  /// The message of the last failure, or null.
  String? get error => _error;

  /// The texts the pages registered.
  List<String> get texts => _texts.toList();

  /// The translation of [source], or null.
  String? translated(String source) => _translations[source];

  /// Registers the [texts].
  ///
  /// Sends nothing while the translation is off; while it is on, the
  /// new texts are translated as well. Registering never notifies:
  /// the pages register their texts while they build, and a
  /// notification during a build marks the scope dirty while it is
  /// building, which flutter rejects. The request for the new texts
  /// therefore leaves on the next turn of the event loop.
  Future<void> addTexts(Iterable<String> texts) async {
    final fresh = <String>[];
    for (final text in texts) {
      if (text.isNotEmpty && _texts.add(text)) fresh.add(text);
    }
    if (fresh.isEmpty || !_enabled) return;
    unawaited(
      Future<void>(() => translateAll(fresh)),
    );
  }

  /// Translates the [texts] that need it.
  ///
  /// Skips the empty texts, the ones already translated and the ones
  /// already in the target language; reads the rest from the cache; and
  /// sends the remainder in batches.
  Future<void> translateAll(Iterable<String> texts) async {
    final pending = <String>[];
    for (final text in texts) {
      if (text.isEmpty || _translations.containsKey(text)) continue;
      if (!needsTranslation(text, targetLanguage: targetLanguage)) continue;
      pending.add(text);
    }
    if (pending.isEmpty) return;
    _translating = true;
    _error = null;
    notifyListeners();
    try {
      final remaining = <String>[];
      for (final text in pending) {
        final cached = await repository.get(
          service.id,
          targetLanguage,
          text,
        );
        if (cached != null) {
          _translations[text] = cached;
        } else {
          remaining.add(text);
        }
      }
      if (remaining.isNotEmpty) {
        // Each text is protected on its own, because the protector's
        // placeholder map holds one text at a time, and each answer is
        // restored with the protector that made its own text.
        final protectors = <String, MarkupProtector>{};
        final protected = <String>[];
        for (final text in remaining) {
          final protector = MarkupProtector();
          protected.add(protector.protect(text));
          protectors[text] = protector;
        }
        var offset = 0;
        for (final batch in planBatches(protected, service)) {
          try {
            final result = await service.translate(
              TranslationRequest(
                texts: batch.texts,
                targetLanguage: targetLanguage,
              ),
            );
            if (result.texts.length != batch.texts.length) {
              throw const TranslationException(
                'the engine sent a different number of answers',
              );
            }
            for (var i = 0; i < batch.texts.length; i++) {
              final source = remaining[offset + i];
              final restored = protectors[source]!.restore(result.texts[i]);
              _translations[source] = restored;
              await repository.put(
                service.id,
                targetLanguage,
                source,
                restored,
              );
            }
          } on TranslationException catch (error) {
            _error = error.message;
            // The run continues with the next batch; the offset moves
            // past the failed batch either way, so the answers of the
            // next one land on their own texts.
          }
          offset += batch.texts.length;
        }
      }
    } finally {
      _translating = false;
      notifyListeners();
    }
  }

  /// Turns the translation on and runs the registered texts.
  void enable() {
    if (_enabled) return;
    _enabled = true;
    _error = null;
    unawaited(translateAll(_texts.toList()));
  }

  /// Turns the translation off and drops the translations.
  void disable() {
    if (!_enabled && _translations.isEmpty) return;
    _enabled = false;
    _translations.clear();
    _error = null;
    notifyListeners();
  }

  /// Follows an app language change.
  ///
  /// The translations held belong to the old language, so they go.
  void setTargetLanguage(String language) {
    if (language == targetLanguage) return;
    targetLanguage = language;
    _translations.clear();
    if (_enabled) unawaited(translateAll(_texts.toList()));
  }

  /// Follows an engine change.
  ///
  /// The translations held belong to the old engine's cache key, so
  /// they go.
  void setService(TranslationService newService) {
    service = newService;
    _translations.clear();
    if (_enabled) unawaited(translateAll(_texts.toList()));
  }
}
