import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import 'assignment_markers.dart';
import 'current_attempt_pointer.dart';
import 'entity_stores.dart';
import 'participant_owner_lock.dart';
import 'sql_placeholders.dart';
import 'table_mapper.dart';

/// Applies changes the service already accepted.
///
/// Keeps the service's revision, writes no `MutationRecord` or `Tombstone`,
/// and refuses derived entity types, which are recomputed locally.
class DriftReplicatedChangeApplier implements core.ReplicatedChangeApplier {
  DriftReplicatedChangeApplier(this._db, this._stores);

  /// Entity types the calculator writes; they never arrive by replication.
  static const derivedEntityTypes = {
    'FlightResult',
    'ParticipationStanding',
    'TeamStanding',
  };

  final SoarScoreDatabase _db;
  final EntityStores _stores;
  late final _mutations = TableMapper(
    _db,
    _db.mutationRecords,
    jsonColumns: {'payload'},
  );

  @override
  Future<bool> applyAggregate(List<core.ReplicatedChange> changes) =>
      _db.transaction<bool>(() async {
        var changed = false;
        for (final change in changes) {
          // Each apply joins this transaction, so one failure undoes all.
          if (await apply(change)) changed = true;
        }
        return changed;
      });

  @override
  Future<bool> apply(core.ReplicatedChange change) async {
    if (change.entityType == core.promotionReceiptEntityType ||
        change.entityType == core.discardReceiptEntityType) {
      return _settleIntent(change);
    }
    if (derivedEntityTypes.contains(change.entityType)) {
      throw core.UnsupportedEntityTypeError(
        change.entityType,
        'is derived data and is recomputed, never replicated',
      );
    }
    final store = _stores.of(change.entityType);
    return _db.transaction<bool>(() async {
      if (change.entityType == 'ParticipantProfile') {
        // The director's list changes: take its lock first. A delete names no
        // owner, so it comes from the stored row (an owner never changes).
        final Object? owner;
        if (change.isDelete) {
          final row = await store.findJson(change.entityId);
          owner = row == null ? null : row['owner_account_id'];
        } else {
          owner = change.payload['owner_account_id'];
        }
        if (owner is String) {
          await lockParticipantOwner(_db, core.Id.parse(owner));
        }
      }
      final stored = await store.findJson(change.entityId);
      if (change.isDelete) {
        if (stored == null) return false;
        if (change.entityType == 'LandingTable') {
          // The entries go with their table.
          await _stores
              .of('LandingResult')
              .removeWhereId('landing_table_id', change.entityId);
        }
        await store.remove(change.entityId);
        if (change.entityType == 'ParticipantProfile') {
          // A deleted participant keeps no link: the pilot is linked again at
          // the next import.
          await _stores
              .of('PilotImportLink')
              .removeWhereId('participant_profile_id', change.entityId);
        }
        if (change.entityType == 'MatrixAssignment') {
          await clearSupersededMarkers(_db, change.entityId);
        }
        return true;
      }
      final storedRevision = stored?['revision'] as int?;
      // The one equal-revision change that is taken: the service closed a
      // review the director's installation had closed itself, for the same
      // reason and on the same revision. The service's decision time and
      // actor stand. A newer local change has a higher revision and is
      // never overwritten.
      final refreshesSupersession =
          change.entityType == 'ReviewRequest' &&
          stored != null &&
          storedRevision == change.revision &&
          core.isSameReviewSupersession(stored, change.payload);
      if (store.hasRevision &&
          storedRevision != null &&
          storedRevision >= change.revision &&
          !refreshesSupersession) {
        return false;
      }
      final json = {...change.payload}..remove('supersedes');
      if (store.hasRevision) json['revision'] = change.revision;
      // The canonical row is already stored: no write, so no observer is
      // told of a change that was none.
      if (refreshesSupersession && store.decode(json) == store.decode(stored)) {
        return false;
      }
      if (change.entityType == 'PilotImportLink' && stored == null) {
        final incoming = core.PilotImportLink.fromJson(json);
        final links = await _stores
            .of('PilotImportLink')
            .whereId('owner_account_id', incoming.ownerAccountId);
        for (final row in links) {
          final local = row as core.PilotImportLink;
          if (local.sourceSystem != incoming.sourceSystem ||
              local.sourcePilotNo != incoming.sourcePilotNo ||
              local.id == incoming.id)
            continue;
          // The service holds another link for this pilot. This installation's
          // own link leaves the unique index so the service's can come in; its
          // mutations stay in the outbox (or already sit in the service's
          // conflict), which keeps the director's choice for the review.
          await store.remove(local.id);
        }
      }
      final supersedes = change.payload['supersedes'];
      // A store with revisions only gets here for a newer one, which is a
      // change. Without revisions an identical payload (a replayed page) is
      // written again and must be told apart by what the rows hold.
      var changed = store.hasRevision && !refreshesSupersession;
      if (change.entityType == 'MatrixAssignment' &&
          !change.isDelete &&
          json['assignment_type'] != 'Reflight' &&
          json['lane'] != null &&
          json['superseded_by_assignment_id'] == null) {
        // The change already carries the service's answer, and a local live
        // row holding the same (round, group, lane) — this installation's own
        // pending move — would break the live-lane unique index when the
        // change is upserted, so the local row yields: its companion score
        // placeholder goes first (the assignment row is its foreign key), the
        // row goes, and the source it superseded comes back live. An incoming
        // re-flight never triggers the yield: re-flight rows leave the
        // live-lane index out, and the service answers re-flight-involving
        // collisions as rejects, so the pulled re-flight lands beside any
        // local row instead of yielding it. When a yielded row's source comes
        // back, any local live row that took the source lane in the meantime
        // yields first — its own companion placeholder and its own dependent
        // chain included — so the source restore cannot break the live-lane
        // index. When a yielded row's source is itself an unwoundable
        // `Moved` row — a link in this installation's own move chain that is
        // still `Pending` or was settled by the push as a `Conflict` or
        // `Rejected` — the intermediate is unwound instead of parked: the
        // intermediate row and its companion placeholder go, and the chain's
        // original predecessor comes back live (its supersession marker
        // cleared) while accepted occupants of other lanes are untouched.
        // The yielded row's mutations stay in the
        // outbox; the push in the same sync lets the server settle them, as
        // the PilotImportLink case above does.
        // Known limitation: a placeholder the director already scored cannot
        // be deleted without cascading those scores, so the collision fails
        // as before; the participation-index variant (same pilot, different
        // lane) is out of scope too. A move chain the push settles as a
        // failure is reconciled when the outcome is recorded
        // ([unwindFailedMoveChain], called by the sync store), since a
        // refusal records nothing server-side and no pulled change would
        // ever collide with it.
        final round = json['scheduled_round_id'];
        final group = json['group'];
        final lane = json['lane'];
        if (round is String && group is int && lane is int) {
          final excludeSupersedes = supersedes is String;
          final colliding = await _db
              .customSelect(
                portableSql(
                  _db,
                  'SELECT id FROM matrix_assignments '
                  'WHERE scheduled_round_id = ? AND "group" = ? AND lane = ? '
                  'AND superseded_by_assignment_id IS NULL '
                  "AND assignment_type <> 'Reflight' "
                  'AND id <> ?'
                  '${excludeSupersedes ? ' AND id <> ?' : ''}',
                ),
                variables: [
                  Variable<String>(round),
                  Variable<int>(group),
                  Variable<int>(lane),
                  Variable<String>(change.entityId.value),
                  if (supersedes is String) Variable<String>(supersedes),
                ],
              )
              .get();
          final yielded = <String>{};
          for (final row in colliding) {
            final id = core.Id.parse(row.read<String>('id'));
            await _yieldCollidingAssignment(
              id,
              change.entityId,
              supersedes,
              yielded,
            );
            changed = true;
          }
        }
      }
      if (change.entityType == 'MatrixAssignment' && supersedes is String) {
        // A move marks the old row first, so it leaves the unique index on
        // live assignments before the new row enters it.
        final marked = await _db.customUpdate(
          portableSql(
            _db,
            'UPDATE matrix_assignments SET superseded_by_assignment_id = ? '
            'WHERE id = ? AND superseded_by_assignment_id IS NULL',
          ),
          variables: [
            Variable<String>(change.entityId.value),
            Variable<String>(supersedes),
          ],
          updates: {_db.matrixAssignments},
        );
        if (marked > 0) changed = true;
      }
      await store.upsertJson(store.encode(store.decode(json)));
      if (!changed && !_same(stored, await store.findJson(change.entityId))) {
        changed = true;
      }
      if (change.entityType == 'LandingTable') {
        // A landing table travels with its entries in one change.
        final results = _stores.of('LandingResult');
        for (final entry in json['results'] as List<Object?>? ?? const []) {
          final result = results.decode(entry! as Map<String, Object?>);
          final id = core.Id.parse(
            (entry as Map<String, Object?>)['id']! as String,
          );
          final before = await results.findJson(id);
          await results.upsertJson(results.encode(result));
          if (!_same(before, await results.findJson(id))) changed = true;
        }
      }
      await _reconcileCurrentAttempt(change.entityType, json);
      return changed;
    });
  }

