import 'package:drift/drift.dart';

// ignore: always_use_package_imports
import 'translation_storage.drift.dart';

@TableIndex(
  name: 'translation_lookup',
  columns: {#service, #target, #source},
  unique: true,
)
class TranslationsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get service => text()();
  TextColumn get target => text()();
  TextColumn get source => text()();
  TextColumn get translation => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftAccessor(tables: [TranslationsTable])
class TranslationRepository extends DatabaseAccessor<GeneratedDatabase>
    with $TranslationRepositoryMixin {
  TranslationRepository({required GeneratedDatabase database})
    : super(database);

  /// The translation of [source] under [service] and [target], or null.
  ///
  /// The unique index over (service, target, source) keeps the lookup at
  /// one row, so a re-put replaces the row instead of adding a second
  /// one.
  Future<String?> get(String service, String target, String source) async {
    final row =
        await (select(translationsTable)..where(
              (tbl) =>
                  tbl.service.equals(service) &
                  tbl.target.equals(target) &
                  tbl.source.equals(source),
            ))
            .getSingleOrNull();
    return row?.translation;
  }

  /// Stores [translation] under [service], [target] and [source].
  ///
  /// The upsert answers the unique tuple, not the row's id: two runs
  /// that fetched the same text in flight both put the same answer,
  /// and the second put replaces the first instead of dying on the
  /// unique index.
  Future<void> put(
    String service,
    String target,
    String source,
    String translation,
  ) {
    TranslationsTableDataCompanion row() =>
        TranslationsTableDataCompanion.insert(
          service: service,
          target: target,
          source: source,
          translation: translation,
          createdAt: DateTime.now(),
        );
    return into(translationsTable).insert(
      row(),
      onConflict: DoUpdate(
        (_) => row(),
        target: [
          translationsTable.service,
          translationsTable.target,
          translationsTable.source,
        ],
      ),
    );
  }

  /// Drops the rows written before [before].
  Future<void> prune(DateTime before) => (delete(
    translationsTable,
  )..where((tbl) => tbl.createdAt.isSmallerThanValue(before))).go();
}

@TableIndex(
  name: 'tag_dictionary_lookup',
  columns: {#language, #tag},
  unique: true,
)
class TagDictionaryTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get language => text()();
  TextColumn get tag => text()();
  TextColumn get description => text()();
}

@DriftAccessor(tables: [TagDictionaryTable])
class TagDictionaryRepository extends DatabaseAccessor<GeneratedDatabase>
    with $TagDictionaryRepositoryMixin {
  TagDictionaryRepository({required GeneratedDatabase database})
    : super(database);

  /// The user's dictionary entries for [language].
  Future<Map<String, String>> all(String language) async {
    final rows = await (select(
      tagDictionaryTable,
    )..where((tbl) => tbl.language.equals(language))).get();
    return {for (final row in rows) row.tag: row.description};
  }

  /// Stores [entries] in the bucket of [language].
  Future<void> putAll(String language, Map<String, String> entries) => batch((
    batch,
  ) {
    for (final entry in entries.entries) {
      batch.insert(
        tagDictionaryTable,
        TagDictionaryTableDataCompanion.insert(
          language: language,
          tag: entry.key,
          description: entry.value,
        ),
        onConflict: DoUpdate(
          (old) =>
              TagDictionaryTableDataCompanion(description: Value(entry.value)),
        ),
      );
    }
  });

  /// Drops the entry of [tag] in [language].
  Future<void> remove(String language, String tag) => (delete(
    tagDictionaryTable,
  )..where((tbl) => tbl.language.equals(language) & tbl.tag.equals(tag))).go();
}
