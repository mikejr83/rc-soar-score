import 'package:drift/drift.dart';

import '../../contests_table.dart';
import 'contest_configuration_revisions_table.dart';
import 'contest_participations_table.dart';
import 'matrix_revisions_table.dart';

/// `ParticipationStanding`: the table of participation standings, one column per model field.
@DataClassName('ParticipationStandingData')
class ParticipationStandings extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();

  /// The round the standing is as of.
  IntColumn get asOfRound => integer()();

  /// The pilot's place in the round's standings.
  IntColumn get place => integer()();

  /// Whether the pilot is tied with the place above or below.
  BoolColumn get isTied => boolean()();

  /// The pilot's raw total points, before penalties.
  RealColumn get rawTotal => real()();

  /// The rounds dropped from the total, as JSON.
  TextColumn get droppedRounds => text()();

  /// The pilot's total penalty points.
  RealColumn get penaltyTotal => real()();

  /// The pilot's overall score in points.
  RealColumn get overallScore => real()();

  /// Whether the standing is still preliminary.
  BoolColumn get isPreliminary => boolean()();

  /// The configuration revision the standing used.
  TextColumn get configRevisionId =>
      text().references(ContestConfigurationRevisions, #id)();

  /// The matrix revision the standing used.
  TextColumn get matrixRevisionId => text().references(MatrixRevisions, #id)();

  /// The calculation version the standing used.
  TextColumn get calculationVersion => text()();

  /// The UTC instant the standing was computed.
  TextColumn get computedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestParticipationId, asOfRound},
  ];
}

/// Columns of `participation_standings` that hold JSON as text.
const participationStandingsJsonColumns = <String>{'dropped_rounds'};
