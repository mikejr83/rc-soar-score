import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../models/round_task.dart';
import '../../services/flight_time_input.dart';
import '../../services/task_text.dart';
import '../../session/score_draft_store.dart';
import '../status_chip.dart';
import '../tasks/task_name_button.dart';
import '../tasks/task_sheet.dart';
import 'attempt_row.dart';
import 'score_entry_area.dart';
import 'task_header.dart';
import 'typing_bars.dart';

/// The attempts of a round's task: one field for each the task uses.
///
/// How many there are, what each can score and what is wrong with them comes
/// from [F3kAttemptRules], which the director's form uses too.
class AttemptsEntryArea extends ScoreEntryArea with F3kAttemptRules {
  /// For a flight whose task this build knows
  /// (`EntryContext.formSupported`).
  AttemptsEntryArea(super.data, super.host)
    : task = data.task!.rules!,
      options = {'fractional_seconds': data.timeDecimalPlaces} {
    for (final row in _rows) {
      row.focus.addListener(() => _focusChanged(row));
    }
  }

  @override
  final F3kTask task;

  @override
  final Map<String, Object?> options;

  late final List<_Row> _rows = [
    for (var i = 0; i < attemptCount; i++) _Row(i),
  ];

  /// The row being typed in.
  _Row? _active;

  /// Submit was pressed, so attempts left empty before a filled one are marked.
  bool _tried = false;

  /// The task description is open. Typing goes on where it stopped when it
  /// closes, so the field being typed in has not been left.
  bool _describing = false;

  /// What the server holds, once the form only shows it.
  Map<String, Object?>? _stored;

  @override
  String get taskCode => task.code;

  @override
  bool get showsStoredScores => true;

  // Draft and score.

  @override
  void restore(ScoreDraft draft) {
    for (final row in _rows) {
      row.typed = draft.attempts.elementAtOrNull(row.index) ?? '';
      row.controller.text = _shown(row);
    }
  }

  @override
  void showStored(Map<String, Object?> components) => _stored = components;

  @override
  ScoreDraft draft({PendingSubmission? pending}) => ScoreDraft(
    attempts: [for (final row in _rows) row.typed],
    taskCode: task.code,
    pending: pending,
  );

  @override
  Map<String, Object?> get components => componentsOf(_times);

  @override
  bool get isComplete => problemsOf(_typed).isEmpty;

  /// Submit stays on: pressing it says what is wrong.
  @override
  bool get canSubmit => true;

  // What is typed.

  TypedAttempt _read(_Row row) {
    // A separator without its decimal yet is a time on its way.
    final text = row.typed.trim().replaceFirst(RegExp(r'[.,]$'), '');
    final input = FlightTimeInput.parse(text, decimals: timeDecimals);
    return (
      time: input.seconds,
      unread: text.isEmpty && row.typed.trim().isNotEmpty
          ? AttemptProblemKind.unreadable
          : input.problem,
    );
  }

  List<TypedAttempt> get _typed => [for (final row in _rows) _read(row)];

  List<double?> get _times => [for (final row in _rows) _read(row).time];

  /// The attempts as if none were left empty before a filled one, so the score
  /// builds up in whatever order they are typed. Submit still asks for the gap
  /// to be closed.
  List<TypedAttempt> get _closedUp {
    final typed = _typed;
    final last = typed.lastIndexWhere(
      (a) => a.time != null || a.unread != null,
    );
    final entered = typed.sublist(0, last + 1);
    bool isEmpty(TypedAttempt a) => a.time == null && a.unread == null;
    return isCredited
        ? [
            for (final attempt in entered)
              if (!isEmpty(attempt)) attempt,
          ]
        : [
            for (final attempt in entered)
              isEmpty(attempt) ? (time: 0, unread: null) : attempt,
          ];
  }

  int get _enteredCount =>
      _rows.where((row) => row.typed.trim().isNotEmpty).length;

