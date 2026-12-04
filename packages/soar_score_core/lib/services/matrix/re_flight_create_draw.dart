part of 're_flight_service.dart';

/// What the director chose for a pilot listed in a drawn re-flight group.
enum ReFlightDrawChoice {
  /// The pilot was granted the re-flight: they get its result.
  granted,

  /// The pilot flies in the group and keeps the better of the two scores.
  accepts,

  /// The pilot declined. They stay in the history and do not fly.
  declines,
}

/// One pilot listed for a drawn re-flight group.
class ReFlightDrawEntry {
  const ReFlightDrawEntry(
    this.participationId,
    this.choice, {
    this.drawPosition,
  });

  final Id participationId;
  final ReFlightDrawChoice choice;

  /// The draw call that listed the pilot, or null for one the director added.
  final int? drawPosition;
}

/// One use of "Add Random" while the group was put together, kept so the pick
/// can be reproduced.
class ReFlightDrawCall {
  ReFlightDrawCall({
    required this.position,
    required this.participationId,
    required Iterable<Id> listed,
    required Iterable<Id> counted,
  }) : listed = Set.unmodifiable(listed),
       counted = Set.unmodifiable(counted);

  /// The number of the call, from 1.
  final int position;

  /// The pilot the call picked.
  final Id participationId;

  /// Every pilot listed at the time, declined ones included.
  final Set<Id> listed;

  /// The listed pilots who counted toward the group at the time.
  final Set<Id> counted;
}

/// One pilot of a round as a candidate for a drawn re-flight group.
class ReFlightDrawPilot {
  const ReFlightDrawPilot({
    required this.participationId,
    this.group,
    this.teamId,
    this.exclusion,
    this.claimBlock,
    this.reFlightId,
  });

  final Id participationId;

  /// The group of the pilot's latest flight of the round, or null for a pilot
  /// who does not fly it.
  final int? group;

  /// The pilot's team, when the contest protects teams.
  final Id? teamId;

  /// Why the pilot cannot fly in a drawn group at all, or null.
  final ExcludedReason? exclusion;

  /// Why the pilot cannot be granted the re-flight, as a `ContestStateError`
  /// code, or null when they can.
  final String? claimBlock;

  /// The re-flight the pilot's latest flight belongs to, or null for a flight
  /// of a regular group.
  final Id? reFlightId;
}

/// What a drawn re-flight group of a round is put together from.
class ReFlightDrawContext {
  ReFlightDrawContext({
    required this.roundId,
    required this.recommendedSize,
    required this.maximumSize,
    required Iterable<ReFlightDrawPilot> pilots,
  }) : pilots = List.unmodifiable(pilots);

  final Id roundId;

  /// The size a re-flight group of the round should have, and starts at.
  final int recommendedSize;

  /// The largest group the contest allows.
  final int maximumSize;

  final List<ReFlightDrawPilot> pilots;
}

/// The pilots of [pilots] "Add Random" can pick: those who can fly the group,
/// are not [listed] already and, where teams are protected, have no teammate
/// among the [counted] pilots.
List<Id> reFlightDrawCandidates(
  Iterable<ReFlightDrawPilot> pilots, {
  required Set<Id> listed,
  required Set<Id> counted,
}) {
  final teams = {
    for (final pilot in pilots)
      if (counted.contains(pilot.participationId)) ?pilot.teamId,
  };
  return [
    for (final pilot in pilots)
      if (pilot.exclusion == null &&
          !listed.contains(pilot.participationId) &&
          (pilot.teamId == null || !teams.contains(pilot.teamId)))
        pilot.participationId,
  ]..sort((a, b) => a.value.compareTo(b.value));
}

