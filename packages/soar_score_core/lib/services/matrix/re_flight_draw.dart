part of 're_flight_service.dart';

const _drawingStatuses = {
  ReFlightStatus.proposed,
  ReFlightStatus.drawPending,
  ReFlightStatus.awaitingResponses,
};

/// The version of the draw routine, stored with every random draw.
///
/// Change it whenever the pool order or the way a seed picks a pilot changes,
/// so an old draw can still be told apart from a new one.
const String reFlightDrawAlgorithmVersion = 'reflight-draw-1';

/// The seed of the draw call that picks the pilot at [position] (from 1), made
/// from the re-flight's [baseSeed]. Every call has a seed of its own, so a
/// call can be reproduced without replaying the ones before it.
int reFlightDrawSeed(int baseSeed, int position) =>
    (baseSeed + position * 0x9E3779B1) & 0xFFFFFFFF;

/// The pilot [seed] picks from [pool]: the pool is put in id order first, so
/// the same pool and seed always give the same pilot.
Id reFlightDrawPick(Iterable<Id> pool, int seed) {
  final sorted = pool.toList()..sort((a, b) => a.value.compareTo(b.value));
  if (sorted.isEmpty) {
    throw ArgumentError.value(pool, 'pool', 'must not be empty');
  }
  return sorted[SeededRandom(seed).nextInt(sorted.length)];
}

/// Where a random draw stands: the re-flight, its participants and the group
/// sizes that apply.
class ReFlightDrawState {
  ReFlightDrawState({
    required this.reFlight,
    required Iterable<ReFlightParticipant> participants,
    required this.recommendedSize,
  }) : participants = List.unmodifiable(participants);

  final ReFlight reFlight;

  /// Every participant row: the claimants, the pilots drawn and the ones who
  /// declined, in the order they were created.
  final List<ReFlightParticipant> participants;

  /// The size the discipline recommends for a re-flight group: the median
  /// group size of the round, until the discipline profile carries it.
  final int recommendedSize;

  /// The size the director asked for.
  int get requestedSize => reFlight.requestedGroupSize!;

  /// The largest group the contest configuration allows.
  int get achievableMaxSize => reFlight.achievableMaxSize!;

  /// The pilots who will fly: the claimants and the pilots drawn who have not
  /// declined.
  List<ReFlightParticipant> get members => [
    for (final p in participants)
      if (p.role == ReFlightParticipantRole.awarded ||
          p.role == ReFlightParticipantRole.drawn)
        p,
  ];

  /// How many pilots will fly.
  int get size => members.length;

  /// The pilots drawn whose answer has not been recorded.
  List<ReFlightParticipant> get awaitingResponse => [
    for (final p in members)
      if (p.response == ReFlightResponse.pending) p,
  ];

  /// Whether the group has fewer pilots than the discipline recommends, or
  /// more than the contest allows. The director must confirm the exception to
  /// create the group.
  bool get sizeExceptionNeeded =>
      size < recommendedSize || size > achievableMaxSize;

  /// A message for the director when the group does not meet the discipline's
  /// size, or null: `below_discipline_size` or `above_maximum`.
  String? get sizeNotice => size > achievableMaxSize
      ? 'above_maximum'
      : size < recommendedSize
      ? 'below_discipline_size'
      : null;

  /// Whether the group can be created now, once any size exception is
  /// confirmed: at least 2 pilots and every answer recorded.
  bool get canFinalize =>
      reFlight.status != ReFlightStatus.readyToFly &&
      reFlight.status != ReFlightStatus.finalized &&
      !reFlight.isCancelled &&
      size >= ReFlightService.minimumGroupSize &&
      awaitingResponse.isEmpty;
}

void _requireSize(int size, {required int claimants}) {
  if (size < ReFlightService.minimumGroupSize) {
    throw ArgumentError.value(
      size,
      'requestedGroupSize',
      'a re-flight group needs at least '
          '${ReFlightService.minimumGroupSize} pilots',
    );
  }
  if (size < claimants) {
    throw ArgumentError.value(
      size,
      'requestedGroupSize',
      'the group must hold its $claimants claimants',
    );
  }
}

/// A pilot drawn, with the state of the draw after it.
typedef ReFlightDrawn = ({
  ReFlightDrawState state,
  ReFlightParticipant participant,
});

