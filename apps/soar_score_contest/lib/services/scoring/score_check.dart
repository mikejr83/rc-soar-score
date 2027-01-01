import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'time_entry.dart';

/// One thing the score check found for a pilot.
class ScoreFinding {
  const ScoreFinding({
    required this.rowKey,
    required this.pilot,
    required this.field,
    required this.message,
  });

  /// The row the finding belongs to (an assignment id value).
  final String rowKey;
  final String pilot;

  /// The F5J field to jump to, such as `time_flown`.
  final String field;
  final String message;

  /// Whether it only informs: it may be right, and nothing has to be done.
  bool get isInformation => false;

  /// The message in the language of [words], where it is translated.
  String textIn(AppLocalizations words) => message;
}

/// What the check says about a flight of attempts.
enum AttemptsFindingKind {
  /// Fewer attempts than the task allows.
  fewer,

  /// A zero with no attempt entered.
  zeroNoAttempts,

  /// A poker score without a credited time.
  noCredited,
}

/// Information about the attempts of a pilot. It never blocks anything.
class AttemptsFinding extends ScoreFinding {
  AttemptsFinding({
    required this.kind,
    required this.entered,
    required this.of,
    required super.rowKey,
    required super.pilot,
    required super.field,
  }) : super(message: _text(AppLocalizationsEn(), kind, entered, of));

  final AttemptsFindingKind kind;

  /// How many attempts are entered, [of] the ones the task allows.
  final int entered;
  final int of;

  @override
  bool get isInformation => true;

  @override
  String textIn(AppLocalizations words) => _text(words, kind, entered, of);

  static String _text(
    AppLocalizations words,
    AttemptsFindingKind kind,
    int entered,
    int of,
  ) => switch (kind) {
    AttemptsFindingKind.fewer => words.scoreCheckFewerAttempts(entered, of),
    AttemptsFindingKind.zeroNoAttempts => words.scoreCheckZeroNoAttempts,
    AttemptsFindingKind.noCredited => words.scoreCheckNoCredited,
  };
}

/// The result of a Score check. Reads the values only; nothing is changed.
class ScoreCheckResult {
  const ScoreCheckResult({required this.checked, required this.findings});

  /// How many pilots were looked at.
  final int checked;
  final List<ScoreFinding> findings;

  bool get isClean => findings.isEmpty;

  /// How many findings only inform, and how many ask for something.
  int get information => findings.where((f) => f.isInformation).length;
  int get toResolve => findings.length - information;

  /// The findings of [rowKey], for the row's marker.
  Iterable<ScoreFinding> of(String rowKey) =>
      findings.where((f) => f.rowKey == rowKey);
}

/// What the check looks at for one pilot.
class CheckInput {
  const CheckInput({
    required this.rowKey,
    required this.pilot,
    required this.components,
    required this.entered,
  });

  final String rowKey;
  final String pilot;
  final Map<String, Object?> components;

  /// Whether the row has a saved score or typed values.
  final bool entered;
}

/// Looks for missing entries and values outside the expected range. The
/// ranges are the placeholders of the design (2:00 or more, 50 to 250 m)
/// until the configuration supplies them.
ScoreCheckResult runScoreCheck(
  Iterable<CheckInput> inputs, {
  double minSeconds = 120,
  int minHeight = 50,
  int maxHeight = 250,
}) {
  final findings = <ScoreFinding>[];
  var count = 0;
  for (final input in inputs) {
    count++;
    if (!input.entered) {
      findings.add(
        ScoreFinding(
          rowKey: input.rowKey,
          pilot: input.pilot,
          field: 'time_flown',
          message: 'Nothing entered yet.',
        ),
      );
      continue;
    }
    final c = input.components;
    final zeroed =
        c['motor_restart'] == true ||
        c['out_of_bounds'] == true ||
        c['no_altitude_recorded'] == true ||
        c['overflight_gt_one_min'] == true ||
        c['overflight_gt_30s'] == true ||
        c['limiter_invalid'] == true;
    if (zeroed) continue;
    final time = c['time_flown'];
    if (time is num && time < minSeconds) {
      findings.add(
        ScoreFinding(
          rowKey: input.rowKey,
          pilot: input.pilot,
          field: 'time_flown',
          message:
              '${TimeEntry.clock(time)} is under '
              '${TimeEntry.clock(minSeconds)}. Is it right?',
        ),
      );
    }
    final height = c['launch_height'];
    if (height is num && (height < minHeight || height > maxHeight)) {
      findings.add(
        ScoreFinding(
          rowKey: input.rowKey,
          pilot: input.pilot,
          field: 'launch_height',
          message:
              '${height.toInt()} m is outside $minHeight to $maxHeight m. '
              'Is it right?',
        ),
      );
    }
  }
  return ScoreCheckResult(checked: count, findings: findings);
}
