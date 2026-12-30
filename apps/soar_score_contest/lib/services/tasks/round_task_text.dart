import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';

/// The words for a round's task, shared by every place that names one.

/// "A: Last flight".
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
  return name == null ? task.definition.name : '${task.letter}: $name';
}

/// What the task asks for, with the working time and maximum of its variant.
String taskDescription(AppLocalizations l10n, F3kTask task) {
  String time() => _clock(task.definition.workingTimeSeconds!);
  String max() => _clock(task.attemptMaxSeconds!.first);
  return switch (task.letter) {
    'A' => l10n.f3kTaskDescriptionA(time()),
    'B' => l10n.f3kTaskDescriptionB(time(), max()),
    'C' => l10n.f3kTaskDescriptionC('${task.launches}'),
    'D' => l10n.f3kTaskDescriptionD,
    'E' => l10n.f3kTaskDescriptionE(time()),
    'F' => l10n.f3kTaskDescriptionF,
    'G' => l10n.f3kTaskDescriptionG,
    'H' => l10n.f3kTaskDescriptionH,
    'I' => l10n.f3kTaskDescriptionI,
    'J' => l10n.f3kTaskDescriptionJ,
    'K' => l10n.f3kTaskDescriptionK,
    'L' => l10n.f3kTaskDescriptionL(time(), max()),
    'M' => l10n.f3kTaskDescriptionM,
    'N' => l10n.f3kTaskDescriptionN,
    _ => '',
  };
}

/// "10:00", "10:00 · 4:00 each", "10:00 · up to 9:59" or "3 launches": the
/// working time, and what a variant changes. Task C has launches instead.
String taskTime(AppLocalizations l10n, F3kTask task) {
  if (task.launches case final launches?) {
    return l10n.taskLaunches('$launches');
  }
  final time = _clock(task.definition.workingTimeSeconds!);
  return switch (task.letter) {
    'B' => '$time · ${l10n.taskEach(_clock(task.attemptMaxSeconds!.first))}',
    'L' => '$time · ${l10n.taskUpTo(_clock(task.attemptMaxSeconds!.first))}',
    _ => time,
  };
}

/// [taskTime] with what the time is, for screen readers.
String taskTimeSpoken(AppLocalizations l10n, F3kTask task) =>
    task.launches == null
    ? l10n.taskWorkingTime(taskTime(l10n, task))
    : taskTime(l10n, task);

/// The choices of a task: "Working time 10:00 or 7:00", "3, 4 or 5 launches".
String taskTimeChoices(AppLocalizations l10n, List<F3kTask> variants) {
  String or(Iterable<String> items) => _joined(items.toList(), l10n.taskListOr);
  return variants.first.launches == null
      ? l10n.taskWorkingTime(
          or(variants.map((t) => _clock(t.definition.workingTimeSeconds!))),
        )
      : l10n.taskLaunches(or(variants.map((t) => '${t.launches}')));
}

/// "5", "5 and 6" or "5, 6 and 7".
String roundNumbers(AppLocalizations l10n, Iterable<int> rounds) =>
    _joined([for (final round in rounds) '$round'], l10n.taskListAnd);

String _joined(List<String> items, String Function(String, String) last) =>
    items.length < 2
    ? items.join()
    : last(items.sublist(0, items.length - 1).join(', '), items.last);

/// "10:00".
String _clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