/// The random draw of a re-flight.
///
/// A draw is a pending re-flight of type `RandomDraw`, stored from the first
/// step: [proposeRandomDraw] stores it with its claimants, seed and sizes;
/// [drawPilot] adds one pilot per call; [recordDrawResponse] records an
/// acceptance or a decline (also for the pilot); [setDrawGroupSize] changes
/// the size; and [finalizeDraw] creates the group at the end of the round,
/// with the flights and score placeholders, and makes the re-flight
/// `ReadyToFly`. [cancel] ends a draw like any other re-flight.
///
/// The status follows the draw: `Proposed` until a pilot is drawn,
/// `DrawPending` while the group is smaller than the requested size, and
/// `AwaitingResponses` once it has the requested size.
///
/// Every draw call is audited with its seed, the algorithm version, the
/// candidate pool and the exclusions, and can be reproduced from the
/// re-flight's seed: call `n` picks with `reFlightDrawSeed(seed, n)` from the
/// recorded pool in id order (`reFlightDrawPick`).
extension ReFlightRandomDraw on ReFlightService {
  /// Starts a random draw as re-flight [id]: the pilots of
  /// [awardedParticipationIds], who fly [group] of round [roundId], claim a
  /// re-flight, and the rest of a new group at the end of the round is drawn
  /// from the pool of the pilots of the round. Returns the draw.
  ///
  /// The group size [requestedGroupSize] defaults to the median group size of
  /// the round, or for F3K to 4 or the achievable maximum when that is smaller
  /// (at least the number of claimants). More than the achievable
  /// maximum, the largest group the contest allows, needs
  /// [sizeExceptionConfirmed]. [seed] makes the draw reproducible; a fresh
  /// one is made when it is null. [deviationAcknowledged] records that the
  /// director acknowledged a move to another group was possible.
  ///
  /// Idempotent on [id]: repeating the request returns the stored draw.
  ///
  /// Throws the errors of `reflyGroup` that apply to the claimants, and
  /// `ContestStateError` with `draw_in_progress` when a claimant is already
  /// in another pending draw, and `size_exceeds_maximum` for a size above the
  /// maximum that is not confirmed. An `ArgumentError` is thrown for a blank
  /// reason, no claimant, or a size below 2 or below the number of claimants.
  Future<ReFlightDrawState> proposeRandomDraw(
    Id contestId, {
    required Id id,
    required Id roundId,
    required int group,
    required Set<Id> awardedParticipationIds,
    required String reason,
    int? requestedGroupSize,
    bool sizeExceptionConfirmed = false,
    int? seed,
    bool deviationAcknowledged = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final stored = await _stored(contestId, id);
    if (stored != null) return _drawState(stored);
    final cleanReason = ReFlightService._requireReason(reason);
    if (awardedParticipationIds.isEmpty) {
      throw ArgumentError('a re-flight needs at least one claimant');
    }
    if (seed != null) requireSeed(seed, 'seed');
    final context = await _load(contestId);
    final round = context.round(roundId);
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final inGroup = live.where((a) => a.group == group).toList();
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
    await _requireNoPendingDraw(context, awardedParticipationIds);

    final fixed = context.fixedReFlightSize;
    final recommended = _recommendedSize(round, live, fixed: fixed);
    final maximum = _rules.groupCapacity(round, rows);
    // Only a size from the rules is lowered to what the round allows. The
    // median of an uneven round can be above it too, but the director confirms
    // that one.
    final usual = fixed == null ? recommended : min(fixed, maximum);
    final size = requestedGroupSize ?? max(usual, sources.length);
    _requireSize(size, claimants: sources.length);
    if (size > maximum && !sizeExceptionConfirmed) {
      throw ContestStateError(
        'size_exceeds_maximum',
        'a group of $size is more than the $maximum the contest allows; '
            'confirm the exception',
      );
    }

    final baseSeed = seed ?? MatrixService.secureSeed();
    final predecessor = _predecessor(context, sources);
    final now = _clock();
    final reFlight = await _newReFlight(
      context: context,
      id: id,
      type: ReFlightType.randomDraw,
      round: round,
      predecessor: predecessor,
      sourceGroup: predecessor?.sourceGroup ?? group,
      creditedRoundId: sources.first.creditedRoundId,
      flownGroup: context.nextGroupNumber(round),
      reason: cleanReason,
      deviationAcknowledged: deviationAcknowledged,
      actorId: actorId,
      now: now,
      status: ReFlightStatus.proposed,
      requestedGroupSize: size,
      achievableMaxSize: maximum,
      sizeExceptionConfirmed: size > maximum,
      randomSeed: baseSeed,
      algorithmVersion: reFlightDrawAlgorithmVersion,
    );
    final claimants = [
      for (final source in sources)
        ReFlightParticipant(
          id: _newId(),
          contestId: contestId,
          reFlightId: id,
          contestParticipationId: source.contestParticipationId,
          role: ReFlightParticipantRole.awarded,
        ),
    ];
    try {
      final saved = await repository.reFlightRepository.saveDrawStep(
        ReFlightDrawStep(reFlight: reFlight, participants: claimants),
        metadata: metadata,
        audit: _audit(
          reFlight,
          event: 'proposed',
          reason: cleanReason,
          metadata: metadata,
          now: now,
          baseRevision: null,
          detail: {
            'seed': baseSeed,
            'algorithm_version': reFlightDrawAlgorithmVersion,
            'requested_group_size': size,
            'achievable_max_size': maximum,
            'recommended_size': recommended,
            'claimants': [
              for (final c in claimants) c.contestParticipationId.value,
            ],
          },
        ),
      );
      return ReFlightDrawState(
        reFlight: saved.reFlight,
        participants: saved.participants,
        recommendedSize: recommended,
      );
    } on AlreadyStoredError {
      final winner = await _stored(contestId, id);
      if (winner == null) rethrow;
      return _drawState(winner);
    }
  });

