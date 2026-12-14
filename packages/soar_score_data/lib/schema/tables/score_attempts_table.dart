import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_configuration_revisions_table.dart';
import 'matrix_revisions_table.dart';
import 'score_placeholders_table.dart';

/// `ScoreAttempt`: the table of score attempts, one column per model field.
@DataClassName('ScoreAttemptData')
class ScoreAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get scorePlaceholderId =>
      text().references(ScorePlaceholders, #id)();
  TextColumn get configRevisionId =>
      text().references(ContestConfigurationRevisions, #id)();
  TextColumn get matrixRevisionId => text().references(MatrixRevisions, #id)();

  /// The raw score components as JSON, keyed like the discipline profile.
  TextColumn get rawComponents => text()();

  /// The account that made the attempt.
  TextColumn get actorId => text()();

  /// The authority the attempt was made under.
  TextColumn get authority => text().check(authority.isIn(authorityValues))();

  /// The invitation the attempt came through, for a guest, or null.
  TextColumn get invitationId => text().nullable()();

  /// The device the attempt came from, when known.
  TextColumn get sourceDevice => text().nullable()();

  /// The idempotency key of the request that stored the attempt.
  TextColumn get clientMutationId => text()();

  /// The score revision the attempt was based on.
  IntColumn get baseScoreRevision => integer()();

  /// The UTC instant the attempt was accepted.
  TextColumn get acceptedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestId, clientMutationId},
  ];
}

/// Columns of `score_attempts` that hold JSON as text.
const scoreAttemptsJsonColumns = <String>{'raw_components'};
