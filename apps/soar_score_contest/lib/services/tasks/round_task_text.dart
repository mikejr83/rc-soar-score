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

/// "10:00".
String _clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
