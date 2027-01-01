import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/foundation.dart';

/// The page-level orchestrator of a translation.
///
/// It holds the texts the pages register, drops the ones that need no
/// translation, serves the rest from the cache, sends the remainder to
/// the engine, and writes the answers back. It lives above the
/// navigator, so it outlives every route: a page registers the texts
/// it shows and reads the answers back, and the same controller
/// answers for every route.
/// The controller's own default: every part translates until the
/// settings say otherwise.
bool _allCategories(TranslationCategory category) => true;

/// The name of a DText tag, without its brackets or its value: where a
/// `[url=...]` tag points stays out of the log.
String _tagName(String tag) {
  final body = tag.substring(1, tag.length - 1);
  final equals = body.indexOf('=');
  return equals == -1 ? body : body.substring(0, equals);
}

class TranslationController extends ChangeNotifier {
  TranslationController({
    required this.service,
    required this.repository,
    required this.targetLanguage,
    this.categoryEnabledByDefault = _allCategories,
    this.cacheLimit = defaultTranslationCacheLimit,
  });

  static final Logger _logger = Logger('Translation');

  /// The engine. Mutable: the user picks the engine in the settings, and
  /// the controller was built long before that.
  TranslationService service;

  /// Where the fetched translations are kept.
  final TranslationRepository repository;

  /// The language the texts are translated into. Mutable: the app
  /// language can change while the controller lives.
  String targetLanguage;

  bool _enabled = false;
  final Map<int, int> _runsByEpoch = {};
  Object? _error;

  /// Whether the texts of a category translate while the global
  /// switch is on.
  ///
  /// The settings own these: they are the defaults every page starts
  /// from, and a part turned off there stays off wherever a page has
  /// no override of its own. The controller reads them through a
  /// lookup so the settings stay out of this class's constructor.
  TranslationCategoryLookup categoryEnabledByDefault = _allCategories;

  /// The run counter: every configuration change (the switch, the
  /// language, the engine) retires the runs that were in flight when
  /// it happened, so a late answer never lands on the screen under a
  /// configuration that never asked for it.
  int _epoch = 0;

  /// How many times an engine or language change wiped the held
  /// translations.
  ///
  /// A page that translates on its own keeps its texts to itself —
  /// the controller's own refetch cannot reach them — so it needs to
  /// know when the answers it is showing were invalidated: the
  /// counter names the wipes, and the page re-runs its own texts on
  /// the next one (issue #52: an engine switch left a self-
  /// translated page on its originals with its switch still on).
  int _invalidations = 0;

  /// The latest invalidation the pages can see.
  int get invalidations => _invalidations;

  /// The tokens of the runs in flight, by their epoch.
  ///
  /// A retired run stops walking its batches on its own, but the
  /// request already handed to the engine keeps its connection, its
  /// quota window and the reader's data plan open until it answers or
  /// times out. Cancelling the token stops the request itself — that
  /// is what the reader who flipped the switch actually wanted.
  final Map<int, List<CancelToken>> _tokensByEpoch = {};

  final Set<String> _texts = {};

  /// The live page leases, by the text they hold. A text with no
  /// lease entry is registered for good — the widgets outside a page
  /// scope have no owner that could release them.
  final Map<String, int> _leaseCounts = {};

  /// How many answers may be held at once; the least recently read
  /// answer leaves first.
  final int cacheLimit;
  final LinkedHashMap<String, String> _translations = LinkedHashMap();

  /// The texts waiting for the coalescing window to close.
  ///
  /// A page registers its texts one widget at a time — every label
  /// and every comment its own call — and a run per call would spend
  /// one request per text on engines that batch. The window collects
  /// the frame's builds — they all run before the microtask that
  /// closes it — and leaves as one run, so the batcher sees the whole
  /// page and the engine answers it in as few requests as its limits
  /// allow. A microtask, not a timer: it rides the same turn of the
  /// event loop the builds did, and a test's frame pump settles it
  /// with nothing pending behind it.
  final Set<String> _pendingRegistration = {};
  bool _registrationScheduled = false;
  bool _disposed = false;

  /// The texts a run in flight is already asking about. Each reservation
  /// belongs to the run epoch that created it, so a retired run cannot clear
  /// a same-text reservation created by the new engine.
  final Map<String, int> _inFlight = {};

