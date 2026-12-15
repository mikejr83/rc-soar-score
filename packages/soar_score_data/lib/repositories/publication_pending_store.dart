import 'package:drift/drift.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import '../schema/table_group.dart';
import '../sync/sql_placeholders.dart';

/// Pending public updates in the service database
/// (`publication_pending_updates`); see [core.PublicationPendingRepository].
///
/// Backend only: an installation has no such table, so [markForPlaceholder]
/// does nothing there and the reads answer nothing.
class PublicationPendingStore implements core.PublicationPendingRepository {
  PublicationPendingStore(this._db);

  final SoarScoreDatabase _db;

  bool get _available => _db.profile.groups.contains(TableGroup.backendOnly);

  /// Marks the round of the score slot [placeholderId] when its contest has
  /// a publication, by one atomic upsert. Call it inside the transaction
  /// that writes the official score: it joins that transaction.
  Future<void> markForPlaceholder(core.Id placeholderId, DateTime at) async {
    if (!_available) return;
    await _db.customStatement(
      portableSql(
        _db,
        'INSERT INTO publication_pending_updates '
        '(contest_id, round_id, version, marked_at) '
        'SELECT h.contest_id, a.scheduled_round_id, ?, ? '
        'FROM score_placeholders h '
        'JOIN matrix_assignments a ON a.id = h.assignment_id '
        'JOIN publication_identities p ON p.contest_id = h.contest_id '
        'WHERE h.id = ? '
        'ON CONFLICT (contest_id, round_id) DO UPDATE SET '
        'version = CASE WHEN excluded.version > '
        'publication_pending_updates.version THEN excluded.version '
        'ELSE publication_pending_updates.version + 1 END, '
        'marked_at = excluded.marked_at',
      ),
      [_generation(), _iso(at), placeholderId.value],
    );
  }

  @override
  Future<List<core.PendingPublication>> listForContest(
    core.Id contestId,
  ) async {
    if (!_available) return const [];
    final rows = await _db
        .customSelect(
          portableSql(
            _db,
            'SELECT contest_id, round_id, version, marked_at '
            'FROM publication_pending_updates WHERE contest_id = ? '
            'ORDER BY round_id',
          ),
          variables: [Variable<String>(contestId.value)],
        )
        .get();
    return [for (final row in rows) _decode(row)];
  }

  @override
  Future<int> clear(
    core.Id contestId,
    Iterable<core.PendingPublication> seen,
  ) async {
    if (!_available) return 0;
    var removed = 0;
    await _db.transaction(() async {
      for (final entry in seen) {
        final rows = await _db
            .customSelect(
              portableSql(
                _db,
                'DELETE FROM publication_pending_updates '
                'WHERE contest_id = ? AND round_id = ? AND version = ? '
                'RETURNING round_id',
              ),
              variables: [
                Variable<String>(contestId.value),
                Variable<String>(entry.roundId.value),
                Variable<int>(entry.version),
              ],
            )
            .get();
        removed += rows.length;
      }
    });
    return removed;
  }

  @override
  Future<List<core.Id>> contestsWithPending() async {
    if (!_available) return const [];
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT contest_id FROM publication_pending_updates '
          'ORDER BY contest_id',
        )
        .get();
    return [
      for (final row in rows) core.Id.parse(row.read<String>('contest_id')),
    ];
  }

  core.PendingPublication _decode(QueryRow row) => core.PendingPublication(
    contestId: core.Id.parse(row.read<String>('contest_id')),
    roundId: core.Id.parse(row.read<String>('round_id')),
    version: row.read<int>('version'),
    markedAt: DateTime.parse(row.read<String>('marked_at')).toUtc(),
  );

  static String _iso(DateTime at) => at.toUtc().toIso8601String();

  /// A new mark's generation: the current time in microseconds, so the generation of
  /// a row deleted by a publish is never reached again by a later mark of the
  /// same round (a repeated one would reuse the publication key of the
  /// earlier state). A mark of an existing row goes past its generation.
  static int _generation() => DateTime.now().toUtc().microsecondsSinceEpoch;
}
