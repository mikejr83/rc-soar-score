import '../models/id.dart';
import '../models/imports/pilot_import_link.dart';
import '../models/participants/participant_profile.dart';
import 'mutation_metadata.dart';

/// Abstract persistence contract for [PilotImportLink]s, the remembered
/// associations a director confirmed while importing source pilots.
abstract interface class PilotImportLinkRepository {
  /// Saves the new [profiles] of a reviewed import and the [links] that
  /// import decided, in one transaction: all of them or none.
  ///
  /// With [reviewedOwner], refuses (a `PilotImportLinkReviewError`) when a
  /// pilot under review is touched, limited to [reviewedPilotNumbers] when
  /// given, and (with [reviewedLinks]) a `PilotImportReviewChangedError` when
  /// one of the owner's links changed since the review. Each stored entity
  /// gets its own mutation, derived from [metadata] with
  /// `MutationMetadata.forPart`. Returns the profiles as stored.
  Future<List<ParticipantProfile>> saveImport(
    List<ParticipantProfile> profiles,
    List<PilotImportLink> links, {
    required MutationMetadata metadata,
    Id? reviewedOwner,
    Map<Id, int>? reviewedLinks,
    Set<int>? reviewedPilotNumbers,
  });

  /// The links owned by [ownerAccountId].
  Future<List<PilotImportLink>> listForOwner(Id ownerAccountId);

  /// The source pilot numbers whose link is not settled: two installations
  /// linked the pilot differently and the director has not decided which link
  /// is right. A link for such a pilot must not be reused by an import.
  Future<Set<int>> pilotsUnderReview(Id ownerAccountId);

  /// Whether another installation manages the remembered links: a link here
  /// came from the service and not from this installation, or the service
  /// refused a link written here because another installation manages them.
  /// An import on this installation then leaves the links alone.
  Future<bool> managedElsewhere(Id ownerAccountId);

  /// Inserts [link], or updates the stored row with the same id.
  ///
  /// Throws an `ArgumentError` when the linked profile is not stored or does
  /// not belong to the link's owner. The database refuses a second link of
  /// the owner for the same source pilot. Returns the link as stored.
  Future<PilotImportLink> save(
    PilotImportLink link, {
    required MutationMetadata metadata,
  });

  /// Deletes the link with [id]; returns whether a row was removed.
  Future<bool> delete(Id id, {required MutationMetadata metadata});
}
