import 'dart:convert';
import 'dart:math';

import '../../enums/admin_lock.dart';
import '../../enums/assignment_type.dart';
import '../../enums/audit_action.dart';
import '../../enums/audit_outcome.dart';
import '../../enums/discipline_type.dart';
import '../../enums/excluded_reason.dart';
import '../../enums/lifecycle_state.dart';
import '../../enums/lane_mode.dart';
import '../../enums/re_flight_participant_role.dart';
import '../../enums/re_flight_response.dart';
import '../../enums/response_actor.dart';
import '../../enums/re_flight_status.dart';
import '../../enums/re_flight_type.dart';
import '../../enums/round_status.dart';
import '../../enums/score_placeholder_state.dart';
import '../../errors/contest_state_error.dart';
import '../../errors/entity_not_found_error.dart';
import '../../models/contest/contest.dart';
import '../../models/id.dart';
import '../../models/shared/scope_ids.dart' show requireSeed;
import '../../models/matrix/matrix_assignment.dart';
import '../../models/matrix/re_flight.dart';
import '../../models/matrix/re_flight_participant.dart';
import '../../models/matrix/round.dart';
import '../../models/matrix/round_group.dart';
import '../../models/participants/contest_participation.dart';
import '../../models/scores/score_placeholder.dart';
import '../../models/sync/audit_event.dart';
import '../../repositories/already_stored_error.dart';
import '../../repositories/finalized_re_flight.dart';
import '../../repositories/re_flight_draw_step.dart';
import '../../repositories/mutation_metadata.dart';
import '../../repositories/repository.dart';
import '../../scoring/f3k/f3k_task_catalogue.dart';
import '../results_service.dart';
import 'matrix_service.dart';
import 'matrix_slot_rules.dart';
import 'seeded_random.dart';

part 're_flight_create_draw.dart';
part 're_flight_draw.dart';

/// How a group of a round suits a pilot who is moved into it for a
/// re-flight.
enum ReFlightMoveFit {
  /// The pilot can be moved into the group.
  open,

  /// The group has no open spot, or a teammate flies in it. The director may
  /// still choose it (see `allowNotIdeal` of [ReFlightService.moveToGroup]).
  notIdeal,

  /// The group cannot take the pilot.
  blocked,
}

/// One group of a round as a place to move a pilot to for a re-flight.
class ReFlightMoveTarget {
  const ReFlightMoveTarget(this.group, this.fit, [this.code, this.message])
    : pilots = 0,
      capacity = 0,
      freeLanes = null;

  const ReFlightMoveTarget._(
    this.group,
    this.fit, {
    this.code,
    this.message,
    required this.pilots,
    required this.capacity,
    this.freeLanes,
  });

  final int group;
  final ReFlightMoveFit fit;

  /// Why the group is [ReFlightMoveFit.notIdeal] or
  /// [ReFlightMoveFit.blocked]: a `ContestStateError` code such as
  /// `group_full`, `team_conflict`, `already_in_group`, `group_locked` or
  /// `group_already_flown`.
  final String? code;
  final String? message;

  /// How many pilots fly the group, and how many it holds. Both are 0 when
  /// the claimant cannot be moved anywhere.
  final int pilots;
  final int capacity;

  /// The lanes of the group nobody holds, in order; null in a contest without
  /// lanes.
  final List<int>? freeLanes;
}

/// Awards re-flights and keeps them in step with the flights that make them
/// up.
///
/// A re-flight is created ready to fly, in one transaction: the re-flight,
/// its participants (the claimants are `Awarded`, the others `GroupMember`),
/// a `Reflight` assignment and an empty score placeholder for every pilot who
/// flies, and the round group of a re-flight that has a group of its own. The
/// original flights are never changed. This service covers `MoveToGroup` and
/// `ReflyEntireGroup`; the random draw (`RandomDraw`, in several steps over a
/// pending re-flight) is in `re_flight_draw.dart`. See
/// `plan/data-model/entities/re_flight.md`.
///
/// A re-flight is refused while the contest is locked or completed, and while
/// the claimant's score, the group or the round is locked. It is also refused
/// until the claimant's group has flown, which any score entered in the group
/// shows (`group_not_flown`). An official score that is not locked can be
/// re-flown, and an open score review does not matter.
///
/// Group numbers: a re-flight group is numbered after the round's regular
/// groups and after the groups of earlier re-flights, cancelled ones
/// included. Where it is listed is [ReFlightPlacement]'s concern.
class ReFlightService {
  ReFlightService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;
  final DateTime Function() _clock;
  final Id Function() _newId;
  late final _rules = MatrixSlotRules(repository);

  /// The fewest pilots a re-flight group can have.
  static const int minimumGroupSize = 2;

  /// The reason stored with a re-flight that is created by the system.
  static const String finalizedReason = 'All flights of the re-flight scored';

