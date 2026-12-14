import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'score_attempts_table.dart';
import 'score_placeholders_table.dart';

/// `OfficialScore`: the table of official scores, one column per model field.
@DataClassName('OfficialScoreData')
class OfficialScores extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get scorePlaceholderId =>
      text().references(ScorePlaceholders, #id)();
  TextColumn get scoreAttemptId => text().references(ScoreAttempts, #id)();

  /// The official-score revision number, starting at 1.
  IntColumn get scoreRevision => integer()();

  /// The JSON of the official score components, keyed like the discipline
  /// profile.
  TextColumn get components => text()();

  /// The UTC instant the official score was set.
  TextColumn get setAt => text()();

  /// The account that set the score, or null when set automatically.
  TextColumn get setBy => text().nullable()();

  /// The reason the official score was set.
  TextColumn get reason => text()();

  /// Whether the score was selected `Manual`ly or `Automatic`ally.
  TextColumn get selectionOrigin => text()
      .withDefault(const Constant('Manual'))
      .check(selectionOrigin.isIn(selectionOriginValues))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {scorePlaceholderId, scoreRevision},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (score_revision >= 1)',
    "CHECK ((selection_origin = 'Automatic') = (set_by IS NULL))",
  ];
}

/// Columns of `official_scores` that hold JSON as text.
const officialScoresJsonColumns = <String>{'components'};
