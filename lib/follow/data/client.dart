import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';

final Logger _logger = Logger('FollowClient');

class FollowTagsTakenException implements Exception {
  const FollowTagsTakenException(this.tags);

  final String tags;
}

class FollowClient {
  FollowClient({
    required GeneratedDatabase database,
    required this.identity,
    required this.dio,
  }) : repository = FollowRepository(database: database);

  final Identity identity;
  final Dio dio;

  final FollowRepository repository;

  Future<Follow> get({required int id, CancelToken? cancelToken}) =>
      repository.get(id);

  Future<Follow?> getByTags({required String tags, CancelToken? cancelToken}) =>
      repository.getByTags(tags, identity.id);

  Future<List<Follow>> page({
    int? page,
    int? limit,
    QueryMap? query,
    CancelToken? cancelToken,
  }) {
    final search = FollowsQuery.from(query);
    return repository.page(
      identity: identity.id,
      page: page ?? 1,
      limit: limit,
      tagRegex: search?.tags?.infixRegex,
      titleRegex: search?.title?.infixRegex,
      hasUnseen: search?.hasUnseen,
      types: search?.type,
    );
  }

  Future<List<Follow>> all({
    QueryMap? query,
    int? limit,
    CancelToken? cancelToken,
  }) {
    final search = FollowsQuery.from(query);
    return repository.all(
      limit: limit,
      identity: identity.id,
      tagRegex: search?.tags?.infixRegex,
      titleRegex: search?.title?.infixRegex,
      types: search?.type,
      hasUnseen: search?.hasUnseen,
    );
  }

  // The write methods log before they rethrow: the callers that drop
  // the future (a popup menu entry, a mark-read tile) would otherwise
  // leave no trace of a follow the repository did not take.
  Future<void> create({
    required String tags,
    required FollowType type,
    String? title,
    String? alias,
  }) async {
    try {
      await repository.add(
        FollowRequest(tags: tags, type: type, title: title, alias: alias),
        identity.id,
      );
    } on Object catch (e, s) {
      _logger.warn(
        'Follow {op} failed',
        {'op': 'create', 'tags': tags, 'type': type.name},
        e,
        s,
      );
      rethrow;
    }
    _invalidateAll();
  }

  Future<void> update({
    required int id,
    String? tags,
    String? title,
    FollowType? type,
  }) async {
    try {
      if (tags?.nullWhenEmpty case final String tags) {
        final Follow? taken = await getByTags(tags: tags);
        if (taken != null && taken.id != id) {
          throw FollowTagsTakenException(tags);
        }
      }
      await repository.transaction(() async {
        await ((repository.update(
          repository.followsTable,
        ))..where((tbl) => tbl.id.equals(id))).write(
          FollowCompanion(
            title: title != null
                ? Value(title.nullWhenEmpty)
                : const Value.absent(),
            type: type != null ? Value(type) : const Value.absent(),
          ),
        );
        if (tags?.nullWhenEmpty != null) {
          await ((repository.update(
            repository.followsTable,
          ))..where((tbl) => tbl.id.equals(id))).write(
            FollowCompanion(
              tags: Value(tags!),
              // A rename that kept the old alias kept resolving through it
              // forever: the sync matches posts with alias ?? tags, and the
              // alias repair only reaches follows that matched nothing,
              // which a stale alias never does.
              alias: const Value(null),
              updated: const Value(null),
              unseen: const Value(null),
              thumbnail: const Value(null),
              latest: const Value(null),
            ),
          );
        }
      });
    } on FollowTagsTakenException {
      // A rejected rename is an answer, not a failure; the caller shows it.
      rethrow;
    } on Object catch (e, s) {
      _logger.warn(
        'Follow {op} failed',
        {'op': 'update', 'id': id, 'tags': tags},
        e,
        s,
      );
      rethrow;
    }
    _invalidateAll();
  }

  Future<void> markSeen(int id) => markAllSeen([id]);

  Future<void> markAllSeen(List<int>? ids) async {
    try {
      await repository.markAllSeen(ids: ids, identity: identity.id);
    } on Object catch (e, s) {
      _logger.warn(
        'Follow {op} failed',
        {'op': 'markAllSeen', 'ids': ids},
        e,
        s,
      );
      rethrow;
    }
    _invalidateAll();
  }

  Future<void> delete(int id) async {
    try {
      await repository.remove(id);
    } on Object catch (e, s) {
      _logger.warn('Follow {op} failed', {'op': 'delete', 'id': id}, e, s);
      rethrow;
    }
    _invalidateAll();
  }

  Future<int> count() => repository.length(identity: identity.id);

  void _invalidateAll() {
    dio.queryCache?.invalidateKey(queryKey);
  }
}

extension type FollowsQuery._(QueryMap self) implements QueryMap {
  factory FollowsQuery({
    String? tags,
    String? title,
    List<FollowType>? types,
    bool? hasUnseen,
  }) => FollowsQuery._(
    {
      'search[tags]': tags,
      'search[title]': title,
      'search[type]': types,
      'search[has_unseen]': hasUnseen,
    }.toQuery(),
  );

  static FollowsQuery? from(QueryMap? map) {
    if (map == null) return null;
    return FollowsQuery._(map);
  }

  String? get tags => self['search[tags]'];
  String? get title => self['search[title]'];
  List<FollowType>? get type => self['search[type]']
      ?.split(',')
      .map((e) => FollowType.values.asNameMap()[e])
      .whereType<FollowType>()
      .toList();
  // TODO: implement this in Disk
  bool? get hasUnseen =>
      bool.tryParse(self['search[has_unseen]'] ?? '', caseSensitive: false);
}
