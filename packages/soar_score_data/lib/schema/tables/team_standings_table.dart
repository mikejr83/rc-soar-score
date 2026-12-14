import 'package:drift/drift.dart';

import '../../contests_table.dart';
import 'contest_configuration_revisions_table.dart';
import 'matrix_revisions_table.dart';
import 'teams_table.dart';

/// `TeamStanding`: the table of team standings, one column per model field.
@DataClassName('TeamStandingData')
class TeamStandings extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get teamId => text().references(Teams, #id)();

  /// The round the standing is as of.
  IntColumn get asOfRound => integer()();

  /// The team's place in the round's standings.
  IntColumn get place => integer()();

  /// Whether the team is tied with the place above or below.
  BoolColumn get isTied => boolean()();

  /// The team's total score in points.
  RealColumn get teamScore => real()();

  /// The participations counted for the team, as JSON.
  TextColumn get countedParticipations => text()();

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
    {teamId, asOfRound},
  ];
}

/// Columns of `team_standings` that hold JSON as text.
const teamStandingsJsonColumns = <String>{'counted_participations'};
