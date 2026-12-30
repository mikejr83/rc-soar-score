import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_reflight_views.dart';
import 'participant_tasks.dart';
import 'participant_views.dart';

/// The participant results routes (#146): the pilot's group in a round and
/// the overall individual standings.
///
/// Both are calculated on read by [PreliminaryResultsService]: official
/// scores plus pilots' submitted attempts. Pilot-entered scores are
/// preliminary and are never stored as results, so these views are the only
/// place they are ranked.

/// The group the pilot flew in during round [roundOrdinal], or null when the
/// pilot has no flight in that round (also for a round that does not exist).
///
/// A round the pilot re-flew has more than one group. [flightSequence] picks
/// the flight whose group is wanted (1 is the original); without it the
/// group is the one of the flight that counts for the pilot's round, else the
/// latest flight with a score, else the original.
Future<ParticipantGroupResultsDto?> participantGroupResults(
  Repository repository,
  ParticipantAccess access,
  int roundOrdinal, {
  int? flightSequence,
}) async {
  final calculation = await PreliminaryResultsService(repository)
      .calculate(access.contestId);
  final round = calculation.rounds
      .where((round) => round.ordinal == roundOrdinal)
      .firstOrNull;
  if (round == null) return null;

  final claims = await ReflightClaims.load(repository, access.contestId);
  final live = claims.standing(
    await repository.matrixAssignmentRepository.listLiveForRound(round.id),
  );
  final granted = claims.excusedSources(live);
  final slots = {
    for (final slot in calculation.input.scored)
      if (slot.round.ordinal == roundOrdinal) slot.assignment.id: slot,
  };
  final pilotKey = access.participation.id.value;
  final engineFlights = {
    for (final flight
        in calculation.recalculation?.flights ?? const <RecalcFlightView>[])
      if (flight.round == roundOrdinal)
        (flight.pilotId, flight.flightSequence): flight,
  };

  // The pilot's own flights in the round, in flight order.
  final own = [
    for (final assignment in live)
      if (assignment.contestParticipationId == access.participation.id)
        assignment,
  ]..sort((a, b) => a.flightSequence.compareTo(b.flightSequence));
  if (own.isEmpty) return null;
  final MatrixAssignment mine;
  if (flightSequence != null) {
    final picked = own
        .where((a) => a.flightSequence == flightSequence)
        .firstOrNull;
    if (picked == null) return null;
    mine = picked;
  } else {
    mine =
        own
            .where(
              (a) =>
                  engineFlights[(pilotKey, a.flightSequence)]?.selected ??
                  false,
            )
            .firstOrNull ??
        own.where((a) => slots.containsKey(a.id)).lastOrNull ??
        own.first;
  }

  final participations = {
    for (final p
        in await repository.contestParticipationRepository.listForContest(
          access.contestId,
        ))
      p.id: p,
  };
  final landing = await _landingResults(repository, calculation.revision);
  final indicators = roundIndicators(calculation);

  final inGroup = <(ContestParticipation, MatrixAssignment)>[
    for (final assignment in live)
      if (assignment.group == mine.group)
        if (participations[assignment.contestParticipationId]
            case final participation? when participation.isPilot)
          (participation, assignment),
  ];
  final profiles = await repository.participantProfileRepository.findByIds([
    for (final (participation, _) in inGroup)
      participation.participantProfileId,
  ]);

  final rows =
      <({double? sortKey, bool pending, ParticipantGroupRowDto row})>[];
  for (final (participation, assignment) in inGroup) {
    final profile = profiles[participation.participantProfileId];
    final name = [
      profile?.firstName,
      profile?.lastName,
    ].whereType<String>().join(' ');
    final slot = slots[assignment.id];
    final pilot = participation.id.value;
    final flight = engineFlights[(pilot, assignment.flightSequence)];
    final retired = participation.hasRetiredBy(roundOrdinal);
    final components = slot?.components;
    final seconds = components?['time_flown'];
    final height = components?['launch_height'];
    final landingKey = components?['landing'];
    final landingResult = landingKey == null ? null : landing[landingKey];
    final zero = flight?.flight.outcome == FlightOutcome.zero;
    final counted = flight?.flight;
    rows.add((
      sortKey: flight?.group.groupScore,
      // Counted on an attempt, whatever the row shows (a zero or a retiree's
      // retained submission included).
      pending: slot?.isPreliminary ?? false,
      row: ParticipantGroupRowDto(
        pilotName: name,
        pilotNumber: participation.participantNumber,
        state: retired
            ? ParticipantScoreState.retired
            : slot == null
            ? ParticipantScoreState.notEntered
            : zero
            ? ParticipantScoreState.zero
            : slot.isPreliminary
            ? ParticipantScoreState.submitted
            : ParticipantScoreState.official,
        isYou: participation.id == access.participation.id,
        isEstimate: false,
        timeFlownSeconds: seconds is num ? seconds.round() : null,
        attempts: counted is AttemptedFlightResult
            ? participantAttempts(counted.attempts)
            : null,
        launchHeight: height is num ? height : null,
        landing: landingResult?.displayValue ?? landingKey?.toString(),
        landingPoints: landingResult?.pointValue,
        noLandingBonus: components?['no_landing_bonus'] == true,
        flightScore: flight?.group.groupScore,
        rawScore: flight?.flight.rawScore,
        // The pilot's round score: the flight that counts, whichever group
        // it was flown in.
        // Null while the engine selects none (a claimant awaiting the
        // re-flight); the flight's own result is `flightScore`.
        roundScore: roundScoreOf(calculation, roundOrdinal, pilot),
        zeroReason: zero ? flight!.flight.zeroReasons.firstOrNull?.code : null,
        // An open review holds the pilot's entry, which is still shown.
        reviewPending:
            slot?.placeholder.state == ScorePlaceholderState.inReview,
        // Only a pilot who flew more than once has a flight that does not
        // count.
        counts: flight?.selected ?? true,
        indicator: indicators[(roundOrdinal, pilot)],
        reFlightGranted: granted.contains(assignment.id),
      ),
    ));
  }
  rows.sort((a, b) {
    if (a.sortKey == null || b.sortKey == null) {
      if (a.sortKey == b.sortKey) {
        return a.row.pilotName.compareTo(b.row.pilotName);
      }
      return a.sortKey == null ? 1 : -1;
    }
    return b.sortKey!.compareTo(a.sortKey!);
  });

  // A group of its own (draw or whole group) is headed by its source group
  // and re-flight number; a move flies in an ordinary group.
  ReFlight? reFlight;
  if (mine.reFlightId != null) {
    reFlight = await repository.reFlightRepository.findById(mine.reFlightId!);
    if (reFlight?.type == ReFlightType.moveToGroup) reFlight = null;
  }

  final tasks = await ParticipantRoundTasks.of(
    repository,
    calculation.revision,
  );
  final latest = calculation.latestRound;
  return ParticipantGroupResultsDto(
    task: tasks.forRound(roundOrdinal),
    round: roundOrdinal,
    group: participantGroupLabel(mine.group - 1),
    flight: mine.flightSequence,
    reFlightNumber: reFlight?.sequence,
    sourceGroup: reFlight == null
        ? null
        : participantGroupLabel(reFlight.sourceGroup - 1),
    latestRound: latest < roundOrdinal ? roundOrdinal : latest,
    preliminary:
        // A retiree with no score is not a missing required score, nor is a
        // claimant's excused original.
        rows.any(
          (r) =>
              (r.sortKey == null &&
                  r.row.state != ParticipantScoreState.retired &&
                  !r.row.reFlightGranted) ||
              r.pending,
        ) ||
        calculation.input.incompleteGroups.contains((roundOrdinal, mine.group)),
    scoresBecomeOfficial:
        calculation.revision.config.coreOptions.scoresBecomeOfficial,
    rows: [for (final r in rows) r.row],
  );
}

