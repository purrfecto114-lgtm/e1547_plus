// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:drift/src/runtime/api/runtime_api.dart' as i1;
import 'package:e1547/query/data/translation_storage.drift.dart' as i2;
import 'package:drift/internal/modular.dart' as i3;
import 'package:e1547/query/data/translation_storage.dart' as i4;

typedef $$TranslationsTableTableCreateCompanionBuilder =
    i2.TranslationsTableDataCompanion Function({
      i0.Value<int> id,
      required String service,
      required String target,
      required String source,
      required String translation,
      required DateTime createdAt,
    });
typedef $$TranslationsTableTableUpdateCompanionBuilder =
    i2.TranslationsTableDataCompanion Function({
      i0.Value<int> id,
      i0.Value<String> service,
      i0.Value<String> target,
      i0.Value<String> source,
      i0.Value<String> translation,
      i0.Value<DateTime> createdAt,
    });

class $$TranslationsTableTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TranslationsTableTable> {
  $$TranslationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$TranslationsTableTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TranslationsTableTable> {
  $$TranslationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get service => $composableBuilder(
    column: $table.service,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$TranslationsTableTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TranslationsTableTable> {
  $$TranslationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  i0.GeneratedColumn<String> get service =>
      $composableBuilder(column: $table.service, builder: (column) => column);

  i0.GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  i0.GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  i0.GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  i0.GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TranslationsTableTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i2.$TranslationsTableTable,
          i2.TranslationsTableData,
          i2.$$TranslationsTableTableFilterComposer,
          i2.$$TranslationsTableTableOrderingComposer,
          i2.$$TranslationsTableTableAnnotationComposer,
          $$TranslationsTableTableCreateCompanionBuilder,
          $$TranslationsTableTableUpdateCompanionBuilder,
          (
            i2.TranslationsTableData,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i2.$TranslationsTableTable,
              i2.TranslationsTableData
            >,
          ),
          i2.TranslationsTableData,
          i0.PrefetchHooks Function()
        > {
  $$TranslationsTableTableTableManager(
    i0.GeneratedDatabase db,
    i2.$TranslationsTableTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i2.$$TranslationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => i2
              .$$TranslationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i2.$$TranslationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                i0.Value<int> id = const i0.Value.absent(),
                i0.Value<String> service = const i0.Value.absent(),
                i0.Value<String> target = const i0.Value.absent(),
                i0.Value<String> source = const i0.Value.absent(),
                i0.Value<String> translation = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
              }) => i2.TranslationsTableDataCompanion(
                id: id,
                service: service,
                target: target,
                source: source,
                translation: translation,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                i0.Value<int> id = const i0.Value.absent(),
                required String service,
                required String target,
                required String source,
                required String translation,
                required DateTime createdAt,
              }) => i2.TranslationsTableDataCompanion.insert(
                id: id,
                service: service,
                target: target,
                source: source,
                translation: translation,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), i0.BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationsTableTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i2.$TranslationsTableTable,
      i2.TranslationsTableData,
      i2.$$TranslationsTableTableFilterComposer,
      i2.$$TranslationsTableTableOrderingComposer,
      i2.$$TranslationsTableTableAnnotationComposer,
      $$TranslationsTableTableCreateCompanionBuilder,
      $$TranslationsTableTableUpdateCompanionBuilder,
      (
        i2.TranslationsTableData,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i2.$TranslationsTableTable,
          i2.TranslationsTableData
        >,
      ),
      i2.TranslationsTableData,
      i0.PrefetchHooks Function()
    >;
typedef $$TagDictionaryTableTableCreateCompanionBuilder =
    i2.TagDictionaryTableDataCompanion Function({
      i0.Value<int> id,
      required String language,
      required String tag,
      required String description,
    });
typedef $$TagDictionaryTableTableUpdateCompanionBuilder =
    i2.TagDictionaryTableDataCompanion Function({
      i0.Value<int> id,
      i0.Value<String> language,
      i0.Value<String> tag,
      i0.Value<String> description,
    });

class $$TagDictionaryTableTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TagDictionaryTableTable> {
  $$TagDictionaryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$TagDictionaryTableTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TagDictionaryTableTable> {
  $$TagDictionaryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$TagDictionaryTableTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$TagDictionaryTableTable> {
  $$TagDictionaryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  i0.GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  i0.GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  i0.GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$TagDictionaryTableTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i2.$TagDictionaryTableTable,
          i2.TagDictionaryTableData,
          i2.$$TagDictionaryTableTableFilterComposer,
          i2.$$TagDictionaryTableTableOrderingComposer,
          i2.$$TagDictionaryTableTableAnnotationComposer,
          $$TagDictionaryTableTableCreateCompanionBuilder,
          $$TagDictionaryTableTableUpdateCompanionBuilder,
          (
            i2.TagDictionaryTableData,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i2.$TagDictionaryTableTable,
              i2.TagDictionaryTableData
            >,
          ),
          i2.TagDictionaryTableData,
          i0.PrefetchHooks Function()
        > {
  $$TagDictionaryTableTableTableManager(
    i0.GeneratedDatabase db,
    i2.$TagDictionaryTableTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => i2
              .$$TagDictionaryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              i2.$$TagDictionaryTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              i2.$$TagDictionaryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                i0.Value<int> id = const i0.Value.absent(),
                i0.Value<String> language = const i0.Value.absent(),
                i0.Value<String> tag = const i0.Value.absent(),
                i0.Value<String> description = const i0.Value.absent(),
              }) => i2.TagDictionaryTableDataCompanion(
                id: id,
                language: language,
                tag: tag,
                description: description,
              ),
          createCompanionCallback:
              ({
                i0.Value<int> id = const i0.Value.absent(),
                required String language,
                required String tag,
                required String description,
              }) => i2.TagDictionaryTableDataCompanion.insert(
                id: id,
                language: language,
                tag: tag,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), i0.BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagDictionaryTableTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i2.$TagDictionaryTableTable,
      i2.TagDictionaryTableData,
      i2.$$TagDictionaryTableTableFilterComposer,
      i2.$$TagDictionaryTableTableOrderingComposer,
      i2.$$TagDictionaryTableTableAnnotationComposer,
      $$TagDictionaryTableTableCreateCompanionBuilder,
      $$TagDictionaryTableTableUpdateCompanionBuilder,
      (
        i2.TagDictionaryTableData,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i2.$TagDictionaryTableTable,
          i2.TagDictionaryTableData
        >,
      ),
      i2.TagDictionaryTableData,
      i0.PrefetchHooks Function()
    >;

mixin $TranslationRepositoryMixin on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$TranslationsTableTable get translationsTable => i3.ReadDatabaseContainer(
    attachedDatabase,
  ).resultSet<i2.$TranslationsTableTable>('translations_table');
  TranslationRepositoryManager get managers =>
      TranslationRepositoryManager(this);
}

class TranslationRepositoryManager {
  final $TranslationRepositoryMixin _db;
  TranslationRepositoryManager(this._db);
  i2.$$TranslationsTableTableTableManager get translationsTable =>
      i2.$$TranslationsTableTableTableManager(
        _db.attachedDatabase,
        _db.translationsTable,
      );
}

class $TranslationsTableTable extends i4.TranslationsTable
    with i0.TableInfo<$TranslationsTableTable, i2.TranslationsTableData> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationsTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<int> id = i0.GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: i0.DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const i0.VerificationMeta _serviceMeta = const i0.VerificationMeta(
    'service',
  );
  @override
  late final i0.GeneratedColumn<String> service = i0.GeneratedColumn<String>(
    'service',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _targetMeta = const i0.VerificationMeta(
    'target',
  );
  @override
  late final i0.GeneratedColumn<String> target = i0.GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _sourceMeta = const i0.VerificationMeta(
    'source',
  );
  @override
  late final i0.GeneratedColumn<String> source = i0.GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _translationMeta = const i0.VerificationMeta(
    'translation',
  );
  @override
  late final i0.GeneratedColumn<String> translation =
      i0.GeneratedColumn<String>(
        'translation',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const i0.VerificationMeta _createdAtMeta = const i0.VerificationMeta(
    'createdAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> createdAt =
      i0.GeneratedColumn<DateTime>(
        'created_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [
    id,
    service,
    target,
    source,
    translation,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translations_table';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i2.TranslationsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service')) {
      context.handle(
        _serviceMeta,
        service.isAcceptableOrUnknown(data['service']!, _serviceMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i2.TranslationsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i2.TranslationsTableData(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      service: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}service'],
      )!,
      target: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      source: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}translation'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TranslationsTableTable createAlias(String alias) {
    return $TranslationsTableTable(attachedDatabase, alias);
  }
}

class TranslationsTableData extends i0.DataClass
    implements i0.Insertable<i2.TranslationsTableData> {
  final int id;
  final String service;
  final String target;
  final String source;
  final String translation;
  final DateTime createdAt;
  const TranslationsTableData({
    required this.id,
    required this.service,
    required this.target,
    required this.source,
    required this.translation,
    required this.createdAt,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['id'] = i0.Variable<int>(id);
    map['service'] = i0.Variable<String>(service);
    map['target'] = i0.Variable<String>(target);
    map['source'] = i0.Variable<String>(source);
    map['translation'] = i0.Variable<String>(translation);
    map['created_at'] = i0.Variable<DateTime>(createdAt);
    return map;
  }

  i2.TranslationsTableDataCompanion toCompanion(bool nullToAbsent) {
    return i2.TranslationsTableDataCompanion(
      id: i0.Value(id),
      service: i0.Value(service),
      target: i0.Value(target),
      source: i0.Value(source),
      translation: i0.Value(translation),
      createdAt: i0.Value(createdAt),
    );
  }

  factory TranslationsTableData.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return TranslationsTableData(
      id: serializer.fromJson<int>(json['id']),
      service: serializer.fromJson<String>(json['service']),
      target: serializer.fromJson<String>(json['target']),
      source: serializer.fromJson<String>(json['source']),
      translation: serializer.fromJson<String>(json['translation']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'service': serializer.toJson<String>(service),
      'target': serializer.toJson<String>(target),
      'source': serializer.toJson<String>(source),
      'translation': serializer.toJson<String>(translation),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  i2.TranslationsTableData copyWith({
    int? id,
    String? service,
    String? target,
    String? source,
    String? translation,
    DateTime? createdAt,
  }) => i2.TranslationsTableData(
    id: id ?? this.id,
    service: service ?? this.service,
    target: target ?? this.target,
    source: source ?? this.source,
    translation: translation ?? this.translation,
    createdAt: createdAt ?? this.createdAt,
  );
  TranslationsTableData copyWithCompanion(
    i2.TranslationsTableDataCompanion data,
  ) {
    return TranslationsTableData(
      id: data.id.present ? data.id.value : this.id,
      service: data.service.present ? data.service.value : this.service,
      target: data.target.present ? data.target.value : this.target,
      source: data.source.present ? data.source.value : this.source,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsTableData(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('target: $target, ')
          ..write('source: $source, ')
          ..write('translation: $translation, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, service, target, source, translation, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i2.TranslationsTableData &&
          other.id == this.id &&
          other.service == this.service &&
          other.target == this.target &&
          other.source == this.source &&
          other.translation == this.translation &&
          other.createdAt == this.createdAt);
}

class TranslationsTableDataCompanion
    extends i0.UpdateCompanion<i2.TranslationsTableData> {
  final i0.Value<int> id;
  final i0.Value<String> service;
  final i0.Value<String> target;
  final i0.Value<String> source;
  final i0.Value<String> translation;
  final i0.Value<DateTime> createdAt;
  const TranslationsTableDataCompanion({
    this.id = const i0.Value.absent(),
    this.service = const i0.Value.absent(),
    this.target = const i0.Value.absent(),
    this.source = const i0.Value.absent(),
    this.translation = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
  });
  TranslationsTableDataCompanion.insert({
    this.id = const i0.Value.absent(),
    required String service,
    required String target,
    required String source,
    required String translation,
    required DateTime createdAt,
  }) : service = i0.Value(service),
       target = i0.Value(target),
       source = i0.Value(source),
       translation = i0.Value(translation),
       createdAt = i0.Value(createdAt);
  static i0.Insertable<i2.TranslationsTableData> custom({
    i0.Expression<int>? id,
    i0.Expression<String>? service,
    i0.Expression<String>? target,
    i0.Expression<String>? source,
    i0.Expression<String>? translation,
    i0.Expression<DateTime>? createdAt,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (service != null) 'service': service,
      if (target != null) 'target': target,
      if (source != null) 'source': source,
      if (translation != null) 'translation': translation,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  i2.TranslationsTableDataCompanion copyWith({
    i0.Value<int>? id,
    i0.Value<String>? service,
    i0.Value<String>? target,
    i0.Value<String>? source,
    i0.Value<String>? translation,
    i0.Value<DateTime>? createdAt,
  }) {
    return i2.TranslationsTableDataCompanion(
      id: id ?? this.id,
      service: service ?? this.service,
      target: target ?? this.target,
      source: source ?? this.source,
      translation: translation ?? this.translation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<int>(id.value);
    }
    if (service.present) {
      map['service'] = i0.Variable<String>(service.value);
    }
    if (target.present) {
      map['target'] = i0.Variable<String>(target.value);
    }
    if (source.present) {
      map['source'] = i0.Variable<String>(source.value);
    }
    if (translation.present) {
      map['translation'] = i0.Variable<String>(translation.value);
    }
    if (createdAt.present) {
      map['created_at'] = i0.Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsTableDataCompanion(')
          ..write('id: $id, ')
          ..write('service: $service, ')
          ..write('target: $target, ')
          ..write('source: $source, ')
          ..write('translation: $translation, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

mixin $TagDictionaryRepositoryMixin
    on i0.DatabaseAccessor<i1.GeneratedDatabase> {
  i2.$TagDictionaryTableTable get tagDictionaryTable =>
      i3.ReadDatabaseContainer(
        attachedDatabase,
      ).resultSet<i2.$TagDictionaryTableTable>('tag_dictionary_table');
  TagDictionaryRepositoryManager get managers =>
      TagDictionaryRepositoryManager(this);
}

class TagDictionaryRepositoryManager {
  final $TagDictionaryRepositoryMixin _db;
  TagDictionaryRepositoryManager(this._db);
  i2.$$TagDictionaryTableTableTableManager get tagDictionaryTable =>
      i2.$$TagDictionaryTableTableTableManager(
        _db.attachedDatabase,
        _db.tagDictionaryTable,
      );
}

class $TagDictionaryTableTable extends i4.TagDictionaryTable
    with i0.TableInfo<$TagDictionaryTableTable, i2.TagDictionaryTableData> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagDictionaryTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<int> id = i0.GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: i0.DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const i0.VerificationMeta _languageMeta = const i0.VerificationMeta(
    'language',
  );
  @override
  late final i0.GeneratedColumn<String> language = i0.GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _tagMeta = const i0.VerificationMeta('tag');
  @override
  late final i0.GeneratedColumn<String> tag = i0.GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _descriptionMeta = const i0.VerificationMeta(
    'description',
  );
  @override
  late final i0.GeneratedColumn<String> description =
      i0.GeneratedColumn<String>(
        'description',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [id, language, tag, description];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_dictionary_table';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i2.TagDictionaryTableData> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i2.TagDictionaryTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i2.TagDictionaryTableData(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      description: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
    );
  }

  @override
  $TagDictionaryTableTable createAlias(String alias) {
    return $TagDictionaryTableTable(attachedDatabase, alias);
  }
}

class TagDictionaryTableData extends i0.DataClass
    implements i0.Insertable<i2.TagDictionaryTableData> {
  final int id;
  final String language;
  final String tag;
  final String description;
  const TagDictionaryTableData({
    required this.id,
    required this.language,
    required this.tag,
    required this.description,
  });
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    map['id'] = i0.Variable<int>(id);
    map['language'] = i0.Variable<String>(language);
    map['tag'] = i0.Variable<String>(tag);
    map['description'] = i0.Variable<String>(description);
    return map;
  }

  i2.TagDictionaryTableDataCompanion toCompanion(bool nullToAbsent) {
    return i2.TagDictionaryTableDataCompanion(
      id: i0.Value(id),
      language: i0.Value(language),
      tag: i0.Value(tag),
      description: i0.Value(description),
    );
  }

  factory TagDictionaryTableData.fromJson(
    Map<String, dynamic> json, {
    i0.ValueSerializer? serializer,
  }) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return TagDictionaryTableData(
      id: serializer.fromJson<int>(json['id']),
      language: serializer.fromJson<String>(json['language']),
      tag: serializer.fromJson<String>(json['tag']),
      description: serializer.fromJson<String>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({i0.ValueSerializer? serializer}) {
    serializer ??= i0.driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'language': serializer.toJson<String>(language),
      'tag': serializer.toJson<String>(tag),
      'description': serializer.toJson<String>(description),
    };
  }

  i2.TagDictionaryTableData copyWith({
    int? id,
    String? language,
    String? tag,
    String? description,
  }) => i2.TagDictionaryTableData(
    id: id ?? this.id,
    language: language ?? this.language,
    tag: tag ?? this.tag,
    description: description ?? this.description,
  );
  TagDictionaryTableData copyWithCompanion(
    i2.TagDictionaryTableDataCompanion data,
  ) {
    return TagDictionaryTableData(
      id: data.id.present ? data.id.value : this.id,
      language: data.language.present ? data.language.value : this.language,
      tag: data.tag.present ? data.tag.value : this.tag,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagDictionaryTableData(')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('tag: $tag, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, language, tag, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is i2.TagDictionaryTableData &&
          other.id == this.id &&
          other.language == this.language &&
          other.tag == this.tag &&
          other.description == this.description);
}

class TagDictionaryTableDataCompanion
    extends i0.UpdateCompanion<i2.TagDictionaryTableData> {
  final i0.Value<int> id;
  final i0.Value<String> language;
  final i0.Value<String> tag;
  final i0.Value<String> description;
  const TagDictionaryTableDataCompanion({
    this.id = const i0.Value.absent(),
    this.language = const i0.Value.absent(),
    this.tag = const i0.Value.absent(),
    this.description = const i0.Value.absent(),
  });
  TagDictionaryTableDataCompanion.insert({
    this.id = const i0.Value.absent(),
    required String language,
    required String tag,
    required String description,
  }) : language = i0.Value(language),
       tag = i0.Value(tag),
       description = i0.Value(description);
  static i0.Insertable<i2.TagDictionaryTableData> custom({
    i0.Expression<int>? id,
    i0.Expression<String>? language,
    i0.Expression<String>? tag,
    i0.Expression<String>? description,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (language != null) 'language': language,
      if (tag != null) 'tag': tag,
      if (description != null) 'description': description,
    });
  }

  i2.TagDictionaryTableDataCompanion copyWith({
    i0.Value<int>? id,
    i0.Value<String>? language,
    i0.Value<String>? tag,
    i0.Value<String>? description,
  }) {
    return i2.TagDictionaryTableDataCompanion(
      id: id ?? this.id,
      language: language ?? this.language,
      tag: tag ?? this.tag,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<int>(id.value);
    }
    if (language.present) {
      map['language'] = i0.Variable<String>(language.value);
    }
    if (tag.present) {
      map['tag'] = i0.Variable<String>(tag.value);
    }
    if (description.present) {
      map['description'] = i0.Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagDictionaryTableDataCompanion(')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('tag: $tag, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

i0.Index get translationLookup => i0.Index(
  'translation_lookup',
  'CREATE UNIQUE INDEX translation_lookup ON translations_table (service, target, source)',
);
i0.Index get tagDictionaryLookup => i0.Index(
  'tag_dictionary_lookup',
  'CREATE UNIQUE INDEX tag_dictionary_lookup ON tag_dictionary_table (language, tag)',
);
