import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'installations_table.dart';

/// `SyncCursor`: the table of sync cursors, one column per model field.
@DataClassName('SyncCursorData')
class SyncCursors extends Table {
  TextColumn get id => text()();

  /// The installation the cursor is for.
  TextColumn get installationId => text().references(Installations, #id)();

  /// The contest the cursor is for, when it is one.
  TextColumn get contestId => text().nullable()();

  /// The account the cursor is for, when it is one.
  TextColumn get ownerAccountId =>
      text().nullable().references(Accounts, #id)();

  /// The sequence position the installation last synced to.
  IntColumn get lastSyncedSequence => integer()();

  /// The UTC instant the cursor last synced, or null.
  TextColumn get lastSyncedAt => text().nullable()();

  /// The UTC instant the cursor was last updated.
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {installationId, contestId},
    {installationId, ownerAccountId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK ((contest_id IS NULL) <> (owner_account_id IS NULL))',
  ];
}

/// Columns of `sync_cursors` that hold JSON as text.
const syncCursorsJsonColumns = <String>{};
