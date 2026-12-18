import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import '../sync/drift_unit_of_work.dart';
import '../sync/entity_store.dart';
import '../sync/entity_stores.dart';
import 'audit_event_repository.dart';
import 'publication_pending_store.dart';

/// Backend-agnostic contest repository backed by [SoarScoreDatabase].
///
/// Reads go straight to the store. Writes go through the unit of work, so each
/// one bumps the revision and records its mutation. Works the same on SQLite
/// and PostgreSQL: the executor is chosen when the database is built.
class ContestRepository implements core.ContestRepository {
  ContestRepository(SoarScoreDatabase db)
    : this._(db, EntityStores.forDatabase(db));

  ContestRepository._(this._db, this.stores)
    : _store = stores.of('Contest') as EntityStore<core.Contest>,
      _unitOfWork = DriftUnitOfWork(_db, stores),
      _audits = AuditEventRepository(_db, stores: stores);

  final SoarScoreDatabase _db;
  final EntityStores stores;
  final EntityStore<core.Contest> _store;
  final core.UnitOfWork _unitOfWork;
  final AuditEventRepository _audits;

  @override
  Future<core.Contest?> findById(core.Id id) => _store.find(id);

  @override
  Future<List<core.Contest>> getAll() => _store.all(orderBy: 'created_at, id');

  @override
  Future<Map<core.Id, core.Contest>> findByIds(Iterable<core.Id> ids) async {
    // Read in chunks: one bound variable per id would pass the database's
    // limit for a long list.
    final found = await _store.whereIdIn('id', ids);
    return {for (final contest in found) contest.id: contest};
  }

  @override
  Future<core.Contest> save(
    core.Contest contest, {
    required core.MutationMetadata metadata,
    core.AuditEvent? audit,
    bool markPublicationPending = false,
  }) => _unitOfWork.run((context) async {
    final saved = await context.save(contest, metadata: metadata);
    if (audit != null) await _audits.append(audit);
    if (markPublicationPending) {
      // The public results are behind from this commit on (#1187).
      await PublicationPendingStore(_db).markForContest(
        saved.id,
        saved.updatedAt,
        identity: true,
        identityContest: saved.toJson(),
      );
    }
    return saved;
  });

  @override
  Future<bool> delete(core.Id id, {required core.MutationMetadata metadata}) =>
      _unitOfWork.run((context) async {
        final contest = await _store.find(id);
        if (contest == null) return false;
        // The stamps are director data without a foreign key, so they are
        // removed here, as synced deletes, with the contest they describe.
        final stamps = stores.of('ImportProvenance');
        // Each delete is its own mutation, so each gets its own request id.
        var count = 0;
        for (final stamp in await stamps.whereId('contest_id', id)) {
          await context.delete(
            stamp as core.Synchronizable,
            metadata: core.MutationMetadata(
              clientMutationId: '${metadata.clientMutationId}:stamp:${count++}',
              authority: metadata.authority,
              clientTime: metadata.clientTime,
              actorId: metadata.actorId,
              sourceInstallationId: metadata.sourceInstallationId,
              sourceDevice: metadata.sourceDevice,
              dependsOnMutationId: metadata.dependsOnMutationId,
            ),
          );
        }
        await context.delete(contest, metadata: metadata);
        return true;
      });

  @override
  Future<void> close() => _db.close();
}
