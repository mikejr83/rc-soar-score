import 'dart:convert';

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
        '(contest_id, round_id, version, published_version, marked_at) '
        'SELECT h.contest_id, a.scheduled_round_id, 1, 0, ? '
        'FROM score_placeholders h '
        'JOIN matrix_assignments a ON a.id = h.assignment_id '
        'JOIN publication_identities p ON p.contest_id = h.contest_id '
        'WHERE h.id = ? '
        'ON CONFLICT (contest_id, round_id) DO UPDATE SET '
        'version = publication_pending_updates.version + 1, '
        'marked_at = excluded.marked_at',
      ),
      [_iso(at), placeholderId.value],
    );
  }

  /// Marks the contest itself (a change that is not a score), when it has a
  /// publication. The entry's round id is the contest's id, which no round
  /// has, so publishes treat it as shown and always clear it. Joins the
  /// caller's transaction.
  ///
  /// [identity] says the change is to what the contest identity shows
  /// (details, results visibility, completion), which makes the next publish
  /// compare the contest identity (#1206).
  Future<void> markForContest(
    core.Id contestId,
    DateTime at, {
    bool identity = false,
    Map<String, Object?>? identityContest,
  }) async {
    if (!_available) return;
    final step = identity ? 1 : 0;
    final snapshot = identity && identityContest != null
        ? jsonEncode(identityContest)
        : null;
    await _db.customStatement(
      portableSql(
        _db,
        'INSERT INTO publication_pending_updates '
        '(contest_id, round_id, version, published_version, identity_version, '
        'identity_snapshot, marked_at) '
        'SELECT p.contest_id, p.contest_id, 1, 0, $step, ?, ? '
        'FROM publication_identities p WHERE p.contest_id = ? '
        'ON CONFLICT (contest_id, round_id) DO UPDATE SET '
        'version = publication_pending_updates.version + 1, '
        'identity_version = publication_pending_updates.identity_version '
        '+ $step, '
        'identity_snapshot = COALESCE(excluded.identity_snapshot, '
        'publication_pending_updates.identity_snapshot), '
        'marked_at = excluded.marked_at',
      ),
      [snapshot, _iso(at), contestId.value],
    );
  }

  /// As [markForPlaceholder], for the round of the assignment [assignmentId].
  Future<void> markForAssignment(core.Id assignmentId, DateTime at) async {
    if (!_available) return;
    await _db.customStatement(
      portableSql(
        _db,
        'INSERT INTO publication_pending_updates '
        '(contest_id, round_id, version, published_version, marked_at) '
        'SELECT a.contest_id, a.scheduled_round_id, 1, 0, ? '
        'FROM matrix_assignments a '
        'JOIN publication_identities p ON p.contest_id = a.contest_id '
        'WHERE a.id = ? '
        'ON CONFLICT (contest_id, round_id) DO UPDATE SET '
        'version = publication_pending_updates.version + 1, '
        'marked_at = excluded.marked_at',
      ),
      [_iso(at), assignmentId.value],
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
            'SELECT contest_id, round_id, version, marked_at, identity_version, '
            'published_identity_version, identity_snapshot '
            'FROM publication_pending_updates WHERE contest_id = ? '
            'AND version > published_version ORDER BY round_id',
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
                'UPDATE publication_pending_updates '
                'SET published_version = version, '
                'published_identity_version = identity_version, '
                'identity_snapshot = NULL '
                'WHERE contest_id = ? AND round_id = ? AND version = ? '
                'AND published_version < version RETURNING round_id',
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
          'WHERE version > published_version ORDER BY contest_id',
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
    identityVersion: row.read<int>('identity_version'),
    publishedIdentityVersion: row.read<int>('published_identity_version'),
    identitySnapshot: switch (row.read<String?>('identity_snapshot')) {
      final String json => (jsonDecode(json) as Map).cast<String, Object?>(),
      null => null,
    },
  );

  static String _iso(DateTime at) => at.toUtc().toIso8601String();
}
