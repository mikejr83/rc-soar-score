import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `ConflictRecord`: a competing mutation that lost, or needs a decision.
@DataClassName('ConflictRecordData')
class ConflictRecords extends Table {
  TextColumn get id => text()();

  /// The contest the conflict is in, when it is one.
  TextColumn get contestId => text().nullable()();

  /// The account the conflict belongs to, when it is one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The kind of entity the conflict is about.
  TextColumn get entityType => text()();

  /// The entity the conflict is about.
  TextColumn get entityId => text()();

  /// The mutation that won, when one did.
  TextColumn get acceptedMutationId => text().nullable()();

  /// The mutation that lost.
  TextColumn get competingMutationId => text()();

  /// The code of the conflict.
  TextColumn get reasonCode => text()();

  /// The human reason for the conflict, when set.
  TextColumn get reason => text().nullable()();

  /// Whether the conflict needs a decision.
  BoolColumn get requiresAction =>
      boolean().withDefault(const Constant(true))();

  /// How the conflict was resolved.
  TextColumn get resolution =>
      text().check(resolution.isIn(conflictResolutionValues))();

  /// The choice made in the resolution, when one was made.
  TextColumn get resolutionChoice => text().nullable().check(
    resolutionChoice.isIn(conflictResolutionChoiceValues),
  )();

  /// The UTC instant the conflict was recorded.
  TextColumn get createdAt => text()();

  /// The UTC instant the conflict was resolved, or null.
  TextColumn get resolvedAt => text().nullable()();

  /// The account that resolved the conflict, or null.
  TextColumn get resolvedBy => text().nullable()();

  /// When and by whom the director marked a silent record reviewed (v5).
  TextColumn get acknowledgedAt => text().nullable()();
  TextColumn get acknowledgedBy => text().nullable()();

  /// JSON: the entity state the service applied, and the colliding mutation's.
  TextColumn get acceptedPayload => text().nullable()();
  TextColumn get competingPayload => text().nullable()();

  /// The revision of the entity the conflict is about, when recorded.
  IntColumn get entityRevision => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((contest_id IS NULL) <> (owner_account_id IS NULL))',
  ];
}

/// Columns of `conflict_records` that hold JSON as text.
const conflictRecordsJsonColumns = <String>{
  'accepted_payload',
  'competing_payload',
};
