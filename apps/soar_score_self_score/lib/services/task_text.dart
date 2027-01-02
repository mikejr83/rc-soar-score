import 'package:soar_score_core/soar_score_core.dart';

import '../l10n/app_localizations.dart';

/// The words for a round's task, shared by every place that names one.

/// "G: Five longest flights".
String taskTitle(AppLocalizations l10n, F3kTask task) {
  final name = switch (task.letter) {
    'A' => l10n.f3kTaskNameA,
    'B' => l10n.f3kTaskNameB,
    'C' => l10n.f3kTaskNameC,
    'D' => l10n.f3kTaskNameD,
    'E' => l10n.f3kTaskNameE,
    'F' => l10n.f3kTaskNameF,
    'G' => l10n.f3kTaskNameG,
    'H' => l10n.f3kTaskNameH,
    'I' => l10n.f3kTaskNameI,
    'J' => l10n.f3kTaskNameJ,
    'K' => l10n.f3kTaskNameK,
    'L' => l10n.f3kTaskNameL,
    'M' => l10n.f3kTaskNameM,
    'N' => l10n.f3kTaskNameN,
    _ => null,
  };
  return name == null
      ? task.definition.name
      : l10n.taskTitle(task.letter, name);
}

/// Whether the task is meant for fly-off rounds. The contest app's task picker
/// marks the same one.
bool isFlyOffTask(F3kTask task) => task.letter == 'M';

/// What the task asks for, with the working time and maximum of its variant.
/// It ships with the app, so it can be read offline.
String taskDescription(AppLocalizations l10n, F3kTask task) {
  String time() => wholeClock(task.definition.workingTimeSeconds!);
  String most() => wholeClock(task.attemptMaxSeconds!.first);
  return switch (task.letter) {
    'A' => l10n.f3kTaskDescriptionA(time()),
    'B' => l10n.f3kTaskDescriptionB(time(), most()),
    'C' => l10n.f3kTaskDescriptionC('${task.launches}'),
    'D' => l10n.f3kTaskDescriptionD,
    'E' => l10n.f3kTaskDescriptionE(time()),
    'F' => l10n.f3kTaskDescriptionF,
    'G' => l10n.f3kTaskDescriptionG,
    'H' => l10n.f3kTaskDescriptionH,
    'I' => l10n.f3kTaskDescriptionI,
    'J' => l10n.f3kTaskDescriptionJ,
    'K' => l10n.f3kTaskDescriptionK,
    'L' => l10n.f3kTaskDescriptionL(time(), most()),
    'M' => l10n.f3kTaskDescriptionM,
    'N' => l10n.f3kTaskDescriptionN,
    _ => '',
  };
}

/// "Enter the 5 longest attempts, in any order": what to type, and in what
/// order.
String taskInstruction(AppLocalizations l10n, F3kTask task) =>
    switch (task.selection) {
      F3kSelection.last => l10n.taskEnterLast(task.attemptCount),
      F3kSelection.longest => l10n.taskEnterLongest(task.attemptCount),
      F3kSelection.all => l10n.taskEnterAll(task.attemptCount),
      F3kSelection.targets => l10n.taskEnterTargets,
    };

/// "2:00", or each place's own where they differ; "the target" for poker.
String taskMost(AppLocalizations l10n, F3kTask task) {
  final most = task.attemptMaxSeconds;
  if (most == null) return l10n.taskMostTarget;
  return most.toSet().length == 1
      ? wholeClock(most.first)
      : most.map(wholeClock).join(', ');
}

/// "a", "a and b" or "a, b and c".
String joinedList(AppLocalizations l10n, List<String> items) => items.length < 2
    ? items.join()
    : l10n.listAnd(items.sublist(0, items.length - 1).join(', '), items.last);

/// "10:00", for a limit in whole seconds.
String wholeClock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// `2:01.4`, always with [decimals] places.
String fixedClock(num seconds, int decimals) {
  final [whole, ...fraction] = seconds.toStringAsFixed(decimals).split('.');
  return [wholeClock(int.parse(whole)), ...fraction].join('.');
}
