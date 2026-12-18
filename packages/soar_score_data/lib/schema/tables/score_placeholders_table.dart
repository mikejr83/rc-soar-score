import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_participations_table.dart';
import 'matrix_assignments_table.dart';

/// `ScorePlaceholder`: the table of score placeholders, one column per model field.
@DataClassName('ScorePlaceholderData')
class ScorePlaceholders extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();
  TextColumn get assignmentId => text().references(MatrixAssignments, #id)();

  /// The placeholder's state, e.g. not entered, entered, or official.
  TextColumn get state =>
      text().check(state.isIn(scorePlaceholderStateValues))();

  /// The official score revision currently held, starting at 0.
  IntColumn get scoreRevision => integer()();

  /// The attempt awaiting officialization, or null.
  TextColumn get currentAttemptId => text().nullable()();

  /// The account holding the score lock, or null.
  TextColumn get lockedBy => text().nullable()();

  /// The UTC instant the lock was taken, or null.
  TextColumn get lockedAt => text().nullable()();

  /// The revision the automatic review closed at, or null.
  IntColumn get reviewClosedScoreRevision => integer().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {assignmentId},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (score_revision >= 0)',
    'CHECK ((locked_by IS NULL) = (locked_at IS NULL))',
  ];
}

/// Columns of `score_placeholders` that hold JSON as text.
const scorePlaceholdersJsonColumns = <String>{};
