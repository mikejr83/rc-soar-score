import 'package:soar_score_contest/services/scoring/score_entry_area.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'matrix_test_support.dart';
import 'scoring_test_support.dart';

/// A running F3K contest whose rounds fly [tasks], by round number.
ScoringServer f3kServer(Map<int, String> tasks) => ScoringServer(
  noLandingTable: true,
  disciplineProfileId: SystemDisciplineProfiles.f3kId,
  core: f3kConfiguration(tasks).config.core,
);

extension F3kServerTasks on ScoringServer {
  /// The rounds fly [tasks] from now on, as another device saved them.
  void flyTasks(Map<int, String> tasks) =>
      matrixServer.configuration = f3kConfiguration(tasks);
}

/// The entry area of task [code].
AttemptsEntryArea attemptsArea(
  String code, {
  Map<String, Object?> options = const {},
}) => AttemptsEntryArea(task: f3kTaskForCode(code)!, options: options);

/// The stored components of attempt [times], in entry order.
Map<String, Object?> attemptTimes(List<num> times) => {
  for (final (i, time) in times.indexed) attemptField(i + 1): time,
};
