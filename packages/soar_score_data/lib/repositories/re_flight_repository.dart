import 'package:soar_score_core/soar_score_core.dart' as core;

import 'audit_event_repository.dart';
import 'drift_repository.dart';
import 'unique_violation.dart';

/// Re-flights in the database.
class ReFlightRepository extends DriftRepository
    implements core.ReFlightRepository {
  ReFlightRepository(super.db, {super.stores});

  late final _store = store<core.ReFlight>('ReFlight');
  late final _audits = AuditEventRepository(db, stores: stores);

  @override
  Future<core.ReFlight?> findById(core.Id id) => _store.find(id);

  @override
  Future<List<core.ReFlight>> listForContest(core.Id contestId) =>
      _store.whereId('contest_id', contestId, orderBy: 'id');

  @override
  Future<List<core.ReFlight>> listForSourceGroup(
    core.Id sourceRoundId,
    int sourceGroup,
  ) async {
    final found = await _store.whereId('source_round_id', sourceRoundId);
    return found.where((r) => r.sourceGroup == sourceGroup).toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
  }

  @override
  Future<List<core.ReFlight>> listForScheduledRound(core.Id scheduledRoundId) =>
      _store.whereId('scheduled_round_id', scheduledRoundId, orderBy: 'id');

  @override
  Future<core.ReFlight> save(
    core.ReFlight reFlight, {
    required core.MutationMetadata metadata,
  }) => unitOfWork.run((context) => context.save(reFlight, metadata: metadata));

  @override
  Future<bool> delete(core.Id id, {required core.MutationMetadata metadata}) =>
      unitOfWork.run((context) async {
        final reFlight = await _store.find(id);
        if (reFlight == null) return false;
        await context.delete(reFlight, metadata: metadata);
        return true;
      });

  @override
  Future<core.FinalizedReFlight> appendFinalized(
    core.FinalizedReFlight finalized, {
    required core.MutationMetadata metadata,
    required core.AuditEvent audit,
  }) async {
    final reFlight = finalized.reFlight;
    // Every record of the re-flight shares an aggregate: the server decides
    // them together and a pull never returns half of them.
    metadata = _grouped(metadata);
    try {
      return await unitOfWork.run((context) async {
        // Insert only: a stored row with this id is a request that already
        // won, never something to update.
        if (await _store.find(reFlight.id) != null) {
          throw core.AlreadyStoredError(
            entityType: 'ReFlight',
            entityId: reFlight.id,
          );
        }
        await context.save(reFlight, metadata: metadata);
        final group = finalized.group;
        if (group != null) {
          await context.save(group, metadata: metadata.forPart(group.id.value));
        }
        for (final assignment in finalized.assignments) {
          await context.append(
            assignment,
            metadata: metadata.forPart(assignment.id.value),
          );
        }
        for (final placeholder in finalized.placeholders) {
          await context.save(
            placeholder,
            metadata: metadata.forPart(placeholder.id.value),
          );
        }
        for (final participant in finalized.participants) {
          await context.save(
            participant,
            metadata: metadata.forPart(participant.id.value),
          );
        }
        await _audits.append(audit);
        return finalized;
      });
    } on Object catch (error) {
      // A re-flight that lost the race for its source group and sequence is
      // rolled back by the unique index on them; say so instead of leaking
      // the database error.
      if (isUniqueViolation(error) &&
          await _store.find(reFlight.id) == null &&
          (await listForSourceGroup(
            reFlight.sourceRoundId,
            reFlight.sourceGroup,
          )).any((r) => r.sequence == reFlight.sequence)) {
        throw core.ContestStateError(
          're_flight_conflict',
          'another re-flight was awarded first; reload and try again',
        );
      }
      rethrow;
    }
  }

  @override
  Future<core.ReFlight> saveWithAudit(
    core.ReFlight reFlight, {
    required core.MutationMetadata metadata,
    required core.AuditEvent audit,
  }) => unitOfWork.run((context) async {
    final stored = await context.save(reFlight, metadata: metadata);
    await _audits.append(audit);
    return stored;
  });

  @override
  Future<core.ReFlightDrawStep> saveDrawStep(
    core.ReFlightDrawStep step, {
    required core.MutationMetadata metadata,
    required core.AuditEvent audit,
  }) async {
    final reFlight = step.reFlight;
    metadata = _grouped(metadata);
    final isNew = await _store.find(reFlight.id) == null;
    try {
      return await unitOfWork.run((context) async {
        final stored = await context.save(reFlight, metadata: metadata);
        final group = step.group;
        if (group != null) {
          await context.save(group, metadata: metadata.forPart(group.id.value));
        }
        for (final assignment in step.assignments) {
          await context.append(
            assignment,
            metadata: metadata.forPart(assignment.id.value),
          );
        }
        for (final placeholder in step.placeholders) {
          await context.save(
            placeholder,
            metadata: metadata.forPart(placeholder.id.value),
          );
        }
        final participants = [
          for (final participant in step.participants)
            await context.save(
              participant,
              metadata: metadata.forPart(participant.id.value),
            ),
        ];
        await _audits.append(audit);
        return core.ReFlightDrawStep(
          reFlight: stored,
          participants: participants,
          assignments: step.assignments,
          placeholders: step.placeholders,
          group: group,
        );
      });
    } on Object catch (error) {
      if (isNew &&
          isUniqueViolation(error) &&
          await _store.find(reFlight.id) == null &&
          (await listForSourceGroup(
            reFlight.sourceRoundId,
            reFlight.sourceGroup,
          )).any((r) => r.sequence == reFlight.sequence)) {
        throw core.ContestStateError(
          're_flight_conflict',
          'another re-flight was awarded first; reload and try again',
        );
      }
      rethrow;
    }
  }

  static core.MutationMetadata _grouped(core.MutationMetadata metadata) =>
      metadata.aggregateId == null
      ? metadata.inAggregate(core.Id.create())
      : metadata;
}