  /// Awards a re-flight of type `MoveToGroup`, as re-flight [id]: the pilots
  /// of the assignments [sourceAssignmentIds], who must all fly the same
  /// group, are moved into [targetGroup] of the same round for another
  /// flight. They are the claimants. Returns the re-flight.
  ///
  /// [lanes] gives the lane of each claimant by source assignment id when the
  /// contest has lanes. A target group with no open spot, or with a teammate
  /// of a claimant, is refused with `group_full` or `team_conflict` unless
  /// [allowNotIdeal] is true; the director then accepts the exception, and
  /// [reason] records why. [deviationAcknowledged] records that the director
  /// acknowledged the discipline's preferred method was not used.
  ///
  /// Idempotent on [id]: repeating the request returns the stored re-flight,
  /// and one that asks for anything else under that id is refused with
  /// `already_created`.
  ///
  /// Throws:
  /// - `EntityNotFoundError` for an unknown contest, assignment or
  ///   configuration;
  /// - `AlreadyStoredError` when [id] belongs to another contest;
  /// - `ContestStateError` when the contest is locked, completed or has no
  ///   matrix; a round, group or score is locked; the claimants' group has not
  ///   flown; an assignment was moved,
  ///   belongs to a cancelled re-flight or was already re-flown; a pilot
  ///   retired; the group is not a regular group of the round, has flown, is
  ///   full or has a teammate (unless [allowNotIdeal]), or already has the
  ///   pilot;
  /// - `ArgumentError` for a blank [reason], no claimant, claimants from
  ///   different groups, or a lane that does not fit the contest's lane mode.
  Future<ReFlight> moveToGroup(
    Id contestId, {
    required Id id,
    required List<Id> sourceAssignmentIds,
    required int targetGroup,
    Map<Id, int> lanes = const {},
    required String reason,
    bool deviationAcknowledged = false,
    bool allowNotIdeal = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final cleanReason = _requireReason(reason);
    Future<ReFlight> repeated(ReFlight stored) async {
      final flights = [for (final f in await _flights(stored)) f.assignment];
      if (stored.type != ReFlightType.moveToGroup ||
          stored.flownGroup != targetGroup ||
          stored.reason != cleanReason ||
          stored.deviationAcknowledged != deviationAcknowledged ||
          flights.length != sourceAssignmentIds.length ||
          flights.any(
            (f) =>
                !sourceAssignmentIds.contains(f.sourceAssignmentId) ||
                f.lane != lanes[f.sourceAssignmentId],
          )) {
        _refuseRepeat();
      }
      return stored;
    }

    final stored = await _stored(contestId, id);
    if (stored != null) return repeated(stored);
    if (sourceAssignmentIds.isEmpty) {
      throw ArgumentError('a re-flight needs at least one claimant');
    }
    final context = await _load(contestId);
    final sources = [
      for (final sourceId in sourceAssignmentIds)
        await _requireSource(context, sourceId),
    ];
    final first = sources.first;
    for (final source in sources) {
      if (source.scheduledRoundId != first.scheduledRoundId ||
          source.group != first.group) {
        throw ArgumentError('the claimants must fly the same group');
      }
    }
    if (sources.map((s) => s.contestParticipationId).toSet().length !=
        sources.length) {
      throw ArgumentError('a pilot can be a claimant once');
    }
    _requireOnePredecessor(sources);
    final round = context.round(first.scheduledRoundId);
    await _requireClaimants(context, round, sources);

    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final assessment = await _assess(
      context: context,
      round: round,
      rows: rows,
      live: live,
      sources: sources,
      group: targetGroup,
      lanes: lanes,
    );
    if (assessment != null &&
        (assessment.fit == ReFlightMoveFit.blocked || !allowNotIdeal)) {
      throw ContestStateError(assessment.code!, assessment.message!);
    }

    final predecessor = _predecessor(context, [first]);
    final now = _clock();
    final reFlight = await _newReFlight(
      context: context,
      id: id,
      type: ReFlightType.moveToGroup,
      round: round,
      predecessor: predecessor,
      sourceGroup: predecessor?.sourceGroup ?? first.group,
      creditedRoundId: first.creditedRoundId,
      flownGroup: targetGroup,
      reason: cleanReason,
      deviationAcknowledged: deviationAcknowledged,
      actorId: actorId,
      now: now,
    );
    final members = [
      for (final source in sources)
        _Member(source, awarded: true, lane: lanes[source.id]),
    ];
    return _store(
      context: context,
      reFlight: reFlight,
      members: members,
      round: round,
      newGroup: false,
      repeated: repeated,
      metadata: metadata,
      actorId: actorId,
      now: now,
    );
  });

