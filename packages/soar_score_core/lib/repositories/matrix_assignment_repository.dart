import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/participants/contest_participation.dart';
import '../models/matrix/re_flight_participant.dart';
import '../models/scores/review_request.dart';
import '../models/scores/score_placeholder.dart';
import '../models/sync/audit_event.dart';
import 'mutation_metadata.dart';

/// Abstract persistence contract for [MatrixAssignment]s.
///
/// Assignments are append-only. The one change to a stored row is the marker
/// that a move writes on the assignment it replaces.
abstract interface class MatrixAssignmentRepository {
  Future<MatrixAssignment?> findById(Id id);

  /// The assignments of [matrixRevisionId], in the order they were created.
  Future<List<MatrixAssignment>> listForRevision(Id matrixRevisionId);

  /// The assignments of [contestParticipationId], in the order they were
  /// created.
  Future<List<MatrixAssignment>> listForParticipation(
    Id contestParticipationId,
  );

  /// The assignments scheduled in [roundId] that no move has replaced and
  /// that do not belong to a cancelled re-flight (a cancelled re-flight is
  /// ignored everywhere; its rows stay stored).
  Future<List<MatrixAssignment>> listLiveForRound(Id roundId);

  /// Stores a new [assignment].
  ///
  /// Throws an `AlreadyStoredError` if one with the same id is stored.
  Future<MatrixAssignment> append(
    MatrixAssignment assignment, {
    required MutationMetadata metadata,
  });

  /// Stores [moved], an assignment of type `Moved` (or `Reflight`, when it
  /// replaces a re-flight flight), and marks the assignment it moves from as
  /// replaced, together with the empty score [placeholder] of [moved], in one
  /// transaction. The replaced row is [replaces], or `moved.sourceAssignmentId`
  /// when null. A [repointed] participant, the re-flight participant whose
  /// flight [moved] replaces, is saved in the same transaction, and so are the
  /// [supersededReviews] (open reviews of the moved-from score, now closed)
  /// with their [audits]; those make the write one sync aggregate.
  ///
  /// [markPublicationPending] marks the rounds of the source and of the moved
  /// assignment as behind the public results (#1193), in the same
  /// transaction: set it when the move clears a score. Backend only.
  ///
  /// Throws an `AlreadySupersededError` if the source was already moved.
  Future<MatrixAssignment> move(
    MatrixAssignment moved, {
    required ScorePlaceholder placeholder,
    Id? replaces,
    ReFlightParticipant? repointed,
    List<ReviewRequest> supersededReviews = const [],
    List<AuditEvent> audits = const [],
    bool markPublicationPending = false,
    required MutationMetadata metadata,
  });

  /// Stores [lateAdd], an assignment of type `LateAdd`, together with its
  /// empty score [placeholder] and, when the pilot had none, the
  /// [numberedParticipation] that gives the pilot a participant number, in
  /// one transaction.
  ///
  /// Throws an `AlreadyStoredError` if one with the same id is stored.
  Future<MatrixAssignment> addLate(
    MatrixAssignment lateAdd, {
    required ScorePlaceholder placeholder,
    ContestParticipation? numberedParticipation,
    required MutationMetadata metadata,
  });
}
