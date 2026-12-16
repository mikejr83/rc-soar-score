import '../enums/discipline_type.dart';
import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../models/contest/contest_configuration_revision.dart';
import '../models/contest/core_options.dart';
import '../models/id.dart';
import '../models/matrix/round.dart';
import '../repositories/repository.dart';
import '../scoring/recalculation/recalculate_ales_contest.dart';
import '../scoring/recalculation/recalculate_f3j_contest.dart';
import '../scoring/recalculation/recalculate_f5j_contest.dart';
import '../scoring/recalculation/recalculation_view.dart';
import 'ales_results_input.dart';
import 'contest_results_input.dart';
import 'f3j_results_input.dart';
import 'f5j_results_input.dart';
import 'results_service.dart';
import 'scoring_profile_resolver.dart';

/// The results of a contest as a participant sees them: official scores
/// plus pilots' submitted attempts, calculated now.
class PreliminaryCalculation {
  const PreliminaryCalculation({
    required this.revision,
    required this.rounds,
    required this.input,
    required this.recalculation,
  });

  final ContestConfigurationRevision revision;

  /// The current rounds, in round order.
  final List<Round> rounds;

  /// The flights that counted, with the attempts they came from.
  final ContestResultsInput input;

  /// Null while no round has a score.
  final RecalculationView? recalculation;

  /// The latest round with a score.
  int get latestRound => input.completedRounds;

  /// True when a score counted as of [round] is a pilot's attempt, or a round
  /// up to [round] still has a missing score.
  bool isPreliminaryAsOf(int round) =>
      input.isIncompleteAsOf(round) ||
      input.scored.any((s) => s.isPreliminary && s.round.ordinal <= round);
}

/// Calculates results for the participant views.
///
/// Official scores win; a flight with none counts on the pilot's newest
/// submitted attempt. The calculation uses the engine the director's results
/// use, runs on every read and stores nothing, so pilot-entered scores never
/// reach the stored results, the director's views or the public site.
class PreliminaryResultsService {
  PreliminaryResultsService(this.repository);

  final Repository repository;

  /// Throws an [EntityNotFoundError] for an unknown contest and a
  /// [ContestStateError] when the contest is not configured or not a
  /// supported discipline.
  Future<PreliminaryCalculation> calculate(Id contestId) async {
    if (await repository.contestRepository.findById(contestId) == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    final revision = await repository.contestConfigurationRevisionRepository
        .latestForContest(contestId);
    if (revision == null) {
      throw ContestStateError(
        'not_configured',
        'the contest has no configuration yet',
      );
    }
    final profile = await resolveContestProfile(
      repository,
      revision,
      notSupported: (_) => 'results are not available for this discipline yet',
    );
    final discipline = profile.discipline;
    final rounds =
        (await repository.roundRepository.listForContest(contestId))
            .where((round) => round.isCurrent)
            .toList()
          ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final options = CoreOptions.fromMap(revision.config.core);
    final participations =
        await repository.contestParticipationRepository.listForContest(
          contestId,
        );
    ContestResultsInput input;
    RecalculationView? recalculation;
    switch (discipline) {
      case DisciplineType.f5j:
        final f5j = await F5jResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: false,
          includePreliminaryAttempts: true,
        );
        input = f5j;
        recalculation = f5j.completedRounds == 0
            ? null
            : recalculateF5jContest(
                f5j.input,
                options: ResultsService.engineOptions(revision),
                completedRounds: f5j.completedRounds,
                dropAfterRounds: options.dropAfterRounds,
                tieBreakerEnabled: options.tiebreakerEnabled,
              );
      case DisciplineType.f3j:
        final f3j = await F3jResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: false,
          includePreliminaryAttempts: true,
        );
        input = f3j;
        recalculation = f3j.completedRounds == 0
            ? null
            : recalculateF3jContest(
                f3j.input,
                options: ResultsService.engineOptions(revision),
                completedRounds: f3j.completedRounds,
                dropAfterRounds: options.dropAfterRounds,
                tieBreakerEnabled: options.tiebreakerEnabled,
              );
      case DisciplineType.ales:
        final ales = await AlesResultsInput.build(
          repository,
          contestId: contestId,
          revision: revision,
          rounds: rounds,
          participations: participations,
          teamsEnabled: false,
          includePreliminaryAttempts: true,
        );
        input = ales;
        recalculation = ales.completedRounds == 0
            ? null
            : recalculateAlesContest(
                ales.input,
                options: ResultsService.engineOptions(revision),
                completedRounds: ales.completedRounds,
                dropAfterRounds: options.dropAfterRounds,
                tieBreakerEnabled: options.tiebreakerEnabled,
              );
      default:
        throw ContestStateError(
          'discipline_not_supported',
          'results are not available for this discipline yet',
        );
    }
    return PreliminaryCalculation(
      revision: revision,
      rounds: rounds,
      input: input,
      recalculation: recalculation,
    );
  }
}
