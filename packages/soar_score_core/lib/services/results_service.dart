import '../enums/discipline_type.dart';
import '../enums/flight_outcome.dart';
import '../enums/re_flight_participant_role.dart';
import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../models/contest/contest.dart';
import '../models/contest/contest_configuration_revision.dart';
import '../models/contest/core_options.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/matrix_revision.dart';
import '../models/matrix/re_flight.dart';
import '../models/matrix/re_flight_participant.dart';
import '../models/matrix/round.dart';
import '../models/results/flight_result.dart';
import '../models/results/participation_standing.dart';
import '../models/results/provenance.dart';
import '../models/results/team_standing.dart';
import '../repositories/repository.dart';
import '../scoring/recalculation/recalculate_ales_contest.dart';
import '../scoring/recalculation/recalculate_f3j_contest.dart';
import '../scoring/recalculation/recalculate_f5j_contest.dart';
import '../scoring/recalculation/recalculation_view.dart';
import 'ales_results_input.dart';
import 'contest_results.dart';
import 'contest_results_input.dart';
import 'f3j_results_input.dart';
import 'f5j_results_input.dart';
import 'reflight_claims.dart';
import 'round_flight_result.dart';
import 'round_re_flight.dart';
import 'round_results.dart';
import 'scoring_profile_resolver.dart';

/// Calculates and serves the results of a contest: flight results, pilot
/// standings and team standings.
///
/// The results are derived data. [recalculate] rebuilds all of them from the
/// official scores under the current configuration and matrix, and stamps
/// each row with the revisions and calculation version it was computed under.
/// The reads flag results as stale when those stamps, or the latest official
/// score, no longer match.
///
/// F5J, F3J and ALES are calculated so far; the other disciplines follow the
/// same path.
class ResultsService {
  ResultsService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;
  final DateTime Function() _clock;
  final Id Function() _newId;

  /// The standings as of the latest scored round, or as of [asOfRound] when
  /// given (the stored standing of that round).
  ///
  /// Throws an [EntityNotFoundError] when the contest does not exist and an
  /// [ArgumentError] when there is no standing as of [asOfRound].
  Future<ContestResults> read(Id contestId, {int? asOfRound}) async {
    final contest = await _requireContest(contestId);
    final stored = await repository.participationStandingRepository
        .listForContest(contestId);
    if (stored.isEmpty) {
      if (asOfRound != null) {
        throw ArgumentError.value(
          asOfRound,
          'asOfRound',
          'there is no standing as of that round',
        );
      }
      return ContestResults(isStale: await _hasScores(contest));
    }
    final latest = stored.map((s) => s.asOfRound).reduce(_max);
    final round = asOfRound ?? latest;
    final standings = [
      for (final standing in stored)
        if (standing.asOfRound == round) standing,
    ]..sort((a, b) => a.place.compareTo(b.place));
    if (standings.isEmpty) {
      throw ArgumentError.value(
        asOfRound,
        'asOfRound',
        'there is no standing as of that round',
      );
    }
    final teams = [
      ...await repository.teamStandingRepository.listAsOfRound(
        contestId,
        round,
      ),
    ]..sort((a, b) => a.place.compareTo(b.place));
    return ContestResults(
      asOfRound: round,
      isStale: await _isStale(
        contest,
        stamps: ResultStamps(
          configRevisionId: standings.first.configRevisionId,
          matrixRevisionId: standings.first.matrixRevisionId,
          calculationVersion: standings.first.calculationVersion,
        ),
        computedAt: standings.first.computedAt,
      ),
      standings: standings,
      teams: teams,
    );
  }

