import 'package:soar_score_core/soar_score_core.dart';

/// Recalculates the results of [contestId] after a retirement or
/// reinstatement, and returns the warning when that fails.
///
/// A retirement can move stored results even when no live score is left
/// (the scores were discarded and the standings still exist), so stored
/// standings count like a live score. A contest with neither has nothing to
/// go stale and nothing to accept; recalculating it would only be refused
/// (a contest with no configuration yet).
Future<String?> recalculateAfterRetirement(
  Repository repository,
  RecalculationService recalculation,
  Id contestId,
) async {
  final scores = await ScoresService(repository).list(contestId);
  final live = scores.slots.any(
    (slot) => slot.officialScore != null || slot.pendingAttempt != null,
  );
  if (!live) {
    final standings = await repository.participationStandingRepository
        .listForContest(contestId);
    final results = await repository.flightResultRepository.listForContest(
      contestId,
    );
    if (standings.isEmpty && results.isEmpty) return null;
  }
  return recalculation.recalculateAfterEntry(
    contestId,
    cause: 'a retirement change',
  );
}
