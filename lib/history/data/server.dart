import 'dart:async';

import 'package:drift/drift.dart';
import 'package:e1547/history/history.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';

class HistoryServer with Disposable {
  HistoryServer({
    required GeneratedDatabase database,
    required this.identity,
    required this.traits,
  }) : repository = HistoryRepository(database: database);

  final HistoryRepository repository;
  final Identity identity;
  final ValueNotifier<Traits> traits;

  static final Logger _logger = Logger('HistoryServer');

  Timer? _trimTimer;

  static const int trimAmount = 5000;
  static const Duration trimAge = Duration(days: 30 * 3);

  Future<History> get({required int id, CancelToken? cancelToken}) =>
      repository.get(id);

  Future<List<History>> page({
    int? page,
    int? limit,
    QueryMap? query,
    CancelToken? cancelToken,
  }) {
    final search = HistoryParams.fromQuery(query);
    return repository.page(
      identity: identity.id,
      page: page,
      limit: limit,
      day: search.date,
      link: search.link?.infixRegex,
      category: search.categories,
      type: search.types,
      title: search.title?.infixRegex,
      subtitle: search.subtitle?.infixRegex,
    );
  }

  Future<void> removeAll(List<int>? ids) =>
      repository.removeAll(ids, identity: identity.id);

  Future<int> count() => repository.length(identity: identity.id);

  Future<List<DateTime>> days() => repository.days(identity: identity.id);

  Future<void> add(HistoryRequest request) async {
    if (!(traits.value.writeHistory ?? true)) return;

    await repository.transaction(() async {
      // The dedup window is per identity: another account's visit of the
      // same link must not swallow this one's history entry.
      if (await repository.isDuplicate(request, identity: identity.id)) {
        return;
      }
      await repository.add(request, identity.id);
    });

    _scheduleTrim();
  }

  void _scheduleTrim() {
    if (!(traits.value.trimHistory ?? false)) return;
    if (_trimTimer != null) return;

    _trimTimer?.cancel();
    _trimTimer = Timer(const Duration(minutes: 1), () async {
      _trimTimer = null;
      try {
        await _performTrim();
      } on Object catch (e, s) {
        // A failed trim must not escape into the zone as an unhandled
        // async error; the next history entry reschedules it anyway.
        _logger.warn('History trim failed', null, e, s);
      }
    });
  }

  Future<void> _performTrim() async {
    if (!(traits.value.trimHistory ?? false)) return;

    await repository.trim(
      maxAmount: trimAmount,
      maxAge: trimAge,
      identity: identity.id,
    );
  }

  @override
  void dispose() {
    _trimTimer?.cancel();
    super.dispose();
  }
}
