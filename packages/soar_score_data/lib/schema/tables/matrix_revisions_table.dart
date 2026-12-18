import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';

/// `MatrixRevision`: the table of matrix revisions, one column per model field.
@DataClassName('MatrixRevisionData')
class MatrixRevisions extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The matrix revision number, from 1.
  IntColumn get revisionNumber => integer()();

  /// The earlier revision this one replaced, or null.
  TextColumn get previousRevisionId =>
      text().nullable().references(MatrixRevisions, #id)();

  /// The first round the matrix covers.
  IntColumn get firstRound => integer()();

  /// The last round the matrix covers.
  IntColumn get lastRound => integer()();

  /// How the matrix was drawn.
  TextColumn get drawMode => text().check(drawMode.isIn(drawModeValues))();

  /// The seed the draw used.
  IntColumn get randomSeed => integer()();

  /// The draw algorithm version used.
  TextColumn get algorithmVersion => text()();

  /// The draw settings as JSON.
  TextColumn get drawConfig => text()();

  /// The seeding snapshot as JSON.
  TextColumn get seedingSnapshot => text()();

  /// A summary of the draw's fairness, as JSON.
  TextColumn get fairnessSummary => text().nullable()();

  /// Why this revision was created, or null.
  TextColumn get reason => text().nullable()();

  /// The account that created the revision.
  TextColumn get createdBy => text()();

  /// The UTC instant the revision was created.
  TextColumn get createdAt => text()();

  /// The account that finalized the revision, or null.
  TextColumn get finalizedBy => text().nullable()();

  /// The UTC instant the revision was finalized, or null.
  TextColumn get finalizedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestId, revisionNumber},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (first_round >= 1 AND first_round <= last_round)',
  ];
}

/// Columns of `matrix_revisions` that hold JSON as text.
const matrixRevisionsJsonColumns = <String>{
  'draw_config',
  'seeding_snapshot',
  'fairness_summary',
};
