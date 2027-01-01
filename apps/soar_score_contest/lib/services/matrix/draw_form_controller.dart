import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The text the draw form holds (the first draw, add rounds and redraw),
/// shared by the form and the page that
/// sends the draw. Values are kept as typed so a failed draw loses nothing.
class DrawFormController extends ChangeNotifier {
  DrawFormController({
    this.configuredRounds,
    this.configuredGroups,
    this.roundsSource = 'contest configuration',
    this.groupsSource = 'the New Contest wizard',
    Map<int, F3kTask> tasks = const {},
  }) : _tasks = Map.of(tasks),
       rounds = TextEditingController(text: configuredRounds?.toString()),
       groups = TextEditingController(text: configuredGroups?.toString()),
       seed = TextEditingController(),
       attempts = TextEditingController(text: '$defaultAttempts'),
       seedCount = TextEditingController(text: '$defaultSeedCount'),
       reason = TextEditingController() {
    for (final controller in [
      rounds,
      groups,
      seed,
      attempts,
      seedCount,
      reason,
    ]) {
      controller.addListener(notifyListeners);
    }
  }

  /// The server's defaults, shown so the director knows what blank means.
  static const int defaultAttempts = 50;
  static const int defaultSeedCount = 3;

  /// The task of every round the director chose or the contest has, by round
  /// number. Fewer rounds only hide the last ones, so more brings them back.
  Map<int, F3kTask> get tasks => Map.unmodifiable(_tasks);
  Map<int, F3kTask> _tasks;

  /// Sets the tasks in [changed]; other rounds keep theirs.
  void setTasks(Map<int, F3kTask> changed) {
    _tasks = {..._tasks, ...changed};
    notifyListeners();
  }

  /// Takes over what changed on the server between [before] and [after],
  /// except for the rounds the director changed here.
  void rebaseTasks(Map<int, F3kTask> before, Map<int, F3kTask> after) {
    for (final round in {...before.keys, ...after.keys}) {
      if (_tasks[round] != before[round]) {
        continue;
      }
      if (after[round] case final task?) {
        _tasks[round] = task;
      } else {
        _tasks.remove(round);
      }
    }
    notifyListeners();
  }

  /// Forgets the tasks of rounds after [rounds], once the others are saved,
  /// and makes [configured] the number of rounds the saved tasks are for.
  void tasksSaved(int rounds, {required int? configured}) {
    _tasks.removeWhere((round, _) => round > rounds);
    configuredRounds = configured;
    notifyListeners();
  }

  /// Set once the director was led to a round without a task, so that rounds
  /// without one show as errors.
  bool get showTaskErrors => _showTaskErrors;
  bool _showTaskErrors = false;
  set showTaskErrors(bool value) {
    if (_showTaskErrors != value) {
      _showTaskErrors = value;
      notifyListeners();
    }
  }

  /// What the contest configuration holds, or `null` when it holds nothing.
  int? configuredRounds;
  final int? configuredGroups;

  /// Where the defaults came from, for the note under each field.
  final String roundsSource;
  final String groupsSource;

  final TextEditingController rounds;
  final TextEditingController groups;
  final TextEditingController seed;
  final TextEditingController attempts;
  final TextEditingController seedCount;

  /// The optional reason of an add rounds or redraw request.
  final TextEditingController reason;

  /// Set once the director has asked to draw, so empty fields are errors.
  bool get submitted => _submitted;
  bool _submitted = false;
  set submitted(bool value) {
    if (_submitted != value) {
      _submitted = value;
      notifyListeners();
    }
  }

  /// Whether [text] differs from [configured] (an empty field never does).
  static bool isEdited(String text, int? configured) =>
      configured != null &&
      text.trim().isNotEmpty &&
      text.trim() != '$configured';

  bool get roundsEdited => isEdited(rounds.text, configuredRounds);
  bool get groupsEdited => isEdited(groups.text, configuredGroups);

  /// Whether the form still holds only what it was filled in with, given that
  /// [saved] are the stored tasks. Clearing a filled-in field is a change.
  bool untouched(Map<int, F3kTask> saved) =>
      rounds.text.trim() == '${configuredRounds ?? ''}' &&
      groups.text.trim() == '${configuredGroups ?? ''}' &&
      seed.text.trim().isEmpty &&
      attempts.text.trim() == '$defaultAttempts' &&
      seedCount.text.trim() == '$defaultSeedCount' &&
      reason.text.trim().isEmpty &&
      mapEquals(_tasks, saved);

  /// The optional advanced number in [controller], or `null` when blank or
  /// not a whole number (the server then uses its default).
  static int? optionalNumber(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  @override
  void dispose() {
    for (final controller in [
      rounds,
      groups,
      seed,
      attempts,
      seedCount,
      reason,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }
}