/// The overall individual standings as of [asOfRound] (the latest scored
/// round when null).
///
/// While the director hides overall results the standings are held at
/// `resultsHiddenThroughRound`: a later round is answered with the held
/// round and `held_at_round` says so. Returns null for a round that has no
/// scores.
Future<ParticipantOverallResultsDto?> participantOverallResults(
  Repository repository,
  ParticipantAccess access, {
  int? asOfRound,
}) async {
  final calculation = await PreliminaryResultsService(repository)
      .calculate(access.contestId);
  final latest = calculation.latestRound;
  final held = access.contest.resultsHiddenThroughRound;
  // A round nobody scored is not found, unless the hidden-results cap
  // answers it with the held round.
  if (asOfRound != null &&
      (asOfRound < 1 || (asOfRound > latest && held == null))) {
    return null;
  }
  var round = asOfRound ?? latest;
  if (held != null && round > held) round = held;
  if (round > latest) round = latest;

  final recalculation = calculation.recalculation;
  if (recalculation == null || round < 1) {
    return ParticipantOverallResultsDto(
      asOfRound: 0,
      latestRound: latest,
      heldAtRound: null,
      preliminary: true,
      scoresBecomeOfficial:
          calculation.revision.config.coreOptions.scoresBecomeOfficial,
      standings: const [],
    );
  }
  final standing = recalculation.standings.firstWhere(
    (s) => s.asOfRound == round,
  );
  final scores = {
    for (final total in standing.totals) total.pilotId: total.overallScore,
  };
  final participations = {
    for (final p
        in await repository.contestParticipationRepository.listForContest(
          access.contestId,
        ))
      p.id.value: p,
  };
  final profiles = await repository.participantProfileRepository.findByIds([
    for (final place in standing.ranking.places)
      if (participations[place.pilotId] case final participation?)
        participation.participantProfileId,
  ]);
  // Pilots with a score held by an open review, in this round or an earlier
  // one: their standing rests on the score as entered.
  final reviewPending = {
    for (final slot in calculation.input.scored)
      if (slot.round.ordinal <= round &&
          slot.placeholder.state == ScorePlaceholderState.inReview)
        slot.assignment.contestParticipationId.value,
  };
  final lines = <ParticipantStandingDto>[];
  for (final place in standing.ranking.places) {
    final participation = participations[place.pilotId];
    if (participation == null) continue;
    final profile = profiles[participation.participantProfileId];
    lines.add(
      ParticipantStandingDto(
        place: place.place,
        pilotName: [
          profile?.firstName,
          profile?.lastName,
        ].whereType<String>().join(' '),
        pilotNumber: participation.participantNumber,
        score: scores[place.pilotId] ?? 0,
        isYou: participation.id == access.participation.id,
        tied: place.isTied,
        reviewPending: reviewPending.contains(place.pilotId),
      ),
    );
  }
  lines.sort((a, b) => a.place.compareTo(b.place));
  final you = lines.where((l) => l.isYou).firstOrNull;
  final teams = calculation.revision.config.coreOptions.teamsEnabled
      ? await _teamStandings(repository, access, round)
      : null;
  return ParticipantOverallResultsDto(
    asOfRound: round,
    latestRound: latest,
    // The round actually shown: a hidden-through round beyond the last
    // scored round is clamped to it.
    heldAtRound: held == null ? null : (held < latest ? held : latest),
    preliminary:
        standing.ranking.isPreliminary ||
        calculation.isPreliminaryAsOf(round) ||
        (teams?.preliminary ?? false),
    yourPlace: you?.place,
    yourScore: you?.score,
    teamStandings: teams?.lines,
    scoresBecomeOfficial:
        calculation.revision.config.coreOptions.scoresBecomeOfficial,
    standings: lines,
  );
}