  /// The state of draw [id]. Reads only: it works on a locked or completed
  /// contest too.
  ///
  /// Throws `EntityNotFoundError` for an unknown re-flight and
  /// `ContestStateError` with `not_a_draw` for another type.
  Future<ReFlightDrawState> drawState(Id contestId, Id id) async {
    final reFlight = await _stored(contestId, id);
    if (reFlight == null) {
      throw EntityNotFoundError(entityType: 'ReFlight', entityId: id);
    }
    return _drawState(reFlight);
  }

  /// Draws one pilot for draw [id] and returns the pilot with the state of the
  /// draw. The pilot starts with no answer (`Pending`) and takes the next draw
  /// position.
  ///
  /// The pool is every pilot of the round who flies it, except the pilots
  /// already in the re-flight (a pilot who declined is never drawn again),
  /// retired pilots and, with team protection, teammates of a pilot in the
  /// group. The seed, the algorithm version, the pool and the exclusions of
  /// the call are audited.
  ///
  /// Throws `ContestStateError`: `re_flight_not_drawing` when the draw is
  /// cancelled or its group created, `group_full` when the group has the
  /// requested size, `no_candidates` when nobody is left to draw, and the
  /// lock errors of a round.
  Future<ReFlightDrawn> drawPilot(
    Id contestId,
    Id id, {
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final context = await _load(contestId);
    final reFlight = await _requireDrawing(context, id);
    final round = context.round(reFlight.scheduledRoundId);
    _requireRoundOpen(round);
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(id);
    final state = _stateOf(reFlight, participants, 0);
    if (state.size >= state.requestedSize) {
      throw ContestStateError(
        'group_full',
        'the group has ${state.size} of the ${state.requestedSize} pilots '
            'asked for; make it larger to draw another pilot',
      );
    }
    final pool = await _pool(context, round, reFlight, participants);
    if (pool.candidates.isEmpty) {
      throw ContestStateError(
        'no_candidates',
        'no pilot is left to draw; confirm a smaller group or cancel the '
            're-flight',
      );
    }
    var position = 0;
    for (final p in participants) {
      position = max(position, p.drawPosition ?? 0);
    }
    position += 1;
    final callSeed = reFlightDrawSeed(reFlight.randomSeed!, position);
    final picked = reFlightDrawPick(pool.candidates, callSeed);
    final drawn = ReFlightParticipant(
      id: _newId(),
      contestId: contestId,
      reFlightId: id,
      contestParticipationId: picked,
      role: ReFlightParticipantRole.drawn,
      drawPosition: position,
      response: ReFlightResponse.pending,
    );
    final all = [...participants, drawn];
    final now = _clock();
    final next = ReFlightService._copy(
      reFlight,
      status: _drawStatus(reFlight, all),
    );
    final saved = await repository.reFlightRepository.saveDrawStep(
      ReFlightDrawStep(reFlight: next, participants: [drawn]),
      metadata: metadata,
      audit: _audit(
        reFlight,
        event: 'drawn',
        reason: reFlight.reason,
        metadata: metadata,
        now: now,
        baseRevision: reFlight.revision,
        detail: {
          'position': position,
          'seed': callSeed,
          'base_seed': reFlight.randomSeed,
          'algorithm_version': reFlight.algorithmVersion,
          'pilot': picked.value,
          'pool': [for (final c in pool.sortedCandidates) c.value],
          'exclusions': [
            for (final e in pool.exclusions.entries)
              {'pilot': e.key.value, 'reason': e.value.name},
          ],
        },
      ),
    );
    final recommended = await _recommendedFor(context, round);
    return (
      state: ReFlightDrawState(
        reFlight: saved.reFlight,
        participants: [...participants, ...saved.participants],
        recommendedSize: recommended,
      ),
      participant: saved.participants.single,
    );
  });

