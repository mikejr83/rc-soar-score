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

/// What the director did while putting a drawn re-flight group together.
enum ReFlightDrawActionKind {
  /// Listed a pilot by hand, as granted the re-flight.
  added,

  /// Used "Add Random", which listed the pilot.
  drawn,

  /// Made the pilot's choice.
  chose,

  /// Took the pilot off the list.
  removed,
}

/// One action of the history a drawn re-flight group was put together with.
class ReFlightDrawAction {
  const ReFlightDrawAction.added(this.participationId)
    : kind = ReFlightDrawActionKind.added,
      choice = null;

  const ReFlightDrawAction.drawn(this.participationId)
    : kind = ReFlightDrawActionKind.drawn,
      choice = null;

  const ReFlightDrawAction.chose(this.participationId, this.choice)
    : kind = ReFlightDrawActionKind.chose;

  const ReFlightDrawAction.removed(this.participationId)
    : kind = ReFlightDrawActionKind.removed,
      choice = null;

  final ReFlightDrawActionKind kind;

  /// The pilot acted on; for [ReFlightDrawActionKind.drawn], the one picked.
  final Id participationId;

  /// The choice made, for [ReFlightDrawActionKind.chose] only.
  final ReFlightDrawChoice? choice;
}

/// One "Add Random" call as the history gives it.
class ReFlightDrawPick {
  ReFlightDrawPick({
    required this.position,
    required this.participationId,
    required Iterable<Id> pool,
    required Iterable<Id> listed,
  }) : pool = List.unmodifiable(pool),
       listed = List.unmodifiable(listed);

  /// The number of the call, from 1.
  final int position;
  final Id participationId;

  /// The pilots the call picked from, in id order.
  final List<Id> pool;

  /// Every pilot listed at the time.
  final List<Id> listed;
}

