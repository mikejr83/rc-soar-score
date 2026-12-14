import 'package:drift/drift.dart';

import 'discipline_profiles_table.dart';

/// `DisciplineValidation`: the table of discipline validations, one column per model field.
@DataClassName('DisciplineValidationData')
class DisciplineValidations extends Table {
  TextColumn get id => text()();
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The fields the validation spans, as JSON.
  TextColumn get fieldKeys => text()();

  /// The kind of constraint.
  TextColumn get constraintType => text()();

  /// The validation's description, when set.
  TextColumn get description => text().nullable()();

  /// The rounds or states the validation applies to, as JSON.
  TextColumn get appliesTo => text().nullable()();

  /// The message shown when it fails, when set.
  TextColumn get message => text().nullable()();

  /// The validation's order in the list.
  IntColumn get displayOrder => integer()();

  /// The UTC instant the validation was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {disciplineProfileId, fieldKeys, constraintType},
  ];
}

/// Columns of `discipline_validations` that hold JSON as text.
const disciplineValidationsJsonColumns = <String>{'field_keys', 'applies_to'};
