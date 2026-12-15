import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_api_handlers/handlers/write_metadata.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _logger = Logger('Scores');

/// The placeholders an unlock covers: the slot, or the slots of the group or
/// round.
Future<List<Id>> _coveredPlaceholders(
  Repository repository,
  LockOutcome outcome,
) async {
  if (outcome.scope == LockScope.score) return [outcome.targetId];
  final round = outcome.scope == LockScope.round
      ? await repository.roundRepository.findById(outcome.targetId)
      : await repository.roundRepository.findById(
          (await repository.roundGroupRepository.findById(outcome.targetId))!
              .roundId,
        );
  final assignments = [
    for (final a
        in await repository.matrixAssignmentRepository.listLiveForRound(
          round!.id,
        ))
      if (outcome.group == null || a.group == outcome.group) a.id,
  ];
  return [
    for (final p
        in await repository.scorePlaceholderRepository.listForAssignments(
          assignments,
        ))
      p.id,
  ];
}

/// Whether the unlock may owe a public update: a score it covers was made
/// official automatically after the target was last locked, which is what a
/// lock holds back. An unlock of a target that was never locked, or that
/// released nothing, owes nothing and leaves the public projection alone,
/// whatever other rounds hold.
///
/// This does not say whether the projection already has the score: the
/// publish key does (see [_unlockPublishKey]; a repeat finds its projection
/// and writes nothing), so a refresh that raced the unlock cannot hide it.
Future<bool> _publicationBehind(
  Repository repository,
  Id contestId,
  LockOutcome outcome,
) async {
  final identity = await repository.publicationIdentityRepository
      .findForContest(contestId);
  if (identity == null) return false;
  final lockedAt = await _lastLockAt(repository, contestId, outcome);
  if (lockedAt == null) return false;
  final placeholders = await _coveredPlaceholders(repository, outcome);
  final officials = await repository.officialScoreRepository
      .currentForPlaceholders(placeholders);
  return officials.values.any(
    (o) =>
        o.selectionOrigin == SelectionOrigin.automatic &&
        o.setAt.isAfter(lockedAt),
  );
}

/// When the unlock's target was last locked, or null if it never was.
Future<DateTime?> _lastLockAt(
  Repository repository,
  Id contestId,
  LockOutcome outcome,
) async {
  DateTime? lockedAt;
  for (final event in await repository.auditEventRepository.listForContest(
    contestId,
    action: AuditAction.stateTransition,
  )) {
    if (event.entityId == outcome.targetId &&
        ScoreLockService.isLockEvent(event) &&
        (lockedAt == null || event.serverTimestamp.isAfter(lockedAt))) {
      lockedAt = event.serverTimestamp;
    }
  }
  return lockedAt;
}

/// The publish key of an unlock: the same for a repeat of a request that
/// released nothing new, new once an acceptance made scores official in the
/// slots it covers.
///
/// The key names the scores the lock held back and acceptance made official
/// (the first automatic official score of each covered slot after the last
/// lock), read from the score history. A later correction of any covered
/// slot, even of one of those, adds a score but never changes which scores
/// the unlock released, so replaying the unlock after it finds its projection
/// instead of appending another.
Future<String> _unlockPublishKey(
  Repository repository,
  Id contestId,
  LockOutcome outcome,
) async {
  final lockedAt = await _lastLockAt(repository, contestId, outcome);
  final released = <String>[];
  if (lockedAt != null) {
    for (final placeholder in await _coveredPlaceholders(repository, outcome)) {
      final history =
          (await repository.officialScoreRepository.listForPlaceholder(
                placeholder,
              ))
              .where(
                (o) =>
                    o.selectionOrigin == SelectionOrigin.automatic &&
                    o.setAt.isAfter(lockedAt),
              )
              .toList()
            ..sort((a, b) => a.setAt.compareTo(b.setAt));
      if (history.isNotEmpty) released.add(history.first.id.value);
    }
  }
  released.sort();
  return 'unlock-${outcome.targetId.value}-${outcome.revision}-'
      '${sha256.convert(utf8.encode(released.join(','))).toString()}';
}