  /// Whether the translation is on.
  bool get enabled => _enabled;

  /// True while at least one request is in flight.
  ///
  /// Counted, not flagged: two runs may overlap — a page's own toggle
  /// beside the global switch — and the state may not drop with the
  /// first answer.
  bool get translating => (_runsByEpoch[_epoch] ?? 0) > 0;

  /// True once at least one translation is in.
  bool get hasTranslations => _translations.isNotEmpty;

  /// The categories whose texts the pages show translated under the
  /// global switch, as the settings have them.
  Iterable<TranslationCategory> get defaultEnabledCategories =>
      TranslationCategory.values.where(categoryEnabledByDefault);

  /// The message of the last failure, or null.
  String? get error => _error?.toString();

  /// The failure itself, not just its words: the quota refusal rides a
  /// flag the notice reads to speak the reader's language, and a
  /// string alone would leave the flag behind.
  Object? get errorException => _error;

  /// The texts the pages registered.
  List<String> get texts => _texts.toList();

  void _retain(String text) {
    _leaseCounts[text] = (_leaseCounts[text] ?? 0) + 1;
  }

  void _release(String text) {
    final count = (_leaseCounts[text] ?? 0) - 1;
    if (count > 0) {
      _leaseCounts[text] = count;
      return;
    }
    _leaseCounts.remove(text);
    // The answers stay: a page that comes back shows them without
    // paying the engine again, until the cache cap evicts them.
    _texts.remove(text);
  }

  /// Test-only state injection for the verdict tables.
  @visibleForTesting
  void debugSetEnabled(bool value) {
    _enabled = value;
    notifyListeners();
  }

  /// The translation of [source], or null.
  ///
  /// A read refreshes the answer's place in the cache: what the page
  /// keeps showing stays, and what nobody looked at goes first.
  String? translated(String source) {
    final answer = _translations[source];
    if (answer != null) {
      _translations.remove(source);
      _translations[source] = answer;
    }
    return answer;
  }

  /// Holds an answer under the cache's own ceiling.
  void _remember(String source, String answer) {
    _translations.remove(source);
    _translations[source] = answer;
    while (_translations.length > cacheLimit) {
      _translations.remove(_translations.keys.first);
    }
  }

  /// Registers the [texts].
  ///
  /// Sends nothing while the translation is off; while it is on, the
  /// new texts are translated as well. Registering never notifies:
  /// the pages register their texts while they build, and a
  /// notification during a build marks the scope dirty while it is
  /// building, which flutter rejects. The request for the new texts
  /// therefore leaves on the next turn of the event loop.
  ///
  /// A page passes its [lease]: when the page goes away, the lease
  /// releases the texts it holds and the registry keeps only what
  /// other live pages or the owner-less widgets still show.
  Future<void> addTexts(
    Iterable<String> texts, {
    TranslationLease? lease,
  }) async {
    final fresh = <String>[];
    for (final text in texts) {
      if (text.isNotEmpty && _texts.add(text)) fresh.add(text);
    }
    // The lease holds every text of this call, fresh or not: a text
    // another lease already registered is still new to this one, and
    // a page must not lose its hold because a sibling page came
    // first.
    lease?.retain([
      for (final text in texts)
        if (text.isNotEmpty) text,
    ]);
    if (fresh.isEmpty) return;
    if (!_enabled) return;
    // The fresh texts wait for the frame's builds to finish: the
    // siblings still building join them, and the one run that follows
    // carries them all. A widget that asks again before the window
    // closes adds nothing — its text is already waiting.
    _pendingRegistration.addAll(fresh);
    if (!_registrationScheduled) {
      _registrationScheduled = true;
      scheduleMicrotask(_flushRegistration);
    }
  }

  /// Sends the texts the window collected, as one run.
  void _flushRegistration() {
    _registrationScheduled = false;
    // A microtask outlives the controller's own dispose — the last
    // registration of a page being torn down — and a run from a dead
    // controller would only crash into its own corpse.
    if (_disposed) return;
    if (!_enabled) {
      _pendingRegistration.clear();
      return;
    }
    if (_pendingRegistration.isEmpty) return;
    final texts = _pendingRegistration.toList();
    _pendingRegistration.clear();
    unawaited(translateAll(texts));
  }

