import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `LandingTable`: the table of landing tables, one column per model field.
@DataClassName('LandingTableData')
class LandingTables extends Table {
  TextColumn get id => text()();

  /// The account that owns the table, or null for a built-in one.
  TextColumn get ownerAccountId => text().nullable()();

  /// The table's name.
  TextColumn get name => text()();

  /// The unit the table's inputs are in, e.g. meters.
  TextColumn get inputUnit =>
      text().check(inputUnit.isIn(landingInputUnitValues))();

  /// The UTC instant the table was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `landing_tables` that hold JSON as text.
const landingTablesJsonColumns = <String>{};