  /// The raw score of what is typed, or null while something is wrong.
  double? get _raw => _enteredCount == 0 || problemsOf(_closedUp).isNotEmpty
      ? null
      : rawScoreOf(componentsOf([for (final a in _closedUp) a.time]));

  /// What the times add up to, when that is over the working time.
  double? get _overTotal =>
      problemsOf(_closedUp)
          .where((p) => p.kind == AttemptProblemKind.total)
          .firstOrNull
          ?.total;

  bool get _hasBadAttempt =>
      problemsOf(_closedUp).any((p) => p.kind != AttemptProblemKind.total);

  /// What to say under [row]: nothing that the next key can still put right.
  AttemptProblemKind? _problemShown(_Row row) {
    final kind = problemsOf(_typed)
        .where((p) => p.number == row.index + 1)
        .firstOrNull
        ?.kind;
    return switch (kind) {
      AttemptProblemKind.gap => _tried ? kind : null,
      AttemptProblemKind.secondsTooHigh ||
      AttemptProblemKind.unreadable ||
      AttemptProblemKind.zeroRefused => row == _active ? null : kind,
      _ => kind,
    };
  }

  String _points(num value) => value.toStringAsFixed(timeDecimals);

  /// A round score, with the decimals the contest gives it.
  String? _roundPoints(ScoreDetails stored) =>
      switch ((stored.roundValue, data.decimalPlaces)) {
        (final value?, final decimals?) => value.toStringAsFixed(decimals),
        _ => stored.roundScore,
      };

  /// What the field shows while it is not typed in: the time as it is read,
  /// or exactly what was typed when it is not one.
  String _shown(_Row row) => switch (_read(row).time) {
    null => row.typed,
    0 => '0',
    final time => clock(time),
  };

  static const _exampleSeconds = 118.2;

  /// How to type an example time, and the time.
  (String, String) get _example => (
    FlightTimeInput.typed(_exampleSeconds, decimals: timeDecimals),
    clock(_exampleSeconds),
  );

  String _label(AppLocalizations l10n, int index) =>
      isCredited ? l10n.creditedLabel(index + 1) : l10n.attemptLabel(index + 1);

  // Focus.

