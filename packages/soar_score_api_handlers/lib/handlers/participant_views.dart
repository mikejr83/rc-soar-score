import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_reflight_views.dart';
import 'participant_tasks.dart';

/// What the participant read routes (#787) answer. Built from the stored
/// contest for one [ParticipantAccess] only: every read is scoped to the
/// access's own participation, so nothing about another pilot is reachable.

/// The contest and pilot of [access], as the invitation link opens and the
/// session check answer.
Future<
  ({
    ParticipantContestDto contest,
    ParticipantLinkDto participant,
    ParticipantRoundTasks tasks,
  })
>
participantContext(Repository repository, ParticipantAccess access) async {
  final profile = await repository.participantProfileRepository.findById(
    access.participation.participantProfileId,
  );
  final contest = access.contest;
  final teamName = await _teamNameOf(repository, access);
  final matrix = await _CurrentRounds.load(repository, contest.id);
  final revision = await repository.contestConfigurationRevisionRepository
      .latestForContest(contest.id);
  final disciplineProfile = revision == null
      ? null
      : await repository.disciplineProfileRepository.findById(
          revision.disciplineProfileId,
        );
  final scoring = access.readOnly
      ? 'read_only'
      : contest.scoringAccess == ScoringAccess.open &&
            contest.adminLock == AdminLock.unlocked
      ? 'open'
      : 'closed';
  return (
    tasks: ParticipantRoundTasks(disciplineProfile?.profile.type, revision),
    contest: ParticipantContestDto(
      contestId: contest.id,
      name: contest.name,
      disciplineType: _disciplineText[disciplineProfile?.profile.type] ?? '',
      lifecycle: switch (contest.lifecycleState) {
        LifecycleState.completed => 'Completed',
        LifecycleState.running => 'Running',
        _ => 'Ready',
      },
      scoringAccess: scoring,
      roundCount: matrix.rounds.length,
      timeZone: contest.timezone,
    ),
    participant: ParticipantLinkDto(
      participationId: access.participation.id,
      pilotName: [
        profile?.firstName,
        profile?.lastName,
      ].whereType<String>().join(' '),
      pilotNumber: access.participation.participantNumber,
      // A helper's own session answers as the helper; the pilot a helper acts
      // for is named in the route, never here.
      role: access.isHelper && access.actor == null ? 'helper' : 'pilot',
      teamName: teamName,
    ),
  );
}

/// The name of the team the pilot is on, or null when they are on none.
Future<String?> _teamNameOf(
  Repository repository,
  ParticipantAccess access,
) async {
  final memberships = await repository.teamMembershipRepository.listForContest(
    access.contest.id,
  );
  final membership = memberships
      .where((m) => m.contestParticipationId == access.participation.id)
      .firstOrNull;
  if (membership == null) return null;
  return (await repository.teamRepository.findById(membership.teamId))?.name;
}

