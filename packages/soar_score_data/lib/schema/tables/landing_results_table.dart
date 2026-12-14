import 'package:drift/drift.dart';

import 'landing_tables_table.dart';

/// `LandingResult`: the table of landing results, one column per model field.
@DataClassName('LandingResultData')
class LandingResults extends Table {
  TextColumn get id => text()();
  TextColumn get landingTableId => text().references(LandingTables, #id)();

  /// The landing key, e.g. the distance band or landing type.
  TextColumn get entryKey => text()();

  /// The text shown for the entry.
  TextColumn get displayValue => text()();

  /// The points the landing is worth.
  IntColumn get pointValue => integer()();

  /// The entry's position in the table, from 1.
  IntColumn get ordinalPosition => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {landingTableId, entryKey},
    {landingTableId, ordinalPosition},
  ];
}

/// Columns of `landing_results` that hold JSON as text.
const landingResultsJsonColumns = <String>{};
