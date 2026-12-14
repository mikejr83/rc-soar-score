import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'accounts_table.dart';

/// `Installation`: the table of installations, one column per model field.
@DataClassName('InstallationData')
class Installations extends Table {
  TextColumn get id => text()();

  /// The account that owns the installation.
  TextColumn get ownerAccountId => text().references(Accounts, #id)();

  /// The installation's label.
  TextColumn get label => text()();

  /// The installation's platform.
  TextColumn get platform => text().check(platform.isIn(platformValues))();

  /// The UTC instant the installation was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the installation was last seen, or null.
  TextColumn get lastSeenAt => text().nullable()();

  /// The UTC instant the installation last synced, or null.
  TextColumn get lastSyncAt => text().nullable()();

  /// The installation's system-data sequence position.
  IntColumn get systemDataSeq => integer()();

  /// The UTC instant the installation was revoked, or null.
  TextColumn get revokedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `installations` that hold JSON as text.
const installationsJsonColumns = <String>{};