/// The pilot's overview: their own flight in every current round, the score
/// state of each, and the next flight to score.
///
/// The next target is the first flight, in round order, whose flight has no
/// score yet and which the pilot has not retired before; a re-flight follows
/// the flight it re-flies, and a flight a claimed re-flight replaces is not
/// owed. The contest has no option to relax sequential entry, so the target
/// is also the only flight the submit service (#144) accepts.
///
/// Re-flights the pilot was granted or selected for are listed on their
/// round, with the round score once one counts (#1086).
Future<ParticipantOverviewDto> participantOverview(
  Repository repository,
  ParticipantAccess access,
) async {
  final context = await participantContext(repository, access);
  final flights = await _pilotFlights(repository, access);
  // The round scores come from the results engine, so they are worked out
  // only for a pilot with a re-flight to explain.
  final withReFlight = {
    for (final round in flights.rounds)
      if (round.hasReFlight) round.ordinal,
  };
  PreliminaryCalculation? calculation;
  var indicators = const <(int, String), ParticipantRoundIndicator>{};
  if (withReFlight.isNotEmpty) {
    try {
      calculation = await PreliminaryResultsService(repository)
          .calculate(access.contestId);
      indicators = roundIndicators(calculation);
    } on ContestStateError {
      // Results are not available for this discipline yet.
    }
  }
  final pilotId = access.participation.id.value;
  final rounds = <ParticipantRoundDto>[];
  var nextFound = false;
  for (final round in flights.rounds) {
    final dtos = <ParticipantRoundDto>[];
    final reFlights = <ParticipantReFlightDto>[];
    for (final flight in round.flights) {
      final next =
          !nextFound &&
          flight.state == ParticipantScoreState.notEntered &&
          !flight.source.reFlownByClaim;
      nextFound |= next;
      if (flight.source.isReFlight) {
        reFlights.add(flight.reFlightCard(isNextToScore: next)!);
      } else {
        dtos.add(flight.toDto(isNextToScore: next));
      }
    }
    for (final pending in round.pending) {
      reFlights.add(
        participantReFlightDto(
          pending.reFlight,
          role: ReFlightParticipantRole.awarded,
          sourceGroup: participantGroupLabel(pending.reFlight.sourceGroup - 1),
        ),
      );
    }
    // The original flight describes the round; a re-flight with no original
    // of the pilot's own (cannot happen in a drawn contest) has no card.
    if (dtos.isEmpty) continue;
    final original = dtos.first;
    final score = calculation == null || !round.hasReFlight
        ? null
        : roundScoreOf(calculation, round.ordinal, pilotId);
    rounds.add(
      ParticipantRoundDto(
        round: original.round,
        group: original.group,
        lane: original.lane,
        assignmentId: original.assignmentId,
        taskType: context.tasks.forRound(round.ordinal)?.code,
        task: context.tasks.forRound(round.ordinal),
        taskNotSet: context.tasks.notSet(round.ordinal),
        state: original.state,
        isNextToScore: original.isNextToScore,
        enteredBy: original.enteredBy,
        enteredAt: original.enteredAt,
        scoreRevision: original.scoreRevision,
        replacedByReFlight: round.flights.first.source.reFlownByClaim,
        reFlights: reFlights,
        roundScore: score,
        roundScoreIndicator: indicators[(round.ordinal, pilotId)],
        roundScorePreliminary:
            score != null &&
            _preliminary(calculation!, round.ordinal, round.flights),
      ),
    );
  }
  return ParticipantOverviewDto(
    contest: context.contest,
    participant: context.participant,
    matrixRevision: flights.matrixRevision,
    access: _accessOf(access),
    rounds: rounds,
  );
}

/// Whether the pilot's round score rests on a score nobody made official, or
/// on a group of the round that still has a flight to score. A score is
/// normalized against the best in its group, so any unconfirmed score in a
/// group the pilot flew in counts, not only the pilot's own.
bool _preliminary(
  PreliminaryCalculation calculation,
  int round,
  List<_Flight> flights,
) {
  for (final flight in flights) {
    if (calculation.input.incompleteGroups.contains((
      round,
      flight.assignment.group,
    ))) {
      return true;
    }
  }
  return calculation.input.scored.any(
    (slot) =>
        slot.round.ordinal == round &&
        slot.isPreliminary &&
        flights.any((f) => f.assignment.group == slot.assignment.group),
  );
}

