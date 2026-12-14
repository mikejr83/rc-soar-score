import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'landing_tables_table.dart';

/// `DisciplineProfile`: the table of discipline profiles, one column per model field.
@DataClassName('DisciplineProfileData')
class DisciplineProfiles extends Table {
  TextColumn get id => text()();

  /// The discipline, e.g. `F5J`, `F3J`, `ALES`, or `ThermalDuration`.
  TextColumn get type => text().check(type.isIn(disciplineTypeValues))();

  /// The profile version, from 1.
  IntColumn get version => integer()();

  /// The profile's display name.
  TextColumn get name => text()();

  /// The profile's description, when set.
  TextColumn get description => text().nullable()();

  /// The profile's category.
  TextColumn get category =>
      text().check(category.isIn(disciplineCategoryValues))();

  /// The landing table used by default, or null.
  TextColumn get defaultLandingTableId =>
      text().references(LandingTables, #id).nullable()();

  /// The default contest options as JSON, when set.
  TextColumn get defaultOptions => text().nullable()();

  /// The profile's status, e.g. active or superseded.
  TextColumn get status => text().check(status.isIn(profileStatusValues))();

  /// The profile that replaced this one, or null.
  TextColumn get supersededBy =>
      text().references(DisciplineProfiles, #id).nullable()();

  /// The account that created the profile.
  TextColumn get createdBy => text()();

  /// The UTC instant the profile was created.
  TextColumn get createdAt => text()();

  /// The account that last updated the profile, or null.
  TextColumn get updatedBy => text().nullable()();

  /// The UTC instant the profile was last updated, or null.
  TextColumn get updatedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {type, version},
  ];
}

/// Columns of `discipline_profiles` that hold JSON as text.
const disciplineProfilesJsonColumns = <String>{'default_options'};
