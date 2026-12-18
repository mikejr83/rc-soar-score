import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'accounts_table.dart';
import 'publication_identities_table.dart';

/// `PublicationProjection`: the table of publication projections, one column per model field.
@DataClassName('PublicationProjectionData')
class PublicationProjections extends Table {
  TextColumn get id => text()();

  /// The publication the projection is for.
  TextColumn get publicationId =>
      text().references(PublicationIdentities, #id)();

  /// The projection's revision, from 1.
  IntColumn get projectionRevision => integer()();

  /// The contest revision the projection used.
  IntColumn get contestRevision => integer()();

  /// The configuration revision the projection used.
  IntColumn get configRevision => integer()();

  /// The matrix revision the projection used.
  IntColumn get matrixRevision => integer()();

  /// The discipline type of the projection.
  TextColumn get disciplineType =>
      text().check(disciplineType.isIn(disciplineTypeValues))();

  /// The discipline rules version the projection used.
  IntColumn get disciplineRulesVersion => integer()();

  /// The calculation version the projection used.
  TextColumn get calculationVersion => text()();

  /// The contest's identity details as JSON.
  TextColumn get contestIdentity => text()();

  /// The published participants as JSON, or null.
  TextColumn get participants => text().nullable()();

  /// The published teams as JSON, or null.
  TextColumn get teams => text().nullable()();

  /// The published matrix details as JSON, or null.
  TextColumn get matrixInfo => text().nullable()();

  /// The published scores as JSON, or null.
  TextColumn get scores => text().nullable()();

  /// The published standings as JSON, or null.
  TextColumn get standings => text().nullable()();

  /// The calculation metadata as JSON, or null.
  TextColumn get calculationMetadata => text().nullable()();

  /// The UTC instant the projection was published.
  TextColumn get publishedAt => text()();

  /// The account that published the projection, or null.
  TextColumn get publishedBy => text().nullable().references(Accounts, #id)();

  /// The idempotency key of the request that created the projection.
  TextColumn get clientMutationId => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {publicationId, projectionRevision},
    {publicationId, clientMutationId},
  ];
}

/// Columns of `publication_projections` that hold JSON as text.
const publicationProjectionsJsonColumns = <String>{
  'contest_identity',
  'participants',
  'teams',
  'matrix_info',
  'scores',
  'standings',
  'calculation_metadata',
};