/// A random draw the director puts together before anything is stored, and
/// then creates in one step.
///
/// The step by step draw ([ReFlightRandomDraw]) stores a pending re-flight
/// from the first pick, for pilots who answer from their own device. This one
/// takes the finished list: the pilots granted the re-flight (who may come
/// from different groups of the round), those who accept or decline, and every
/// "Add Random" call, each reproduced from the draw's seed.
extension ReFlightWholeDraw on ReFlightService {
  /// What a drawn re-flight group of round [roundId] can be made of.
  ///
  /// Throws the contest errors of an award, and `EntityNotFoundError` for an
  /// unknown contest or round.
  Future<ReFlightDrawContext> drawContext(Id contestId, Id roundId) async {
    final context = await _load(contestId);
    final round = context.round(roundId);
    final rows = await _rules.assignmentsOfRound(round);
    final pilots = await _drawPilots(context, round, context.counting(rows));
    return ReFlightDrawContext(
      roundId: round.id,
      recommendedSize: _recommendedSize(round, context.counting(rows)),
      maximumSize: _rules.groupCapacity(round, rows),
      pilots: [
        for (final entry in pilots.values)
          ReFlightDrawPilot(
            participationId: entry.pilot.participationId,
            group: entry.pilot.group,
            teamId: entry.pilot.teamId,
            exclusion: entry.pilot.exclusion,
            reFlightId: entry.pilot.reFlightId,
            claimBlock: await _claimBlock(context, round, entry.latest),
          ),
      ],
    );
  }