/// Plays [history] through, from an empty list, with the draw's [seed]: the
/// pilots listed at the end, in the order they were listed, and every "Add
/// Random" call. The pool of each call follows from the actions before it, so
/// nothing about it is taken on trust. A pilot who declined stays listed, and
/// is in no later pool even if the choice is changed and the pilot removed.
///
/// A list still being put together is checked with [finished] false: pilots
/// without a choice are then allowed, and left out of the entries.
///
/// Throws `ContestStateError` with `draw_changed` when a call does not pick
/// the pilot the history says it did from [pilots], or was made with
/// [maximumSize] pilots already counted, and `ArgumentError` for an action
/// the list at that point does not allow.
({List<ReFlightDrawEntry> entries, List<ReFlightDrawPick> picks})
replayReFlightDraw(
  Iterable<ReFlightDrawAction> history, {
  required Iterable<ReFlightDrawPilot> pilots,
  required int seed,
  required int maximumSize,
  bool finished = true,
}) {
  final known = {for (final p in pilots) p.participationId};
  final listed = <Id, ({ReFlightDrawChoice? choice, int? position})>{};
  final picks = <ReFlightDrawPick>[];
  final everDeclined = <Id>{};
  Set<Id> counted() => {
    for (final MapEntry(:key, :value) in listed.entries)
      if (value.choice != ReFlightDrawChoice.declines) key,
  };

  for (final action in history) {
    final id = action.participationId;
    if (!known.contains(id)) {
      throw ArgumentError.value(id.value, 'history', 'is not a pilot');
    }
    final isListed = listed.containsKey(id);
    switch (action.kind) {
      case ReFlightDrawActionKind.added:
        if (isListed) throw ArgumentError('a pilot is listed once');
        listed[id] = (choice: ReFlightDrawChoice.granted, position: null);
      case ReFlightDrawActionKind.drawn:
        final taken = counted();
        final pool = reFlightDrawCandidates(
          pilots,
          listed: {...listed.keys, ...everDeclined},
          counted: taken,
        );
        final position = picks.length + 1;
        if (taken.length >= maximumSize ||
            pool.isEmpty ||
            reFlightDrawPick(pool, reFlightDrawSeed(seed, position)) != id) {
          throw ContestStateError(
            'draw_changed',
            'the pilots who can be drawn changed since the draw was made',
          );
        }
        picks.add(
          ReFlightDrawPick(
            position: position,
            participationId: id,
            pool: pool,
            listed: listed.keys,
          ),
        );
        listed[id] = (choice: null, position: position);
      case ReFlightDrawActionKind.chose:
        final choice = action.choice;
        if (!isListed || choice == null) {
          throw ArgumentError('only a listed pilot makes a choice');
        }
        listed[id] = (choice: choice, position: listed[id]!.position);
        if (choice == ReFlightDrawChoice.declines) everDeclined.add(id);
      case ReFlightDrawActionKind.removed:
        if (!isListed) throw ArgumentError('only a listed pilot is removed');
        if (listed[id]!.choice == ReFlightDrawChoice.declines) {
          throw ArgumentError('a pilot who declined stays listed');
        }
        listed.remove(id);
    }
  }
  if (finished && listed.values.any((v) => v.choice == null)) {
    throw ArgumentError('every listed pilot needs a choice');
  }
  return (
    entries: [
      for (final MapEntry(:key, :value) in listed.entries)
        if (value.choice case final choice?)
          ReFlightDrawEntry(key, choice, drawPosition: value.position),
    ],
    picks: picks,
  );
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
/// are not among the [listed] pilots, who are the ones listed already or who
/// declined before, and, where teams are protected, have no teammate among the
/// [counted] pilots.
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
/// takes the history of the finished list: pilots granted the re-flight (who
/// may come from different groups of the round), pilots drawn, who accepted or
/// declined, and pilots removed again.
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
      recommendedSize: _recommendedSize(
        round,
        context.counting(rows),
        fixed: context.fixedReFlightSize,
      ),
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
  /// [history] is everything the director did to the list, from empty, and
  /// [seed] the seed of its "Add Random" calls. The service plays it through
  /// ([replayReFlightDraw]), so the pool of every call follows from the
  /// actions before it; all of them are audited. The group is named after the
  /// group of the first pilot granted the re-flight in the resulting list. A
  /// group with fewer pilots than [requestedGroupSize] or than recommended
  /// needs [sizeExceptionConfirmed].
  ///
  /// The history is what the director's app reports: the service checks that
  /// it is consistent, not that it happened.
  ///
  /// Idempotent on [id]: a request for the group already stored under it
  /// returns that re-flight. One that asks for anything else (the round, who
  /// is listed and how, who the group is named after, the size, the seed, the
  /// reason or the acknowledgement) is refused with `already_created`, since a
  /// director who changed the list after losing the answer must not take the
  /// stored group for the new one.
  ///
  /// Throws the errors of `reflyGroup` for every pilot granted the re-flight,
  /// and `ContestStateError` with `draw_changed` when a call does not pick the
  /// pilot the history says it did, `group_too_small` for fewer than 2 pilots
  /// who fly, `size_exception_required`, `pilot_retired`, `not_flying` and
  /// `draw_in_progress`. `ArgumentError` for a blank reason, nobody granted,
  /// an unknown pilot, an action the list does not allow, a pilot without a
  /// choice, or a size the contest does not allow or that does not hold the
  /// pilots.
  Future<ReFlight> createRandomDraw(
    Id contestId, {
    required Id id,
    required Id roundId,
    required List<ReFlightDrawAction> history,
    required int seed,
    required int requestedGroupSize,
    bool sizeExceptionConfirmed = false,
    required String reason,
    bool deviationAcknowledged = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(contestId, () async {
    final cleanReason = ReFlightService._requireReason(reason);
    requireSeed(seed, 'seed');
    Future<ReFlight> repeated(ReFlight stored) async {
      await _requireSameDraw(
        stored,
        roundId: roundId,
        history: history,
        seed: seed,
        requestedGroupSize: requestedGroupSize,
        reason: cleanReason,
        deviationAcknowledged: deviationAcknowledged,
      );
      return stored;
    }

    final stored = await _stored(contestId, id);
    if (stored != null) return repeated(stored);
    final context = await _load(contestId);
    final round = context.round(roundId);
    _requireRoundOpen(round);
    final rows = await _rules.assignmentsOfRound(round);
    final live = context.counting(rows);
    final known = await _drawPilots(context, round, live);

    final maximum = _rules.groupCapacity(round, rows);
    final replayed = replayReFlightDraw(
      history,
      pilots: [for (final entry in known.values) entry.pilot],
      seed: seed,
      maximumSize: maximum,
    );
    final entries = replayed.entries;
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
    final recommended = _recommendedSize(
      round,
      live,
      fixed: context.fixedReFlightSize,
    );
    _requireSize(requestedGroupSize, claimants: flying.length);
    if (requestedGroupSize > maximum) {
      throw ArgumentError.value(
        requestedGroupSize,
        'requestedGroupSize',
        'the contest allows at most $maximum pilots in a group',
      );
    }
    // Short of the places asked for, or of the size a group should have.
    final tooSmall =
        flying.length < requestedGroupSize || flying.length < recommended;
    if (tooSmall && !sizeExceptionConfirmed) {
      throw ContestStateError(
        'size_exception_required',
        'the group of ${flying.length} does not fill the $requestedGroupSize '
            'places asked for or meet the recommended size of $recommended; '
            'confirm the exception',
      );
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
            'history': [
              for (final action in history)
                {
                  'action': action.kind.name,
                  'pilot': action.participationId.value,
                  'choice': ?action.choice?.name,
                },
            ],
          },
        ),
      );
      // Inside the gate's transaction, like the group itself: a write that
      // fails here keeps nothing at all.
      for (final pick in replayed.picks) {
        await repository.auditEventRepository.append(
          _audit(
            reFlight,
            event: 'drawn',
            reason: cleanReason,
            metadata: metadata,
            now: now,
            baseRevision: null,
            detail: {
              'position': pick.position,
              'seed': reFlightDrawSeed(seed, pick.position),
              'base_seed': seed,
              'algorithm_version': reFlightDrawAlgorithmVersion,
              'pilot': pick.participationId.value,
              'pool': [for (final pilot in pick.pool) pilot.value],
              'listed': [for (final pilot in pick.listed) pilot.value],
            },
          ),
        );
      }
      return saved.reFlight;
    } on AlreadyStoredError {
      final winner = await _stored(contestId, id);
      if (winner == null) rethrow;
      return repeated(winner);
    }
  });

  /// Throws `already_created` unless the request asks for the group [stored]
  /// is. How the list was arrived at may differ: only what it came to counts.
  Future<void> _requireSameDraw(
    ReFlight stored, {
    required Id roundId,
    required List<ReFlightDrawAction> history,
    required int seed,
    required int requestedGroupSize,
    required String reason,
    required bool deviationAcknowledged,
  }) async {
    if (stored.type != ReFlightType.randomDraw ||
        stored.scheduledRoundId != roundId ||
        stored.randomSeed != seed ||
        stored.requestedGroupSize != requestedGroupSize ||
        stored.reason != reason ||
        stored.deviationAcknowledged != deviationAcknowledged) {
      ReFlightService._refuseRepeat();
    }
    final listed = <Id, ({ReFlightDrawChoice? choice, int? position})>{};
    var calls = 0;
    for (final action in history) {
      final id = action.participationId;
      switch (action.kind) {
        case ReFlightDrawActionKind.added:
          listed[id] = (choice: ReFlightDrawChoice.granted, position: null);
        case ReFlightDrawActionKind.drawn:
          listed[id] = (choice: null, position: ++calls);
        case ReFlightDrawActionKind.chose:
          listed[id] = (choice: action.choice, position: listed[id]?.position);
        case ReFlightDrawActionKind.removed:
          listed.remove(id);
      }
    }
    final participants = await repository.reFlightParticipantRepository
        .listForReFlight(stored.id);
    if (participants.length != listed.length) ReFlightService._refuseRepeat();
    for (final p in participants) {
      final asked = listed[p.contestParticipationId];
      final choice = switch (p.role) {
        ReFlightParticipantRole.awarded => ReFlightDrawChoice.granted,
        ReFlightParticipantRole.drawn => ReFlightDrawChoice.accepts,
        ReFlightParticipantRole.excluded => ReFlightDrawChoice.declines,
        // A drawn group has no other kind of pilot.
        _ => null,
      };
      if (asked == null ||
          asked.choice != choice ||
          asked.position != p.drawPosition) {
        ReFlightService._refuseRepeat();
      }
    }
    // Claimants of different regular groups: the first listed names the group.
    if (stored.previousReflightId != null) return;
    final first = listed.entries
        .where((e) => e.value.choice == ReFlightDrawChoice.granted)
        .firstOrNull;
    final flight = participants
        .where((p) => p.contestParticipationId == first?.key)
        .firstOrNull
        ?.assignmentId;
    if (flight == null) ReFlightService._refuseRepeat();
    final assignment = await repository.matrixAssignmentRepository.findById(
      flight,
    );
    final origin = assignment?.sourceAssignmentId;
    final source = origin == null
        ? null
        : await repository.matrixAssignmentRepository.findById(origin);
    if (source?.group != stored.sourceGroup) ReFlightService._refuseRepeat();
  }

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