  /// The calculated flights of the round with [ordinal], by group.
  ///
  /// Throws an [EntityNotFoundError] when the contest or round does not
  /// exist.
  Future<RoundResults> round(Id contestId, int ordinal) async {
    final contest = await _requireContest(contestId);
    final round = (await _currentRounds(contestId))
        .where((round) => round.ordinal == ordinal)
        .firstOrNull;
    if (round == null) {
      throw ArgumentError.value(ordinal, 'ordinal', 'no such round');
    }
    final live = await repository.matrixAssignmentRepository.listLiveForRound(
      round.id,
    );
    final assignmentOf = {
      for (final assignment in live) assignment.id: assignment,
    };
    final placeholders = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForAssignments(
            assignmentOf.keys,
          ))
        placeholder.id: placeholder,
    };
    // One read of the contest's re-flights (and, when there are any, of
    // their participants) serves the claims and the detail list alike.
    final reFlights = [
      for (final reFlight in await repository.reFlightRepository.listForContest(
        contestId,
      ))
        if (reFlight.creditedRoundId == round.id) reFlight,
    ];
    final participants = reFlights.isEmpty
        ? const <ReFlightParticipant>[]
        : await repository.reFlightParticipantRepository.listForContest(
            contestId,
          );
    final claims = ReflightClaims.of(reFlights, participants);
    final flights = <RoundFlightResult>[];
    FlightResult? first;
    for (final result in await repository.flightResultRepository.listForRound(
      contestId,
      round.id,
    )) {
      final assignment =
          assignmentOf[placeholders[result.scorePlaceholderId]?.assignmentId];
      if (assignment == null) continue;
      first ??= result;
      flights.add(
        RoundFlightResult(
          group: assignment.group,
          result: result,
          flightSequence: assignment.flightSequence,
          reFlightId: assignment.reFlightId,
          claimed: claims.isClaimed(assignment),
        ),
      );
    }
    flights.sort((a, b) {
      final byGroup = a.group.compareTo(b.group);
      return byGroup != 0
          ? byGroup
          : b.result.groupScore.compareTo(a.result.groupScore);
    });
    return RoundResults(
      ordinal: ordinal,
      isStale: first == null
          ? await _hasScores(contest)
          : await _isStale(
              contest,
              stamps: ResultStamps(
                configRevisionId: first.configRevisionId,
                matrixRevisionId: first.matrixRevisionId,
                calculationVersion: first.calculationVersion,
              ),
              computedAt: first.computedAt,
            ),
      flights: flights,
      reFlights: _reFlightsOf(reFlights, participants, live, claims),
    );
  }

  /// The re-flights that credit the round, cancelled ones included, with who
  /// claimed each and which flight each claim re-flies, for the detail view.
  List<RoundReFlight> _reFlightsOf(
    List<ReFlight> reFlights,
    List<ReFlightParticipant> participants,
    List<MatrixAssignment> live,
    ReflightClaims claims,
  ) {
    if (reFlights.isEmpty) return const [];
    final claimed = <Id, List<Id>>{};
    for (final participant in participants) {
      if (participant.role == ReFlightParticipantRole.awarded) {
        claimed
            .putIfAbsent(participant.reFlightId, () => [])
            .add(participant.contestParticipationId);
      }
    }
    final sources = <Id, List<Id>>{};
    for (final assignment in live) {
      if (assignment.reFlightId != null &&
          assignment.sourceAssignmentId != null &&
          claims.isClaimed(assignment)) {
        sources
            .putIfAbsent(assignment.reFlightId!, () => [])
            .add(assignment.sourceAssignmentId!);
      }
    }
    return [
      for (final reFlight in reFlights)
        RoundReFlight(
          id: reFlight.id,
          sequence: reFlight.sequence,
          type: reFlight.type,
          status: reFlight.status,
          sourceGroup: reFlight.sourceGroup,
          flownGroup: reFlight.flownGroup,
          claimants: claimed[reFlight.id] ?? const [],
          claimedSources: sources[reFlight.id] ?? const [],
        ),
    ]..sort((a, b) {
      final byGroup = a.sourceGroup.compareTo(b.sourceGroup);
      return byGroup != 0 ? byGroup : a.sequence.compareTo(b.sequence);
    });
  }

  /// Recalculates every result of the contest from its official scores and
  /// stores them in place of the earlier ones, then returns the standings.
  ///
  /// A contest with no matrix yet, or no scores, ends with no results.
  /// Throws a [ContestStateError] when the contest has no configuration or
  /// is not a supported discipline.
  Future<ContestResults> recalculate(Id contestId) async {
    final contest = await _requireContest(contestId);
    final revision = await repository.contestConfigurationRevisionRepository
        .latestForContest(contestId);
    if (revision == null) {
      throw ContestStateError(
        'not_configured',
        'the contest has no configuration yet',
      );
    }
    final discipline = await _requireSupported(revision);
    final matrix = await _currentMatrixRevision(contestId);
    if (matrix == null) {
      await _store(contestId, const [], const [], const []);
      return read(contest.id);
    }

    final options = CoreOptions.fromMap(revision.config.core);
    final rounds = await _currentRounds(contestId);
    final participations =
        await repository.contestParticipationRepository.listForContest(
          contestId,
        );
    ContestResultsInput built;
    RecalculationView calculation;
    switch (discipline) {
      case DisciplineType.f5j:
        final f5j = await F5jResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: options.teamsEnabled,
        );
        built = f5j;
        if (f5j.completedRounds == 0) {
          await _store(contestId, const [], const [], const []);
          return read(contest.id);
        }
        calculation = recalculateF5jContest(
          f5j.input,
          options: _engineOptions(revision),
          completedRounds: f5j.completedRounds,
          dropAfterRounds: options.dropAfterRounds,
          tieBreakerEnabled: options.tiebreakerEnabled,
          teamPilotCount: options.teamPilotCount,
        );
      case DisciplineType.f3j:
        final f3j = await F3jResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: options.teamsEnabled,
        );
        built = f3j;
        if (f3j.completedRounds == 0) {
          await _store(contestId, const [], const [], const []);
          return read(contest.id);
        }
        calculation = recalculateF3jContest(
          f3j.input,
          options: _engineOptions(revision),
          completedRounds: f3j.completedRounds,
          dropAfterRounds: options.dropAfterRounds,
          tieBreakerEnabled: options.tiebreakerEnabled,
          teamPilotCount: options.teamPilotCount,
        );
      case DisciplineType.ales:
        final ales = await AlesResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: options.teamsEnabled,
        );
        built = ales;
        if (ales.completedRounds == 0) {
          await _store(contestId, const [], const [], const []);
          return read(contest.id);
        }
        calculation = recalculateAlesContest(
          ales.input,
          options: _engineOptions(revision),
          completedRounds: ales.completedRounds,
          dropAfterRounds: options.dropAfterRounds,
          tieBreakerEnabled: options.tiebreakerEnabled,
          teamPilotCount: options.teamPilotCount,
        );
      default:
        throw ContestStateError(
          'discipline_not_supported',
          'results are not available for this discipline yet',
        );
    }

    final now = _clock();
    final stamps = _Stamps(revision.id, matrix.id, calculation, now);
    await _store(
      contestId,
      _flightResults(contestId, built, calculation, stamps),
      _standings(contestId, built, calculation, stamps),
      _teamStandings(contestId, built, calculation, stamps),
    );
    return read(contestId);
  }

  List<FlightResult> _flightResults(
    Id contestId,
    ContestResultsInput built,
    RecalculationView calculation,
    _Stamps stamps,
  ) {
    final slots = {for (final slot in built.scored) _key(slot): slot};
    return [
      for (final flight in calculation.flights)
        if (slots[(flight.round, flight.pilotId, flight.flightSequence)]
            case final slot?)
          FlightResult(
            id: _newId(),
            contestId: contestId,
            scorePlaceholderId: slot.placeholder.id,
            officialScoreId: slot.officialScore!.id,
            contestParticipationId: slot.assignment.contestParticipationId,
            creditedRoundId: slot.assignment.creditedRoundId,
            outcome: flight.outcome,
            rawPoints: flight.rawScore,
            landingPoints: flight.outcome == FlightOutcome.scored
                ? flight.landingBonus
                : null,
            flightPenaltyPoints: flight.flightPenalty,
            cumulativePenalty: slot.components['cumulative_penalty'] as int?,
            groupScore: flight.groupScore,
            isSelected: flight.selected,
            isPreliminary: built.incompleteGroups.contains((
              flight.round,
              slot.group,
            )),
            configRevisionId: stamps.configRevisionId,
            matrixRevisionId: stamps.matrixRevisionId,
            calculationVersion: stamps.calculationVersion,
            computedAt: stamps.computedAt,
          ),
    ];
  }

  (int, String, int) _key(ScoredSlot slot) => (
    slot.round.ordinal,
    slot.assignment.contestParticipationId.value,
    slot.assignment.flightSequence,
  );

  List<ParticipationStanding> _standings(
    Id contestId,
    ContestResultsInput built,
    RecalculationView calculation,
    _Stamps stamps,
  ) => [
    for (final standing in calculation.standings)
      for (final total in standing.totals)
        if (standing.ranking.places
                .where((place) => place.pilotId == total.pilotId)
                .firstOrNull
            case final place?)
          ParticipationStanding(
            id: _newId(),
            contestId: contestId,
            contestParticipationId: Id.parse(total.pilotId),
            asOfRound: standing.asOfRound,
            place: place.place,
            isTied: place.isTied,
            rawTotal: total.rawTotal,
            droppedRounds: total.droppedRounds,
            penaltyTotal: total.penaltyTotal,
            overallScore: total.overallScore,
            isPreliminary:
                total.isPreliminary ||
                standing.ranking.isPreliminary ||
                built.isIncompleteAsOf(standing.asOfRound),
            configRevisionId: stamps.configRevisionId,
            matrixRevisionId: stamps.matrixRevisionId,
            calculationVersion: stamps.calculationVersion,
            computedAt: stamps.computedAt,
          ),
  ];

  List<TeamStanding> _teamStandings(
    Id contestId,
    ContestResultsInput built,
    RecalculationView calculation,
    _Stamps stamps,
  ) => [
    for (final standing in calculation.standings)
      for (final team in standing.teams)
        TeamStanding(
          id: _newId(),
          contestId: contestId,
          teamId: Id.parse(team.teamId),
          asOfRound: standing.asOfRound,
          place: team.place,
          isTied: team.isTied,
          teamScore: team.total,
          countedParticipations: [
            for (final pilot in team.countedPilotIds) Id.parse(pilot),
          ],
          isPreliminary:
              team.isPreliminary || built.isIncompleteAsOf(standing.asOfRound),
          configRevisionId: stamps.configRevisionId,
          matrixRevisionId: stamps.matrixRevisionId,
          calculationVersion: stamps.calculationVersion,
          computedAt: stamps.computedAt,
        ),
  ];

  Future<void> _store(
    Id contestId,
    List<FlightResult> flights,
    List<ParticipationStanding> standings,
    List<TeamStanding> teams,
  ) => repository.resultsRepository.replaceResultsForContest(
    contestId,
    flights,
    standings,
    teams,
  );

  /// The engine's options: the discipline settings plus the core settings
  /// that shape the group score.
  Map<String, Object?> _engineOptions(ContestConfigurationRevision revision) =>
      engineOptions(revision);

  /// The engine's options for [revision]; shared with the participant views,
  /// which calculate the same way.
  static Map<String, Object?> engineOptions(
    ContestConfigurationRevision revision,
  ) => {
    for (final key in const [
      'group_score_mode',
      'rounding_mode',
      'decimal_places',
    ])
      if (revision.config.core[key] != null) key: revision.config.core[key],
    ...revision.config.discipline,
  };

  /// The discipline of the contest's scoring profile, resolved from the
  /// stored profile row.
  ///
  /// The caller branches on the returned discipline; the profile never comes
  /// from a label or a field in a submission.
  Future<DisciplineType> _requireSupported(
    ContestConfigurationRevision revision,
  ) async {
    final profile = await resolveContestProfile(repository, revision);
    return profile.discipline;
  }

  Future<bool> _isStale(
    Contest contest, {
    required ResultStamps stamps,
    required DateTime computedAt,
  }) async {
    final revision = await repository.contestConfigurationRevisionRepository
        .latestForContest(contest.id);
    final matrix = await _currentMatrixRevision(contest.id);
    if (revision == null || matrix == null) return true;
    final calculationVersion = await _calculationVersionOf(revision);
    if (calculationVersion == null) return true;
    if (stamps.isStale(
      ResultStamps(
        configRevisionId: revision.id,
        matrixRevisionId: matrix.id,
        calculationVersion: calculationVersion,
      ),
    )) {
      return true;
    }
    return await _latestScoreAt(contest.id, after: computedAt) ||
        await _reFlightChangedAfter(contest.id, computedAt);
  }

  /// The calculation version stamped on the contest's results now, or null
  /// when the discipline has no calculation yet and the results are stale.
  /// A contest that is not configured yet never reaches this: its revision
  /// is null and the results are stale already.
  Future<String?> _calculationVersionOf(
    ContestConfigurationRevision revision,
  ) async {
    try {
      final profile = await resolveContestProfile(repository, revision);
      return calculationVersionFor(profile.discipline);
    } on Object {
      return null;
    }
  }

  /// Whether a re-flight was awarded, had its group finalized or was
  /// cancelled after [after]. Who counts for a pilot's round depends on the
  /// re-flights, which change no score and no matrix revision. A re-flight
  /// closing its outcome (all flights scored) changes nothing the results
  /// read, so it is not a change here.
  Future<bool> _reFlightChangedAfter(Id contestId, DateTime after) async {
    for (final reFlight in await repository.reFlightRepository.listForContest(
      contestId,
    )) {
      for (final at in [
        reFlight.createdAt,
        reFlight.groupFinalizedAt,
        reFlight.cancelledAt,
      ]) {
        if (at != null && at.isAfter(after)) return true;
      }
    }
    return false;
  }

  /// Whether the contest has an official score at all.
  Future<bool> _hasScores(Contest contest) =>
      _latestScoreAt(contest.id, after: null);

  /// Whether an official score was set after [after], or at all when null.
  Future<bool> _latestScoreAt(Id contestId, {required DateTime? after}) async {
    // Only the current score of each placeholder counts: a correction can
    // carry an earlier set_at than the score it replaced.
    final current = await repository.officialScoreRepository
        .currentForPlaceholders([
          for (final placeholder
              in await repository.scorePlaceholderRepository.listForContest(
                contestId,
              ))
            placeholder.id,
        ]);
    for (final official in current.values) {
      if (after == null || official.setAt.isAfter(after)) return true;
    }
    return false;
  }

  Future<MatrixRevision?> _currentMatrixRevision(Id contestId) async {
    final finalized = (await repository.matrixRevisionRepository.listForContest(
      contestId,
    )).where((r) => r.isFinalized).toList();
    return finalized.isEmpty ? null : finalized.last;
  }

  Future<List<Round>> _currentRounds(Id contestId) async =>
      (await repository.roundRepository.listForContest(contestId))
          .where((round) => round.isCurrent)
          .toList()
        ..sort((a, b) => a.ordinal.compareTo(b.ordinal));

  Future<Contest> _requireContest(Id contestId) async {
    final contest = await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    return contest;
  }

  static int _max(int a, int b) => a > b ? a : b;
}

class _Stamps {
  _Stamps(
    this.configRevisionId,
    this.matrixRevisionId,
    RecalculationView c,
    this.computedAt,
  ) : calculationVersion = c.calculationVersion;

  final Id configRevisionId;
  final Id matrixRevisionId;
  final String calculationVersion;
  final DateTime computedAt;
}
