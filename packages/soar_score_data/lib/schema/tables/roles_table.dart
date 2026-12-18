import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `Role`: the table of roles, one column per model field.
@DataClassName('RoleData')
class Roles extends Table {
  TextColumn get id => text()();

  /// The account that owns the role, or null for a built-in one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The role's display name.
  TextColumn get displayName => text()();

  /// The role's type.
  TextColumn get type => text().check(type.isIn(roleTypeValues))();

  /// The UTC instant the role was archived, or null.
  TextColumn get archivedAt => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `roles` that hold JSON as text.
const rolesJsonColumns = <String>{};