/// What the entry form needs for round [roundOrdinal] of the pilot, or null
/// when the pilot has no flight in that round (also for a round that does
/// not exist, so the two cannot be told apart). [flightSequence] picks a
/// re-flight of the round; without it the flight is the first the pilot
/// still has to score, else the original.
Future<ParticipantEntryContextDto?> participantEntryContext(
  Repository repository,
  ParticipantAccess access,
  int roundOrdinal, {
  int? flightSequence,
}) async {
  final flights = await _pilotFlights(repository, access);
  final flight = flights.find(roundOrdinal, sequence: flightSequence);
  if (flight == null) return null;
  final revision = await repository.contestConfigurationRevisionRepository
      .latestForContest(access.contestId);
  if (revision == null) return null;
  // Score entry follows the resolved profile, as on the director's route.
  final profile = await resolveContestProfile(
    repository,
    revision,
    notSupported: (name) =>
        'self-scoring is not available for this '
        'discipline yet',
  );
  if (profile is! ScoringEngineProfile) {
    throw ContestStateError(
      'discipline_not_supported',
      'self-scoring is not available for this discipline yet',
    );
  }
  final task = roundTaskOf(profile, revision, flight.ordinal);
  // A round with tasks takes the attempts of its own task only.
  final attemptKeys = profile.tasks.isEmpty
      ? null
      : {for (final field in task?.scoreFields ?? const []) field.key};
  final hints = profile.formHints(revision.config.discipline, task: task);
  final allowsRestart = hints.motorRestartAllowed ?? true;
  final fractionalSeconds = hints.timeDecimals;
  final table = revision.landingTableId == null
      ? null
      : await repository.landingTableRepository.findById(
          revision.landingTableId!,
        );
  final hasScore =
      flight.state != ParticipantScoreState.notEntered &&
      flight.state != ParticipantScoreState.draft;
  final pilot = (await participantContext(repository, access)).participant;
  return ParticipantEntryContextDto(
    pilotName: pilot.pilotName,
    pilotNumber: pilot.pilotNumber,
    submittedScore: hasScore
        ? await _submittedScore(
            repository,
            access,
            flight,
            profile: profile,
            revision: revision,
            task: task,
          )
        : null,
    assignmentId: flight.assignmentId,
    round: flight.ordinal,
    roundCount: flights.roundCount,
    lastOpenRound:
        (flights.all
                    .where(
                      (f) =>
                          f.state == ParticipantScoreState.notEntered &&
                          !f.source.reFlownByClaim,
                    )
                    .firstOrNull ??
                flights.all.last)
            .ordinal,
    flight: flight.source.sequence,
    reFlight: flight.reFlightCard(),
    group: flight.group,
    lane: flight.lane,
    taskType: task?.code,
    task: participantTask(task?.code),
    taskNotSet: attemptKeys != null && task == null ? true : null,
    decimalPlaces: task == null
        ? null
        : profile
              .groupScoreOptions(ResultsService.engineOptions(revision))
              .decimalPlaces,
    matrixRevision: flights.matrixRevision,
    scoreRevision: flight.scoreRevision,
    rulesVersion: '${profile.discipline.name}-${profile.rulesVersion}',
    state: flight.state,
    allowsMotorRestart: allowsRestart,
    targetTime: hints.targetTimeSeconds,
    workingTime: hints.workingTimeSeconds,
    fields: [
      for (final field in profile.fields)
        // Derived values are the server's to work out, and the cumulative
        // penalty is the director's alone.
        if (field.acceptedInSubmission &&
            field.id != 'cumulative_penalty' &&
            (allowsRestart || field.id != 'motor_restart') &&
            (attemptKeys == null || attemptKeys.contains(field.id)))
          _field(
            field,
            fractionalSeconds: fractionalSeconds,
            // The longest time accepted, not the most that counts.
            max: task == null ? null : F3kProfile.longestTimeSeconds(task),
          ),
    ],
    landingTable: [
      for (final result in table?.results ?? const <LandingResult>[])
        LandingOptionDto(
          id: result.entryKey,
          label: result.displayValue,
          points: result.pointValue,
        ),
    ],
  );
}