  /// Reconciles a move chain after the push settled [failedId] — a
  /// `MatrixAssignment` mutation of this installation — as a `Conflict` or
  /// `Rejected`.
  ///
  /// A refusal records nothing on the service, so no pulled change ever
  /// collides with the chain's last row. When [failedId] is a `Moved` row
  /// that a later local move of the same pilot superseded, every move after
  /// it depends on a move the service does not hold, so the whole chain from
  /// [failedId] to its live head is removed (companion placeholders first) and
  /// the predecessor of [failedId] comes back live, with whatever sits in its
  /// lane unwound by the same recovery a pulled collision uses. The unwound
  /// rows' own mutations stay in the outbox, as they do for a yield.
  ///
  /// A failed move with no later move is left alone unless the move it
  /// replaced also failed (the operator moved again between syncs); then it is
  /// the end of a dead chain and goes too. Otherwise it stays live for the
  /// director to see and decide, as before. Nothing is removed when a later
  /// link is accepted, a link below [failedId] is a move that is still
  /// `Pending`, or a placeholder in the chain already holds a score.
  /// Returns whether the chain was unwound.
  Future<bool> unwindFailedMoveChain(core.Id failedId) =>
      _db.transaction<bool>(() async {
        Future<({String type, String? next})?> row(String id) async {
          final rows = await _db
              .customSelect(
                portableSql(
                  _db,
                  'SELECT assignment_type, superseded_by_assignment_id '
                  'FROM matrix_assignments WHERE id = ?',
                ),
                variables: [Variable<String>(id)],
              )
              .get();
          if (rows.isEmpty) return null;
          return (
            type: rows.single.read<String>('assignment_type'),
            next: rows.single.read<String?>('superseded_by_assignment_id'),
          );
        }

        final first = await row(failedId.value);
        if (first == null || first.type != 'Moved') return false;
        if (first.next == null && !await _predecessorMoveFailed(failedId)) {
          // A lone failed move stays live; a failed move made after its
          // own predecessor failed is the end of a dead chain.
          return false;
        }
        // Forward: every later link must be this installation's own move
        // that is not accepted.
        final chain = <String>[failedId.value];
        var next = first.next;
        while (next != null) {
          final link = await row(next);
          if (link == null ||
              link.type != 'Moved' ||
              chain.contains(next) ||
              !await _isUnwindableLocalMove(next)) {
            return false;
          }
          chain.add(next);
          next = link.next;
        }
        // Backward: a move below the failed one that is still pending is a
        // live request the service may yet accept; it is not this chain's to
        // undo.
        var below = failedId.value;
        while (true) {
          final sources = await _db
              .customSelect(
                portableSql(
                  _db,
                  'SELECT id, assignment_type FROM matrix_assignments '
                  'WHERE superseded_by_assignment_id = ?',
                ),
                variables: [Variable<String>(below)],
              )
              .get();
          if (sources.isEmpty) break;
          final id = sources.first.read<String>('id');
          if (sources.first.read<String>('assignment_type') != 'Moved' ||
              !await _isUnwindableLocalMove(id)) {
            break;
          }
          if (await _mutations.count(
                "entity_type = 'MatrixAssignment' AND entity_id = ? "
                "AND outcome = 'Pending'",
                [Variable<String>(id)],
              ) >
              0) {
            return false;
          }
          below = id;
        }
        final marks = List.filled(chain.length, '?').join(', ');
        final scored = await _db
            .customSelect(
              portableSql(
                _db,
                'SELECT '
                '(SELECT COUNT(*) FROM score_attempts a '
                'JOIN score_placeholders p ON a.score_placeholder_id = p.id '
                'WHERE p.assignment_id IN ($marks)) + '
                '(SELECT COUNT(*) FROM official_scores o '
                'JOIN score_placeholders p ON o.score_placeholder_id = p.id '
                'WHERE p.assignment_id IN ($marks)) AS n',
              ),
              variables: [
                for (final id in [...chain, ...chain]) Variable<String>(id),
              ],
            )
            .getSingle();
        if (scored.read<int>('n') > 0) return false;
        final head = core.Id.parse(chain.last);
        await _yieldCollidingAssignment(head, head, null, <String>{});
        return true;
      });

