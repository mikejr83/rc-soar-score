import '../models/id.dart';
import '../models/participants/participant_profile.dart';
import 'mutation_metadata.dart';
import 'reviewed_participants.dart';

/// Abstract persistence contract for [ParticipantProfile]s.
abstract interface class ParticipantProfileRepository {
  Future<ParticipantProfile?> findById(Id id);

  /// The profiles with the given [ids], by id, in a bulk lookup (long lists may take a few reads). An unknown id is
  /// absent from the result.
  Future<Map<Id, ParticipantProfile>> findByIds(Iterable<Id> ids);

  /// The profiles whose email equals [email], ignoring case, from every
  /// director, in the order they were created.
  ///
  /// For the account-link candidate lookup only: callers pass the verified
  /// email of the signed-in account, never a value a user typed.
  Future<List<ParticipantProfile>> listByEmail(String email);

  /// The profiles owned by [accountId], in the order they were created.
  Future<List<ParticipantProfile>> listForOwner(Id accountId);

  /// Inserts [profile], or updates the stored row with the same id.
  ///
  /// Throws a `StaleRevisionError` when [profile] was read at an older
  /// revision. Returns the profile as stored.
  Future<ParticipantProfile> save(
    ParticipantProfile profile, {
    required MutationMetadata metadata,
  });

  /// Saves all of [profiles] in one transaction, as [save] does for each: a
  /// failure on any of them stores none. Each profile is written with
  /// `metadata.forPart(profile.id.value)`. Returns the profiles as stored, in
  /// order.
  ///
  /// With [reviewed], the owner's profiles are compared with it in the same
  /// transaction before anything is written; a difference throws a
  /// `PilotImportReviewChangedError` and stores none.
  Future<List<ParticipantProfile>> saveAll(
    List<ParticipantProfile> profiles, {
    required MutationMetadata metadata,
    ReviewedParticipants? reviewed,
  });

  /// Deletes the profile with [id]; returns whether a row was removed.
  ///
  /// A profile that still has participations cannot be deleted.
  Future<bool> delete(Id id, {required MutationMetadata metadata});
}