  /// Translates the [texts] that need it.
  ///
  /// Skips the empty texts, the ones already translated and the ones
  /// already in the target language; reads the rest from the cache; and
  /// sends the remainder in batches.
  Future<void> translateAll(Iterable<String> texts) async {
    final pending = <String>[];
    final seen = <String>{};
    for (final text in texts) {
      if (text.isEmpty || !seen.add(text) || _translations.containsKey(text)) {
        continue;
      }
      // A run already in flight is asking about this text: its answer
      // reaches the screen through the same scope, and a second
      // request would only pay the engine twice for it.
      if (_inFlight[text] == _epoch) continue;
      if (!needsTranslation(text, targetLanguage: targetLanguage)) continue;
      pending.add(text);
    }
    if (pending.isEmpty) return;
    _error = null;
    // Everything the run reads is captured here: the run may still be
    // in flight when the switch, the language or the engine changes,
    // and its answers must land on the configuration that asked for
    // them. The epoch retires the run on the screen when that
    // configuration is already gone; the cache keeps the answers
    // either way, keyed by the configuration that fetched them.
    final service = this.service;
    final target = targetLanguage;
    final epoch = _epoch;
    final cancelToken = CancelToken();
    _runsByEpoch.update(epoch, (runs) => runs + 1, ifAbsent: () => 1);
    _tokensByEpoch.putIfAbsent(epoch, () => []).add(cancelToken);
    for (final text in pending) {
      _inFlight[text] = epoch;
    }
    notifyListeners();
    try {
      final remaining = <String>[];
      for (final text in pending) {
        final cached = await repository.get(service.cacheKey, target, text);
        // A blank answer is no answer: an engine that once answered
        // nothing (issue #57) left rows the screen renders as holes.
        // Reading one is the same as never having asked — the text
        // rides out to the engine again, and the next put overwrites
        // the row. Every reader still carrying such rows heals their
        // cache on the first page that shows the text again.
        if (cached != null && cached.trim().isNotEmpty) {
          if (epoch == _epoch) {
            _remember(text, cached);
          }
        } else {
          remaining.add(text);
        }
      }
      if (remaining.isNotEmpty) {
        // A retired run still walks its batches, but its later ones
        // stop asking: the switch, the language or the engine changed
        // under it, and the answers nobody is waiting for must not
        // spend the engine's quota.
        var retired = false;
        // Each text is protected on its own, because the protector's
        // placeholder map holds one text at a time, and each answer is
        // restored with the protector that made its own text.
        //
        // A text longer than the engine's byte limit rides as several
        // segments under the one protector — a placeholder never
        // breaks — and the segments' answers rejoin into one
        // translation when the last of them lands: a long comment used
        // to ride into a request the engine refused whole, and stayed
        // in its original language for it.
        final protectors = <String, MarkupProtector>{};
        final protected = <String>[];
        final segmentOwners = <String>[];
        final segmentCounts = <String, int>{};
        for (final text in remaining) {
          final protector = MarkupProtector();
          protectors[text] = protector;
          final segments = splitForEngine(
            protector.protect(text),
            limit: service.maxCharactersPerRequest,
          );
          segmentCounts[text] = segments.length;
          for (final segment in segments) {
            protected.add(segment);
            segmentOwners.add(text);
          }
        }
        // A source's segments land one by one, in the order they were
        // asked; the answers rejoin when the last of them arrives.
        final collected = <String, List<String>>{};
        Future<void> landSegment(String source, String answer) async {
          collected.putIfAbsent(source, () => []).add(answer);
          if (collected[source]!.length < segmentCounts[source]!) return;
          final protector = protectors[source]!;
          final restored = protector.restore(collected[source]!.join());
          // A blank answer is not a translation: nothing here renders,
          // and the row it would leave turns the text into a hole for
          // every reader to come (issue #57). The text keeps its
          // original on the screen, nothing is stored, and the next
          // reader's run asks the engine again.
          if (restored.trim().isEmpty) {
            _logger.warn('Translation blank answer', {
              'engine': service.id,
              'source_length': source.length,
            });
            return;
          }
          // The protector repairs what it can; a tag the answer no
          // longer carries is gone from the screen — a quote without
          // its frame, a bold run without its style. The source's tags
          // the restored text lost name the loss, and only their names
          // go into the log, never the text around them.
          final kept = protector.extractTags(restored);
          final lost = <String>[];
          for (final tag in protector.extractTags(source)) {
            if (kept.remove(tag)) continue;
            final name = _tagName(tag);
            if (!lost.contains(name)) lost.add(name);
          }
          if (lost.isNotEmpty) {
            _logger.warn('Translation markup lost', {
              'engine': service.id,
              'lost': lost,
            });
          }
          try {
            await repository.put(service.cacheKey, target, source, restored);
          } on Object catch (error, stackTrace) {
            // The answer is on the screen either way; only its
            // persistence is lost, and the next reader's run pays the
            // engine for it again. A cache the database cannot write
            // to must not cost the run its remaining batches.
            _logger.error(
              'Translation cache write failed',
              {'engine': service.id},
              error,
              stackTrace,
            );
          }
          if (epoch == _epoch) {
            _remember(source, restored);
          }
        }

        var offset = 0;
        for (final batch in planBatches(protected, service)) {
          // A retired run stops asking — on the success path too: the
          // configuration changed under it, and the answers nobody is
          // waiting for must not spend the engine's quota. The flag
          // covers the failures; the epoch covers everything else.
          if (retired || epoch != _epoch) break;
          // The batch's source guess rides both paths — the batch's
          // own request and the per-text retry a failed batch falls
          // back to — so an explicit-source engine never falls back
          // to a hardcoded language between them.
          final batchSource = batchSourceLanguage(batch.texts);
          try {
            final result = await service.translate(
              TranslationRequest(
                texts: batch.texts,
                targetLanguage: target,
                sourceLanguage: batchSource,
              ),
              cancelToken: cancelToken,
            );
            if (result.texts.length != batch.texts.length) {
              throw const TranslationException(
                'the engine sent a different number of answers',
                kind: TranslationFailureKind.structure,
              );
            }
            for (var i = 0; i < batch.texts.length; i++) {
              await landSegment(segmentOwners[offset + i], result.texts[i]);
            }
          } on TranslationException catch (error) {
            if (epoch == _epoch) {
              _error = error;
              _logger.warn('a translation batch failed', {
                'engine': service.id,
                'kind': error.kind.name,
                'failure': error.toString(),
              });
            } else {
              // The configuration changed under this run: the texts
              // it still holds belong to a screen nobody is looking
              // at, and the per-text retries would only spend the
              // new configuration's quota on them.
              retired = true;
              break;
            }
            // An exhausted allowance dooms every request this run
            // would still make — retrying the batch text by text and
            // walking the later batches only spend what is left of
            // the day on refusals the page already saw. The same goes
            // for every class that answers all texts alike: a
            // timed-out, unauthorized or unreachable batch costs its
            // texts nothing a single-text request could recover, and
            // the per-text fallback would only pay the same failure
            // once per text.
            if (error.exhaustsQuota || !error.kind.perTextRetryable) {
              retired = true;
              break;
            }
            // A failed batch costs the whole batch its answers when a
            // public engine merges or swallows some of its texts — a
            // batch of tag labels comes back with the wrong count and
            // every label in it stays untranslated. Asking each text on
            // its own recovers the batch's texts: a single-text request
            // cannot lose its place in a count, and the ones the
            // engine still refuses stay in the original language with
            // the failure that names them. A failed batch of one has
            // lost nothing a repeat could recover — the retry below is
            // for counts, and a count of one sent out twice only pays
            // the engine twice for the same refusal.
            if (batch.texts.length > 1) {
              for (var i = 0; i < batch.texts.length; i++) {
                if (retired || epoch != _epoch) break;
                try {
                  final single = await service.translate(
                    TranslationRequest(
                      texts: [batch.texts[i]],
                      targetLanguage: target,
                      sourceLanguage: batchSource,
                    ),
                    cancelToken: cancelToken,
                  );
                  if (single.texts.length != 1) {
                    throw const TranslationException(
                      'the engine sent a different number of answers',
                      kind: TranslationFailureKind.structure,
                    );
                  }
                  await landSegment(segmentOwners[offset + i], single.texts[0]);
                } on TranslationException catch (error) {
                  if (epoch == _epoch) {
                    _error = error;
                    _logger.warn('a translation retry failed', {
                      'engine': service.id,
                      'kind': error.kind.name,
                      'failure': error.toString(),
                    });
                  }
                }
              }
            }
          }
          offset += batch.texts.length;
          // A page's texts arrive batch by batch, and a reader staring
          // at a translated screen should not wait for the last batch
          // to see the first ones land. The announcement between
          // batches is cheap — the scopes rebuild, the texts that
          // already hold an answer show it — and a run that retired
          // mid-batch stays silent: its answers belong to a screen
          // nobody is looking at. A controller going away stays
          // silent too: its answers land in the cache for whoever
          // asks again, and a notify from a disposed controller
          // asserts.
          if (epoch == _epoch && !retired && !_disposed) {
            notifyListeners();
          }
        }
      }
    } on DioException catch (error) {
      // A cancelled token unwinds the request through the engine's
      // transport: the run was stopped on purpose, and its unwinding
      // must not escape as an error nobody asked for. Anything else
      // the transport raised is a real failure and surfaces as usual.
      if (!cancelToken.isCancelled || !CancelToken.isCancel(error)) {
        rethrow;
      }
    } on TranslationException {
      // Engines wrap their transport's cancellation in their own
      // exception type; a run stopped on purpose settles quietly.
      if (!cancelToken.isCancelled) rethrow;
    } on Object catch (error, stackTrace) {
      // A failure neither handler above knows — a cache the database
      // cannot read, a disk that went away — used to unwind the run
      // with no notice: nothing on the screen, nothing in the log. The
      // texts that were not answered stay in their original language,
      // and the error state names why, the way a failed batch does.
      if (epoch == _epoch) {
        _error = error;
      }
      _logger.warn(
        'Translation run aborted',
        {'engine': service.id},
        error,
        stackTrace,
      );
    } finally {
      for (final text in pending) {
        if (_inFlight[text] == epoch) _inFlight.remove(text);
      }
      final tokens = _tokensByEpoch[epoch];
      if (tokens != null) {
        tokens.remove(cancelToken);
        if (tokens.isEmpty) _tokensByEpoch.remove(epoch);
      }
      final remainingRuns = (_runsByEpoch[epoch] ?? 1) - 1;
      if (remainingRuns == 0) {
        _runsByEpoch.remove(epoch);
      } else {
        _runsByEpoch[epoch] = remainingRuns;
      }
      if (epoch == _epoch && remainingRuns == 0 && !_disposed) {
        notifyListeners();
      }
    }
  }

