import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `Tombstone`: the record that an entity was deleted, kept until every
/// installation has acknowledged it.
@DataClassName('TombstoneData')
class Tombstones extends Table {
  TextColumn get id => text()();

  /// The contest the deleted entity was in, when it was one.
  TextColumn get contestId => text().nullable()();

  /// The account the deleted entity belonged to, when it was one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The kind of entity that was deleted.
  TextColumn get entityType => text()();

  /// The entity that was deleted.
  TextColumn get entityId => text()();

  /// The tombstone's status.
  TextColumn get status => text().check(status.isIn(tombstoneStatusValues))();

  /// The UTC instant the entity was deleted.
  TextColumn get deletedAt => text()();

  /// The UTC instant the last installation acknowledged the deletion, or null.
  TextColumn get acknowledgedAt => text().nullable()();

  /// The UTC instant after which the tombstone may be purged, or null.
  TextColumn get purgeAfter => text().nullable()();

  /// The reason the entity was deleted, when set.
  TextColumn get deletionReason => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {entityType, entityId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK ((contest_id IS NULL) <> (owner_account_id IS NULL))',
  ];
}