  /// Yields [id], unwinds any unwoundable `Moved` sources it supersedes,
  /// and restores the surviving predecessor.
  Future<void> _yieldCollidingAssignment(
    core.Id id,
    core.Id incomingId,
    Object? supersedes,
    Set<String> yielded,
  ) async {
    if (!yielded.add(id.value)) return;
    await _stores.of('ScorePlaceholder').removeWhereId('assignment_id', id);
    await _stores.of('MatrixAssignment').remove(id);
    final sources = await _db
        .customSelect(
          portableSql(
            _db,
            'SELECT id FROM matrix_assignments '
            'WHERE superseded_by_assignment_id = ?',
          ),
          variables: [Variable<String>(id.value)],
        )
        .get();
    for (final source in sources) {
      final sourceId = source.read<String>('id');
      final slot = await _db
          .customSelect(
            portableSql(
              _db,
              'SELECT scheduled_round_id, "group", lane, assignment_type '
              'FROM matrix_assignments WHERE id = ?',
            ),
            variables: [Variable<String>(sourceId)],
          )
          .getSingle();
      final round = slot.read<String?>('scheduled_round_id');
      final group = slot.read<int?>('group');
      final lane = slot.read<int?>('lane');
      final sourceType = slot.read<String>('assignment_type');
      if (sourceType == 'Moved' && await _isUnwindableLocalMove(sourceId)) {
        // An unwoundable intermediate move — a link in this installation's
        // own move chain, still `Pending` or settled as a failure — is
        // unwound, not parked under an accepted occupant: the recursion
        // removes the intermediate row and its companion placeholder and
        // restores the chain's original predecessor live. Root rows
        // (`Original`, `LateAdd`, `Reflight`) are what a chain restores and
        // are never yielded, even if one carried a stale pending record.
        await _yieldCollidingAssignment(
          core.Id.parse(sourceId),
          incomingId,
          supersedes,
          yielded,
        );
        continue;
      }
      if (round is String && group is int && lane is int) {
        final occupants = await _db
            .customSelect(
              portableSql(
                _db,
                'SELECT id FROM matrix_assignments '
                'WHERE scheduled_round_id = ? AND "group" = ? AND lane = ? '
                'AND superseded_by_assignment_id IS NULL '
                "AND assignment_type <> 'Reflight'",
              ),
              variables: [
                Variable<String>(round),
                Variable<int>(group),
                Variable<int>(lane),
              ],
            )
            .get();
        for (final row in occupants) {
          final occupantId = row.read<String>('id');
          if (occupantId == id.value ||
              occupantId == incomingId.value ||
              yielded.contains(occupantId) ||
              (supersedes is String && occupantId == supersedes)) {
            continue;
          }
          if (await _isUnwindableLocalMove(occupantId)) {
            await _yieldCollidingAssignment(
              core.Id.parse(occupantId),
              incomingId,
              supersedes,
              yielded,
            );
          } else {
            // The occupant is server-confirmed (an `Accepted` record, or a
            // replicated row with no local record) and must not be yielded:
            // it holds the source's lane, so the source cannot be restored
            // there. Redirecting the marker keeps the source out of the
            // live-lane index and satisfies the deferred foreign key when
            // `id` is removed; the blanket `clearSupersededMarkers(id)`
            // below will not touch this source because its marker no longer
            // names `id`.
            await _db.customUpdate(
              portableSql(
                _db,
                'UPDATE matrix_assignments '
                'SET superseded_by_assignment_id = ? '
                'WHERE id = ? AND superseded_by_assignment_id = ?',
              ),
              variables: [
                Variable<String>(occupantId),
                Variable<String>(sourceId),
                Variable<String>(id.value),
              ],
              updates: {_db.matrixAssignments},
            );
          }
        }
      }
    }
    await clearSupersededMarkers(_db, id);
  }

