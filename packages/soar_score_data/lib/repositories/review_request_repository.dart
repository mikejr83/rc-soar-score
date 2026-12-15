import 'package:soar_score_core/soar_score_core.dart' as core;

import '../sync/drift_sync_acceptor_store.dart' show asConstraintError;
import 'audit_event_repository.dart';
import 'drift_repository.dart';

/// Review requests in the database.
class ReviewRequestRepository extends DriftRepository
    implements core.ReviewRequestRepository {
  ReviewRequestRepository(super.db, {super.stores});

  late final _store = store<core.ReviewRequest>('ReviewRequest');
  late final _audits = AuditEventRepository(db, stores: stores);
  late final _placeholders = store<core.ScorePlaceholder>('ScorePlaceholder');

  @override
  Future<core.ReviewRequest?> findById(core.Id id) => _store.find(id);

  @override
  Future<List<core.ReviewRequest>> listForContest(core.Id contestId) =>
      _store.whereId('contest_id', contestId, orderBy: 'id');

  @override
  Future<List<core.ReviewRequest>> listForScorePlaceholder(
    core.Id scorePlaceholderId,
  ) =>
      _store.whereId('score_placeholder_id', scorePlaceholderId, orderBy: 'id');

  @override
  Future<core.ReviewRequest?> findOpenForScorePlaceholder(
    core.Id scorePlaceholderId,
  ) async {
    final all = await listForScorePlaceholder(scorePlaceholderId);
    return all.where((r) => r.isOpen).firstOrNull;
  }

  @override
  Future<List<core.ReviewRequest>> listOpenForContest(core.Id contestId) async {
    final all = await listForContest(contestId);
    return all.where((r) => r.isOpen).toList();
  }

  @override
  Future<core.ReviewRequest?> findByClientMutationId(
    core.Id contestId,
    String clientMutationId,
  ) async {
    final found = await _store.whereIdAndText(
      'contest_id',
      contestId,
      textColumn: 'client_mutation_id',
      text: clientMutationId,
      limit: 1,
    );
    return found.firstOrNull;
  }

  @override
  Future<core.ReviewRequest> recordRequest(
    core.ReviewRequest request,
    core.ScorePlaceholder placeholder, {
    core.AuditEvent? audit,
    required core.MutationMetadata metadata,
  }) async {
    if (placeholder.id != request.scorePlaceholderId ||
        placeholder.contestId != request.contestId) {
      throw ArgumentError('the placeholder is not the request\'s');
    }
    if (!request.isOpen) {
      throw ArgumentError('only an open request is recorded this way');
    }
    final grouped = metadata.aggregateId == null
        ? metadata.inAggregate(core.Id.create())
        : metadata;
    try {
      return await unitOfWork.run((context) async {
        final saved = await context.save(
          request,
          metadata: grouped.forPart(request.id.value),
        );
        await context.save(
          placeholder,
          metadata: grouped.forPart(placeholder.id.value),
        );
        if (audit != null) await _audits.append(audit);
        return saved;
      });
    } on Object catch (error) {
      throw asConstraintError(error) ?? error;
    }
  }

  @override
  Future<core.ReviewRequest> recordDecision(
    core.ReviewRequest review,
    core.ScorePlaceholder placeholder, {
    List<core.AuditEvent> audits = const [],
    required core.MutationMetadata metadata,
  }) {
    if (placeholder.id != review.scorePlaceholderId ||
        placeholder.contestId != review.contestId) {
      throw ArgumentError('the placeholder is not the review\'s');
    }
    if (review.isOpen) {
      throw ArgumentError('a decision closes the review');
    }
    final grouped = metadata.aggregateId == null
        ? metadata.inAggregate(core.Id.create())
        : metadata;
    return unitOfWork.run((context) async {
      final saved = await context.save(
        review,
        metadata: grouped.forPart(review.id.value),
      );
      await context.save(
        placeholder,
        metadata: grouped.forPart(placeholder.id.value),
      );
      for (final audit in audits) {
        await _audits.append(audit);
      }
      return saved;
    });
  }

  @override
  Future<core.ReviewRequest> save(
    core.ReviewRequest request, {
    required core.MutationMetadata metadata,
  }) async {
    final placeholder = await _placeholders.find(request.scorePlaceholderId);
    if (placeholder == null) {
      throw core.EntityNotFoundError(
        entityType: 'ScorePlaceholder',
        entityId: request.scorePlaceholderId,
      );
    }
    if (placeholder.contestId != request.contestId) {
      throw ArgumentError(
        'a ReviewRequest belongs to the contest of its score placeholder',
      );
    }
    return unitOfWork.run(
      (context) => context.save(request, metadata: metadata),
    );
  }
}
