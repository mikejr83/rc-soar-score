import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'participant_profiles_table.dart';
import 'roles_table.dart';

/// `ContestParticipation`: the table of contest participations, one column per model field.
@DataClassName('ContestParticipationData')
class ContestParticipations extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The pilot profile this participation is for.
  TextColumn get participantProfileId =>
      text().references(ParticipantProfiles, #id)();

  /// The pilot's class, when set.
  TextColumn get classification => text().nullable()();

  /// The role the pilot has in the contest.
  TextColumn get roleId => text().references(Roles, #id)();

  /// The name of the role.
  TextColumn get roleName => text()();

  /// The type of the role.
  TextColumn get roleType => text().check(roleType.isIn(roleTypeValues))();

  /// The pilot's number in the contest, from 1.
  IntColumn get participantNumber => integer().nullable()();

  /// The stable identifier scoring tools use for the pilot.
  TextColumn get scoringUuid => text()();

  /// The round the pilot retired in, or null.
  IntColumn get retiredAtRound => integer().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestId, participantNumber},
    {contestId, scoringUuid},
    {contestId, participantProfileId},
  ];
}

/// Columns of `contest_participations` that hold JSON as text.
const contestParticipationsJsonColumns = <String>{};
