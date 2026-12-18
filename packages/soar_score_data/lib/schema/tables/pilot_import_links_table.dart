import 'package:drift/drift.dart';

/// Confirmed source pilot associations; independent of provenance history.
@DataClassName('PilotImportLinkData')
class PilotImportLinks extends Table {
  TextColumn get id => text()();

  /// The account the import link belongs to.
  TextColumn get ownerAccountId => text()();

  /// The source system the link is from.
  TextColumn get sourceSystem => text()();

  /// The pilot's number in the source system.
  IntColumn get sourcePilotNo => integer()();

  /// The participant profile the link maps to.
  TextColumn get participantProfileId => text()();

  /// The values from the source system as JSON.
  TextColumn get sourceValues => text()();

  /// The UTC instant the link was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the link was last updated.
  TextColumn get updatedAt => text()();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerAccountId, sourceSystem, sourcePilotNo},
  ];
}
