import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_configuration_revisions_table.dart';
import 'contest_participations_table.dart';
import 'matrix_revisions_table.dart';
import 'official_scores_table.dart';
import 'rounds_table.dart';
import 'score_placeholders_table.dart';

/// `FlightResult`: the table of flight results, one column per model field.
@DataClassName('FlightResultData')
class FlightResults extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get scorePlaceholderId =>
      text().references(ScorePlaceholders, #id)();
  TextColumn get officialScoreId => text().references(OfficialScores, #id)();
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();
  TextColumn get creditedRoundId => text().references(Rounds, #id)();

  /// The flight outcome: `scored` or `zero`.
  TextColumn get outcome => text().check(outcome.isIn(flightOutcomeValues))();

  /// The discipline raw score in points; never negative.
  RealColumn get rawPoints => real()();

  /// The landing bonus in points, or null when none was awarded.
  RealColumn get landingPoints => real().nullable()();

  /// The flight penalty in points, or null when none was applied.
  RealColumn get flightPenaltyPoints => real().nullable()();

  /// Cumulative whole-point penalties on the pilot's flights in the round, or
  /// null.
  IntColumn get cumulativePenalty => integer().nullable()();

  /// The selected flight's group score in points.
  RealColumn get groupScore => real()();

  /// True when this flight counts for the pilot's round.
  BoolColumn get isSelected => boolean()();

  /// True while the round's result is still preliminary.
  BoolColumn get isPreliminary => boolean()();
  TextColumn get configRevisionId =>
      text().references(ContestConfigurationRevisions, #id)();
  TextColumn get matrixRevisionId => text().references(MatrixRevisions, #id)();

  /// The calculation logic version this result was computed with.
  TextColumn get calculationVersion => text()();

  /// The UTC instant this row was computed.
  TextColumn get computedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {scorePlaceholderId},
  ];

  @override
  List<String> get customConstraints => ['CHECK (raw_points >= 0)'];
}

/// Columns of `flight_results` that hold JSON as text.
const flightResultsJsonColumns = <String>{};
