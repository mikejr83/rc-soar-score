import 'package:drift/drift.dart';

/// `ImportProvenance`: the table of import stamps, one column per model field.
///
/// The table is director data. `contest_id` and `stamped_entity_id` are plain
/// text, not references: a stamp must outlive the profile it describes, and a
/// contest delete removes its stamps through the repository so the removal
/// syncs.
@DataClassName('ImportProvenanceData')
class ImportProvenances extends Table {
  TextColumn get id => text()();

  /// The account the stamp belongs to.
  TextColumn get ownerAccountId => text()();

  /// The contest the stamp is in, when it is one.
  TextColumn get contestId => text().nullable()();

  /// The kind of entity the stamp describes.
  TextColumn get stampedEntityType => text()();

  /// The entity the stamp describes.
  TextColumn get stampedEntityId => text()();

  /// The source system the stamp is from.
  TextColumn get sourceSystem => text()();

  /// The source keys of the imported row as JSON.
  TextColumn get sourceKeys => text()();

  /// The source values of the imported row as JSON, or null.
  TextColumn get sourceValues => text().nullable()();

  /// The fingerprint of the imported file.
  TextColumn get fileFingerprint => text()();

  /// The key used to dedupe the stamp, when one applies.
  TextColumn get dedupeKey => text().nullable()();

  /// The import operation that created the stamp.
  TextColumn get importOperationId => text()();

  /// The version of the tool that made the stamp.
  TextColumn get toolVersion => text()();

  /// The UTC instant the stamp was imported.
  TextColumn get importedAt => text()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  /// The singular name the data-model docs use.
  @override
  String get tableName => 'import_provenance';

  @override
  Set<Column> get primaryKey => {id};

  /// One contest stamp per owner and competition. Rows without a dedupe key
  /// (participation and profile stamps) are never equal, so they never clash.
  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerAccountId, dedupeKey},
  ];
}

/// Columns of `import_provenance` that hold JSON as text.
const importProvenancesJsonColumns = <String>{'source_keys', 'source_values'};
