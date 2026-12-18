import 'package:drift/drift.dart';

import '../../contests_table.dart';
import 'contest_configuration_presets_table.dart';
import 'discipline_profiles_table.dart';
import 'landing_tables_table.dart';

/// `ContestConfigurationRevision`: the table of contest configuration revisions, one column per model field.
@DataClassName('ContestConfigurationRevisionData')
class ContestConfigurationRevisions extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The configuration revision number, from 1.
  IntColumn get revisionNumber => integer()();

  /// The discipline profile the configuration uses.
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The preset the configuration came from, or null.
  TextColumn get sourcePresetId => text()
      .references(ContestConfigurationPresets, #id, onDelete: KeyAction.setNull)
      .nullable()();

  /// The configuration settings as JSON.
  TextColumn get config => text()();

  /// The landing table the configuration uses, or null.
  TextColumn get landingTableId =>
      text().references(LandingTables, #id).nullable()();

  /// The account that created the revision.
  TextColumn get createdBy => text()();

  /// Notes on the change, when set.
  TextColumn get notes => text().nullable()();

  /// The UTC instant the revision was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestId, revisionNumber},
  ];
}

/// Columns of `contest_configuration_revisions` that hold JSON as text.
const contestConfigurationRevisionsJsonColumns = <String>{'config'};
