import '../models/id.dart';
import '../models/participants/participant_profile.dart';

/// The participants differ from the list the import was reviewed against:
/// one was added, removed or edited, whether or not the import touches it.
class PilotImportReviewChangedError extends Error {
  PilotImportReviewChangedError(this.changedIds);

  /// The participants that were added, removed or changed since the review.
  final List<Id> changedIds;

  @override
  String toString() =>
      'PilotImportReviewChangedError: ${changedIds.length} participant(s) '
      'changed since the review';
}

/// The participants of one director as an import review saw them. A save that
/// is given one checks it inside its own transaction, so a participant added,
/// removed or edited after the review but before the write is never missed.
class ReviewedParticipants {
  const ReviewedParticipants({
    required this.ownerAccountId,
    required this.revisions,
    this.expectedNew = const {},
  });

  final Id ownerAccountId;

  /// Participant id to the revision the review saw.
  final Map<Id, int> revisions;

  /// Profiles the saved import itself adds. One already stored is what an
  /// earlier try of the same import left, which is expected.
  final Set<Id> expectedNew;

  /// The ids that differ between [stored] (the owner's profiles now) and the
  /// review; empty when they match.
  List<Id> changedAgainst(Iterable<ParticipantProfile> stored) {
    final seen = <Id>{};
    final changed = <Id>[];
    for (final profile in stored) {
      seen.add(profile.id);
      if (revisions[profile.id] != profile.revision &&
          !expectedNew.contains(profile.id)) {
        changed.add(profile.id);
      }
    }
    for (final id in revisions.keys) {
      if (!seen.contains(id)) changed.add(id);
    }
    return changed;
  }

  /// Throws a [PilotImportReviewChangedError] when [stored] differs.
  void check(Iterable<ParticipantProfile> stored) {
    final changed = changedAgainst(stored);
    if (changed.isNotEmpty) throw PilotImportReviewChangedError(changed);
  }
}