  /// Awards a re-flight of type `ReflyEntireGroup`, as re-flight [id]: the
  /// pilots flying [group] of round [roundId] fly again in a group of their
  /// own, numbered after the round's other groups. The pilots of
  /// [awardedParticipationIds] are the claimants; the others fly as group
  /// members. Returns the re-flight.
  ///
  /// [group] may itself be a re-flight group, which makes this a re-flight of
  /// that re-flight. A pilot who retired is left out of the new group.
  /// [deviationAcknowledged] records that the director acknowledged a move to
  /// another group was possible.
  ///
  /// Idempotent on [id]: repeating the request returns the stored re-flight,
  /// and one that asks for anything else under that id is refused with
  /// `already_created`.
  ///
  /// Throws the errors of [moveToGroup], and `ContestStateError` with
  /// `group_empty` for a group nobody flies and `not_in_group` for a claimant
  /// who does not fly it.
  Future<ReFlight> reflyGroup(
    Id contestId, {
    required Id id,
    required Id roundId,
    required int group,
    required Set<Id> awardedParticipationIds,
    required String reason,
    bool deviationAcknowledged = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final cleanReason = _requireReason(reason);
    Future<ReFlight> repeated(ReFlight stored) async {
      final participants = await repository.reFlightParticipantRepository
          .listForReFlight(stored.id);
      final claimants = {
        for (final p in participants)
          if (p.role == ReFlightParticipantRole.awarded)
            p.contestParticipationId,
      };
      if (stored.type != ReFlightType.reflyEntireGroup ||
          stored.scheduledRoundId != roundId ||
          stored.reason != cleanReason ||
          stored.deviationAcknowledged != deviationAcknowledged ||
          claimants.length != awardedParticipationIds.length ||
          !claimants.containsAll(awardedParticipationIds)) {
        _refuseRepeat();
      }
      for (final flight in await _flights(stored)) {
        final source = await repository.matrixAssignmentRepository.findById(
          flight.assignment.sourceAssignmentId!,
        );
        if (source?.group != group) _refuseRepeat();
      }
      return stored;
    }

    final stored = await _stored(contestId, id);
    if (stored != null) return repeated(stored);
    if (awardedParticipationIds.isEmpty) {
      throw ArgumentError('a re-flight needs at least one claimant');
    }
    final context = await _load(contestId);
    final round = context.round(roundId);
    final rows = await _rules.assignmentsOfRound(round);
    final members = context.counting(rows).where((a) => a.group == group);
    final inGroup = members.toList();
    if (inGroup.isEmpty) {
      throw ContestStateError(
        'group_empty',
        'nobody flies group $group of round ${round.ordinal}',
      );
    }
    final sources = <MatrixAssignment>[];
    for (final participationId in awardedParticipationIds) {
      final source = inGroup
          .where((a) => a.contestParticipationId == participationId)
          .firstOrNull;
      if (source == null) {
        throw ContestStateError(
          'not_in_group',
          'the pilot does not fly group $group',
        );
      }
      await _requireSource(context, source.id);
      sources.add(source);
    }
    _requireOnePredecessor(sources);
    await _requireClaimants(context, round, sources);

    final participations = await _participations(contestId);
    final flying = <_Member>[];
    for (final assignment in inGroup) {
      final claimant = awardedParticipationIds.contains(
        assignment.contestParticipationId,
      );
      final participation = participations[assignment.contestParticipationId];
      if (!claimant &&
          (participation == null ||
              participation.hasRetiredBy(round.ordinal))) {
        continue;
      }
      if (!claimant && _reFlownBy(context, assignment) != null) {
        // A re-flight already took this pilot on to another group.
        continue;
      }
      flying.add(_Member(assignment, awarded: claimant, lane: assignment.lane));
    }

    final predecessor = _predecessor(context, sources);
    final now = _clock();
    final flownGroup = context.nextGroupNumber(round);
    final reFlight = await _newReFlight(
      context: context,
      id: id,
      type: ReFlightType.reflyEntireGroup,
      round: round,
      predecessor: predecessor,
      sourceGroup: predecessor?.sourceGroup ?? group,
      creditedRoundId: sources.first.creditedRoundId,
      flownGroup: flownGroup,
      reason: cleanReason,
      deviationAcknowledged: deviationAcknowledged,
      actorId: actorId,
      now: now,
    );
    return _store(
      context: context,
      reFlight: reFlight,
      members: flying,
      round: round,
      newGroup: true,
      repeated: repeated,
      metadata: metadata,
      actorId: actorId,
      now: now,
    );
  });

  /// The groups of the round of [sourceAssignmentId] as places to move that
  /// pilot to, in group order: which are open, which are not ideal and which
  /// are blocked. Only regular groups are offered. In a contest with lanes a
  /// group with no free lane is blocked (`lane_taken`), since a move needs
  /// one.
  Future<List<ReFlightMoveTarget>> moveTargets(
    Id contestId,
    Id sourceAssignmentId,
  ) async {
    final context = await _load(contestId);
    final source = await _requireSource(context, sourceAssignmentId);
    final round = context.round(source.scheduledRoundId);
    // The same checks as moveToGroup: a claimant that cannot be awarded a
    // re-flight has no open target.
    try {
      await _requireClaimants(context, round, [source]);
    } on ContestStateError catch (error) {
      return [
        for (var group = 1; group <= round.groupCount; group++)
          ReFlightMoveTarget(
            group,
            ReFlightMoveFit.blocked,
            error.code,
            error.message,
          ),
      ];
    }
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final configuration = await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final hasLanes =
        (configuration?.config.coreOptions.laneMode ?? LaneMode.none) !=
        LaneMode.none;
    final capacity = _rules.groupCapacity(round, rows);
    final targets = <ReFlightMoveTarget>[];
    for (var group = 1; group <= round.groupCount; group++) {
      var assessment = await _assess(
        context: context,
        round: round,
        rows: rows,
        live: live,
        sources: [source],
        group: group,
        lanes: const {},
        preview: true,
      );
      List<int>? freeLanes;
      if (hasLanes) {
        final taken = {
          for (final row in rows)
            if (!row.isSuperseded && row.group == group) row.lane,
        };
        freeLanes = [
          for (var lane = 1; lane <= _rules.capacity(rows); lane++)
            if (!taken.contains(lane)) lane,
        ];
        if (freeLanes.isEmpty && assessment?.fit != ReFlightMoveFit.blocked) {
          assessment = ReFlightMoveTarget(
            group,
            ReFlightMoveFit.blocked,
            'lane_taken',
            'group $group has no free lane',
          );
        }
      }
      targets.add(
        ReFlightMoveTarget._(
          group,
          assessment?.fit ?? ReFlightMoveFit.open,
          code: assessment?.code,
          message: assessment?.message,
          pilots: live.where((a) => a.group == group).length,
          capacity: capacity,
          freeLanes: freeLanes,
        ),
      );
    }
    return targets;
  }

