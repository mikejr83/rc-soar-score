import '../models/id.dart';
import '../models/matrix/re_flight.dart';
import '../models/sync/audit_event.dart';
import 'finalized_re_flight.dart';
import 're_flight_draw_step.dart';
import 'mutation_metadata.dart';

/// Abstract persistence contract for [ReFlight]s.
abstract interface class ReFlightRepository {
  Future<ReFlight?> findById(Id id);

  /// The re-flights of [contestId], in the order they were created.
  Future<List<ReFlight>> listForContest(Id contestId);

  /// The re-flights awarded for [sourceGroup] of [sourceRoundId], by
  /// sequence.
  Future<List<ReFlight>> listForSourceGroup(Id sourceRoundId, int sourceGroup);

  /// The re-flights flown in [scheduledRoundId], in the order they were
  /// created.
  Future<List<ReFlight>> listForScheduledRound(Id scheduledRoundId);

  /// Inserts [reFlight], or updates the stored row with the same id.
  ///
  /// Throws a `StaleRevisionError` when it was read at an older revision.
  /// Returns the re-flight as stored.
  Future<ReFlight> save(
    ReFlight reFlight, {
    required MutationMetadata metadata,
  });

  /// Deletes the re-flight with [id]; returns whether a row was removed.
  ///
  /// A re-flight that has participants or assignments cannot be deleted.
  Future<bool> delete(Id id, {required MutationMetadata metadata});

  /// Stores [finalized]: the re-flight, its participants, assignments, score
  /// placeholders and round group, and the [audit] event, in one
  /// transaction, so a re-flight is complete or absent.
  ///
  /// Each stored entity gets its own mutation, derived from [metadata] with
  /// `MutationMetadata.forPart`. Throws an `AlreadyStoredError` if the
  /// re-flight or an assignment is already stored, and a `ContestStateError`
  /// with the `re_flight_conflict` code when another re-flight took the same
  /// source group and sequence first.
  Future<FinalizedReFlight> appendFinalized(
    FinalizedReFlight finalized, {
    required MutationMetadata metadata,
    required AuditEvent audit,
  });

  /// Saves [reFlight] (a status change) and the [audit] event in one
  /// transaction. Throws a `StaleRevisionError` when it was read at an older
  /// revision. Returns the re-flight as stored.
  Future<ReFlight> saveWithAudit(
    ReFlight reFlight, {
    required MutationMetadata metadata,
    required AuditEvent audit,
  });

  /// Stores [step] of a random draw and the [audit] event in one transaction:
  /// the re-flight (inserted, or updated when already stored), its
  /// participants, and on finalization the assignments, score placeholders
  /// and round group.
  ///
  /// Throws a `StaleRevisionError` when the re-flight or a participant was
  /// read at an older revision (another director got in first), and a
  /// `ContestStateError` with the `re_flight_conflict` code when a new
  /// re-flight lost the race for its source group and sequence. Returns the
  /// step as stored.
  Future<ReFlightDrawStep> saveDrawStep(
    ReFlightDrawStep step, {
    required MutationMetadata metadata,
    required AuditEvent audit,
  });
}