  /// Re-runs the texts the pages already registered.
  ///
  /// A configuration change — the switch turning on, a new engine, a
  /// new language — must reach the texts the screens already show. The
  /// pages re-register them on their rebuild, but an already registered
  /// text is not fresh, so the registration carries no run of its own:
  /// without this, the readers held their originals until they opened
  /// a page that had never registered them before (issue #41).
  void _refetchRegistered() {
    if (!_enabled || _texts.isEmpty) return;
    unawaited(translateAll(_texts));
  }

  /// Announces that the settings' part defaults changed.
  ///
  /// The lookup the holder installed is read on every build, so a
  /// flip needs nothing but the announcement: no texts move, no runs
  /// retire, and a page that translates on its own keeps its own.
  void defaultsChanged() => notifyListeners();

  /// Turns the translation on.
  ///
  /// The flip re-runs what the pages still hold: the announcement
  /// rebuilds the scopes, the widgets that now show translations
  /// re-register texts that are no longer fresh — so the controller
  /// carries the registered texts out as one run of its own, and a
  /// reader who turns the switch on sees the words move without
  /// reopening anything. A page that was already translated on its
  /// own keeps its answers; the flip only adds what was missing.
  void enable() {
    if (_enabled) return;
    _enabled = true;
    _error = null;
    notifyListeners();
    _refetchRegistered();
  }

