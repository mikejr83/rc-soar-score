import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_results_views.dart';
import 'participant_tasks.dart';
import 'participant_views.dart';

/// The team page of a helper (#547): the pilots of the helper's [teamId]
/// with Up now / Up next / Just flown, and the standing of every team.
///
/// [access] is the helper's own session (no pilot chosen), already checked
/// against the team by the caller. Every helper of the team gets the same
/// answer, because the indicators come from the stored scores only. The
/// response carries no email addresses, links or notes, and no pilot of
/// another team.
Future<ParticipantTeamOverviewDto?> participantTeamOverview(
  Repository repository,
  ParticipantAccess access,
  Id teamId,
) async {
  final team = await repository.teamRepository.findById(teamId);
  if (team == null || team.contestId != access.contestId) return null;

  final memberIds = {
    for (final m in await repository.teamMembershipRepository.listForTeam(
      teamId,
    ))
      m.contestParticipationId,
  };
  final pilots = [
    for (final p
        in await repository.contestParticipationRepository.listForContest(
          access.contestId,
        ))
      if (memberIds.contains(p.id) && p.roleType == RoleType.pilot) p,
  ];

  final finalized = (await repository.matrixRevisionRepository.listForContest(
    access.contestId,
  )).any((revision) => revision.isFinalized);
  final rounds = !finalized
      ? const <Round>[]
      : (await repository.roundRepository.listForContest(access.contestId))
            .where((round) => round.isCurrent)
            .toList();
  final placeholders = {
    for (final p in await repository.scorePlaceholderRepository.listForContest(
      access.contestId,
    ))
      p.assignmentId: p,
  };
  // Every group of the matrix, empty ones too, so the order is the matrix's.
  final groups = teamOverviewGroups(
    rounds,
    await repository.roundGroupRepository.listForContest(access.contestId),
  );
  final claims = await ReflightClaims.load(repository, access.contestId);
  final slots = <TeamOverviewSlot>[];
  for (final round in rounds) {
    slots.addAll(
      teamOverviewSlots(
        round: round.ordinal,
        live: await repository.matrixAssignmentRepository.listLiveForRound(
          round.id,
        ),
        claims: claims,
        hasScore: (assignment) {
          final placeholder = placeholders[assignment.id];
          return placeholder != null && placeholder.scoreRevision > 0;
        },
      ),
    );
  }

  final result = calculateTeamOverview(
    slots: slots,
    groups: groups,
    team: [
      for (final p in pilots)
        TeamOverviewPilotInput(pilotId: p.id, retiredAtRound: p.retiredAtRound),
    ],
  );

  final profiles = await repository.participantProfileRepository.findByIds([
    for (final p in pilots) p.participantProfileId,
  ]);
  final byId = {for (final p in pilots) p.id: p};
  final tasks = await ParticipantRoundTasks.load(repository, access.contestId);
  final lines = <TeamOverviewPilotDto>[];
  for (final r in result.pilots) {
    final participation = byId[r.pilotId]!;
    final profile = profiles[participation.participantProfileId];
    final next = r.next;
    final up = r.upSlot;
    lines.add(
      TeamOverviewPilotDto(
        participationId: participation.id,
        pilotName: [
          profile?.firstName,
          profile?.lastName,
        ].whereType<String>().join(' '),
        pilotNumber: participation.participantNumber,
        indicator: r.indicator,
        isRetired: r.isRetired,
        justFlown: r.justFlown,
        nextRound: next?.round,
        nextGroup: next == null ? null : participantGroupLabel(next.group - 1),
        nextLane: next?.lane,
        nextTask: next == null ? null : tasks.forRound(next.round),
        nextTaskNotSet: next == null ? null : tasks.notSet(next.round),
        upRound: up?.round,
        upGroup: up == null ? null : participantGroupLabel(up.group - 1),
        upLane: up?.lane,
        upTask: up == null ? null : tasks.forRound(up.round),
        upTaskNotSet: up == null ? null : tasks.notSet(up.round),
      ),
    );
  }
  lines.sort(
    (a, b) => (a.pilotNumber ?? 1 << 30) != (b.pilotNumber ?? 1 << 30)
        ? (a.pilotNumber ?? 1 << 30).compareTo(b.pilotNumber ?? 1 << 30)
        : a.pilotName.compareTo(b.pilotName),
  );

  // The standings, with the hidden-results cap, come from the same read as
  // the participant results, so the two always agree.
  ParticipantOverallResultsDto? results;
  try {
    results = await participantOverallResults(repository, access);
  } on ContestStateError {
    // Results are not available for this discipline yet.
  }
  return ParticipantTeamOverviewDto(
    teamName: team.name,
    pilots: lines,
    noFurtherFlightDrawn: result.noFurtherFlightDrawn,
    standings: results?.teamStandings ?? const [],
    standingsAsOfRound: results?.asOfRound ?? 0,
    heldAtRound: results?.heldAtRound,
    preliminary: results?.preliminary ?? true,
  );
}
