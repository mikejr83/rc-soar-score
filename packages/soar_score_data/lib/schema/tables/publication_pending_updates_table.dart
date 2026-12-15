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

  /// The generation of the latest mark (microseconds since the epoch, raised
  /// by one for a mark in the same microsecond); never reused after a delete.
  IntColumn get version => integer()();

  /// When the round was last marked, UTC, ISO 8601 with milliseconds.
  TextColumn get markedAt => text()();

  @override
  Set<Column> get primaryKey => {contestId, roundId};

  @override
  List<String> get customConstraints => ['CHECK (version >= 1)'];
}
