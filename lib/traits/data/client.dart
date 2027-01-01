import 'dart:async';

import 'package:async/async.dart';
import 'package:drift/drift.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';

final Logger _logger = Logger('Traits');

class TraitsClient extends TraitsRepository with ChangeNotifier {
  TraitsClient({required GeneratedDatabase database, this.onCreate})
    : super(database);

  StreamSubscription<Traits?>? _subscription;

  final FutureOr<TraitsRequest?> Function(int identity)? onCreate;

  /// Counts every activate and dispose.
  ///
  /// An activate that lost a race against a newer activate or a dispose
  /// must not write its result back: the earlier caller's await can
  /// resume after a later one already installed different traits.
  int _generation = 0;

  Future<void> activate(int id) async {
    try {
      await _activate(id);
    } on Object catch (e, s) {
      // The provider layer shows the failure to the user, but nothing
      // records which identity failed to activate or why.
      _logger.warn('Traits activation failed', {'identity': id}, e, s);
      rethrow;
    }
  }

  Future<void> _activate(int id) async {
    final int generation = ++_generation;
    _subscription?.cancel();
    Traits? result;
    Stream<Traits?>? stream;
    stream = _find(id);
    result = await stream.firstOrNull;
    if (_generation != generation) return;
    if (result == null) {
      if (onCreate == null) {
        throw StateError(
          'TraitsClient failed to activate because no traits '
          'were found and no onCreate callback was provided',
        );
      }
      TraitsRequest? request = await onCreate!(id);
      if (_generation != generation) return;
      if (request == null) return; // assuming the identity was deleted
      result = await add(request);
      if (_generation != generation) return;
    }
    _traits = result;
    _subscription = stream.listen(
      _onChanged,
      onError: (Object e, StackTrace s) =>
          _logger.warn('Traits stream failed', {'identity': id}, e, s),
    );
    notifyListeners();
  }

  Stream<Traits?> _find(int id) => (select(
    traitsTable,
  )..where((tbl) => tbl.id.equals(id))).watchSingleOrNull();

  Future<void> _onChanged(Traits? value) async {
    if (value == null) {
      if (_traits == null) return;
      // A stream listener's failure has no caller to surface it, so the
      // re-activation reports here instead of escaping into the zone.
      final int id = _traits!.id;
      try {
        await _activate(id);
      } on Object catch (e, s) {
        _logger.warn('Traits re-activation failed', {'identity': id}, e, s);
      }
      return;
    }
    if (value == _traits) return;
    _traits = value;
    notifyListeners();
  }

  Traits? _traits;

  Traits get traits {
    if (_traits == null) {
      throw StateError(
        'IdentitySettingsClient was not activated before accessing '
        'the traits property',
      );
    }
    return _traits!;
  }

  @override
  Future<void> replace(Traits value) async {
    try {
      await super.replace(value);
      await _mirrorToSiblingIdentities(value);
    } on Object catch (e, s) {
      // The in-memory value moves on regardless, so a failed write
      // leaves the database behind it until the next one succeeds: a
      // loss the log carries with the fields it concerned, never their
      // values.
      _logger.error(
        'Traits write failed',
        {'identity': value.id, 'fields': value.toJson().keys.toList()},
        e,
        s,
      );
      rethrow;
    }
  }

  /// Copies the denylist and the account id onto the same account's
  /// other identities.
  ///
  /// e926 is e621's all-ages mirror: the same account exists on both
  /// hosts, and the same username names it on each. The november 2026
  /// server update took the blacklist out of the account payload, so
  /// the server no longer carries the denylist between the two ends —
  /// the app's own mirror write is what keeps blocking a tag on one
  /// end from quietly not applying on the other.
  Future<void> _mirrorToSiblingIdentities(Traits value) async {
    final identity = await (attachedDatabase.select(
      identitiesTable,
    )..where((tbl) => tbl.id.equals(value.id))).getSingleOrNull();
    final String? username = identity?.username;
    if (username == null) return;
    final siblings = await (attachedDatabase.select(
      identitiesTable,
    )..where((tbl) => tbl.username.equals(username))).get();
    for (final sibling in siblings) {
      if (sibling.id == value.id) continue;
      final Traits? traits = await getOrNull(sibling.id);
      if (traits == null) continue;
      final mirrored = traits.copyWith(
        userId: value.userId,
        denylist: value.denylist,
      );
      if (mirrored != traits) {
        await super.replace(mirrored);
      }
    }
  }

  ValueNotifier<Traits> get notifier {
    final int id = traits.id;
    Stream<Traits> stream = _find(id).transform(
      StreamTransformer.fromHandlers(
        handleData: (value, sink) {
          // we drop null events. this is fine because [_onChanged] will
          // be called and repupulate the value in the database
          if (value == null) return;
          sink.add(value);
        },
      ),
    );
    final result = _StreamedValueNotifier<Traits>(
      initial: traits,
      stream: stream,
      onChanged: replace,
      onStreamError: (Object e, StackTrace s) =>
          _logger.warn('Traits stream failed', {'identity': id}, e, s),
    );
    return result;
  }

  @override
  void dispose() {
    // Invalidate any in-flight activate: its completion must neither
    // write the traits back nor notify disposed listeners.
    _generation++;
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }
}

class _StreamedValueNotifier<T> extends ValueNotifier<T> {
  _StreamedValueNotifier({
    required T initial,
    required this.stream,
    required this.onChanged,
    required this.onStreamError,
  }) : super(initial) {
    _subscription = stream.listen(
      (value) => this.value = value,
      onError: onStreamError,
    );
  }

  final Stream<T> stream;
  final Future<void> Function(T) onChanged;
  final void Function(Object error, StackTrace stackTrace) onStreamError;

  StreamSubscription<T>? _subscription;

  @override
  set value(T newValue) {
    if (newValue != value) {
      // The write reports its own failure; the in-memory value must
      // still update, so the rejection is swallowed here.
      unawaited(onChanged(newValue).catchError((Object _) {}));
    }
    super.value = newValue;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
