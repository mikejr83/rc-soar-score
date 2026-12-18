import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'discipline_profiles_table.dart';

/// `DisciplineFormula`: the table of discipline formulas, one column per model field.
@DataClassName('DisciplineFormulaData')
class DisciplineFormulas extends Table {
  TextColumn get id => text()();
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The formula's stable key within the profile.
  TextColumn get formulaKey => text()();

  /// The formula's description, when set.
  TextColumn get description => text().nullable()();

  /// The human-readable formula.
  TextColumn get formulaText => text()();

  /// The kind of formula.
  TextColumn get formulaType =>
      text().check(formulaType.isIn(formulaTypeValues))();

  /// The fields the formula reads, as JSON.
  TextColumn get inputs => text()();

  /// The fields the formula writes, as JSON.
  TextColumn get outputs => text().nullable()();

  /// The formulas this one depends on, as JSON.
  TextColumn get dependsOn => text()();

  /// Whether the formula is the discipline's main score.
  BoolColumn get isPrimary => boolean()();

  /// The formula's order in the list.
  IntColumn get displayOrder => integer()();

  /// The UTC instant the formula was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {disciplineProfileId, formulaKey},
  ];
}

/// Columns of `discipline_formulas` that hold JSON as text.
const disciplineFormulasJsonColumns = <String>{
  'inputs',
  'outputs',
  'depends_on',
};