  /// Whether the row [moveId] supersedes is a `Moved` row whose own move the
  /// service refused (`Conflict` or `Rejected`): [moveId] was made on top of a
  /// move the service does not hold.
  Future<bool> _predecessorMoveFailed(core.Id moveId) async {
    final sources = await _db
        .customSelect(
          portableSql(
            _db,
            'SELECT id FROM matrix_assignments '
            "WHERE superseded_by_assignment_id = ? AND assignment_type = 'Moved'",
          ),
          variables: [Variable<String>(moveId.value)],
        )
        .get();
    for (final source in sources) {
      final failed = await _mutations.count(
        "entity_type = 'MatrixAssignment' AND entity_id = ? "
        "AND outcome IN ('Conflict', 'Rejected')",
        [Variable<String>(source.read<String>('id'))],
      );
      if (failed > 0) return true;
    }
    return false;
  }

  /// Whether [assignmentId] is this installation's own move that recovery
  /// may unwind: the outbox holds a `MatrixAssignment` mutation record for
  /// it that is still `Pending` (not pushed yet) or was settled by the push
  /// as a failure (`Conflict`/`Rejected`). The record is kept with its
  /// settled outcome and settles exactly once. An accepted move — an
  /// `Accepted` record, or a replicated row with no local record at all —
  /// is never unwoundable, so this returns `false` for it; `Skipped` is
  /// excluded because the engine never persists it.
  Future<bool> _isUnwindableLocalMove(String assignmentId) async {
    final unwindable = await _mutations.count(
      "entity_type = 'MatrixAssignment' AND entity_id = ? "
      "AND outcome IN ('Pending', 'Conflict', 'Rejected')",
      [Variable<String>(assignmentId)],
    );
    return unwindable > 0;
  }