  /// Creates the drawn re-flight [id] of round [roundId], ready to fly, in a
  /// group of its own at the end of the round.
  ///
  /// [entries] are the pilots listed, in the order the director listed them:
  /// the group is named after the group of the first pilot granted the
  /// re-flight. [draws] are all "Add Random" calls made with [seed], those
  /// whose pilot was removed again included; each is checked to pick the same
  /// pilot from the pilots who can be drawn now. A group with fewer pilots
  /// than recommended needs [sizeExceptionConfirmed].
  ///
  /// Idempotent on [id]: repeating the request returns the stored re-flight.
  ///
  /// Throws the errors of `reflyGroup` for every pilot granted the re-flight,
  /// and `ContestStateError` with `draw_changed` when a call no longer picks
  /// the same pilot, `group_too_small` for fewer than 2 pilots who fly,
  /// `size_exception_required`, `pilot_retired`, `not_flying` and
  /// `draw_in_progress`. `ArgumentError` for a blank reason, nobody granted,
  /// a pilot listed twice or unknown, a size the contest does not allow or
  /// that does not hold the pilots, or calls that are not numbered from 1.
  Future<ReFlight> createRandomDraw(
    Id contestId, {
    required Id id,
    required Id roundId,
    required List<ReFlightDrawEntry> entries,
    List<ReFlightDrawCall> draws = const [],
    required int seed,
    required int requestedGroupSize,
    bool sizeExceptionConfirmed = false,
    required String reason,
    bool deviationAcknowledged = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final stored = await _stored(contestId, id);
    if (stored != null) return stored;
    final cleanReason = ReFlightService._requireReason(reason);
    requireSeed(seed, 'seed');
    final context = await _load(contestId);
    final round = context.round(roundId);
    _requireRoundOpen(round);
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final known = await _drawPilots(context, round, live);

    final listed = <Id>{};
    for (final entry in entries) {
      if (!known.containsKey(entry.participationId)) {
        throw ArgumentError.value(
          entry.participationId.value,
          'entries',
          'is not a pilot of the contest',
        );
      }
      if (!listed.add(entry.participationId)) {
        throw ArgumentError('a pilot is listed once');
      }
    }
    final flying = [
      for (final entry in entries)
        if (entry.choice != ReFlightDrawChoice.declines) entry,
    ];
    final granted = [
      for (final entry in entries)
        if (entry.choice == ReFlightDrawChoice.granted) entry,
    ];
    if (granted.isEmpty) {
      throw ArgumentError('a re-flight needs at least one pilot granted it');
    }
    if (flying.length < ReFlightService.minimumGroupSize) {
      throw ContestStateError(
        'group_too_small',
        'a re-flight group needs at least '
            '${ReFlightService.minimumGroupSize} pilots',
      );
    }
    final recommended = _recommendedSize(round, live);
    final maximum = _rules.groupCapacity(round, rows);
    _requireSize(requestedGroupSize, claimants: flying.length);
    if (requestedGroupSize > maximum) {
      throw ArgumentError.value(
        requestedGroupSize,
        'requestedGroupSize',
        'the contest allows at most $maximum pilots in a group',
      );
    }
    final tooSmall = flying.length < recommended;
    if (tooSmall && !sizeExceptionConfirmed) {
      throw ContestStateError(
        'size_exception_required',
        'the group of ${flying.length} does not meet the recommended size of '
            '$recommended; confirm the exception',
      );
    }

    final candidates = [for (final entry in known.values) entry.pilot];
    final pools = <List<Id>>[];
    for (final (index, draw) in draws.indexed) {
      if (draw.position != index + 1) {
        throw ArgumentError('the draw calls must be numbered from 1');
      }
      final pool = reFlightDrawCandidates(
        candidates,
        listed: draw.listed,
        counted: draw.counted,
      );
      if (pool.isEmpty ||
          reFlightDrawPick(pool, reFlightDrawSeed(seed, draw.position)) !=
              draw.participationId) {
        throw ContestStateError(
          'draw_changed',
          'the pilots who can be drawn changed since the draw was made',
        );
      }
      pools.add(pool);
    }
    for (final entry in entries) {
      final position = entry.drawPosition;
      if (position != null &&
          (position < 1 ||
              position > draws.length ||
              draws[position - 1].participationId != entry.participationId)) {
        throw ArgumentError('a drawn pilot must name the call that drew them');
      }
    }

    final sources = <Id, MatrixAssignment>{};
    for (final entry in flying) {
      final pilot = known[entry.participationId]!;
      if (pilot.pilot.exclusion == ExcludedReason.retired) {
        throw ContestStateError(
          'pilot_retired',
          'a pilot of the group has retired',
        );
      }
      final latest = pilot.latest;
      if (latest == null) {
        throw ContestStateError(
          'not_flying',
          'a pilot of the group does not fly this round',
        );
      }
      sources[entry.participationId] = latest;
    }
    final claims = [
      for (final entry in granted) sources[entry.participationId]!,
    ];
    for (final source in claims) {
      await _requireSource(context, source.id);
    }
    _requireOnePredecessor(claims);
    for (final group in {for (final source in claims) source.group}) {
      await _requireClaimants(context, round, [
        for (final source in claims)
          if (source.group == group) source,
      ]);
    }
    await _requireNoPendingDraw(context, {
      for (final entry in granted) entry.participationId,
    });

    var highest = context.nextGroupNumber(round) - 1;
    for (final group in await repository.roundGroupRepository.listForRound(
      round.id,
    )) {
      highest = max(highest, group.groupNumber);
    }
    final predecessor = _predecessor(context, claims);
    final now = _clock();
    final reFlight = await _newReFlight(
      context: context,
      id: id,
      type: ReFlightType.randomDraw,
      round: round,
      predecessor: predecessor,
      sourceGroup: predecessor?.sourceGroup ?? claims.first.group,
      creditedRoundId: claims.first.creditedRoundId,
      flownGroup: highest + 1,
      reason: cleanReason,
      deviationAcknowledged: deviationAcknowledged,
      actorId: actorId,
      now: now,
      requestedGroupSize: requestedGroupSize,
      achievableMaxSize: maximum,
      sizeExceptionConfirmed: tooSmall,
      randomSeed: seed,
      algorithmVersion: reFlightDrawAlgorithmVersion,
    );
    final members = [
      for (final entry in flying)
        _Member(
          sources[entry.participationId]!,
          awarded: entry.choice == ReFlightDrawChoice.granted,
          lane: null,
        ),
    ];
    final lanes = await _lanesFor(contestId, rows, members, const {});
    final assignments = <MatrixAssignment>[];
    final placeholders = <ScorePlaceholder>[];
    final flights = <Id, Id>{};
    for (final member in members) {
      final pilot = member.source.contestParticipationId;
      final flight = await _newFlight(
        context: context,
        reFlight: reFlight,
        round: round,
        member: _Member(
          member.source,
          awarded: member.awarded,
          lane: lanes[pilot],
        ),
        actorId: actorId,
        now: now,
      );
      assignments.add(flight.assignment);
      placeholders.add(flight.placeholder);
      flights[pilot] = flight.assignment.id;
    }
    final participants = [
      for (final entry in entries)
        ReFlightParticipant(
          id: _newId(),
          contestId: contestId,
          reFlightId: id,
          contestParticipationId: entry.participationId,
          role: switch (entry.choice) {
            ReFlightDrawChoice.granted => ReFlightParticipantRole.awarded,
            ReFlightDrawChoice.accepts => ReFlightParticipantRole.drawn,
            ReFlightDrawChoice.declines => ReFlightParticipantRole.excluded,
          },
          excludedReason: entry.choice == ReFlightDrawChoice.declines
              ? ExcludedReason.declined
              : null,
          drawPosition: entry.drawPosition,
          response: switch (entry.choice) {
            ReFlightDrawChoice.granted => ReFlightResponse.notRequired,
            ReFlightDrawChoice.accepts => ReFlightResponse.accepted,
            ReFlightDrawChoice.declines => ReFlightResponse.declined,
          },
          respondedBy: entry.choice == ReFlightDrawChoice.granted
              ? null
              : ResponseActor.director,
          respondedAt: entry.choice == ReFlightDrawChoice.granted ? null : now,
          assignmentId: flights[entry.participationId],
        ),
    ];
    try {
      final saved = await repository.reFlightRepository.saveDrawStep(
        ReFlightDrawStep(
          reFlight: reFlight,
          participants: participants,
          assignments: assignments,
          placeholders: placeholders,
          group: RoundGroup(
            id: _newId(),
            contestId: contestId,
            roundId: round.id,
            groupNumber: reFlight.flownGroup,
          ),
        ),
        metadata: metadata,
        audit: _audit(
          reFlight,
          event: 'created',
          reason: cleanReason,
          metadata: metadata,
          now: now,
          baseRevision: null,
          detail: {
            'seed': seed,
            'algorithm_version': reFlightDrawAlgorithmVersion,
            'requested_group_size': requestedGroupSize,
            'achievable_max_size': maximum,
            'recommended_size': recommended,
            'size_exception_confirmed': tooSmall,
            'pilots': [
              for (final entry in entries)
                {
                  'pilot': entry.participationId.value,
                  'choice': entry.choice.name,
                  'draw_position': entry.drawPosition,
                },
            ],
          },
        ),
      );
      // Inside the gate's transaction, like the group itself: a write that
      // fails here keeps nothing at all.
      for (final (index, draw) in draws.indexed) {
        await repository.auditEventRepository.append(
          _audit(
            reFlight,
            event: 'drawn',
            reason: cleanReason,
            metadata: metadata,
            now: now,
            baseRevision: null,
            detail: {
              'position': draw.position,
              'seed': reFlightDrawSeed(seed, draw.position),
              'base_seed': seed,
              'algorithm_version': reFlightDrawAlgorithmVersion,
              'pilot': draw.participationId.value,
              'pool': [for (final pilot in pools[index]) pilot.value],
              'listed': [for (final pilot in draw.listed) pilot.value],
            },
          ),
        );
      }
      return saved.reFlight;
    } on AlreadyStoredError {
      final winner = await _stored(contestId, id);
      if (winner == null) rethrow;
      return winner;
    }
  });

