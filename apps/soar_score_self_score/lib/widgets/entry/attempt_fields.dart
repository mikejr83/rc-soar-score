import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import '../../services/attempt_changes.dart';
import '../../services/flight_time_input.dart';
import '../../services/task_text.dart';
import '../form_host.dart';
import '../tasks/task_name_button.dart';
import '../tasks/task_sheet.dart';
import 'attempt_row.dart';
import 'task_header.dart';
import 'typing_bars.dart';

/// The attempts of a round's task as fields: one for each the task uses, with
/// what is typed in them, what is wrong and what each counts for.
///
/// Score entry and the review request are both built on it, so an attempt
/// looks and behaves the same in both.
mixin AttemptFields on F3kAttemptRules {
  EntryContext get data;
  FormHost get form;

  late final List<AttemptEntry> rows = [
    for (var i = 0; i < attemptCount; i++) _newRow(i),
  ];

  AttemptEntry _newRow(int index) {
    final row = AttemptEntry(index);
    row.focus.addListener(() => _focusChanged(row));
    return row;
  }

  /// The row being typed in.
  AttemptEntry? _active;
  bool isActive(AttemptEntry row) => row == _active;

  /// Submit was pressed, so attempts left empty before a filled one are marked.
  bool isTried = false;

  /// The task description is open. Typing goes on where it stopped when it
  /// closes, so the field being typed in has not been left.
  bool _describing = false;

  // What is typed.

  TypedAttempt read(AttemptEntry row) {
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

  List<TypedAttempt> get typed => [for (final row in rows) read(row)];

  List<double?> get times => [for (final row in rows) read(row).time];

  /// The attempts as if none were left empty before a filled one, so the score
  /// builds up in whatever order they are typed. Submit still asks for the gap
  /// to be closed.
  List<TypedAttempt> get closedUp {
    final all = typed;
    final last = all.lastIndexWhere((a) => a.time != null || a.unread != null);
    final entered = all.sublist(0, last + 1);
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

  int get enteredCount =>
      rows.where((row) => row.typed.trim().isNotEmpty).length;

  /// The raw score of what is typed, or null while something is wrong.
  double? get typedRaw => enteredCount == 0 || problemsOf(closedUp).isNotEmpty
      ? null
      : rawScoreOf(componentsOf([for (final a in closedUp) a.time]));

  /// What the times add up to, when that is over the working time.
  double? get overTotal =>
      problemsOf(closedUp)
          .where((p) => p.kind == AttemptProblemKind.total)
          .firstOrNull
          ?.total;

  /// Says that the times add up to [total], over the working time.
  String overText(AppLocalizations l10n, double total) {
    final limit = wholeClock(workingTimeSeconds!);
    return isCredited
        ? l10n.creditedOverTotal(clock(total), limit)
        : l10n.attemptsOverTotal(clock(total), limit);
  }

  bool get hasBadAttempt =>
      problemsOf(closedUp).any((p) => p.kind != AttemptProblemKind.total);

  /// Whether an attempt left empty before a filled one is marked. They can be
  /// typed in any order, so not before Submit.
  bool showsGap(AttemptEntry row) => isTried;

  /// How [row] stands against the score as entered, where that is shown.
  AttemptChange? changeOf(AttemptEntry row) => null;

  /// What the button after the last field says it does.
  String checkSays(AppLocalizations l10n) => l10n.typingCheckSays;

  /// What to say under [row]: nothing that the next key can still put right.
  AttemptProblemKind? problemShown(AttemptEntry row) {
    final kind = problemsOf(typed)
        .where((p) => p.number == row.index + 1)
        .firstOrNull
        ?.kind;
    return switch (kind) {
      AttemptProblemKind.gap => showsGap(row) ? kind : null,
      AttemptProblemKind.secondsTooHigh ||
      AttemptProblemKind.unreadable ||
      AttemptProblemKind.zeroRefused => row == _active ? null : kind,
      _ => kind,
    };
  }

  String points(num value) => value.toStringAsFixed(timeDecimals);

  /// What the field shows while it is not typed in: the time as it is read,
  /// or exactly what was typed when it is not one.
  String _shown(AttemptEntry row) => switch (read(row).time) {
    null => row.typed,
    0 => '0',
    final time => clock(time),
  };

  /// Fills the fields with [texts], as they would be typed.
  void fill(List<String> texts) {
    for (final row in rows) {
      row.typed = texts.elementAtOrNull(row.index) ?? '';
      row.controller.text = _shown(row);
    }
  }

  static const _exampleSeconds = 118.2;

  /// How to type an example time, and the time.
  (String, String) get _example => (
    FlightTimeInput.typed(_exampleSeconds, decimals: timeDecimals),
    clock(_exampleSeconds),
  );

  /// A time in words: nothing was flown, a zero, or the time itself.
  String timeText(AppLocalizations l10n, double? time) => switch (time) {
    null => l10n.attemptNotFlownLine,
    0 => '0',
    final time => clock(time),
  };

  String labelOf(AppLocalizations l10n, int index) =>
      isCredited ? l10n.creditedLabel(index + 1) : l10n.attemptLabel(index + 1);

  // Focus.

  void _focusChanged(AttemptEntry row) {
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
      form.refresh();
      reveal();
      return;
    }
    if (_describing) return;
    if (_active == row) _active = null;
    row.controller.text = _shown(row);
    _announce(row);
    form.refresh();
  }

  /// A filled field is selected when it is opened, so the next digit replaces
  /// the old time.
  void _selectAll(AttemptEntry row) => row.controller.selection = TextSelection(
    baseOffset: 0,
    extentOffset: row.controller.text.length,
  );

  void _announce(AttemptEntry row) {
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

  void goTo(int index) => rows[index].focus.requestFocus();

  void focusFirst() => goTo(0);

  void reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final active = _active;
    if (active == null) return;
    final next = rows.elementAtOrNull(active.index + 1) ?? active;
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

  TypingAid? typingAid(BuildContext context) {
    final active = _active;
    if (active == null || !form.isEditable) return null;
    final l10n = AppLocalizations.of(context);
    final over = overTotal;
    final raw = typedRaw;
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
          : l10n.typingRaw(points(raw)),
      hasError: over != null,
      nextLabel: isLast ? l10n.typingCheck : labelOf(l10n, next),
      nextSemantics: isLast
          ? checkSays(l10n)
          : l10n.typingNext(labelOf(l10n, next)),
      nextIcon: isLast ? Icons.arrow_downward : Icons.arrow_forward,
      onNext: isLast ? form.showSummary : () => goTo(next),
    );
  }

  // Fields.

  String _errorText(
    AppLocalizations l10n,
    AttemptEntry row,
    AttemptProblemKind kind,
  ) => switch (kind) {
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
    AttemptProblemKind.gap => isCredited ? l10n.creditedGap : l10n.attemptGap,
    AttemptProblemKind.total => '',
  };

  String? _rowError(AppLocalizations l10n, AttemptEntry row) {
    final problem = problemShown(row);
    return problem != null
        ? _errorText(l10n, row, problem)
        : form.isRefused(attemptField(row.index + 1))
        ? l10n.scoreFieldRefused
        : null;
  }

  AttemptLine _line(AttemptEntry row) => breakdown(times).lines[row.index];

  static bool _isCapped(AttemptLine line) =>
      line.time != null && line.most != null && line.time! > line.most!;

  String _semantics(AppLocalizations l10n, AttemptEntry row) {
    final line = _line(row);
    final time = line.time;
    final error = form.isEditable ? _rowError(l10n, row) : null;
    final said = [
      labelOf(l10n, row.index),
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
      if (changeOf(row) case (kind: AttemptChangeKind.changed, :final was))
        l10n.attemptSaysChanged(timeText(l10n, was)),
    ].join(', ');
    return error == null ? said : '$said. $error';
  }

  Widget _buildRow(
    AppLocalizations l10n,
    AttemptEntry row, {
    required bool isReadOnly,
  }) {
    final line = _line(row);
    final time = line.time;
    final error = isReadOnly ? null : _rowError(l10n, row);
    final change = changeOf(row);
    final isChanged = change?.kind == AttemptChangeKind.changed;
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
      label: labelOf(l10n, row.index),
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
      enabled: form.isEditable,
      isLast: row.index == attemptCount - 1,
      target: hasLadder ? l10n.attemptTarget(most) : null,
      caption: caption,
      captionIcon: icon,
      strongCaption: strong,
      errorText: error,
      isChanged: isChanged,
      submitted: isChanged
          ? l10n.reviewSubmittedValue(timeText(l10n, change?.was))
          : null,
      readOnlyValue: isReadOnly ? timeText(l10n, line.time) : null,
      onChanged: (text) => form.edit(() {
        row.typed = text;
        row.isFresh = false;
        form.clearRefusal(attemptField(row.index + 1));
      }),
      // The tap that opened the field has just put the cursor in it.
      onTap: () {
        if (row.isFresh) _selectAll(row);
        row.isFresh = false;
      },
      onDone: () => row.index == attemptCount - 1
          ? row.focus.unfocus()
          : goTo(row.index + 1),
    );
  }

  /// The task and, with [showRows], a field for each attempt. [isReadOnly]
  /// shows the values as text, with nothing about typing them.
  List<Widget> buildAttempts(
    BuildContext context, {
    bool showRows = true,
    bool isReadOnly = false,
  }) {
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
        showInstruction: showRows && !isReadOnly,
        onDescribe: () => _describe(context),
      ),
      if (showRows) ...[
        const SizedBox(height: 16),
        // One child of the lazy list, so that every field exists while one is
        // on screen and Submit can go to the first that is wrong.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isCredited && !isReadOnly) ...[
              Text(
                l10n.taskCreditedHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
            ],
            for (final row in rows) ...[
              if (row.index > 0) const SizedBox(height: 8),
              _buildRow(l10n, row, isReadOnly: isReadOnly),
            ],
            if (!isReadOnly) ...[
              const SizedBox(height: 12),
              Text(
                isCredited
                    ? l10n.creditedHint(digits, time)
                    : l10n.attemptsHint(digits, time, attemptCount),
                style: muted,
              ),
            ],
          ],
        ),
      ],
    ];
  }

  void disposeRows() {
    for (final row in rows) {
      row.dispose();
    }
  }
}

/// One attempt field: what was typed, apart from what the field shows.
class AttemptEntry {
  AttemptEntry(this.index);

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