  /// Cancels re-flight [id]: it looks like it was never awarded. Its group,
  /// assignments and scores are ignored everywhere, and the original flights
  /// count as before. The rows stay, as `Cancelled`, with [reason].
  ///
  /// Repeating it returns the cancelled re-flight. Throws:
  /// - `EntityNotFoundError` for an unknown contest or re-flight;
  /// - `ContestStateError` when the contest is locked or completed, the
  ///   re-flight is finalized (`re_flight_finalized`), a later re-flight
  ///   follows it (`has_follow_up`), its group is locked, or one of its
  ///   flights has a score (`has_scores`) and [authorizedCorrection] is false.
  ///   A cancellation after scores needs an authorized correction; the scores
  ///   stay stored but stop counting;
  /// - `ArgumentError` for a blank [reason].
  Future<ReFlight> cancel(
    Id contestId,
    Id id, {
    required String reason,
    bool authorizedCorrection = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final cleanReason = _requireReason(reason);
    final context = await _load(contestId);
    final reFlight = context.reFlights.where((r) => r.id == id).firstOrNull;
    if (reFlight == null) {
      throw EntityNotFoundError(entityType: 'ReFlight', entityId: id);
    }
    if (reFlight.isCancelled) return reFlight;
    if (reFlight.status == ReFlightStatus.finalized) {
      throw ContestStateError(
        're_flight_finalized',
        'a finalized re-flight can no longer be cancelled',
      );
    }
    if (context.reFlights.any(
      (r) => r.previousReflightId == id && !r.isCancelled,
    )) {
      throw ContestStateError(
        'has_follow_up',
        'a later re-flight follows this one; cancel that one first',
      );
    }
    final flights = await _flights(reFlight);
    if (flights.any((f) {
      final follower = context.followers[f.assignment.id];
      return follower != null && follower.id != id;
    })) {
      throw ContestStateError(
        'has_follow_up',
        'a later re-flight follows one of these flights; cancel that one '
            'first',
      );
    }
    final round = context.round(reFlight.scheduledRoundId);
    _requireRoundOpen(round);
    final groups = await repository.roundGroupRepository.listForRound(round.id);
    if (groups.any((g) => g.groupNumber == reFlight.flownGroup && g.isLocked)) {
      throw ContestStateError(
        'group_locked',
        'group ${reFlight.flownGroup} is locked; unlock it first',
      );
    }
    if (flights.any((f) => f.placeholder?.isLocked == true)) {
      throw ContestStateError(
        'score_locked',
        'a score of the re-flight is locked; unlock it first',
      );
    }
    final scored = flights.any(
      (f) =>
          f.placeholder != null &&
          f.placeholder!.state != ScorePlaceholderState.notEntered,
    );
    if (scored && !authorizedCorrection) {
      throw ContestStateError(
        'has_scores',
        'flights of the re-flight have scores; cancelling needs an '
            'authorized correction',
      );
    }

    final now = _clock();
    final cancelled = _copy(
      reFlight,
      status: ReFlightStatus.cancelled,
      cancelledBy: actorId,
      cancelledAt: now,
      cancelReason: cleanReason,
    );
    final stored = await repository.reFlightRepository.saveWithAudit(
      cancelled,
      metadata: metadata,
      audit: _audit(
        reFlight,
        event: 'cancelled',
        reason: cleanReason,
        metadata: metadata,
        now: now,
        baseRevision: reFlight.revision,
      ),
    );
    // Standings that counted an official score of the cancelled flights are
    // calculated again, in the same transaction; the scores stay stored.
    if (flights.any(
      (f) => f.placeholder?.state == ScorePlaceholderState.official,
    )) {
      try {
        await ResultsService(
          repository,
          clock: _clock,
          newId: _newId,
        ).recalculate(contestId);
      } on ContestStateError {
        // A contest that cannot calculate results (not F5J) has none to fix.
      }
    }
    return stored;
  });

  /// Finalizes the `ReadyToFly` re-flights of [contestId] whose flights all
  /// have an official score, and returns them. The re-flight closes its
  /// outcome by itself once every flight is in; [actorId] is recorded as the
  /// account that did it, and the audit event carries the authority of
  /// [metadata]. An automatic acceptance has no director: with a null
  /// [actorId] the column the model requires takes the director who awarded
  /// the re-flight, and the audit event names no actor.
  ///
  /// Meant to be called after scores become official. It stores nothing when
  /// no re-flight is complete, and is safe to repeat. Flights of a cancelled
  /// re-flight are not looked at.
  Future<List<ReFlight>> finalizeCompleted(
    Id contestId, {
    Id? actorId,
    required MutationMetadata metadata,
  }) async {
    // Most scores finish no re-flight: look before taking the contest gate.
    if (!await _hasReadyReFlight(contestId)) return const [];
    return repository.officialScoreRepository.withContestGate(
      contestId,
      () => _finalizeCompleted(contestId, actorId, metadata),
    );
  }

  Future<bool> _hasReadyReFlight(Id contestId) async => [
    for (final reFlight in await repository.reFlightRepository.listForContest(
      contestId,
    ))
      if (reFlight.status == ReFlightStatus.readyToFly) reFlight,
  ].isNotEmpty;

  Future<List<ReFlight>> _finalizeCompleted(
    Id contestId,
    Id? actorId,
    MutationMetadata metadata,
  ) async {
    final ready = [
      for (final reFlight in await repository.reFlightRepository.listForContest(
        contestId,
      ))
        if (reFlight.status == ReFlightStatus.readyToFly) reFlight,
    ];
    if (ready.isEmpty) return const [];
    final finalized = <ReFlight>[];
    for (final reFlight in ready) {
      final flights = await _flights(reFlight);
      final complete =
          flights.isNotEmpty &&
          flights.every(
            (f) => f.placeholder?.state == ScorePlaceholderState.official,
          );
      if (!complete) continue;
      final now = _clock();
      final done = _copy(
        reFlight,
        status: ReFlightStatus.finalized,
        finalizedBy: actorId ?? reFlight.createdBy,
        finalizedAt: now,
      );
      finalized.add(
        await repository.reFlightRepository.saveWithAudit(
          done,
          metadata: metadata.forPart(reFlight.id.value),
          audit: _audit(
            reFlight,
            event: 'finalized',
            reason: finalizedReason,
            metadata: metadata,
            now: now,
            baseRevision: reFlight.revision,
          ),
        ),
      );
    }
    return finalized;
  }

