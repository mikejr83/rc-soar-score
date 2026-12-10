import 'package:drift/drift.dart' show SqlDialect, Variable;
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../sync/sql_placeholders.dart';
import 'drift_repository.dart';

/// Participant profiles in the database.
class ParticipantProfileRepository extends DriftRepository
    implements core.ParticipantProfileRepository {
  ParticipantProfileRepository(super.db, {super.stores});

  late final _store = store<core.ParticipantProfile>('ParticipantProfile');

  @override
  Future<core.ParticipantProfile?> findById(core.Id id) => _store.find(id);

  @override
  Future<Map<core.Id, core.ParticipantProfile>> findByIds(
    Iterable<core.Id> ids,
  ) async => {
    for (final profile in await _store.whereIdIn('id', ids))
      profile.id: profile,
  };

  @override
  Future<List<core.ParticipantProfile>> listByEmail(String email) =>
      // lower(email) is indexed (participant_profiles_lower_email).
      _store.whereSql('lower(email) = ?', [
        Variable<String>(email.trim().toLowerCase()),
      ], orderBy: 'created_at, id');

  @override
  Future<List<core.ParticipantProfile>> listForOwner(core.Id accountId) =>
      _store.whereId('owner_account_id', accountId, orderBy: 'created_at, id');

  @override
  Future<core.ParticipantProfile> save(
    core.ParticipantProfile profile, {
    required core.MutationMetadata metadata,
  }) => unitOfWork.run((context) async {
    await _lockOwner(profile.ownerAccountId);
    return context.save(profile, metadata: metadata);
  });

  /// On PostgreSQL, a transaction-scoped lock on one director's profile list:
  /// an import that checks the list against its review and the saves that
  /// would change it take turns, so none lands between the check and the
  /// write. SQLite has one writer at a time.
  Future<void> _lockOwner(core.Id owner) async {
    if (db.executor.dialect != SqlDialect.postgres) return;
    await db
        .customSelect(
          portableSql(
            db,
            'SELECT pg_advisory_xact_lock(hashtextextended(?, 0))',
          ),
          variables: [Variable<String>('participant_profiles:${owner.value}')],
        )
        .get();
  }

  @override
  Future<List<core.ParticipantProfile>> saveAll(
    List<core.ParticipantProfile> profiles, {
    required core.MutationMetadata metadata,
    core.ReviewedParticipants? reviewed,
  }) => unitOfWork.run((context) async {
    if (reviewed != null) {
      await _lockOwner(reviewed.ownerAccountId);
      reviewed.check(await listForOwner(reviewed.ownerAccountId));
    } else {
      for (final owner in {for (final p in profiles) p.ownerAccountId}) {
        await _lockOwner(owner);
      }
    }
    final saved = <core.ParticipantProfile>[];
    for (final profile in profiles) {
      saved.add(
        await context.save(
          profile,
          metadata: metadata.forPart(profile.id.value),
        ),
      );
    }
    return saved;
  });

  @override
  Future<bool> delete(core.Id id, {required core.MutationMetadata metadata}) =>
      unitOfWork.run((context) async {
        final profile = await _store.find(id);
        if (profile == null) return false;
        final links = await store<core.PilotImportLink>('PilotImportLink')
            .whereId('participant_profile_id', id);
        for (final link in links) {
          await context.delete(
            link,
            metadata: metadata.forPart('pilot-link-${link.id.value}'),
          );
        }
        await context.delete(profile, metadata: metadata);
        return true;
      });
}