  /// Turns the global switch off.
  ///
  /// The translations stay: a page that translates on its own keeps
  /// its answers, and the pages that follow the global switch stop
  /// showing theirs through [categoryEnabledByDefault] and the
  /// scopes' own gates — not through a wipe. A wipe would couple
  /// the switches the other way round: the settings' switch would
  /// kill a page's own translation, which is the page's to kill.
  void disable() {
    if (!_enabled && !translating) return;
    _enabled = false;
    // The runs in flight keep their answers — they land in the cache
    // for whoever asks again — but their later batches stop: a reader
    // who turned the switch off does not want the rest of the quota
    // spent on texts nobody is looking at anymore.
    _retireRuns();
    notifyListeners();
  }

  /// Follows an app language change.
  ///
  /// The translations held belong to the old language, so they go — and
  /// the new language's answers reach the pages that still show them
  /// through the controller's own re-run, the same way a flip of the
  /// switch works.
  void setTargetLanguage(String language) {
    if (language == targetLanguage) return;
    targetLanguage = language;
    _translations.clear();
    _retireRuns();
    _invalidations++;
    notifyListeners();
    _refetchRegistered();
  }

  /// Follows an engine change.
  ///
  /// The translations held belong to the old engine's cache key, so
  /// they go, and the new engine's answers reach the pages that still
  /// show them through the controller's own re-run — the reader who
  /// picked the new engine sees its words without reopening anything.
  /// An engine equal to the current one changes nothing: the settings
  /// fire this per keystroke, and typing in a field of the engine
  /// already in use must not clear what the reader is looking at.
  void setService(TranslationService newService) {
    if (sameTranslationEngine(newService, service)) return;
    service = newService;
    _translations.clear();
    _retireRuns();
    _invalidations++;
    notifyListeners();
    _refetchRegistered();
  }