  // -- shared checks ---------------------------------------------------------

  Future<ReFlight?> _stored(Id contestId, Id id) async {
    final stored = await repository.reFlightRepository.findById(id);
    if (stored == null) return null;
    if (stored.contestId != contestId) {
      throw AlreadyStoredError(entityType: 'ReFlight', entityId: id);
    }
    return stored;
  }

  /// Refuses a request that reuses the id of a stored re-flight to ask for
  /// something else, as a director does who changed it after losing the answer.
  static Never _refuseRepeat() => throw ContestStateError(
    'already_created',
    'an earlier request already created this re-flight differently; '
        'nothing more was changed',
  );

  static String _requireReason(String reason) {
    final clean = reason.trim();
    if (clean.isEmpty) {
      throw ArgumentError('a reason is required for a re-flight');
    }
    return clean;
  }

  Future<_Context> _load(Id contestId) async {
    final contest = await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    if (contest.adminLock == AdminLock.locked) {
      throw ContestStateError(
        'contest_locked',
        'the contest is locked; unlock it to award a re-flight',
      );
    }
    if (contest.lifecycleState == LifecycleState.completed) {
      throw ContestStateError(
        'contest_completed',
        'the contest is completed; no re-flight can be awarded',
      );
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running) {
      throw ContestStateError(
        'matrix_not_editable',
        're-flights can be awarded once the matrix is drawn and until the '
            'contest is completed',
      );
    }
    final rounds = {
      for (final round in await repository.roundRepository.listForContest(
        contestId,
      ))
        round.id: round,
    };
    final reFlights = await repository.reFlightRepository.listForContest(
      contestId,
    );
    final configuration = await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final context = _Context(
      contest: contest,
      rounds: rounds,
      reFlights: reFlights,
      configurationRevisionId: configuration?.id,
      fixedReFlightSize: await _fixedSize(configuration?.disciplineProfileId),
    );
    final byId = {for (final r in reFlights) r.id: r};
    for (final revisionId in {
      for (final round in rounds.values) round.matrixRevisionId,
    }) {
      for (final assignment
          in await repository.matrixAssignmentRepository.listForRevision(
            revisionId,
          )) {
        final reFlight = byId[assignment.reFlightId];
        if (reFlight != null &&
            context.counts(assignment) &&
            assignment.sourceAssignmentId != null) {
          context.followers[assignment.sourceAssignmentId!] = reFlight;
        }
      }
    }
    return context;
  }

  /// The re-flight group size the rules of the discipline [profileId]
  /// recommend, or `null` when they leave it to the round's groups.
  Future<int?> _fixedSize(Id? profileId) async {
    if (profileId == null) return null;
    final profile = await repository.disciplineProfileRepository.findHeadById(
      profileId,
    );
    return switch (profile?.type) {
      DisciplineType.f3k => f3kReFlightGroupSize,
      _ => null,
    };
  }

  Future<Map<Id, ContestParticipation>> _participations(Id contestId) async => {
    for (final p
        in await repository.contestParticipationRepository.listForContest(
          contestId,
        ))
      p.id: p,
  };

  /// The assignment of [sourceId], when a re-flight can be awarded for it.
  Future<MatrixAssignment> _requireSource(_Context context, Id sourceId) async {
    final source = await repository.matrixAssignmentRepository.findById(
      sourceId,
    );
    if (source == null || source.contestId != context.contest.id) {
      throw EntityNotFoundError(
        entityType: 'MatrixAssignment',
        entityId: sourceId,
      );
    }
    if (source.isSuperseded) {
      throw ContestStateError(
        'assignment_superseded',
        'this assignment was moved; award the re-flight for the current one',
      );
    }
    if (source.reFlightId != null &&
        context.cancelledIds.contains(source.reFlightId)) {
      throw ContestStateError(
        'assignment_cancelled',
        'this flight belongs to a cancelled re-flight',
      );
    }
    final round = context.round(source.scheduledRoundId);
    if (!round.isCurrent) {
      throw ContestStateError(
        'round_not_current',
        'the assignment belongs to a round that is no longer current',
      );
    }
    if (_reFlownBy(context, source) != null) {
      throw ContestStateError(
        'already_re_flown',
        'a re-flight was already awarded for this flight; award the next one '
            'from the re-flight\'s own flight',
      );
    }
    return source;
  }

  /// The live re-flight that re-flies [source], if any.
  ReFlight? _reFlownBy(_Context context, MatrixAssignment source) =>
      context.followers[source.id];

  void _requireRoundOpen(Round round) {
    if (round.status == RoundStatus.locked) {
      throw ContestStateError(
        'round_locked',
        'round ${round.ordinal} is locked; unlock it first',
      );
    }
  }