/// What the flight's score holds, so the entry form can show it read-only.
///
/// The stored components come from the flight's own score, so a flight the
/// results do not count (a late add credited to another round) still shows
/// what was entered. The calculated numbers come from the preliminary
/// results, the same as the group results, and are null when the results do
/// not count the flight.
Future<ParticipantScoreDto?> _submittedScore(
  Repository repository,
  ParticipantAccess access,
  _Flight flight, {
  required ScoringEngineProfile profile,
  required ContestConfigurationRevision revision,
  required TaskDefinition? task,
}) async {
  final components = flight.components;
  if (components == null) return null;
  final calculation = await PreliminaryResultsService(repository)
      .calculate(access.contestId);
  final slot = calculation.input.scored
      .where((s) => s.assignment.id == flight.assignmentId)
      .firstOrNull;
  final pilotId = access.participation.id.value;
  final result = slot == null
      ? null
      : (calculation.recalculation?.flights ?? const <RecalcFlightView>[])
            .where(
              (f) =>
                  f.round == slot.round.ordinal &&
                  f.pilotId == pilotId &&
                  f.flightSequence == slot.assignment.flightSequence,
            )
            .firstOrNull;
  // The round score is the flight that counts, which a re-flight can make
  // another flight of the round. It is null while none counts, as for a
  // claimant whose re-flight is not scored yet, even if this flight is.
  final roundScore = slot == null
      ? null
      : roundScoreOf(calculation, slot.round.ordinal, pilotId);
  // A flight the results do not count still shows its attempts.
  final counted = result?.flight;
  final attempts = task == null
      ? null
      : participantAttempts(
          (counted is AttemptedFlightResult
                  ? counted
                  : profile.calculateFlight(
                      components,
                      overrides: revision.config.discipline,
                      task: task,
                    ) as AttemptedFlightResult)
              .attempts,
        );
  return ParticipantScoreDto(
    attempts: attempts,
    assignmentId: flight.assignmentId,
    round: flight.ordinal,
    state: flight.state,
    revision: flight.scoreRevision,
    components: components,
    enteredBy: flight.enteredBy ?? '',
    enteredAt:
        flight.enteredAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    flightScore: result?.group.groupScore,
    rawScore: result?.flight.rawScore,
    roundScore: roundScore,
  );
}

ScoreFieldDto _field(
  ScoringFieldDefinition field, {
  required int fractionalSeconds,
  num? max,
}) => ScoreFieldDto(
  key: field.id,
  label: field.label,
  type: switch (field.type) {
    ScoreFieldType.time => 'seconds',
    ScoreFieldType.int => 'integer',
    ScoreFieldType.landing => 'landing',
    ScoreFieldType.bool => 'boolean',
    _ => field.type.name,
  },
  required: field.required,
  unit: field.unit,
  precision: field.type == ScoreFieldType.time
      ? fractionalSeconds
      : field.precision,
  min: field.min,
  max: max ?? field.max,
);

ParticipantAccessDto _accessOf(ParticipantAccess access) {
  final contest = access.contest;
  if (access.readOnly) {
    return const ParticipantAccessDto(
      code: 'contest_completed',
      message: 'This contest is complete. Scores can be read, not entered.',
    );
  }
  if (access.participation.retiredAtRound != null) {
    return const ParticipantAccessDto(code: 'retired');
  }
  if (contest.adminLock != AdminLock.unlocked) {
    return const ParticipantAccessDto(code: 'locked');
  }
  if (contest.scoringAccess != ScoringAccess.open) {
    return const ParticipantAccessDto(code: 'scoring_closed');
  }
  return const ParticipantAccessDto(code: 'open');
}

