import 'package:drift/drift.dart';

import '../../contests_table.dart';
import 'contest_participations_table.dart';
import 'model_catalogs_table.dart';

/// `ContestModelLink`: the table of contest model links, one column per model field.
@DataClassName('ContestModelLinkData')
class ContestModelLinks extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The participation the model link is for.
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();

  /// The model catalog the link points to, or null.
  TextColumn get modelCatalogId => text()
      .references(ModelCatalogs, #id, onDelete: KeyAction.setNull)
      .nullable()();

  /// The model's name in the contest.
  TextColumn get modelName => text()();

  /// The model's manufacturer, when set.
  TextColumn get manufacturer => text().nullable()();

  /// The model's identifying id, when set.
  TextColumn get modelId => text().nullable()();

  /// The model's contest-specific id, when set.
  TextColumn get contestSpecificIdentifier => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `contest_model_links` that hold JSON as text.
const contestModelLinksJsonColumns = <String>{};