  /// Checks the claimants' pilots, score locks, and the round and group
  /// locks of their source group.
  Future<void> _requireClaimants(
    _Context context,
    Round round,
    List<MatrixAssignment> sources,
  ) async {
    _requireRoundOpen(round);
    final participations = await _participations(context.contest.id);
    final groups = await repository.roundGroupRepository.listForRound(round.id);
    final group = sources.first.group;
    if (groups.any((g) => g.groupNumber == group && g.isLocked)) {
      throw ContestStateError(
        'group_locked',
        'group $group is locked; unlock it first',
      );
    }
    await _requireFlown(context, round, group);
    for (final source in sources) {
      final participation = participations[source.contestParticipationId];
      if (participation == null) {
        throw EntityNotFoundError(
          entityType: 'ContestParticipation',
          entityId: source.contestParticipationId,
        );
      }
      if (!participation.isPilot) {
        throw ContestStateError(
          'not_a_pilot',
          'only a pilot can be awarded a re-flight',
        );
      }
      if (participation.hasRetiredBy(round.ordinal)) {
        throw ContestStateError(
          'pilot_retired',
          'a retired pilot cannot be awarded a re-flight',
        );
      }
      final placeholder = await repository.scorePlaceholderRepository
          .findForAssignment(source.id);
      if (placeholder != null && placeholder.isLocked) {
        throw ContestStateError(
          'score_locked',
          'the pilot\'s score is locked; unlock it first',
        );
      }
    }
  }

  /// Refuses a re-flight of a group nobody has a score in yet: there is no
  /// flight to fly again.
  Future<void> _requireFlown(_Context context, Round round, int group) async {
    final inGroup = context
        .counting(await _rules.assignmentsOfRound(round))
        .where((a) => a.group == group)
        .toList();
    final placeholders = {
      for (final p
          in await repository.scorePlaceholderRepository.listForAssignments(
            inGroup.map((a) => a.id),
          ))
        p.assignmentId: p,
    };
    if (!inGroup.any((a) => _rules.hasFlown(a, placeholders))) {
      throw ContestStateError('group_not_flown', 'group $group has not flown');
    }
  }

  /// Why [group] cannot take every claimant of [sources], as a target, or
  /// null when it can. A group that is merely not ideal is reported as such
  /// and counts as fine when [allowNotIdeal].
  Future<ReFlightMoveTarget?> _assess({
    required _Context context,
    required Round round,
    required List<MatrixAssignment> rows,
    required List<MatrixAssignment> live,
    required List<MatrixAssignment> sources,
    required int group,
    required Map<Id, int> lanes,
    bool preview = false,
  }) async {
    ReFlightMoveTarget blocked(String code, String message) =>
        ReFlightMoveTarget(group, ReFlightMoveFit.blocked, code, message);
    if (group < 1 || group > round.groupCount) {
      if (preview) {
        return blocked('not_a_regular_group', 'not a regular group');
      }
      throw ArgumentError(
        'group must be between 1 and ${round.groupCount} for this round',
      );
    }
    final inGroup = live.where((a) => a.group == group).toList();
    final claimants = sources.map((s) => s.contestParticipationId).toSet();
    if (inGroup.any((a) => claimants.contains(a.contestParticipationId))) {
      return blocked('already_in_group', 'the pilot already flies this group');
    }
    final groups = await repository.roundGroupRepository.listForRound(round.id);
    if (groups.any((g) => g.groupNumber == group && g.isLocked)) {
      return blocked('group_locked', 'group $group is locked');
    }
    final placeholders = {
      for (final p
          in await repository.scorePlaceholderRepository.listForAssignments(
            inGroup.map((a) => a.id),
          ))
        p.assignmentId: p,
    };
    if (inGroup.any((a) => _rules.hasFlown(a, placeholders))) {
      return blocked('group_already_flown', 'group $group has flown');
    }
    if (!preview) {
      final laneChoices = <int?>[
        for (final source in sources) lanes[source.id],
      ];
      for (final lane in laneChoices) {
        await _rules.checkSlot(
          contestId: context.contest.id,
          round: round,
          rows: rows,
          group: group,
          lane: lane,
        );
        if (lane != null &&
            (rows.any(
                  (a) => !a.isSuperseded && a.group == group && a.lane == lane,
                ) ||
                laneChoices.where((l) => l == lane).length > 1)) {
          throw ContestStateError(
            'lane_taken',
            'lane $lane of group $group is taken by another pilot',
          );
        }
      }
    }
    String? code;
    String? message;
    if (inGroup.length + sources.length > _rules.groupCapacity(round, rows)) {
      code = 'group_full';
      message = 'group $group has no open spot';
    } else {
      for (final source in sources) {
        try {
          await _rules.checkTeams(
            contestId: context.contest.id,
            participationId: source.contestParticipationId,
            live: live,
            group: group,
          );
        } on ContestStateError catch (error) {
          code = error.code;
          message = error.message;
          break;
        }
      }
    }
    if (code == null) return null;
    return ReFlightMoveTarget(group, ReFlightMoveFit.notIdeal, code, message);
  }

  /// The re-flight [members] of one group fly in, when the group is itself a
  /// re-flight group.
  /// Refuses claimants whose flights come from different re-flights: a new
  /// re-flight links one predecessor, and the others could be cancelled
  /// while this one still follows them.
  void _requireOnePredecessor(List<MatrixAssignment> sources) {
    if (sources.map((s) => s.reFlightId).toSet().length > 1) {
      throw ContestStateError(
        'mixed_re_flights',
        'the claimants\' flights come from different re-flights; award them '
            'separately',
      );
    }
  }

  ReFlight? _predecessor(_Context context, List<MatrixAssignment> members) {
    final id = members.first.reFlightId;
    if (id == null) return null;
    return context.reFlights.where((r) => r.id == id).firstOrNull;
  }