/// The score routes (all inside `/api/v1`):
///
/// - `GET /contests/{id}/scores` is every score slot of the current matrix
///   with its current official score, and how far each round is scored;
/// - `POST /contests/{id}/assignments/{assignmentId}/scores` enters the
///   official score of one pilot in one group (201). Entering a score for a
///   slot that already has one is a correction and adds the next score
///   revision; the earlier ones are kept. `cumulative_penalty` in
///   `components` is tri-state: absent (or `null`) means never applied, a
///   positive integer is an applied penalty and its value is the points
///   deducted, and `0` is a penalty that was applied and later removed; a
///   `0` is stored as stored, not dropped. The results are recalculated
///   afterwards in a separate transaction; the entry retries that once and,
///   if it still fails, keeps the score, leaves the results stale and warns
///   the director on the entry response (ticket 297). On a server that
///   publishes, the contest's public update mode then decides whether the
///   entry also reaches the public projection; a failed publish is logged
///   and audited, never an error;
/// - `POST /contests/{id}/assignments/{assignmentId}/scores/official`
///   accepts the stored participant submission named in the body
///   (`source_attempt_id`, `expected_score_revision`) as the official score
///   (201, or 200 with `replayed: true` for an exact repeat). No components
///   are taken from the request. A source or revision that is no longer
///   current, or a newer official score, is 409 `stale_revision`; a locked
///   contest, round, group or score is 409 (`contest_locked`,
///   `score_locked`) as in an entry; another request while the slot has a
///   queued intent is 409 `promotion_pending`. Open reviews of the slot are
///   superseded. The recalculation and public update then follow as for an
///   entry. Naming a submission the contest already accepted automatically
///   (selection origin `Automatic`, review not yet closed) is the director's
///   confirmation: review closes on the score and no second official version
///   is written (201, with `replayed: false`). On an installation whose contest syncs
///   (and whose first upload has finished) the request is answered 202 with
///   the queued `promote_score` intent and changes nothing; the service
///   decides it on the next sync (`stale_source` if the slot moved);
/// - `POST /contests/{id}/rounds/{roundId}/groups/{group}/scores/official`
///   accepts the stored submissions named in the body (1 to
///   [PromoteGroupRequest.maxItems] items of `assignment_id`,
///   `source_attempt_id`, `expected_score_revision`) for one group (200). A
///   repeated slot or one outside the group is a 400. Each item is checked
///   like a single promotion and answered on its own (adopted, replayed, or
///   the refusal it would have got alone); live slots the request did not
///   name are never promoted and are listed as `not_requested`. The results
///   are recalculated ONCE and the public projection updated at most ONCE;
/// - `POST /contests/{id}/scores/bulk` enters the scores of 1 to
///   [EnterScoresRequest.maxEntries] slots of ONE round in one request (200;
///   more or none is a 400; an entry for another round, a second entry for a
///   slot or a repeated `client_mutation_id` is refused alone with 400). Each
///   entry is checked like a single one and answered on its own (stored, or
///   the refusal it would have got alone); the stored entries go in ONE
///   transaction, then the results are recalculated ONCE (own transaction,
///   one retry, a warning on the response when it still fails) and the public
///   projection is updated at most ONCE. A repeat is safe and finishes an
///   interrupted request: each entry keeps its `client_mutation_id`, so it
///   replays, and the contest start, recalculation and publish run again
///   whenever any entry is saved, replayed or new. The whole request runs in
///   the contest's score gate: it waits for other score writers of the
///   contest (up to the 30 s lock timeout on PostgreSQL), and a timeout or
///   deadlock is a 503 `contest_busy` with `retry-after` and nothing kept
///   (every route here that takes the gate answers it so, and a repeat of the
///   same request is safe);
/// - `POST /contests/{id}/locks` locks or unlocks one score, group or round
///   (body `action`, `scope`, `round_id`, `group`, `assignment_id`, optional
///   `reason`, `expected_revision` and `dry_run`; 200). The answer says how
///   many groups and scores the scope covers, whether anything changed, and
///   the target's `target_id` and `revision`; with `dry_run` nothing is
///   stored. A committed unlock (a repeat too) then runs the automatic
///   acceptance, recalculation and, when a held-back score was accepted, the
///   public update, so a held-back submission is accepted when due. A lock on a level blocks every score
///   below it; asking for the state a target already has changes nothing.
///   409 `contest_locked` while the contest's administration lock is on,
///   `round_not_current`, `assignment_superseded`, `stale_revision`. An
///   entry (`POST .../scores`) with `correct_locked` and a reason goes
///   through a locked score, group or round or a completed contest, adds a
///   revision, audits it and leaves the locks in place;
/// - `GET /contests/{id}/assignments/{assignmentId}/scores/history` is every
///   submission to a slot, oldest first: the official revisions with their
///   reasons, and the attempts that never became official.
///
/// After every request that changes who has scored, the handler also runs the
/// contest's automatic officialization (the setting "Scores become official",
/// see `AutomaticOfficializationService`) through the [RecalculationService]:
/// accepted submissions are stored as the system and the results are
/// recalculated in the same transaction, so the response's data may already
/// include them. A failure of that run never fails the request.
///
/// The handlers only translate between HTTP and [ScoresService].
///
/// [recalculation] defaults to a [RecalculationService] over [repository]; it
/// is exposed so tests can force a recalculation failure (ticket 297).
void addScoreRoutes(
  Router router,
  Repository repository, {
  bool publishingEnabled = false,
  RecalculationService? recalculation,
  PromotionIntentPolicy? promotionIntents,
}) {
  final service = ScoresService(repository, promotionIntents: promotionIntents);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);
  final publicUpdates = PublicUpdateService(repository);
  final locks = ScoreLockService(repository);

  router.get('/contests/<id>/scores', (Request request, String id) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final scores = await service.list(contestId);
    return jsonResponse(scores.toJson());
  });

  router.post('/contests/<id>/locks', (Request request, String id) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, LockRequest.fromJson);
    final lock = switch (body.action) {
      'lock' => true,
      'unlock' => false,
      _ => throw ArgumentError('the action is lock or unlock'),
    };
    final scope = LockScope.values.firstWhere(
      (s) => s.name == body.scope,
      orElse: () => throw ArgumentError('the scope is score, group or round'),
    );
    _logger.fine('${body.action} ${body.scope} in contest $id');
    final metadata = writeMetadata(principal);
    Future<LockOutcome> applyLock({required bool dryRun, int? expected}) =>
        locks.apply(
          contestId,
          lock: lock,
          scope: scope,
          roundId: body.roundId == null ? null : Id.parse(body.roundId!),
          group: body.group,
          assignmentId: body.assignmentId == null
              ? null
              : Id.parse(body.assignmentId!),
          reason: body.reason,
          expectedRevision: expected,
          dryRun: dryRun,
          actorId: principal.accountId,
          metadata: metadata,
        );
    var outcome = await applyLock(
      dryRun: body.dryRun,
      expected: body.expectedRevision,
    );
    if (!lock && !outcome.dryRun) {
      // A submission held back by the lock may be due now: run the same
      // acceptance, recalculation and public update as after an entry. The
      // unlock is stored either way. This runs for a repeated unlock too (it
      // changes nothing itself), so a request whose acceptance failed can be
      // sent again; the work is idempotent.
      try {
        await recalculationService.recalculateAfterEntry(
          contestId,
          cause: 'an unlock',
          onAcceptanceFailure: (_) => outcome = outcome.withFollowUpFailed(),
        );
        // The acceptance may have moved the score's own revision, so the
        // answer and the publish key use what is stored now. A dry run of the
        // same unlock reads it without writing.
        outcome = outcome.withRevision(
          (await applyLock(dryRun: true)).revision,
        );
        if (publishingEnabled &&
            await _publicationBehind(repository, contestId, outcome)) {
          final slot =
              outcome.assignmentId ??
              (await repository.matrixAssignmentRepository.listLiveForRound(
                Id.parse(body.roundId!),
              )).firstOrNull?.id;
          if (slot != null) {
            await publicUpdates.afterScoreEntry(
              contestId,
              assignmentId: slot,
              entryMutationId: await _unlockPublishKey(
                repository,
                contestId,
                outcome,
              ),
            );
          }
        }
      } on Object catch (error, stackTrace) {
        _logger.warning(
          'Acceptance or public update after an unlock failed',
          error,
          stackTrace,
        );
        outcome = outcome.withFollowUpFailed();
      }
    }
    // [LockOutcome.followUpFailed] puts `warning: follow_up_failed` on the
    // answer: the unlock is stored and a repeat of the same request runs the
    // follow-up again.
    return jsonResponse(outcome.toJson());
  });

  router.get('/contests/<id>/assignments/<assignmentId>/scores/history', (
    Request request,
    String id,
    String assignmentId,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    _logger.fine(
      'Fetching score history for assignment $assignmentId in contest $id',
    );
    final history = await service.history(contestId, Id.parse(assignmentId));
    return jsonResponse(history.toJson());
  });

  router.post('/contests/<id>/scores/bulk', (Request request, String id) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, EnterScoresRequest.fromJson);
    if (body.entries.isEmpty ||
        body.entries.length > EnterScoresRequest.maxEntries) {
      throw ArgumentError(
        'a bulk entry takes 1 to ${EnterScoresRequest.maxEntries} entries',
      );
    }

    _logger.fine(
      'Entering ${body.entries.length} official scores in contest $id',
    );

    final outcomes = await service.enterOfficialScores(
      contestId,
      [
        for (final entry in body.entries)
          BulkScoreEntry(
            assignmentId: entry.assignmentId,
            clientMutationId: entry.clientMutationId,
            baseScoreRevision: entry.baseScoreRevision,
            components: entry.components,
            reason: entry.reason,
          ),
      ],
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );

    String? warning;
    // A replayed entry counts too: the request that stored it may have
    // stopped before the recalculation or the publish, so a repeat finishes
    // them (the publish key makes an unchanged repeat publish once).
    final savedAt = [
      for (final (i, outcome) in outcomes.indexed)
        if (outcome.isSaved) i,
    ];
    if (savedAt.isNotEmpty) {
      warning = await recalculationService.recalculateAfterEntry(contestId);
      if (warning != null) {
        _logger.info(
          'Recalculation warning after ${savedAt.length} scores in contest '
          '$id: $warning',
        );
      }
      if (publishingEnabled) {
        // One publish for the request. A bulk request is for one round, so
        // the round-completion mode looks at the round of any stored entry.
        // The key is the last saved entry's mutation id: a request repeated
        // with new entries after it changes the key, a plain repeat of the
        // same entries does not.
        try {
          await publicUpdates.afterScoreEntry(
            contestId,
            assignmentId: body.entries[savedAt.last].assignmentId,
            entryMutationId: body.entries[savedAt.last].clientMutationId,
          );
        } on Object catch (error, stackTrace) {
          _logger.warning(
            'Public update after a bulk score entry failed; the last '
            'projection stays public',
            error,
            stackTrace,
          );
        }
      }
    }
    return jsonResponse(
      EnterScoresResult(
        results: outcomes,
        recalculationWarning: warning,
      ).toJson(),
    );
  });

  router.post('/contests/<id>/assignments/<assignmentId>/scores/official', (
    Request request,
    String id,
    String assignmentId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, PromoteScoreRequest.fromJson);
    final metadata = writeMetadata(principal);

    _logger.fine('Marking assignment $assignmentId official in contest $id');

    final decision = await service.promoteOrQueue(
      contestId,
      Id.parse(assignmentId),
      sourceAttemptId: Id.parse(body.sourceAttemptId),
      expectedScoreRevision: body.expectedScoreRevision,
      actorId: principal.accountId,
      metadata: metadata,
    );
    final queued = decision.queued;
    if (queued != null) {
      // Nothing was adopted: the intent waits in the outbox for the service,
      // so there is nothing to recalculate or publish yet.
      return jsonResponse(decision.toJson(), statusCode: 202);
    }
    final promoted = decision.adopted!;
    var entry = promoted.entry;
    // A replay still finishes the recalculation and publish a request that
    // stopped after the adoption may have missed.
    final warning = await recalculationService.recalculateAfterEntry(contestId);
    if (warning != null) {
      _logger.info(
        'Recalculation warning after marking assignment $assignmentId '
        'official in contest $id: $warning',
      );
      entry = ScoreEntryResult(
        officialScore: entry.officialScore,
        placeholder: entry.placeholder,
        contest: entry.contest,
        calculated: entry.calculated,
        recalculationWarning: warning,
      );
    }
    if (publishingEnabled) {
      try {
        await publicUpdates.afterScoreEntry(
          contestId,
          assignmentId: Id.parse(assignmentId),
          entryMutationId: entry.officialScore.id.value,
        );
      } on Object catch (error, stackTrace) {
        _logger.warning(
          'Public update after marking a score official failed; the last '
          'projection stays public',
          error,
          stackTrace,
        );
      }
    }
    return jsonResponse(
      ScorePromotionResult(entry: entry, replayed: promoted.replayed).toJson(),
      statusCode: promoted.replayed ? 200 : 201,
    );
  });

  router.post(
    '/contests/<id>/rounds/<roundId>/groups/<group>/scores/official',
    (Request request, String id, String roundId, String group) async {
      final principal = requirePrincipal(request);
      final contestId = Id.parse(id);
      await requireContestDirector(request, repository, contestId);
      final groupNumber = int.tryParse(group);
      if (groupNumber == null || groupNumber < 1) {
        throw ArgumentError('the group must be a positive whole number');
      }
      final body = await readJsonBody(request, PromoteGroupRequest.fromJson);
      if (body.items.isEmpty ||
          body.items.length > PromoteGroupRequest.maxItems) {
        throw ArgumentError(
          'a group promotion takes 1 to ${PromoteGroupRequest.maxItems} items',
        );
      }

      _logger.fine(
        'Marking ${body.items.length} slots of group $group of round $roundId '
        'official in contest $id',
      );

      var result = await service.promoteGroup(
        contestId,
        Id.parse(roundId),
        groupNumber,
        [for (final item in body.items) _promotionItem(item)],
        actorId: principal.accountId,
        metadata: writeMetadata(principal),
      );
      final adopted = [
        for (final outcome in result.outcomes)
          if (outcome.isAdopted) outcome,
      ];
      if (adopted.isNotEmpty) {
        // Once for the request; a replay counts, so a repeat finishes work an
        // interrupted request left.
        result = result.withWarning(
          await recalculationService.recalculateAfterEntry(contestId),
        );
        if (publishingEnabled) {
          try {
            await publicUpdates.afterScoreEntry(
              contestId,
              assignmentId: adopted.last.assignmentId,
              entryMutationId: _batchKey(adopted),
            );
          } on Object catch (error, stackTrace) {
            _logger.warning(
              'Public update after marking a group official failed; the last '
              'projection stays public',
              error,
              stackTrace,
            );
          }
        }
      }
      return jsonResponse(result.toJson());
    },
  );

  router.post('/contests/<id>/assignments/<assignmentId>/scores', (
    Request request,
    String id,
    String assignmentId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, EnterScoreRequest.fromJson);

    _logger.fine(
      'Entering official score for assignment $assignmentId in contest $id',
    );

    var result = await service.enterOfficialScore(
      contestId,
      Id.parse(assignmentId),
      clientMutationId: body.clientMutationId,
      baseScoreRevision: body.baseScoreRevision,
      components: body.components,
      reason: body.reason,
      correctLocked: body.correctLocked,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    final warning = await recalculationService.recalculateAfterEntry(contestId);
    if (warning != null) {
      _logger.info(
        'Recalculation warning for assignment $assignmentId in contest $id: $warning',
      );
      result = ScoreEntryResult(
        officialScore: result.officialScore,
        placeholder: result.placeholder,
        contest: result.contest,
        calculated: result.calculated,
        recalculationWarning: warning,
      );
    } else {
      _logger.finer(
        'No recalculation warning for assignment $assignmentId in contest $id',
      );
    }
    if (publishingEnabled) {
      _logger.fine(
        'Publishing enabled, attempting public update for assignment $assignmentId in contest $id',
      );
      try {
        await publicUpdates.afterScoreEntry(
          contestId,
          assignmentId: Id.parse(assignmentId),
          entryMutationId: body.clientMutationId,
        );
      } on Object catch (error, stackTrace) {
        _logger.warning(
          'Public update after a score entry failed; the last projection '
          'stays public',
          error,
          stackTrace,
        );
      }
    }
    return jsonResponse(result.toJson(), statusCode: 201);
  });
}