/// The pilot's flights in each current round of the current matrix, by the
/// round they are credited to.
///
/// A late add can be flown in a later round and credited to an earlier one,
/// and a re-flight is scored in the round it re-flies, so a flight belongs
/// to its `creditedRoundId`, as in the results. The group and lane are
/// where it is flown. A round lists every flight the pilot has in it, the
/// original first, then each re-flight in order; a cancelled re-flight is
/// not there.
Future<_PilotFlights> _pilotFlights(
  Repository repository,
  ParticipantAccess access,
) async {
  final matrix = await _CurrentRounds.load(repository, access.contestId);
  final participation = access.participation;
  final owned = await ParticipantFlights.load(
    repository,
    access,
    rounds: matrix.rounds,
  );
  final profile = await repository.participantProfileRepository.findById(
    participation.participantProfileId,
  );
  final pilotName = [
    profile?.firstName,
    profile?.lastName,
  ].whereType<String>().join(' ');

  // The scores of every flight, in three reads whatever the round count.
  final placeholderIds = [
    for (final flight in owned.flights)
      if (flight.placeholder case final placeholder?) placeholder.id,
  ];
  final officials = await repository.officialScoreRepository
      .currentForPlaceholders(placeholderIds);
  final latestAttempts = await repository.scoreAttemptRepository
      .latestForPlaceholders(placeholderIds);
  final attempts = await repository.scoreAttemptRepository.findByIds([
    for (final official in officials.values) official.scoreAttemptId,
  ]);

  final rounds = <_PilotRound>[];
  for (final round in matrix.rounds) {
    final flights = <_Flight>[];
    for (final source in owned.inRound(round.ordinal)) {
      final assignment = source.assignment;
      final placeholder = source.placeholder;
      final groups =
          matrix.groups[assignment.scheduledRoundId] ?? const <RoundGroup>[];
      final groupLocked = groups.any(
        (g) => g.groupNumber == assignment.group && g.isLocked,
      );
      final official = placeholder == null ? null : officials[placeholder.id];
      final attempt = official != null
          ? attempts[official.scoreAttemptId]
          : placeholder == null || placeholder.scoreRevision == 0
          ? null
          : latestAttempts[placeholder.id];
      flights.add(
        _Flight(
          source: source,
          state: participation.hasRetiredBy(round.ordinal)
              ? ParticipantScoreState.retired
              : _stateOf(placeholder, groupLocked: groupLocked),
          // The pilot's own entry carries their name, which the app shows as
          // "you"; anyone else is named by role, never by account.
          enteredBy: switch (attempt?.authority) {
            null => null,
            Authority.participant => pilotName,
            Authority.helper => 'Helper',
            _ => 'Director',
          },
          enteredAt: attempt?.acceptedAt ?? official?.setAt,
          components: official?.components ?? attempt?.rawComponents,
        ),
      );
    }
    final pending = [
      for (final p in owned.pending)
        if (p.round.id == round.id) p,
    ];
    if (flights.isEmpty && pending.isEmpty) continue;
    rounds.add(
      _PilotRound(ordinal: round.ordinal, flights: flights, pending: pending),
    );
  }
  return _PilotFlights(
    rounds: rounds,
    roundCount: matrix.rounds.length,
    matrixRevision: matrix.revisionNumber,
  );
}

ParticipantScoreState _stateOf(
  ScorePlaceholder? placeholder, {
  required bool groupLocked,
}) {
  if (placeholder == null) {
    return groupLocked
        ? ParticipantScoreState.locked
        : ParticipantScoreState.notEntered;
  }
  if (placeholder.isLocked) return ParticipantScoreState.locked;
  return switch (placeholder.state) {
    ScorePlaceholderState.notEntered =>
      groupLocked
          ? ParticipantScoreState.locked
          : ParticipantScoreState.notEntered,
    ScorePlaceholderState.submitted => ParticipantScoreState.submitted,
    ScorePlaceholderState.inReview => ParticipantScoreState.underReview,
    ScorePlaceholderState.official => ParticipantScoreState.official,
  };
}

class _PilotRound {
  const _PilotRound({
    required this.ordinal,
    required this.flights,
    required this.pending,
  });

  final int ordinal;

  /// The flights of the round, the original first.
  final List<_Flight> flights;

  /// Re-flights the pilot is awarded that have no group yet.
  final List<PendingParticipantReFlight> pending;

  bool get hasReFlight => flights.length > 1 || pending.isNotEmpty;
}

class _PilotFlights {
  const _PilotFlights({
    required this.rounds,
    required this.roundCount,
    required this.matrixRevision,
  });

  final List<_PilotRound> rounds;
  final int roundCount;
  final int matrixRevision;

  /// Every flight, in the order they are flown.
  List<_Flight> get all => [for (final round in rounds) ...round.flights];

