import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `AuditEvent`: the immutable audit trail. Director-only detail, so it is
/// private data and never part of a publication.
@DataClassName('AuditEventData')
class AuditEvents extends Table {
  TextColumn get id => text()();

  /// The kind of entity the event is about.
  TextColumn get entityType => text()();

  /// The entity the event is about.
  TextColumn get entityId => text()();

  /// The contest the event is in, when it is one.
  TextColumn get contestId => text().nullable()();

  /// The account the event belongs to, when it is one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The publication the event is about, when it is one.
  TextColumn get publicationId => text().nullable()();

  /// What happened.
  TextColumn get action => text().check(action.isIn(auditActionValues))();

  /// The account that acted, when one did.
  TextColumn get actorId => text().nullable()();

  /// The authority the action was made under.
  TextColumn get authority => text().check(authority.isIn(authorityValues))();

  /// The installation that acted, when it was one.
  TextColumn get installationId => text().nullable()();

  /// The device that acted, when known.
  TextColumn get device => text().nullable()();

  /// The revision the action was based on, when one applies.
  IntColumn get baseRevision => integer().nullable()();

  /// The revision the action produced, when one applies.
  IntColumn get resultingRevision => integer().nullable()();

  /// The server's UTC instant the event was recorded.
  TextColumn get serverTimestamp => text()();

  /// The client's UTC instant the action happened, when recorded.
  TextColumn get clientTimestamp => text().nullable()();

  /// The reason for the action, when given.
  TextColumn get reason => text().nullable()();

  /// Whether the action succeeded or was refused.
  TextColumn get outcome => text().check(outcome.isIn(auditOutcomeValues))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((CASE WHEN contest_id IS NULL THEN 0 ELSE 1 END) + '
        '(CASE WHEN owner_account_id IS NULL THEN 0 ELSE 1 END) + '
        '(CASE WHEN publication_id IS NULL THEN 0 ELSE 1 END) <= 1)',
  ];
}
