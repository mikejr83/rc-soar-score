import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../sync/participant_owner_lock.dart';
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
  }) => unitOfWork.run((context) => context.save(profile, metadata: metadata));

  @override
  Future<List<core.ParticipantProfile>> saveAll(
    List<core.ParticipantProfile> profiles, {
    required core.MutationMetadata metadata,
    core.ReviewedParticipants? reviewed,
  }) => unitOfWork.run((context) async {
    if (reviewed != null) {
      // Writers of this director's list take the same lock (the unit of
      // work), so the list cannot change between this check and the writes.
      await lockParticipantOwner(db, reviewed.ownerAccountId);
      reviewed.check(await listForOwner(reviewed.ownerAccountId));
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
        // The owner lock comes before the first mutation record (the links'),
        // the order every writer of the list keeps, so overlapping imports
        // and deletes of one director cannot deadlock.
        await lockParticipantOwner(db, profile.ownerAccountId);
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
