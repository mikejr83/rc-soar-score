import 'package:drift/drift.dart';

import 'discipline_profiles_table.dart';
import 'landing_tables_table.dart';

/// `ContestConfigurationPreset`: the table of contest configuration presets, one column per model field.
@DataClassName('ContestConfigurationPresetData')
class ContestConfigurationPresets extends Table {
  TextColumn get id => text()();

  /// The account that owns the preset.
  TextColumn get ownerAccountId => text()();

  /// The discipline profile the preset uses.
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The preset's name.
  TextColumn get name => text()();

  /// The preset's description, when set.
  TextColumn get description => text().nullable()();

  /// The preset's settings as JSON.
  TextColumn get config => text()();

  /// The landing table the preset uses, or null.
  TextColumn get landingTableId =>
      text().references(LandingTables, #id).nullable()();

  /// The UTC instant the preset was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the preset was last updated.
  TextColumn get updatedAt => text()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `contest_configuration_presets` that hold JSON as text.
const contestConfigurationPresetsJsonColumns = <String>{'config'};