  /// Records the answer of a drawn pilot: accepted, or declined. The director
  /// can record it on the pilot's behalf ([respondedBy] stays
  /// [ResponseActor.director]) or relay the pilot's own ([ResponseActor.participant]).
  ///
  /// A pilot who declines becomes `Excluded` with the reason `Declined`, stays
  /// in the history, does not count toward the size and is never drawn again;
  /// the answer cannot be taken back. An acceptance can still be changed to a
  /// decline. Repeating an answer changes nothing.
  ///
  /// Throws `ContestStateError`: `re_flight_not_drawing`, `not_drawn` for a
  /// pilot who is not a drawn pilot of the draw (claimants have no answer to
  /// give), and `already_declined` for an acceptance after a decline.
  Future<ReFlightDrawState> recordDrawResponse(
    Id contestId,
    Id id,
    Id participationId, {
    required bool accepted,
    ResponseActor respondedBy = ResponseActor.director,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final context = await _load(contestId);
    final reFlight = await _requireDrawing(context, id);
    _requireRoundOpen(context.round(reFlight.scheduledRoundId));
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(id);
    final target = participants
        .where((p) => p.contestParticipationId == participationId)
        .firstOrNull;
    if (target == null ||
        (target.role != ReFlightParticipantRole.drawn &&
            target.excludedReason != ExcludedReason.declined)) {
      throw ContestStateError(
        'not_drawn',
        'only a pilot who was drawn can accept or decline',
      );
    }
    final wanted = accepted
        ? ReFlightResponse.accepted
        : ReFlightResponse.declined;
    if (target.response == wanted) {
      return _stateOf(
        reFlight,
        participants,
        await _recommendedFor(
          context,
          context.round(reFlight.scheduledRoundId),
        ),
      );
    }
    if (target.response == ReFlightResponse.declined) {
      throw ContestStateError(
        'already_declined',
        'the pilot declined and is not drawn again; draw another pilot',
      );
    }
    final now = _clock();
    final answered = ReFlightParticipant(
      id: target.id,
      contestId: target.contestId,
      reFlightId: target.reFlightId,
      contestParticipationId: target.contestParticipationId,
      role: accepted
          ? ReFlightParticipantRole.drawn
          : ReFlightParticipantRole.excluded,
      excludedReason: accepted ? null : ExcludedReason.declined,
      drawPosition: target.drawPosition,
      response: wanted,
      respondedBy: respondedBy,
      respondedAt: now,
      notificationState: target.notificationState,
      notifiedAt: target.notifiedAt,
      acknowledgedAt: target.acknowledgedAt,
      revision: target.revision,
    );
    final all = [
      for (final p in participants) p.id == target.id ? answered : p,
    ];
    final next = ReFlightService._copy(
      reFlight,
      status: _drawStatus(reFlight, all),
    );
    final saved = await repository.reFlightRepository.saveDrawStep(
      ReFlightDrawStep(reFlight: next, participants: [answered]),
      metadata: metadata,
      audit: _audit(
        reFlight,
        event: accepted ? 'accepted' : 'declined',
        reason: reFlight.reason,
        metadata: metadata,
        now: now,
        baseRevision: reFlight.revision,
        detail: {
          'pilot': participationId.value,
          'responded_by': respondedBy == ResponseActor.director
              ? 'Director'
              : 'Participant',
        },
      ),
    );
    return ReFlightDrawState(
      reFlight: saved.reFlight,
      participants: [
        for (final p in participants)
          p.id == target.id ? saved.participants.single : p,
      ],
      recommendedSize: await _recommendedFor(
        context,
        context.round(reFlight.scheduledRoundId),
      ),
    );
  });