  @override
  void dispose() {
    _disposed = true;
    _pendingRegistration.clear();
    // The runs in flight are retired before their requests are cut: a
    // run left walking after a dispose would re-ask every remaining
    // batch on the cancelled token and write its error onto a dead
    // controller. service.dart names the controller's own disposal a
    // retirement cause; this is what makes it one.
    _retireRuns();
    super.dispose();
  }

  /// Drops the screen state of the runs in flight.
  void _retireRuns() {
    _epoch++;
    // The retired runs are still asking about their texts, but their
    // answers belong to a configuration nobody is looking at: the
    // next one's runs must be free to ask about the same texts.
    _inFlight.clear();
    // Their requests are stopped too: a retired run's remaining
    // batches walk no further than the current await, and the request
    // that await sits on is cancelled out from under it.
    _cancelRunTokens();
    _error = null;
  }

  /// Cancels all in-flight translation requests while keeping already
  /// completed translations and the current enabled state intact.
  void cancelPending() {
    if (!translating &&
        _tokensByEpoch.isEmpty &&
        _pendingRegistration.isEmpty) {
      return;
    }
    _pendingRegistration.clear();
    _retireRuns();
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Clears the displayed translation error without dropping completed
  /// translations or turning translation off.
  void dismissError() {
    if (_error == null) return;
    _error = null;
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Cancels the engine requests of every run in flight.
  void _cancelRunTokens() {
    for (final tokens in _tokensByEpoch.values) {
      for (final token in tokens) {
        if (!token.isCancelled) token.cancel();
      }
    }
    _tokensByEpoch.clear();
  }
}

/// A page's hold on the texts it registered.
///
/// The page creates one through its constructor and passes it to every [TranslationController.addTexts] call; when
/// the page goes away, [release] hands its texts back, and a text no
/// other lease or owner-less registration still holds leaves the
/// controller's registry — so a long session of browsed pages does not
/// grow it without end.
class TranslationLease {
  TranslationLease(this._controller);

  final TranslationController _controller;
  final Set<String> _retained = {};
  bool _released = false;

  void retain(Iterable<String> texts) {
    for (final text in texts) {
      if (_retained.add(text)) _controller._retain(text);
    }
  }

  /// Hands the leased texts back. Releasing twice keeps its word.
  void release() {
    if (_released) return;
    _released = true;
    for (final text in _retained) {
      _controller._release(text);
    }
    _retained.clear();
  }
}