  /// A receipt: the service decided this installation's `promote_score`
  /// intent and accepted it. The intent leaves the pending list. The receipt
  /// of an intent this installation does not hold (another installation made
  /// it) changes nothing, and neither does one for an intent already decided.
  Future<bool> _settleIntent(core.ReplicatedChange change) async {
    final contest = change.scope;
    if (contest is! core.ContestScopeKey) return false;
    return _db.transaction<bool>(() async {
      final rows = await _mutations.where(
        'entity_type = ? AND entity_id = ? AND contest_id = ?',
        [
          Variable<String>(change.entityType),
          Variable<String>(change.entityId.value),
          Variable<String>(contest.contestId.value),
        ],
      );
      var changed = false;
      for (final row in rows) {
        final current = core.MutationRecord.fromJson(row);
        if (current.outcome != core.MutationOutcome.pending) continue;
        await _mutations.upsert(
          core.MutationRecord(
            id: current.id,
            contestId: current.contestId,
            ownerAccountId: current.ownerAccountId,
            sequence: change.sequence,
            entityType: current.entityType,
            entityId: current.entityId,
            baseRevision: current.baseRevision,
            clientMutationId: current.clientMutationId,
            actorId: current.actorId,
            authority: current.authority,
            sourceInstallationId: current.sourceInstallationId,
            sourceDevice: current.sourceDevice,
            clientTime: current.clientTime,
            serverAcceptanceTime: DateTime.now().toUtc(),
            payload: current.payload,
            outcome: core.MutationOutcome.accepted,
            dependsOnMutationId: current.dependsOnMutationId,
            aggregateId: change.aggregateId,
          ).toJson(),
        );
        changed = true;
      }
      return changed;
    });
  }

  /// Fills the slot pointer for scores that arrive without one: changes
  /// written before the pointer existed carry none, and the rows they depend
  /// on may come in separate batches. A slot whose placeholder already holds a
  /// pointer, or has no score yet, is left alone, so newer snapshots win.
  Future<void> _reconcileCurrentAttempt(
    String entityType,
    Map<String, Object?> json,
  ) async {
    final placeholderId = switch (entityType) {
      'ScorePlaceholder' => json['id'],
      'ScoreAttempt' || 'OfficialScore' => json['score_placeholder_id'],
      _ => null,
    };
    if (placeholderId is! String) return;
    await fillCurrentAttemptIds(_db, placeholderId: placeholderId);
  }

  /// Whether two stored rows hold the same values.
  static bool _same(Map<String, Object?>? a, Map<String, Object?>? b) =>
      a == null || b == null ? a == b : jsonEncode(a) == jsonEncode(b);
}
