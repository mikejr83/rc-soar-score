import 'package:soar_score_core/soar_score_core.dart' as core;

import 'audit_event_repository.dart';
import 'drift_repository.dart';
import 'publication_pending_store.dart';

/// Matrix assignments in the database.
class MatrixAssignmentRepository extends DriftRepository
    implements core.MatrixAssignmentRepository {
  MatrixAssignmentRepository(super.db, {super.stores});

  late final _store = store<core.MatrixAssignment>('MatrixAssignment');
  late final _reFlights = store<core.ReFlight>('ReFlight');
  late final _audits = AuditEventRepository(db, stores: stores);

  @override
  Future<core.MatrixAssignment?> findById(core.Id id) => _store.find(id);

  @override
  Future<List<core.MatrixAssignment>> listForRevision(
    core.Id matrixRevisionId,
  ) => _store.whereId(
    'matrix_revision_id',
    matrixRevisionId,
    orderBy: 'created_at, id',
  );

  @override
  Future<List<core.MatrixAssignment>> listForParticipation(
    core.Id contestParticipationId,
  ) => _store.whereId(
    'contest_participation_id',
    contestParticipationId,
    orderBy: 'created_at, id',
  );

  @override
  Future<List<core.MatrixAssignment>> listLiveForRound(core.Id roundId) async {
    final scheduled = await _store.whereId(
      'scheduled_round_id',
      roundId,
      orderBy: 'created_at, id',
    );
    // Only a round with re-flight flights needs the re-flights read.
    final cancelled = scheduled.any((a) => a.reFlightId != null)
        ? {
            for (final reFlight in await _reFlights.whereId(
              'scheduled_round_id',
              roundId,
            ))
              if (reFlight.isCancelled) reFlight.id,
          }
        : const <core.Id>{};
    return [
      for (final assignment in scheduled)
        if (assignment.supersededByAssignmentId == null &&
            !cancelled.contains(assignment.reFlightId))
          assignment,
    ];
  }

  @override
  Future<core.MatrixAssignment> append(
    core.MatrixAssignment assignment, {
    required core.MutationMetadata metadata,
  }) => unitOfWork.run(
    (context) => context.append(assignment, metadata: metadata),
  );

  @override
  Future<core.MatrixAssignment> move(
    core.MatrixAssignment moved, {
    required core.ScorePlaceholder placeholder,
    core.Id? replaces,
    core.ReFlightParticipant? repointed,
    List<core.ReviewRequest> supersededReviews = const [],
    List<core.AuditEvent> audits = const [],
    bool markPublicationPending = false,
    required core.MutationMetadata metadata,
  }) {
    final grouped = supersededReviews.isNotEmpty && metadata.aggregateId == null
        ? metadata.inAggregate(core.Id.create())
        : metadata;
    return unitOfWork.run((context) async {
      final stored = await context.moveAssignment(
        moved,
        replaces: replaces,
        metadata: grouped,
      );
      await context.save(
        placeholder,
        metadata: grouped.forPart(placeholder.id.value),
      );
      for (final review in supersededReviews) {
        await context.save(review, metadata: grouped.forPart(review.id.value));
      }
      for (final audit in audits) {
        await _audits.append(audit);
      }
      if (repointed != null) {
        await context.save(
          repointed,
          metadata: grouped.forPart(repointed.id.value),
        );
      }
      if (markPublicationPending) {
        // The public results are behind from this commit on (#1193).
        final pending = PublicationPendingStore(db);
        if (replaces != null) {
          await pending.markForAssignment(replaces, moved.createdAt);
        }
        await pending.markForAssignment(moved.id, moved.createdAt);
      }
      return stored;
    });
  }

  @override
  Future<core.MatrixAssignment> addLate(
    core.MatrixAssignment lateAdd, {
    required core.ScorePlaceholder placeholder,
    core.ContestParticipation? numberedParticipation,
    required core.MutationMetadata metadata,
  }) => unitOfWork.run((context) async {
    final stored = await context.append(lateAdd, metadata: metadata);
    await context.save(
      placeholder,
      metadata: metadata.forPart(placeholder.id.value),
    );
    if (numberedParticipation != null) {
      await context.save(
        numberedParticipation,
        metadata: metadata.forPart(numberedParticipation.id.value),
      );
    }
    return stored;
  });
}