  /// Changes the size asked for draw [id]. More than the achievable maximum
  /// needs [sizeExceptionConfirmed]. The size cannot go below the pilots who
  /// are already in the group.
  ///
  /// Throws `ContestStateError`: `re_flight_not_drawing`,
  /// `size_exceeds_maximum`, `size_below_group` when the group is larger.
  /// `ArgumentError` for a size below 2.
  Future<ReFlightDrawState> setDrawGroupSize(
    Id contestId,
    Id id,
    int requestedGroupSize, {
    bool sizeExceptionConfirmed = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final context = await _load(contestId);
    final reFlight = await _requireDrawing(context, id);
    _requireRoundOpen(context.round(reFlight.scheduledRoundId));
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(id);
    final current = _stateOf(reFlight, participants, 0);
    _requireSize(requestedGroupSize, claimants: 1);
    if (requestedGroupSize < current.size) {
      throw ContestStateError(
        'size_below_group',
        'the group already has ${current.size} pilots; decline a pilot first',
      );
    }
    final maximum = reFlight.achievableMaxSize!;
    final exceeds = requestedGroupSize > maximum;
    // An oversize that was confirmed stays confirmed only for that size.
    final unchangedExceeding =
        reFlight.sizeExceptionConfirmed &&
        requestedGroupSize == reFlight.requestedGroupSize;
    if (exceeds && !sizeExceptionConfirmed && !unchangedExceeding) {
      throw ContestStateError(
        'size_exceeds_maximum',
        'a group of $requestedGroupSize is more than the $maximum the '
            'contest allows; confirm the exception',
      );
    }
    final now = _clock();
    final changed = ReFlightService._copy(
      reFlight,
      requestedGroupSize: requestedGroupSize,
      sizeExceptionConfirmed: exceeds,
    );
    final next = ReFlightService._copy(
      changed,
      status: _drawStatus(changed, participants),
    );
    final saved = await repository.reFlightRepository.saveDrawStep(
      ReFlightDrawStep(reFlight: next),
      metadata: metadata,
      audit: _audit(
        reFlight,
        event: 'size_changed',
        reason: reFlight.reason,
        metadata: metadata,
        now: now,
        baseRevision: reFlight.revision,
        detail: {
          'requested_group_size': requestedGroupSize,
          'achievable_max_size': maximum,
        },
      ),
    );
    return ReFlightDrawState(
      reFlight: saved.reFlight,
      participants: participants,
      recommendedSize: await _recommendedFor(
        context,
        context.round(reFlight.scheduledRoundId),
      ),
    );
  });

