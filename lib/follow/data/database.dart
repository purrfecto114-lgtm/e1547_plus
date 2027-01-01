import 'dart:math';

import 'package:drift/drift.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/identity/data/database.dart';
import 'package:e1547/shared/shared.dart';

// Follow lookups match a follow by its exact tags; the index keeps the
// lookups from scanning the whole table.
@TableIndex(name: 'follows_tags', columns: {#tags})
@UseRowClass(Follow, generateInsertable: true)
class FollowsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tags => text()();
  TextColumn get title => text().nullable()();
  TextColumn get alias => text().nullable()();
  TextColumn get type => textEnum<FollowType>()();
  IntColumn get latest => integer().nullable()();
  IntColumn get unseen => integer().nullable()();
  TextColumn get thumbnail => text().nullable()();
  DateTimeColumn get updated => dateTime().nullable()();
}

@DataClassName('FollowIdentity')
class FollowsIdentitiesTable extends Table {
  IntColumn get identity => integer().references(
    IdentitiesTable,
    #id,
    onDelete: KeyAction.noAction,
    onUpdate: KeyAction.noAction,
  )();
  IntColumn get follow => integer().references(
    FollowsTable,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {identity, follow};
}

@DriftAccessor(tables: [FollowsTable, FollowsIdentitiesTable, IdentitiesTable])
class FollowRepository extends DatabaseAccessor<GeneratedDatabase>
    with $FollowRepositoryMixin {
  FollowRepository({required GeneratedDatabase database}) : super(database);

  StreamFuture<Follow> get(int id) => (select(
    followsTable,
  )..where((tbl) => tbl.id.equals(id))).watchSingle().future;

  StreamFuture<Follow?> getByTags(String tags, int identity) =>
      (select(followsTable)
            ..where((tbl) => _identityQuery(tbl, identity))
            // A case-insensitive full-string match: the old anchored
            // regexp meant the same thing, but invoked the regexp engine
            // once per row and could never use the tags index.
            ..where((tbl) => tbl.tags.lower().equals(tags.toLowerCase())))
          .watchSingleOrNull()
          .future;

  Expression<bool> _identityQuery($FollowsTableTable tbl, int? identity) {
    // A null identity matches every row: a constant spares the
    // association table a pointless scan.
    if (identity == null) return const Constant(true);
    // A plain equality keeps the association table's composite primary
    // key (identity first) in play, and a correlated EXISTS lets every
    // outer row probe it directly; the IN form materialized the whole
    // subquery before the scan started.
    return existsQuery(
      select(followsIdentitiesTable)..where(
        (link) =>
            link.identity.equals(identity) & link.follow.equalsExp(tbl.id),
      ),
    );
  }

  SimpleSelectStatement<FollowsTable, Follow> _querySelect({
    int? limit,
    int? offset,
    int? identity,
    String? tagRegex,
    String? titleRegex,
    List<FollowType>? types,
    bool? hasUnseen,
  }) {
    final selectable = select(followsTable)
      ..orderBy([
        (t) => OrderingTerm(expression: t.latest, mode: OrderingMode.desc),
        (t) => OrderingTerm(
          expression: coalesce([t.title, t.tags]),
          mode: OrderingMode.desc,
        ),
      ])
      ..where((tbl) => _identityQuery(tbl, identity));
    if (tagRegex != null) {
      selectable.where(
        (tbl) => tbl.tags.regexp(tagRegex, caseSensitive: false),
      );
    }
    if (titleRegex != null) {
      selectable.where(
        (tbl) => tbl.title.regexp(titleRegex, caseSensitive: false),
      );
    }
    if (types != null) {
      selectable.where((tbl) => tbl.type.isIn(types.map((e) => e.name)));
    }
    if (hasUnseen ?? false) {
      selectable.where((tbl) => tbl.unseen.isBiggerThanValue(0));
    }
    assert(
      offset == null || limit != null,
      'Cannot specify offset without limit!',
    );
    if (limit != null) {
      selectable.limit(limit, offset: offset);
    }
    return selectable;
  }

  StreamFuture<List<Follow>> page({
    int? page,
    int? limit,
    int? identity,
    String? tagRegex,
    String? titleRegex,
    List<FollowType>? types,
    bool? hasUnseen,
  }) {
    page ??= 1;
    limit ??= 80;
    int offset = (max(1, page) - 1) * limit;
    return _querySelect(
      limit: limit,
      offset: offset,
      identity: identity,
      tagRegex: tagRegex,
      titleRegex: titleRegex,
      types: types,
      hasUnseen: hasUnseen,
    ).watch().future;
  }

  StreamFuture<List<Follow>> all({
    int? limit,
    int? identity,
    String? tagRegex,
    String? titleRegex,
    List<FollowType>? types,
    bool? hasUnseen,
  }) => _querySelect(
    limit: limit,
    identity: identity,
    tagRegex: tagRegex,
    titleRegex: titleRegex,
    types: types,
    hasUnseen: hasUnseen,
  ).watch().future;

  StreamFuture<int> length({int? identity}) {
    final Expression<int> count = followsTable.id.count();
    final Expression<bool> identified = _identityQuery(followsTable, identity);

    return (selectOnly(followsTable)
          ..where(identified)
          ..addColumns([count]))
        .map((row) => row.read(count)!)
        .watchSingle()
        .future;
  }

  StreamFuture<List<Follow>> outdated({
    required Duration minAge,
    List<FollowType>? types,
    int? identity,
  }) =>
      (_querySelect(types: types, identity: identity)..where(
            (tbl) =>
                (tbl.updated.isSmallerThanValue(
                  DateTime.now().subtract(minAge),
                )) |
                tbl.updated.isNull(),
          ))
          .watch()
          .future;

  StreamFuture<List<Follow>> fresh({List<FollowType>? types, int? identity}) =>
      (_querySelect(
        types: types,
        identity: identity,
      )..where((tbl) => tbl.updated.isNull())).watch().future;

  Future<void> add(FollowRequest item, int identity) {
    // The lookup and both inserts are one transaction: two concurrent
    // adds of the same tags (a double tap) would otherwise both see no
    // existing follow and insert one each, and a crash between the
    // inserts would leave an ownerless follow behind.
    return transaction(() async {
      Follow? existing = await _querySelect(
        identity: identity,
        tagRegex: r'^' + RegExp.escape(item.tags) + r'$',
      ).getSingleOrNull();
      if (existing != null) {
        Follow follow = existing.copyWith(
          title: item.title,
          alias: item.alias,
          type: item.type,
        );
        await replace(follow);
      } else {
        Follow follow = await into(followsTable).insertReturning(
          FollowCompanion(
            tags: Value(item.tags),
            title: Value(item.title),
            alias: Value(item.alias),
            type: Value(item.type),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        await into(followsIdentitiesTable).insert(
          FollowIdentityCompanion(
            identity: Value(identity),
            follow: Value(follow.id),
          ),
        );
      }
    });
  }

  Future<void> markAllSeen({List<int>? ids, int? identity}) {
    final query = update(followsTable)
      ..where((tbl) => _identityQuery(tbl, identity))
      ..where((tbl) => (tbl.unseen.isBiggerThanValue(0)));
    // A plain isIn keeps the optional list in SQL terms. Binding the
    // bare list to a Variable only worked by accident: sqlite treats
    // the List as an opaque blob for the IS NULL probe, which drift
    // never promised to accept.
    if (ids != null) {
      query.where((tbl) => tbl.id.isIn(ids));
    }
    return query.write(const FollowCompanion(unseen: Value(0)));
  }

  Future<void> replace(Follow item) => ((update(
    followsTable,
  ))..where((tbl) => tbl.id.equals(item.id))).write(item.toInsertable());

  /// Writes a row the sync refreshed from [stale] to [fresh], keeping the
  /// edits made while the request was in flight.
  ///
  /// A whole-row [replace] would write the stale tally, title and type
  /// back over a markAllSeen or a rename made meanwhile, and would move
  /// `latest` back if the row advanced on its own. The sync owns what it
  /// computed — the delta of [fresh] over [stale] — and the row keeps the
  /// rest. Returns early when the row was deleted meanwhile.
  Future<void> replaceSynced(Follow stale, Follow fresh) => transaction(
    () async {
      final Follow? current = await (select(
        followsTable,
      )..where((tbl) => tbl.id.equals(fresh.id))).getSingleOrNull();
      if (current == null) return;
      final bool advances = (fresh.latest ?? 0) > (current.latest ?? 0);
      await replace(
        current.copyWith(
          latest: advances ? fresh.latest : current.latest,
          thumbnail: advances ? fresh.thumbnail : current.thumbnail,
          alias: fresh.alias != stale.alias ? fresh.alias : current.alias,
          title: fresh.title != stale.title ? fresh.title : current.title,
          type: fresh.type != stale.type ? fresh.type : current.type,
          unseen:
              (current.unseen ?? 0) + (fresh.unseen ?? 0) - (stale.unseen ?? 0),
          updated: fresh.updated,
        ),
      );
    },
  );

  Future<void> remove(int id) =>
      (delete(followsTable)..where((tbl) => tbl.id.equals(id))).go();

  /// Deletes follows that no identity links to.
  ///
  /// Association rows vanish with their follow or their identity, so
  /// a follow without a link row is invisible to every query while
  /// still being synced and exported. Sweeping them when an identity
  /// is deleted keeps the table free of such strays.
  Future<void> removeOrphans() {
    final ownerless = followsIdentitiesTable.selectOnly()
      ..addColumns([followsIdentitiesTable.follow]);
    return (delete(
      followsTable,
    )..where((tbl) => tbl.id.isNotInQuery(ownerless))).go();
  }
}