/// The stored team standings as of [round] (#1123), best place first.
///
/// They are stored per round, so the hidden-results cap needs no new
/// calculation: the caller passes the already capped round. Every
/// participant sees the same table; [ParticipantTeamStandingDto.isYourTeam]
/// marks the viewer's own team. `preliminary` is true while any team's
/// standing is.
Future<({List<ParticipantTeamStandingDto> lines, bool preliminary})>
_teamStandings(
  Repository repository,
  ParticipantAccess access,
  int round,
) async {
  final standings = await repository.teamStandingRepository.listAsOfRound(
    access.contestId,
    round,
  );
  final teams = {
    for (final team in await repository.teamRepository.listForContest(
      access.contestId,
    ))
      team.id: team,
  };
  final ownTeams = {
    for (final membership
        in await repository.teamMembershipRepository.listForContest(
          access.contestId,
        ))
      if (membership.contestParticipationId == access.participation.id)
        membership.teamId,
  };
  final lines = <ParticipantTeamStandingDto>[
    for (final standing in standings)
      if (teams[standing.teamId] case final team?)
        ParticipantTeamStandingDto(
          place: standing.place,
          teamName: team.name,
          score: standing.teamScore,
          isYourTeam: ownTeams.contains(standing.teamId),
          tied: standing.isTied,
        ),
  ]..sort((a, b) => a.place.compareTo(b.place));
  return (
    lines: lines,
    preliminary: standings.any((standing) => standing.isPreliminary),
  );
}

Future<Map<String, LandingResult>> _landingResults(
  Repository repository,
  ContestConfigurationRevision revision,
) async {
  final tableId = revision.landingTableId;
  final table = tableId == null
      ? null
      : await repository.landingTableRepository.findById(tableId);
  return {
    for (final result in table?.results ?? const <LandingResult>[])
      result.entryKey: result,
  };
}