  /// The flight a request for [ordinal] means: the one with flight sequence
  /// [sequence], else the first the pilot still owes, else the original.
  _Flight? find(int ordinal, {int? sequence}) {
    final inRound = [
      for (final round in rounds)
        if (round.ordinal == ordinal) ...round.flights,
    ];
    if (inRound.isEmpty) return null;
    if (sequence != null) {
      return inRound.where((f) => f.source.sequence == sequence).firstOrNull;
    }
    return inRound.where((f) => f.source.owesScore).firstOrNull ??
        inRound.first;
  }
}

class _Flight {
  const _Flight({
    required this.source,
    required this.state,
    required this.enteredBy,
    required this.enteredAt,
    required this.components,
  });

  final ParticipantFlight source;
  final ParticipantScoreState state;
  final String? enteredBy;
  final DateTime? enteredAt;

  /// The stored components of the score the flight has, null without one.
  final Map<String, Object?>? components;

  int get ordinal => source.round.ordinal;
  MatrixAssignment get assignment => source.assignment;
  ScorePlaceholder? get placeholder => source.placeholder;
  Id get assignmentId => assignment.id;
  String get group => participantGroupLabel(assignment.group - 1);
  int? get lane => assignment.lane;
  int get scoreRevision => placeholder?.scoreRevision ?? 0;

  ParticipantRoundDto toDto({required bool isNextToScore}) =>
      ParticipantRoundDto(
        round: ordinal,
        group: group,
        lane: lane,
        assignmentId: assignmentId,
        state: state,
        isNextToScore: isNextToScore,
        enteredBy: enteredBy,
        enteredAt: enteredAt,
        scoreRevision: scoreRevision,
      );

  /// The re-flight card of a re-flight flight; null for an original flight.
  ParticipantReFlightDto? reFlightCard({bool isNextToScore = false}) {
    final reFlight = source.reFlight;
    if (reFlight == null) return null;
    return participantReFlightDto(
      reFlight,
      role: source.role,
      sourceGroup: participantGroupLabel(reFlight.sourceGroup - 1),
      group: group,
      assignment: assignment,
      state: state,
      isNextToScore: isNextToScore,
      enteredBy: enteredBy,
      enteredAt: enteredAt,
      scoreRevision: scoreRevision,
    );
  }
}

/// A, B, … Z, AA, AB, …: the group letters the pilot cards print.
String participantGroupLabel(int index) {
  var n = index;
  var label = '';
  do {
    label = String.fromCharCode(0x41 + n % 26) + label;
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return label;
}

/// The current rounds of the latest finalized matrix, in round order, with
/// their groups.
class _CurrentRounds {
  const _CurrentRounds(this.rounds, this.groups, this.revisionNumber);

  final List<Round> rounds;
  final Map<Id, List<RoundGroup>> groups;
  final int revisionNumber;

  static Future<_CurrentRounds> load(
    Repository repository,
    Id contestId,
  ) async {
    final finalized = (await repository.matrixRevisionRepository.listForContest(
      contestId,
    )).where((revision) => revision.isFinalized).toList();
    if (finalized.isEmpty) return const _CurrentRounds([], {}, 0);
    final rounds =
        (await repository.roundRepository.listForContest(contestId))
            .where((round) => round.isCurrent)
            .toList()
          ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final byRound = <Id, List<RoundGroup>>{};
    for (final group in await repository.roundGroupRepository.listForContest(
      contestId,
    )) {
      byRound.putIfAbsent(group.roundId, () => []).add(group);
    }
    return _CurrentRounds(rounds, byRound, finalized.last.revisionNumber);
  }
}

const _disciplineText = {
  DisciplineType.ales: 'ALES',
  DisciplineType.thermalDuration: 'ThermalDuration',
  DisciplineType.f3j: 'F3J',
  DisciplineType.f5j: 'F5J',
  DisciplineType.f3l: 'F3L',
  DisciplineType.f3k: 'F3K',
  DisciplineType.f5l: 'F5L',
};