  /// Creates the group of draw [id] at the end of the round and makes the
  /// re-flight `ReadyToFly`: the group is named from the source group and the
  /// re-flight number, and every pilot who flies (the claimants and the pilots
  /// drawn who accepted) gets a `Reflight` flight with an empty score. A
  /// pilot's source flight is their latest flight of the credited round.
  ///
  /// The group needs at least 2 pilots and every answer recorded. A group
  /// with fewer pilots than the discipline recommends needs
  /// [sizeExceptionConfirmed]. With lanes, [lanes] gives each pilot's lane by
  /// participation id; pilots without one take the next free lanes in the
  /// order claimants, then drawn.
  ///
  /// Throws `ContestStateError`: `re_flight_not_drawing`, `group_too_small`,
  /// `responses_pending`, `size_exception_required`, `too_many_for_lanes`,
  /// `lane_taken`, the lock and claimant errors of `reflyGroup`
  /// (`already_re_flown` when a claimant was re-flown meanwhile), and
  /// `pilot_retired` for a drawn pilot who retired since.
  Future<ReFlight> finalizeDraw(
    Id contestId,
    Id id, {
    bool sizeExceptionConfirmed = false,
    Map<Id, int> lanes = const {},
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final context = await _load(contestId);
    final reFlight = await _requireDrawing(context, id);
    final round = context.round(reFlight.scheduledRoundId);
    _requireRoundOpen(round);
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(id);
    final recommended = await _recommendedFor(context, round);
    final state = _stateOf(reFlight, participants, recommended);
    if (state.size < ReFlightService.minimumGroupSize) {
      throw ContestStateError(
        'group_too_small',
        'a re-flight group needs at least '
            '${ReFlightService.minimumGroupSize} pilots; draw another pilot '
            'or cancel the re-flight',
      );
    }
    if (state.awaitingResponse.isNotEmpty) {
      throw ContestStateError(
        'responses_pending',
        'record whether ${state.awaitingResponse.length} drawn pilot(s) '
            'accept or decline first',
      );
    }
    // Fewer pilots than recommended needs a fresh confirmation; more than the
    // maximum is covered by the confirmation of the requested size.
    final tooSmall = state.size < recommended;
    final tooBig = state.size > state.achievableMaxSize;
    if ((tooSmall && !sizeExceptionConfirmed) ||
        (tooBig &&
            !sizeExceptionConfirmed &&
            !reFlight.sizeExceptionConfirmed)) {
      throw ContestStateError(
        'size_exception_required',
        'the group of ${state.size} does not meet the recommended size of '
            '$recommended; confirm the exception',
      );
    }

    // The claimants must still be where they were when the draw began.
    final participations = await _participations(contestId);
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final members = <_Member>[];
    final claimantSources = <MatrixAssignment>[];
    final predecessor = reFlight.previousReflightId == null
        ? null
        : context.reFlights
              .where((r) => r.id == reFlight.previousReflightId)
              .firstOrNull;
    final expectedGroup = predecessor?.flownGroup ?? reFlight.sourceGroup;
    for (final participant in state.members) {
      final participationId = participant.contestParticipationId;
      final source = _latestFlight(live, reFlight, participationId);
      final awarded = participant.role == ReFlightParticipantRole.awarded;
      if (source == null) {
        throw ContestStateError(
          'not_flying',
          'a pilot of the group no longer flies this round',
        );
      }
      if (awarded) {
        if (source.group != expectedGroup) {
          throw ContestStateError(
            'already_re_flown',
            'a claimant was re-flown or moved since the draw began',
          );
        }
        await _requireSource(context, source.id);
        claimantSources.add(source);
      } else {
        final participation = participations[participationId];
        if (participation == null ||
            participation.hasRetiredBy(round.ordinal)) {
          throw ContestStateError(
            'pilot_retired',
            'a drawn pilot retired since the draw; record a decline',
          );
        }
      }
      members.add(_Member(source, awarded: awarded, lane: null));
    }
    _requireOnePredecessor(claimantSources);
    await _requireClaimants(context, round, claimantSources);

    final laneOf = await _lanesFor(contestId, rows, members, lanes);
    // The group goes last: number it after every group that exists now.
    final flownGroup = await _lastGroupNumber(context, round, reFlight) + 1;
    final now = _clock();
    final ready = ReFlightService._copy(
      reFlight,
      status: ReFlightStatus.readyToFly,
      groupFinalizedBy: actorId,
      groupFinalizedAt: now,
      flownGroup: flownGroup,
      sizeExceptionConfirmed: tooBig || (tooSmall && sizeExceptionConfirmed),
    );
    final assignments = <MatrixAssignment>[];
    final placeholders = <ScorePlaceholder>[];
    final updated = <ReFlightParticipant>[];
    for (final member in state.members) {
      final source = members
          .firstWhere(
            (m) =>
                m.source.contestParticipationId ==
                member.contestParticipationId,
          )
          .source;
      final flight = await _newFlight(
        context: context,
        reFlight: ready,
        round: round,
        member: _Member(
          source,
          awarded: member.role == ReFlightParticipantRole.awarded,
          lane: laneOf[member.contestParticipationId],
        ),
        actorId: actorId,
        now: now,
      );
      assignments.add(flight.assignment);
      placeholders.add(flight.placeholder);
      updated.add(
        ReFlightParticipant(
          id: member.id,
          contestId: member.contestId,
          reFlightId: member.reFlightId,
          contestParticipationId: member.contestParticipationId,
          role: member.role,
          drawPosition: member.drawPosition,
          response: member.response,
          respondedBy: member.respondedBy,
          respondedAt: member.respondedAt,
          notificationState: member.notificationState,
          notifiedAt: member.notifiedAt,
          acknowledgedAt: member.acknowledgedAt,
          assignmentId: flight.assignment.id,
          revision: member.revision,
        ),
      );
    }
    try {
      final saved = await repository.reFlightRepository.saveDrawStep(
        ReFlightDrawStep(
          reFlight: ready,
          participants: updated,
          assignments: assignments,
          placeholders: placeholders,
          group: RoundGroup(
            id: _newId(),
            contestId: contestId,
            roundId: round.id,
            groupNumber: ready.flownGroup,
          ),
        ),
        metadata: metadata,
        audit: _audit(
          reFlight,
          event: 'group_finalized',
          reason: reFlight.reason,
          metadata: metadata,
          now: now,
          baseRevision: reFlight.revision,
          detail: {
            'group': ready.flownGroup,
            'size': state.size,
            'recommended_size': recommended,
            'size_exception_confirmed': ready.sizeExceptionConfirmed,
            'pilots': [
              for (final m in state.members) m.contestParticipationId.value,
            ],
          },
        ),
      );
      return saved.reFlight;
    } on AlreadyStoredError {
      final winner = await _stored(contestId, id);
      if (winner == null) rethrow;
      return winner;
    }
  });

  // -- helpers ---------------------------------------------------------------