/// One requested slot; a malformed id becomes a refusal of that slot alone.
PromotionItem _promotionItem(PromoteGroupItem item) {
  final Id assignmentId;
  try {
    assignmentId = Id.parse(item.assignmentId);
  } on Object {
    throw ArgumentError('an assignment id is not valid');
  }
  final Id sourceAttemptId;
  try {
    final raw = item.rawSourceAttemptId;
    if (raw is! String) throw const FormatException();
    sourceAttemptId = Id.parse(raw);
  } on Object {
    return PromotionItem.invalid(
      assignmentId: assignmentId,
      invalidMessage: 'the source attempt id is not valid',
    );
  }
  final int revision;
  try {
    revision = wholeNumber(item.rawExpectedScoreRevision);
  } on Object {
    return PromotionItem.invalid(
      assignmentId: assignmentId,
      invalidMessage: 'the expected score revision must be a whole number',
    );
  }
  return PromotionItem(
    assignmentId: assignmentId,
    sourceAttemptId: sourceAttemptId,
    expectedScoreRevision: revision,
  );
}

/// Publication key for a batch: derived from every adopted official score, so
/// a corrected retry publishes anew and an exact retry reuses the projection.
String _batchKey(List<PromotionOutcome> adopted) {
  final ids = [
    for (final outcome in adopted)
      outcome.promotion!.entry.officialScore.id.value,
  ]..sort();
  return 'group-${sha256.convert(utf8.encode(ids.join(','))).toString()}';
}
