import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `MutationRecord`: the outbox on a client and the accepted log on the server.
///
/// No foreign keys: a record must outlive the entity and contest it names.
/// Exactly one of `contest_id` and `owner_account_id` is set, and a client
/// mutation id is unique within its scope, which makes a retried request
/// idempotent.
@DataClassName('MutationRecordData')
class MutationRecords extends Table {
  TextColumn get id => text()();

  /// The contest the mutation is in, when it is one.
  TextColumn get contestId => text().nullable()();

  /// The account the mutation belongs to, when it is one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The mutation's position in its scope's log, when it has one.
  IntColumn get sequence => integer().nullable()();

  /// The kind of entity the mutation changes.
  TextColumn get entityType => text()();

  /// The entity the mutation changes.
  TextColumn get entityId => text()();

  /// The revision the mutation was based on, when it has one.
  IntColumn get baseRevision => integer().nullable()();

  /// The client's idempotency key for the request.
  TextColumn get clientMutationId => text()();

  /// The account that made the mutation, when one did.
  TextColumn get actorId => text().nullable()();

  /// The authority the mutation was made under.
  TextColumn get authority => text().check(authority.isIn(authorityValues))();

  /// The installation the mutation came from, when it was one.
  TextColumn get sourceInstallationId => text().nullable()();

  /// The device the mutation came from, when known.
  TextColumn get sourceDevice => text().nullable()();

  /// The client's UTC instant the mutation was made.
  TextColumn get clientTime => text()();

  /// The server's UTC instant the mutation was accepted, or null.
  TextColumn get serverAcceptanceTime => text().nullable()();

  /// The server's UTC instant the mutation was rejected, or null.
  TextColumn get serverRejectionTime => text().nullable()();

  /// The UTC instant the director dismissed a refusal of this mutation on the
  /// sync page, or null. Local-only: it never changes the outcome, and the
  /// service ignores it (version 7, #499).
  TextColumn get acknowledgedAt => text().nullable()();

  /// A `VersionedPayload` as JSON text.
  TextColumn get payload => text()();

  /// Whether the mutation was accepted or rejected.
  TextColumn get outcome => text().check(outcome.isIn(mutationOutcomeValues))();

  /// The code of the outcome, when set.
  TextColumn get reasonCode => text().nullable()();

  /// The message on the outcome, when set.
  TextColumn get errorMessage => text().nullable()();

  /// The mutation this one depends on, when it has one.
  TextColumn get dependsOnMutationId => text().nullable()();

  /// Groups the records one operation wrote (a score promotion); pages of
  /// changes never split a group.
  TextColumn get aggregateId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestId, clientMutationId},
    {ownerAccountId, clientMutationId},
    {contestId, sequence},
    {ownerAccountId, sequence},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK ((contest_id IS NULL) <> (owner_account_id IS NULL))',
    "CHECK (sequence IS NULL OR outcome = 'Accepted')",
  ];
}