  Future<ReFlight> _requireDrawing(_Context context, Id id) async {
    final reFlight = context.reFlights.where((r) => r.id == id).firstOrNull;
    if (reFlight == null) {
      throw EntityNotFoundError(entityType: 'ReFlight', entityId: id);
    }
    if (reFlight.type != ReFlightType.randomDraw ||
        !_drawingStatuses.contains(reFlight.status)) {
      throw ContestStateError(
        're_flight_not_drawing',
        'this re-flight is not a random draw that is still being made',
      );
    }
    return reFlight;
  }

  Future<void> _requireNoPendingDraw(
    _Context context,
    Set<Id> claimants,
  ) async {
    for (final other in context.reFlights) {
      if (other.type != ReFlightType.randomDraw ||
          !_drawingStatuses.contains(other.status)) {
        continue;
      }
      final participants = await repository.reFlightParticipantRepository
          .listForReFlight(other.id);
      if (participants.any(
        (p) =>
            p.role == ReFlightParticipantRole.awarded &&
            claimants.contains(p.contestParticipationId),
      )) {
        throw ContestStateError(
          'draw_in_progress',
          'a draw for this pilot is already being made; finish or cancel it',
        );
      }
    }
  }

  /// The size the discipline's rules recommend ([fixed]), else the median size
  /// of the groups the draw made in [round]; the upper one of the two middle
  /// sizes for an even count.
  int _recommendedSize(
    Round round,
    List<MatrixAssignment> live, {
    required int? fixed,
  }) {
    if (fixed != null) return fixed;
    final sizes = <int, int>{};
    for (final a in live) {
      if (a.assignmentType == AssignmentType.original &&
          a.group <= round.groupCount) {
        sizes.update(a.group, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    if (sizes.isEmpty) return ReFlightService.minimumGroupSize;
    final sorted = sizes.values.toList()..sort();
    return sorted[sorted.length ~/ 2];
  }

  Future<int> _recommendedFor(_Context context, Round round) async {
    final rows = await _rules.assignmentsOfRound(round);
    return _recommendedSize(
      round,
      context.counting(rows),
      fixed: context.fixedReFlightSize,
    );
  }

  Future<ReFlightDrawState> _drawState(ReFlight reFlight) async {
    if (reFlight.type != ReFlightType.randomDraw) {
      throw ContestStateError('not_a_draw', 'this re-flight is not a draw');
    }
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(reFlight.id);
    final round = await repository.roundRepository.findById(
      reFlight.scheduledRoundId,
    );
    var recommended = ReFlightService.minimumGroupSize;
    if (round != null) {
      final rows = await _rules.assignmentsOfRound(round);
      final configuration = await repository
          .contestConfigurationRevisionRepository
          .latestForContest(round.contestId);
      recommended = _recommendedSize(
        round,
        _rules.live(rows),
        fixed: await _fixedSize(configuration?.disciplineProfileId),
      );
    }
    return _stateOf(reFlight, participants, recommended);
  }

  ReFlightDrawState _stateOf(
    ReFlight reFlight,
    List<ReFlightParticipant> participants,
    int? recommended,
  ) => ReFlightDrawState(
    reFlight: reFlight,
    participants: participants,
    recommendedSize: recommended ?? ReFlightService.minimumGroupSize,
  );

  /// The status of the draw: `Proposed` until a pilot is drawn, `DrawPending`
  /// while the group is smaller than the size asked for, then
  /// `AwaitingResponses`.
  ReFlightStatus _drawStatus(
    ReFlight reFlight,
    List<ReFlightParticipant> participants,
  ) {
    if (!participants.any((p) => p.drawPosition != null)) {
      return ReFlightStatus.proposed;
    }
    final size = participants
        .where(
          (p) =>
              p.role == ReFlightParticipantRole.awarded ||
              p.role == ReFlightParticipantRole.drawn,
        )
        .length;
    return size < reFlight.requestedGroupSize!
        ? ReFlightStatus.drawPending
        : ReFlightStatus.awaitingResponses;
  }

  /// The latest flight of the credited round [participationId] has among
  /// [live], or null.
  MatrixAssignment? _latestFlight(
    List<MatrixAssignment> live,
    ReFlight reFlight,
    Id participationId,
  ) {
    MatrixAssignment? latest;
    for (final a in live) {
      if (a.contestParticipationId == participationId &&
          a.creditedRoundId == reFlight.creditedRoundId &&
          a.scheduledRoundId == reFlight.scheduledRoundId &&
          (latest == null || a.flightSequence > latest.flightSequence)) {
        latest = a;
      }
    }
    return latest;
  }

  Future<
    ({
      List<Id> candidates,
      List<Id> sortedCandidates,
      Map<Id, ExcludedReason> exclusions,
    })
  >
  _pool(
    _Context context,
    Round round,
    ReFlight reFlight,
    List<ReFlightParticipant> participants,
  ) async {
    final contestId = reFlight.contestId;
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final configuration = await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final teamsOn = configuration?.config.coreOptions.teamProtection == true;
    final teamOf = teamsOn
        ? {
            for (final m
                in await repository.teamMembershipRepository.listForContest(
                  contestId,
                ))
              m.contestParticipationId: m.teamId,
          }
        : const <Id, Id>{};
    final memberTeams = {
      for (final p in participants)
        if (p.role == ReFlightParticipantRole.awarded ||
            p.role == ReFlightParticipantRole.drawn)
          ?teamOf[p.contestParticipationId],
    };
    final taken = {for (final p in participants) p.contestParticipationId};
    final exclusions = <Id, ExcludedReason>{
      for (final p in participants)
        if (p.excludedReason != null)
          p.contestParticipationId: p.excludedReason!,
    };
    final candidates = <Id>[];
    for (final participation in (await _participations(contestId)).values) {
      if (!participation.isPilot || taken.contains(participation.id)) continue;
      if (participation.hasRetiredBy(round.ordinal)) {
        exclusions[participation.id] = ExcludedReason.retired;
      } else if (_latestFlight(live, reFlight, participation.id) == null) {
        exclusions[participation.id] = ExcludedReason.notEligible;
      } else if (teamsOn &&
          teamOf[participation.id] != null &&
          memberTeams.contains(teamOf[participation.id])) {
        exclusions[participation.id] = ExcludedReason.sameTeam;
      } else {
        candidates.add(participation.id);
      }
    }
    final sorted = [...candidates]..sort((a, b) => a.value.compareTo(b.value));
    return (
      candidates: candidates,
      sortedCandidates: sorted,
      exclusions: exclusions,
    );
  }

  /// The highest group number of [round] other than [reFlight]'s own: the
  /// regular groups, the groups of the other re-flights (pending ones
  /// included) and the stored round groups.
  Future<int> _lastGroupNumber(
    _Context context,
    Round round,
    ReFlight reFlight,
  ) async {
    var highest = round.groupCount;
    for (final other in context.reFlights) {
      if (other.id != reFlight.id &&
          other.scheduledRoundId == round.id &&
          other.flownGroup > highest) {
        highest = other.flownGroup;
      }
    }
    for (final group in await repository.roundGroupRepository.listForRound(
      round.id,
    )) {
      if (group.groupNumber > highest) highest = group.groupNumber;
    }
    return highest;
  }

  /// The lane of each pilot of [members], when the contest has lanes: the
  /// ones in [lanes], and the next free lanes for the rest.
  Future<Map<Id, int>> _lanesFor(
    Id contestId,
    List<MatrixAssignment> rows,
    List<_Member> members,
    Map<Id, int> lanes,
  ) async {
    final configuration = await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final mode = configuration?.config.coreOptions.laneMode ?? LaneMode.none;
    if (mode == LaneMode.none) {
      if (lanes.isNotEmpty) {
        throw ArgumentError('the contest has no lanes; leave lanes empty');
      }
      return const {};
    }
    final count = _rules.capacity(rows);
    if (members.length > count) {
      throw ContestStateError(
        'too_many_for_lanes',
        'the group has ${members.length} pilots but the contest has $count '
            'lanes',
      );
    }
    final memberIds = {
      for (final m in members) m.source.contestParticipationId,
    };
    final result = <Id, int>{};
    final used = <int>{};
    for (final entry in lanes.entries) {
      if (!memberIds.contains(entry.key)) {
        throw ArgumentError.value(
          entry.key.value,
          'lanes',
          'is not a pilot of the group',
        );
      }
      if (entry.value < 1 || entry.value > count || !used.add(entry.value)) {
        throw ContestStateError(
          'lane_taken',
          'lane ${entry.value} is not free in the group',
        );
      }
      result[entry.key] = entry.value;
    }
    var next = 1;
    for (final member in members) {
      final id = member.source.contestParticipationId;
      if (result.containsKey(id)) continue;
      while (used.contains(next)) {
        next++;
      }
      if (next > count) {
        throw ContestStateError(
          'too_many_for_lanes',
          'no free lane is left in the group',
        );
      }
      used.add(next);
      result[id] = next;
    }
    return result;
  }
}
