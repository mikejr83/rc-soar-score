import 'package:drift/drift.dart';

import '../../contests_table.dart';

/// Rounds of a published contest whose official scores changed since the
/// public projection last showed them (#1187): one row per contest and round.
///
/// Operational state of the service, not an entity: it never syncs, is never
/// exported and holds no contest data beyond ids. The score write sets the
/// row in its own transaction ([version] counts how often); a successful
/// publish deletes the rows it read before building, if still at that
/// version.
@DataClassName('PublicationPendingUpdateData')
class PublicationPendingUpdates extends Table {
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The round the changed score is flown in; no key, since a dropped round
  /// only leaves a stale entry that the next publish clears.
  TextColumn get roundId => text()();

  /// How many times the round was marked (1 for the first). Rows are kept
  /// after a publish, so this only grows and a version is never reused: the
  /// publication key of a pending state can never repeat.
  IntColumn get version => integer()();

  /// The version a publish has shown; the round is pending while [version]
  /// is greater.
  IntColumn get publishedVersion => integer().withDefault(const Constant(0))();

  /// For the contest-level entry (the round id is the contest's own id): how
  /// many times a change to what the contest identity shows (name, dates,
  /// venue, results visibility, completion) was marked. A publish compares
  /// the contest identity only while this is greater than
  /// [publishedIdentityVersion], so a pending roster or matrix change never
  /// publishes a staged contest edit (#1206).
  IntColumn get identityVersion => integer().withDefault(const Constant(0))();

  /// The identity version a publish has shown.
  IntColumn get publishedIdentityVersion =>
      integer().withDefault(const Constant(0))();

  /// The contest row (JSON) as the latest sync write that changed the
  /// contest identity left it, so a recovery publishes the accepted values
  /// even when a later hosted edit is staged (#1206). Cleared when a publish
  /// shows that identity change.
  TextColumn get identitySnapshot => text().nullable()();

  /// When the round was last marked, UTC, ISO 8601 with milliseconds.
  TextColumn get markedAt => text()();

  @override
  Set<Column> get primaryKey => {contestId, roundId};

  @override
  List<String> get customConstraints => [
    'CHECK (version >= 1 AND published_version >= 0 AND published_version <= version)',
    'CHECK (identity_version >= 0 AND published_identity_version >= 0 AND published_identity_version <= identity_version AND identity_version <= version)',
  ];
}