  void _focusChanged(_Row row) {
    if (row.focus.hasFocus) {
      _active = row;
      if (row.returning case final selection?) {
        // Back from the description: nothing changed.
        row.returning = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (row.focus.hasFocus) row.controller.selection = selection;
        });
      } else {
        row.controller.text = row.typed;
        _selectAll(row);
        row.isFresh = true;
      }
      host.refresh();
      reveal();
      return;
    }
    if (_describing) return;
    if (_active == row) _active = null;
    row.controller.text = _shown(row);
    _announce(row);
    host.refresh();
  }

  /// A filled field is selected when it is opened, so the next digit replaces
  /// the old time.
  void _selectAll(_Row row) => row.controller.selection = TextSelection(
    baseOffset: 0,
    extentOffset: row.controller.text.length,
  );

  void _announce(_Row row) {
    final context = row.key.currentContext;
    if (context == null || row.typed.trim().isEmpty) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _semantics(AppLocalizations.of(context), row),
        Directionality.of(context),
      ),
    );
  }

  void _goTo(int index) => _rows[index].focus.requestFocus();

  @override
  void focusFirst() => _goTo(0);

  @override
  void reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final active = _active;
    if (active == null) return;
    final next = _rows.elementAtOrNull(active.index + 1) ?? active;
    for (final (row, policy) in [
      (next, ScrollPositionAlignmentPolicy.keepVisibleAtEnd),
      (active, ScrollPositionAlignmentPolicy.keepVisibleAtStart),
    ]) {
      if (row.key.currentContext case final context?) {
        Scrollable.ensureVisible(context, alignmentPolicy: policy);
      }
    }
  });

  Future<void> _describe(BuildContext context) async {
    final active = _active;
    _describing = true;
    active?.returning = active.controller.selection;
    await showTaskSheet(context, task);
    _describing = false;
    if (active == null || active.isDisposed) return;
    if (!active.focus.hasFocus) active.focus.requestFocus();
  }

  @override
  TypingAid? typingAid(BuildContext context) {
    final active = _active;
    if (active == null || !host.isEditable) return null;
    final l10n = AppLocalizations.of(context);
    final over = _overTotal;
    final raw = _raw;
    final next = active.index + 1;
    final isLast = next == attemptCount;
    return TypingAid(
      instruction: taskInstruction(l10n, task),
      about: TaskNameButton(
        task: data.task!,
        short: true,
        onPressed: () => _describe(context),
      ),
      status: over != null
          ? l10n.typingOver(clock(over), wholeClock(workingTimeSeconds!))
          : raw == null
          ? l10n.typingRawNone
          : l10n.typingRaw(_points(raw)),
      hasError: over != null,
      nextLabel: isLast ? l10n.typingCheck : _label(l10n, next),
      nextSemantics: isLast
          ? l10n.typingCheckSays
          : l10n.typingNext(_label(l10n, next)),
      nextIcon: isLast ? Icons.arrow_downward : Icons.arrow_forward,
      onNext: isLast ? host.showSummary : () => _goTo(next),
    );
  }

  // Submit.

  String _overText(AppLocalizations l10n, double total) {
    final limit = wholeClock(workingTimeSeconds!);
    return isCredited
        ? l10n.creditedOverTotal(clock(total), limit)
        : l10n.attemptsOverTotal(clock(total), limit);
  }

  @override
  String? refuseSubmit(AppLocalizations l10n) {
    final problem = problemsOf(_typed).firstOrNull;
    if (problem == null) return null;
    _tried = true;
    if (problem.number case final number?) {
      _goTo(number - 1);
      return isCredited ? l10n.creditedNotSentFix : l10n.attemptsNotSentFix;
    }
    return l10n.attemptsNotSent(_overText(l10n, problem.total!));
  }

  @override
  String? zeroQuestion(AppLocalizations l10n) {
    if (rawScoreOf(components) != 0) return null;
    final pilot = data.pilotName;
    return _enteredCount > 0
        ? l10n.scoreZeroAllZeros(pilot)
        : isCredited
        ? l10n.scoreZeroNoCredited(pilot)
        : l10n.scoreZeroNoAttempts(pilot);
  }

  // Fields.

  String _errorText(AppLocalizations l10n, _Row row, AttemptProblemKind kind) =>
      switch (kind) {
        AttemptProblemKind.unreadable => l10n.attemptUnreadable(
          _example.$1,
          _example.$2,
        ),
        AttemptProblemKind.secondsTooHigh || AttemptProblemKind.tooPrecise =>
          FlightTimeInput.parse(row.typed, decimals: timeDecimals).error ?? '',
        AttemptProblemKind.zeroRefused => l10n.creditedZeroRefused,
        AttemptProblemKind.tooLong =>
          workingTimeSeconds == null
              ? l10n.attemptTooLongLaunch(wholeClock(longestSeconds))
              : l10n.attemptTooLong(wholeClock(longestSeconds)),
        AttemptProblemKind.gap =>
          isCredited ? l10n.creditedGap : l10n.attemptGap,
        AttemptProblemKind.total => '',
      };

  String? _rowError(AppLocalizations l10n, _Row row) {
    final problem = _problemShown(row);
    return problem != null
        ? _errorText(l10n, row, problem)
        : host.isRefused(attemptField(row.index + 1))
        ? l10n.scoreFieldRefused
        : null;
  }

  AttemptLine _line(_Row row) => breakdown(_times).lines[row.index];

  static bool _isCapped(AttemptLine line) =>
      line.time != null && line.most != null && line.time! > line.most!;

  String _semantics(AppLocalizations l10n, _Row row) {
    final line = _line(row);
    final time = line.time;
    final error = _rowError(l10n, row);
    final said = [
      _label(l10n, row.index),
      if (hasLadder) l10n.attemptTarget(wholeClock(line.most!)),
      if (row.typed.trim().isEmpty)
        isCredited ? l10n.attemptSaysEmpty : l10n.attemptSaysNotFlown
      else if (time == 0)
        l10n.attemptSaysZero
      else if (time != null)
        _isCapped(line)
            ? l10n.attemptSaysCounts(clock(time), wholeClock(line.most!))
            : clock(time),
      if (matchesByLength && time != null && time > 0)
        l10n.attemptSaysMatched(wholeClock(line.most!)),
    ].join(', ');
    return error == null ? said : '$said. $error';
  }

  Widget _buildRow(AppLocalizations l10n, _Row row) {
    final line = _line(row);
    final time = line.time;
    final error = _rowError(l10n, row);
    final isActive = row == _active;
    final most = line.most == null ? '' : wholeClock(line.most!);
    final capped = _isCapped(line);
    final (String? caption, IconData? icon, bool strong) = switch (time) {
      _ when error != null => (null, null, false),
      null => (null, null, false),
      0 =>
        isCredited
            ? (null, null, false)
            : (l10n.attemptScoredZero, Icons.block, true),
      _ when isActive => (
        capped
            ? l10n.attemptReadsCounts(clock(time), most)
            : l10n.attemptReads(clock(time)),
        null,
        true,
      ),
      _ when matchesByLength => (
        capped ? l10n.attemptMatchedCounts(most) : l10n.attemptMatched(most),
        capped ? Icons.arrow_downward : null,
        false,
      ),
      _ when capped => (l10n.attemptCounts(most), Icons.arrow_downward, false),
      _ => (null, null, false),
    };
    return AttemptRow(
      key: row.key,
      label: _label(l10n, row.index),
      semanticsLabel: _semantics(l10n, row),
      controller: row.controller,
      focusNode: row.focus,
      state: isActive
          ? AttemptRowState.typing
          : row.typed.trim().isEmpty
          ? AttemptRowState.empty
          : time == 0 && error == null
          ? AttemptRowState.zero
          : AttemptRowState.filled,
      allowDecimal: timeDecimals > 0,
      enabled: host.isEditable,
      isLast: row.index == attemptCount - 1,
      target: hasLadder ? l10n.attemptTarget(most) : null,
      caption: caption,
      captionIcon: icon,
      strongCaption: strong,
      errorText: error,
      onChanged: (text) => host.edit(() {
        row.typed = text;
        row.isFresh = false;
        host.clearRefusal(attemptField(row.index + 1));
      }),
      // The tap that opened the field has just put the cursor in it.
      onTap: () {
        if (row.isFresh) _selectAll(row);
        row.isFresh = false;
      },
      onDone: () => row.index == attemptCount - 1
          ? row.focus.unfocus()
          : _goTo(row.index + 1),
    );
  }

  @override
  List<Widget> buildFields(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final (digits, time) = _example;
    return [
      TaskHeader(
        task: data.task!,
        showInstruction: !host.isSubmitted,
        onDescribe: () => _describe(context),
      ),
      if (!host.isSubmitted) ...[
        const SizedBox(height: 16),
        // One child of the lazy list, so that every field exists while one is
        // on screen and Submit can go to the first that is wrong.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isCredited) ...[
              Text(
                l10n.taskCreditedHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
            ],
            for (final row in _rows) ...[
              if (row.index > 0) const SizedBox(height: 8),
              _buildRow(l10n, row),
            ],
            const SizedBox(height: 12),
            Text(
              isCredited
                  ? l10n.creditedHint(digits, time)
                  : l10n.attemptsHint(digits, time, attemptCount),
              style: muted,
            ),
          ],
        ),
      ],
    ];
  }

  // Summary.

  @override
  List<Widget> buildSummary(BuildContext context, {ScoreDetails? stored}) =>
      host.isSubmitted ? _buildStored(context, stored) : _buildCheck(context);

  /// How what is typed adds up, worked out here.
  List<Widget> _buildCheck(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final raw = _raw;
    final over = _overTotal;
    final missing = attemptCount - _enteredCount;
    final lines = breakdown(_times).lines;
    final showsError = _rows.any((row) => _problemShown(row) != null);
    return [
      ..._spaced([
        if (lines.any((line) => line.time != null))
          _BreakdownLines([
            for (final line in lines)
              if (line.time != null && !(isCredited && line.time == 0))
                _breakdownLine(l10n, line),
          ]),
        if (over != null)
          _IconLine(
            icon: Icons.error_outline,
            text: _overText(l10n, over),
            isError: true,
          )
        else if (_hasBadAttempt && showsError)
          _IconLine(
            icon: Icons.error_outline,
            text: isCredited ? l10n.creditedFix : l10n.attemptsFix,
            isError: true,
          ),
        if (raw != null) ...[
          const Divider(height: 1),
          _ScoreLine(
            label: l10n.scoreRawLabel,
            value: l10n.scorePoints(_points(raw)),
          ),
          ?_limit(context, lines, raw),
        ],
        if (_enteredCount == 0)
          _IconLine(
            icon: Icons.info_outline,
            text: isCredited ? l10n.creditedNone : l10n.attemptsNone,
          )
        else if (missing > 0 && !isCredited)
          _IconLine(
            icon: Icons.info_outline,
            text: l10n.attemptsFewer(_enteredCount, attemptCount, missing),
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
        _BreakdownLines([for (final line in lines) _breakdownLine(l10n, line)]),
      if (raw != null) ...[
        const Divider(height: 1),
        _ScoreLine(
          label: l10n.scoreRawLabel,
          value: l10n.scorePoints(_points(raw)),
        ),
        ?_limit(context, lines, raw),
      ],
      if (round != null) _ScoreLine(label: l10n.scoreRoundLabel, value: round),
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
    name: _label(l10n, line.number - 1),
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
    points: line.time == null ? '–' : _points(line.counted),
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
          l10n.attemptsLimited(_points(counted.sum), _points(raw)),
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
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
  }
}

/// One attempt field: what was typed, apart from what the field shows.
class _Row {
  _Row(this.index);

  /// From 0.
  final int index;
  final key = GlobalKey();
  final controller = TextEditingController();
  final focus = FocusNode();

  /// Exactly what was typed. The field shows the time it reads as once it is
  /// left.
  String typed = '';

  /// The field was just opened and its text is still selected.
  bool isFresh = false;

  /// The selection to put back after the task description closes.
  TextSelection? returning;
  bool isDisposed = false;

  void dispose() {
    isDisposed = true;
    controller.dispose();
    focus.dispose();
  }
}

/// How a score adds up: a name, a time and its points on each line.
class _BreakdownLines extends StatelessWidget {
  const _BreakdownLines(this.lines);

  final List<({String name, String time, String points})> lines;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.4,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(String text, {bool isEnd = false}) => Padding(
      padding: EdgeInsets.only(top: 2, bottom: 2, right: isEnd ? 0 : 10),
      child: Text(
        text,
        style: style,
        textAlign: isEnd ? TextAlign.end : TextAlign.start,
      ),
    );
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      children: [
        for (final line in lines)
          TableRow(
            children: [
              cell(line.name),
              cell(line.time),
              cell(line.points, isEnd: true),
            ],
          ),
      ],
    );
  }
}

/// A score, large, with its name.
class _ScoreLine extends StatelessWidget {
  const _ScoreLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // At large text the value goes under its name.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    this.isError = false,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: isError ? scheme.error : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.4,
              fontWeight: isError ? FontWeight.w600 : null,
              color: isError ? scheme.error : scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
