import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'discipline_profiles_table.dart';

/// `DisciplineConfigField`: the table of discipline config fields, one column per model field.
@DataClassName('DisciplineConfigFieldData')
class DisciplineConfigFields extends Table {
  TextColumn get id => text()();
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The field's stable key within the profile.
  TextColumn get fieldKey => text()();

  /// The kind of configuration field.
  TextColumn get fieldType =>
      text().check(fieldType.isIn(configFieldTypeValues))();

  /// The field's display name.
  TextColumn get name => text()();

  /// The field's description, when set.
  TextColumn get description => text().nullable()();

  /// The field's unit, e.g. meters or seconds.
  TextColumn get unit => text().nullable()();

  /// Whether the field must be provided.
  BoolColumn get required => boolean()();

  /// The field's default value as JSON, when set.
  TextColumn get defaultValue => text().nullable()();

  /// The choices the field offers, as JSON.
  TextColumn get options => text().nullable()();

  /// The field's validation rules as JSON, when set.
  TextColumn get validation => text().nullable()();

  /// The field's order in the list.
  IntColumn get displayOrder => integer()();

  /// The UTC instant the field was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {disciplineProfileId, fieldKey},
  ];
}

/// Columns of `discipline_config_fields` that hold JSON as text.
const disciplineConfigFieldsJsonColumns = <String>{
  'default_value',
  'options',
  'validation',
};