  Future<ReFlight> _newReFlight({
    required _Context context,
    required Id id,
    required ReFlightType type,
    required Round round,
    required ReFlight? predecessor,
    required int sourceGroup,
    required Id creditedRoundId,
    required int flownGroup,
    required String reason,
    required bool deviationAcknowledged,
    required Id actorId,
    required DateTime now,
    ReFlightStatus status = ReFlightStatus.readyToFly,
    int? requestedGroupSize,
    int? achievableMaxSize,
    bool sizeExceptionConfirmed = false,
    int? randomSeed,
    String? algorithmVersion,
  }) async {
    final configurationId = context.configurationRevisionId;
    if (configurationId == null) {
      throw EntityNotFoundError(
        entityType: 'ContestConfigurationRevision',
        entityId: context.contest.id,
      );
    }
    final sourceRoundId = predecessor?.sourceRoundId ?? round.id;
    final earlier = context.reFlights.where(
      (r) => r.sourceRoundId == sourceRoundId && r.sourceGroup == sourceGroup,
    );
    final sequence =
        earlier.fold<int>(0, (n, r) => n > r.sequence ? n : r.sequence) + 1;
    return ReFlight(
      id: id,
      contestId: context.contest.id,
      creditedRoundId: creditedRoundId,
      sourceRoundId: sourceRoundId,
      sourceGroup: sourceGroup,
      type: type,
      sequence: sequence,
      previousReflightId: predecessor?.id,
      status: status,
      reason: reason,
      scheduledRoundId: round.id,
      flownGroup: flownGroup,
      deviationAcknowledged: deviationAcknowledged,
      requestedGroupSize: requestedGroupSize,
      achievableMaxSize: achievableMaxSize,
      sizeExceptionConfirmed: sizeExceptionConfirmed,
      randomSeed: randomSeed,
      algorithmVersion: algorithmVersion,
      configRevisionId: configurationId,
      createdBy: actorId,
      createdAt: now,
      groupFinalizedBy: status == ReFlightStatus.readyToFly ? actorId : null,
      groupFinalizedAt: status == ReFlightStatus.readyToFly ? now : null,
    );
  }

  Future<ReFlight> _store({
    required _Context context,
    required ReFlight reFlight,
    required List<_Member> members,
    required Round round,
    required bool newGroup,
    required Future<ReFlight> Function(ReFlight stored) repeated,
    required MutationMetadata metadata,
    required Id actorId,
    required DateTime now,
  }) async {
    final contestId = context.contest.id;
    final assignments = <MatrixAssignment>[];
    final placeholders = <ScorePlaceholder>[];
    final participants = <ReFlightParticipant>[];
    for (final member in members) {
      final flight = await _newFlight(
        context: context,
        reFlight: reFlight,
        round: round,
        member: member,
        actorId: actorId,
        now: now,
      );
      assignments.add(flight.assignment);
      placeholders.add(flight.placeholder);
      participants.add(
        ReFlightParticipant(
          id: _newId(),
          contestId: contestId,
          reFlightId: reFlight.id,
          contestParticipationId: member.source.contestParticipationId,
          role: member.awarded
              ? ReFlightParticipantRole.awarded
              : ReFlightParticipantRole.groupMember,
          assignmentId: flight.assignment.id,
        ),
      );
    }
    final finalized = FinalizedReFlight(
      reFlight: reFlight,
      participants: participants,
      assignments: assignments,
      placeholders: placeholders,
      group: newGroup
          ? RoundGroup(
              id: _newId(),
              contestId: contestId,
              roundId: round.id,
              groupNumber: reFlight.flownGroup,
            )
          : null,
    );
    try {
      final stored = await repository.reFlightRepository.appendFinalized(
        finalized,
        metadata: metadata,
        audit: _audit(
          reFlight,
          event: 'created',
          reason: reFlight.reason,
          metadata: metadata,
          now: now,
          baseRevision: null,
        ),
      );
      return stored.reFlight;
    } on AlreadyStoredError {
      // Another request with this id won the race.
      final winner = await _stored(contestId, reFlight.id);
      if (winner == null) rethrow;
      return repeated(winner);
    }
  }

  /// The `Reflight` assignment and empty score placeholder of [member]'s
  /// flight in [reFlight]: it follows the pilot's latest flight of the
  /// credited round in the flight sequence.
  Future<({MatrixAssignment assignment, ScorePlaceholder placeholder})>
  _newFlight({
    required _Context context,
    required ReFlight reFlight,
    required Round round,
    required _Member member,
    required Id actorId,
    required DateTime now,
  }) async {
    final source = member.source;
    final held = await repository.matrixAssignmentRepository
        .listForParticipation(source.contestParticipationId);
    var sequence = source.flightSequence;
    for (final other in held) {
      if (other.creditedRoundId == source.creditedRoundId &&
          context.counts(other) &&
          other.flightSequence > sequence) {
        sequence = other.flightSequence;
      }
    }
    final assignment = MatrixAssignment(
      id: _newId(),
      contestId: reFlight.contestId,
      matrixRevisionId: round.matrixRevisionId,
      contestParticipationId: source.contestParticipationId,
      scheduledRoundId: round.id,
      creditedRoundId: source.creditedRoundId,
      group: reFlight.flownGroup,
      lane: member.lane,
      flightSequence: sequence + 1,
      assignmentType: AssignmentType.reflight,
      sourceAssignmentId: source.id,
      reFlightId: reFlight.id,
      actorId: actorId,
      reason: reFlight.reason,
      createdAt: now,
    );
    return (
      assignment: assignment,
      placeholder: ScorePlaceholder(
        id: _newId(),
        contestId: reFlight.contestId,
        contestParticipationId: source.contestParticipationId,
        assignmentId: assignment.id,
      ),
    );
  }