  /// Every pilot of the contest as a candidate for a drawn group of [round],
  /// with their latest flight of it among [live].
  Future<Map<Id, ({ReFlightDrawPilot pilot, MatrixAssignment? latest})>>
  _drawPilots(
    _Context context,
    Round round,
    List<MatrixAssignment> live,
  ) async {
    final contestId = context.contest.id;
    final configuration = await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final teamOf = configuration?.config.coreOptions.teamProtection == true
        ? {
            for (final m
                in await repository.teamMembershipRepository.listForContest(
                  contestId,
                ))
              m.contestParticipationId: m.teamId,
          }
        : const <Id, Id>{};
    final latest = <Id, MatrixAssignment>{};
    for (final a in live) {
      if (a.scheduledRoundId != round.id || a.creditedRoundId != round.id) {
        continue;
      }
      final held = latest[a.contestParticipationId];
      if (held == null || a.flightSequence > held.flightSequence) {
        latest[a.contestParticipationId] = a;
      }
    }
    return {
      for (final participation in (await _participations(contestId)).values)
        if (participation.isPilot)
          participation.id: (
            pilot: ReFlightDrawPilot(
              participationId: participation.id,
              group: latest[participation.id]?.group,
              teamId: teamOf[participation.id],
              reFlightId: latest[participation.id]?.reFlightId,
              exclusion: participation.hasRetiredBy(round.ordinal)
                  ? ExcludedReason.retired
                  : latest[participation.id] == null
                  ? ExcludedReason.notEligible
                  : null,
            ),
            latest: latest[participation.id],
          ),
    };
  }

  /// Why the pilot flying [flight] cannot be granted a re-flight, or null.
  Future<String?> _claimBlock(
    _Context context,
    Round round,
    MatrixAssignment? flight,
  ) async {
    if (flight == null) return 'not_flying';
    try {
      await _requireSource(context, flight.id);
      await _requireClaimants(context, round, [flight]);
      await _requireNoPendingDraw(context, {flight.contestParticipationId});
    } on ContestStateError catch (error) {
      return error.code;
    }
    return null;
  }
}
