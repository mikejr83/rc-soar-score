import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../models/round_task.dart';
import '../../services/task_text.dart';
import '../../session/score_draft_store.dart';
import '../form_host.dart';
import '../status_chip.dart';
import 'attempt_fields.dart';
import 'score_entry_area.dart';
import 'score_lines.dart';

/// The attempts of a round's task: one field for each the task uses.
///
/// How many there are, what each can score and what is wrong with them comes
/// from [F3kAttemptRules], which the director's form uses too.
class AttemptsEntryArea extends ScoreEntryArea
    with F3kAttemptRules, AttemptFields {
  /// For a flight whose task this build knows
  /// (`EntryContext.formSupported`).
  AttemptsEntryArea(super.data, super.host)
    : task = data.task!.rules!,
      options = {'fractional_seconds': data.timeDecimalPlaces};

  @override
  FormHost get form => host;

  @override
  final F3kTask task;

  @override
  final Map<String, Object?> options;

  /// What the server holds, once the form only shows it.
  Map<String, Object?>? _stored;

  @override
  String get taskCode => task.code;

  @override
  bool get showsStoredScores => true;

  // Draft and score.

  @override
  void restore(ScoreDraft draft) => fill(draft.attempts);

  @override
  void showStored(Map<String, Object?> components) => _stored = components;

  @override
  ScoreDraft draft({PendingSubmission? pending}) => ScoreDraft(
    attempts: [for (final row in rows) row.typed],
    taskCode: task.code,
    pending: pending,
  );

  @override
  Map<String, Object?> get components => componentsOf(times);

  @override
  bool get isComplete => problemsOf(typed).isEmpty;

  /// Submit stays on: pressing it says what is wrong.
  @override
  bool get canSubmit => true;

  /// A round score, with the decimals the contest gives it.
  String? _roundPoints(ScoreDetails stored) =>
      switch ((stored.roundValue, data.decimalPlaces)) {
        (final value?, final decimals?) => value.toStringAsFixed(decimals),
        _ => stored.roundScore,
      };

  // Submit.

  @override
  String? refuseSubmit(AppLocalizations l10n) {
    final problem = problemsOf(typed).firstOrNull;
    if (problem == null) return null;
    isTried = true;
    if (problem.number case final number?) {
      goTo(number - 1);
      return isCredited ? l10n.creditedNotSentFix : l10n.attemptsNotSentFix;
    }
    return l10n.attemptsNotSent(overText(l10n, problem.total!));
  }

  @override
  String? zeroQuestion(AppLocalizations l10n) {
    if (rawScoreOf(components) != 0) return null;
    final pilot = data.pilotName;
    return enteredCount > 0
        ? l10n.scoreZeroAllZeros(pilot)
        : isCredited
        ? l10n.scoreZeroNoCredited(pilot)
        : l10n.scoreZeroNoAttempts(pilot);
  }

  @override
  List<Widget> buildFields(BuildContext context) =>
      buildAttempts(context, showRows: !host.isSubmitted);

  // Summary.

  @override
  List<Widget> buildSummary(BuildContext context, {ScoreDetails? stored}) =>
      host.isSubmitted ? _buildStored(context, stored) : _buildCheck(context);

  /// How what is typed adds up, worked out here.
  List<Widget> _buildCheck(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final raw = typedRaw;
    final over = overTotal;
    final missing = attemptCount - enteredCount;
    final lines = breakdown(times).lines;
    final showsError = rows.any((row) => problemShown(row) != null);
    return [
      ..._spaced([
        if (lines.any((line) => line.time != null))
          ScoreBreakdownLines([
            for (final line in lines)
              if (line.time != null && !(isCredited && line.time == 0))
                _breakdownLine(l10n, line),
          ]),
        if (over != null)
          ScoreNote(
            icon: Icons.error_outline,
            text: overText(l10n, over),
            isError: true,
          )
        else if (hasBadAttempt && showsError)
          ScoreNote(
            icon: Icons.error_outline,
            text: isCredited ? l10n.creditedFix : l10n.attemptsFix,
            isError: true,
          ),
        if (raw != null) ...[
          const Divider(height: 1),
          ScoreLine(
            label: l10n.scoreRawLabel,
            value: l10n.scorePoints(points(raw)),
          ),
          ?_limit(context, lines, raw),
        ],
        if (enteredCount == 0)
          ScoreNote(
            icon: Icons.info_outline,
            text: isCredited ? l10n.creditedNone : l10n.attemptsNone,
          )
        else if (missing > 0 && !isCredited)
          ScoreNote(
            icon: Icons.info_outline,
            text: l10n.attemptsFewer(enteredCount, attemptCount, missing),
          ),
        if (raw != null)
          Text(
            l10n.scoreWorkedOutHere,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ]),
    ];
  }

  /// What the server kept, in its own numbers.
  List<Widget> _buildStored(BuildContext context, ScoreDetails? stored) {
    final l10n = AppLocalizations.of(context);
    final counted = {
      for (final attempt in stored?.attempts ?? const <AttemptResult>[])
        attempt.number: attempt,
    };
    // An answer that lists no attempts still has the values that were sent.
    final own = breakdown(timesOf(_stored ?? components)).lines;
    final lines = [
      for (final line in own)
        stored?.attempts == null
            ? line
            : (
                number: line.number,
                time: counted[line.number]?.enteredSeconds.toDouble(),
                most: line.most,
                counted: counted[line.number]?.countedSeconds.toDouble() ?? 0,
              ),
    ];
    final raw = stored?.rawValue;
    final round = stored == null ? null : _roundPoints(stored);
    return _spaced([
      if (lines.every((line) => line.time == null)) ...[
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            label: l10n.attemptsZeroRecorded,
            icon: Icons.block,
            style: StatusChipStyle.tonal,
          ),
        ),
        Text(
          isCredited ? l10n.creditedNoneEntered : l10n.attemptsNoneEntered,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ] else
        ScoreBreakdownLines([
          for (final line in lines) _breakdownLine(l10n, line),
        ]),
      if (raw != null) ...[
        const Divider(height: 1),
        ScoreLine(
          label: l10n.scoreRawLabel,
          value: l10n.scorePoints(points(raw)),
        ),
        ?_limit(context, lines, raw),
      ],
      if (round != null) ScoreLine(label: l10n.scoreRoundLabel, value: round),
    ]);
  }

  static List<Widget> _spaced(List<Widget> children) => [
    for (final (i, child) in children.indexed) ...[
      if (i > 0) const SizedBox(height: 10),
      child,
    ],
  ];

  ({String name, String time, String points}) _breakdownLine(
    AppLocalizations l10n,
    AttemptLine line,
  ) => (
    name: labelOf(l10n, line.number - 1),
    time: switch (line.time) {
      null => l10n.attemptNotFlownLine,
      0 => l10n.attemptZeroLine,
      // The server's own count, so a stored score is never explained wrongly.
      final time when line.counted < time => l10n.attemptSaysCounts(
        clock(time),
        wholeClock(line.counted.round()),
      ),
      final time => clock(time),
    },
    points: line.time == null ? '–' : points(line.counted),
  );

  /// Says that the working time took points off, and why.
  Widget? _limit(BuildContext context, List<AttemptLine> lines, num raw) {
    final counted = AttemptsBreakdown(
      lines: lines,
      sum: lines.fold(0, (sum, l) => sum + (l.counted * 1000).round()) / 1000,
      raw: raw.toDouble(),
    );
    final working = workingTimeSeconds;
    if (working == null || !counted.isLimited) return null;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final why = isCredited
        ? l10n.creditedLimitedWhy(wholeClock(working), counted.scoring)
        : l10n.attemptsLimitedWhy(wholeClock(working), counted.scoring);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.attemptsLimited(points(counted.sum), points(raw)),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          why,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() => disposeRows();
}
