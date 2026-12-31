import '../../enums/score_field_type.dart';
import '../task/task_definition.dart';
import 'f3k_task.dart';

/// Fewest pilots in an F3K group (F3K.9.1).
const int f3kMinimumGroupSize = 5;

/// The most rounds an F3K contest can have tasks for.
const int f3kMaximumRounds = 50;

/// The recommended size of a new group drawn for a re-flight.
const int f3kReFlightGroupSize = 4;

/// The 20 F3K task codes (ADR 0009). A code and its meaning never change
/// within a rules version.
///
/// Plain data: reading it needs no scoring profile.
final List<F3kTask> f3kTaskCatalogue = List.unmodifiable([
  _task('A10', F3kSelection.last, 1, max: [300], workingTime: 600),
  _task('A7', F3kSelection.last, 1, max: [300], workingTime: 420),
  _task('B10', F3kSelection.last, 2, max: [240, 240], workingTime: 600),
  _task('B7', F3kSelection.last, 2, max: [180, 180], workingTime: 420),
  _task(
    'C3',
    F3kSelection.all,
    3,
    max: [180, 180, 180],
    workingTime: null,
    launches: 3,
  ),
  _task(
    'C4',
    F3kSelection.all,
    4,
    max: [180, 180, 180, 180],
    workingTime: null,
    launches: 4,
  ),
  _task(
    'C5',
    F3kSelection.all,
    5,
    max: [180, 180, 180, 180, 180],
    workingTime: null,
    launches: 5,
  ),
  _task('D', F3kSelection.all, 2, max: [300, 300], workingTime: 600),
  _task('E10', F3kSelection.targets, 3, max: null, workingTime: 600),
  _task('E15', F3kSelection.targets, 3, max: null, workingTime: 900),
  _task('F', F3kSelection.longest, 3, max: [180, 180, 180], workingTime: 600),
  _task(
    'G',
    F3kSelection.longest,
    5,
    max: [120, 120, 120, 120, 120],
    workingTime: 600,
  ),
  _task(
    'H',
    F3kSelection.longest,
    4,
    max: [240, 180, 120, 60],
    workingTime: 600,
  ),
  _task('I', F3kSelection.longest, 3, max: [200, 200, 200], workingTime: 600),
  _task('J', F3kSelection.last, 3, max: [180, 180, 180], workingTime: 600),
  _task(
    'K',
    F3kSelection.all,
    5,
    max: [60, 90, 120, 150, 180],
    workingTime: 600,
  ),
  _task('L10', F3kSelection.all, 1, max: [599], workingTime: 600),
  _task('L7', F3kSelection.all, 1, max: [419], workingTime: 420),
  _task('M', F3kSelection.all, 3, max: [180, 300, 420], workingTime: 900),
  _task('N', F3kSelection.longest, 1, max: [599], workingTime: 600),
]);

final Map<String, F3kTask> _byCode = {
  for (final task in f3kTaskCatalogue) task.code: task,
};

/// The task stored as [code], or null when the catalogue has no such code.
F3kTask? f3kTaskForCode(String code) => _byCode[code];

const Map<String, String> _letterNames = {
  'A': 'Last flight',
  'B': 'Last two flights',
  'C': 'All up, last down',
  'D': 'Two flights',
  'E': 'Poker',
  'F': 'Three longest of six',
  'G': 'Five longest flights',
  'H': 'One, two, three, four',
  'I': 'Three longest flights',
  'J': 'Last three flights',
  'K': 'Big Ladder',
  'L': 'One flight',
  'M': 'Huge Ladder',
  'N': 'Best flight',
};

F3kTask _task(
  String code,
  F3kSelection selection,
  int attemptCount, {
  required List<int>? max,
  required int? workingTime,
  int? launches,
}) {
  final letter = code.substring(0, 1);
  return F3kTask(
    definition: TaskDefinition(
      code: code,
      name: '$letter: ${_letterNames[letter]}',
      workingTimeSeconds: workingTime,
      scoreFields: [
        for (var i = 1; i <= attemptCount; i++)
          TaskScoreField(
            key: 'attempt_${i}_time',
            name: 'Attempt $i',
            type: ScoreFieldType.time,
            precision: 1,
            unit: 'seconds',
          ),
      ],
      minimumGroupSize: f3kMinimumGroupSize,
    ),
    letter: letter,
    variant: int.tryParse(code.substring(1)),
    selection: selection,
    attemptCount: attemptCount,
    attemptMaxSeconds: max,
    launches: launches,
  );
}