  Future<List<({MatrixAssignment assignment, ScorePlaceholder? placeholder})>>
  _flights(ReFlight reFlight) async {
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(reFlight.id);
    final flights =
        <({MatrixAssignment assignment, ScorePlaceholder? placeholder})>[];
    for (final participant in participants) {
      final assignmentId = participant.assignmentId;
      if (assignmentId == null) continue;
      final assignment = await repository.matrixAssignmentRepository.findById(
        assignmentId,
      );
      if (assignment == null) continue;
      flights.add((
        assignment: assignment,
        placeholder: await repository.scorePlaceholderRepository
            .findForAssignment(assignmentId),
      ));
    }
    return flights;
  }

  AuditEvent _audit(
    ReFlight reFlight, {
    required String event,
    required String reason,
    required MutationMetadata metadata,
    required DateTime now,
    required int? baseRevision,
    Map<String, Object?> detail = const {},
  }) => AuditEvent(
    id: _newId(),
    entityType: reFlight.entityType,
    entityId: reFlight.id,
    contestId: reFlight.contestId,
    action: AuditAction.stateTransition,
    actorId: metadata.actorId,
    authority: metadata.authority,
    installationId: metadata.sourceInstallationId,
    device: metadata.sourceDevice,
    baseRevision: baseRevision,
    resultingRevision: baseRevision == null ? 0 : baseRevision + 1,
    serverTimestamp: now,
    clientTimestamp: metadata.clientTime,
    reason: jsonEncode({
      'v': 1,
      'event': event,
      'type': reFlight.type.name,
      'reason': reason,
      ...detail,
    }),
    outcome: AuditOutcome.success,
  );

  static ReFlight _copy(
    ReFlight r, {
    ReFlightStatus? status,
    Id? finalizedBy,
    DateTime? finalizedAt,
    Id? cancelledBy,
    DateTime? cancelledAt,
    String? cancelReason,
    Id? groupFinalizedBy,
    DateTime? groupFinalizedAt,
    int? requestedGroupSize,
    bool? sizeExceptionConfirmed,
    int? flownGroup,
  }) => ReFlight(
    id: r.id,
    contestId: r.contestId,
    creditedRoundId: r.creditedRoundId,
    sourceRoundId: r.sourceRoundId,
    sourceGroup: r.sourceGroup,
    type: r.type,
    sequence: r.sequence,
    previousReflightId: r.previousReflightId,
    status: status ?? r.status,
    reason: r.reason,
    scheduledRoundId: r.scheduledRoundId,
    flownGroup: flownGroup ?? r.flownGroup,
    deviationAcknowledged: r.deviationAcknowledged,
    requestedGroupSize: requestedGroupSize ?? r.requestedGroupSize,
    achievableMaxSize: r.achievableMaxSize,
    sizeExceptionConfirmed: sizeExceptionConfirmed ?? r.sizeExceptionConfirmed,
    randomSeed: r.randomSeed,
    algorithmVersion: r.algorithmVersion,
    configRevisionId: r.configRevisionId,
    createdBy: r.createdBy,
    createdAt: r.createdAt,
    groupFinalizedBy: groupFinalizedBy ?? r.groupFinalizedBy,
    groupFinalizedAt: groupFinalizedAt ?? r.groupFinalizedAt,
    finalizedBy: finalizedBy ?? r.finalizedBy,
    finalizedAt: finalizedAt ?? r.finalizedAt,
    cancelledBy: cancelledBy ?? r.cancelledBy,
    cancelledAt: cancelledAt ?? r.cancelledAt,
    cancelReason: cancelReason ?? r.cancelReason,
    revision: r.revision,
  );
}

class _Member {
  const _Member(this.source, {required this.awarded, required this.lane});

  final MatrixAssignment source;
  final bool awarded;
  final int? lane;
}

class _Context {
  _Context({
    required this.contest,
    required this.rounds,
    required this.reFlights,
    required this.configurationRevisionId,
    required this.fixedReFlightSize,
  }) : cancelledIds = {
         for (final r in reFlights)
           if (r.isCancelled) r.id,
       };

  final Contest contest;
  final Map<Id, Round> rounds;
  final List<ReFlight> reFlights;
  final Id? configurationRevisionId;

  /// The re-flight group size the discipline's rules recommend; `null` when
  /// it is the median group size of the round.
  final int? fixedReFlightSize;
  final Set<Id> cancelledIds;

  /// The live re-flight that re-flies each assignment, by the re-flown
  /// assignment's id.
  final Map<Id, ReFlight> followers = {};

  Round round(Id id) {
    final round = rounds[id];
    if (round == null) {
      throw EntityNotFoundError(entityType: 'Round', entityId: id);
    }
    return round;
  }

  /// Whether [assignment] counts: it was not replaced by a move and does not
  /// belong to a cancelled re-flight.
  bool counts(MatrixAssignment assignment) =>
      !assignment.isSuperseded &&
      (assignment.reFlightId == null ||
          !cancelledIds.contains(assignment.reFlightId));

  List<MatrixAssignment> counting(List<MatrixAssignment> rows) => [
    for (final row in rows)
      if (counts(row)) row,
  ];

  /// The number for a new re-flight group of [round]: after the regular
  /// groups and after every re-flight group, cancelled ones included.
  int nextGroupNumber(Round round) {
    var highest = round.groupCount;
    for (final r in reFlights) {
      if (r.scheduledRoundId == round.id && r.flownGroup > highest) {
        highest = r.flownGroup;
      }
    }
    return highest + 1;
  }
}
