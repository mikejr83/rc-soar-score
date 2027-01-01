import 'package:flutter/services.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/attempts_draft.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/score_entry_draft.dart';
import '../../../services/scoring/time_entry.dart';
import '../focus_step.dart';
import '../score_grid_columns.dart';
import 'attempts_comparison.dart';
import 'attempts_sum_table.dart';
import 'penalty_guidance.dart';
import 'score_entry_fields.dart';

/// The attempts of a round's task, on a line of their own under the pilot:
/// one field for each attempt the task uses, whether that is one or five.
///
/// Enter moves through them and saves after the last. On an empty attempt
/// after a filled one the first Enter asks and the second saves, so an attempt
/// is not skipped by accident; on an empty first attempt it opens the zero
/// confirmation.
class AttemptsEntryFields extends ScoreEntryFields {
  AttemptsEntryFields(this.area, ScoreEntryDraft draft, super.host)
    : draft = draft as AttemptsDraft {
    for (var i = 0; i < area.attemptCount; i++) {
      _controllers.add(TextEditingController());
      _nodes.add(FocusNode()..addListener(() => _onFocus(i)));
    }
    sync();
  }

  AttemptsEntryArea area;
  AttemptsDraft draft;

  final _controllers = <TextEditingController>[];
  final _nodes = <FocusNode>[];
  bool _disposed = false;

  /// The empty attempt where Enter was pressed once, or null.
  int? _askedNotFlown;

  /// Whether the director was asked to confirm a zero.
  bool _askedZero = false;

  static const double fieldWidth = 136;
  static const double _gap = 12;

  @override
  bool update(ScoreEntryArea area, ScoreEntryDraft draft) {
    if (area != this.area || draft is! AttemptsDraft) return false;
    if (!identical(draft, this.draft)) {
      this.draft = draft;
      _askedNotFlown = null;
      _askedZero = false;
      sync();
    }
    return true;
  }

  @override
  void sync() {
    for (final (i, text) in draft.texts.indexed) {
      if (_controllers[i].text != text) _controllers[i].text = text;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
  }

  /// Leaving a field shows a valid time as the contest writes it.
  void _onFocus(int index) {
    if (_disposed) return;
    if (!_nodes[index].hasFocus) {
      if (_askedNotFlown == index) _askedNotFlown = null;
      final time = draft.times[index];
      if (time != null) {
        final shown = time == 0 ? '0' : area.clock(time);
        if (shown != draft.texts[index]) draft.setAttempt(index, shown);
      }
    }
    host.rebuild();
  }

  void _onChanged(int index, String text) {
    _askedNotFlown = null;
    _askedZero = false;
    draft.setAttempt(index, text);
  }

  @override
  void focusFirst() => _nodes.first.requestFocus();

  @override
  void focusField(String field) {
    for (var i = 0; i < _nodes.length; i++) {
      if (attemptField(i + 1) == field) return _nodes[i].requestFocus();
    }
    _nodes.first.requestFocus();
  }

  void _onEnter(int index) {
    if (draft.problemAt(index) != null) return;
    final empty = draft.texts[index].trim().isEmpty;
    if (!empty && index < area.attemptCount - 1) {
      _nodes[index + 1].requestFocus();
      return;
    }
    final problem = draft.fieldProblems.firstOrNull;
    if (problem != null) {
      if (problem.number case final number?) _nodes[number - 1].requestFocus();
      return;
    }
    if (draft.needsZeroConfirmation && !host.isSavedAsTyped) {
      if (_askedZero && !draft.zeroConfirmed) draft.confirmZero();
      if (!draft.zeroConfirmed) return askZero();
    } else if (empty && !host.isSavedAsTyped && _askedNotFlown != index) {
      _askedNotFlown = index;
      return host.rebuild();
    }
    _askedNotFlown = null;
    host.submit();
  }

  @override
  bool get zeroAsked => _askedZero || draft.zeroConfirmed;

  @override
  void askZero() {
    _askedZero = true;
    host.rebuild();
  }

  // The line of fields.

  @override
  bool get hasOwnLine => true;

  @override
  List<ScoreEntryCell> cells(
    BuildContext context,
    MediumColumns medium, {
    required bool labels,
    required bool editable,
  }) => const [];

  @override
  Widget line(
    BuildContext context, {
    required bool labels,
    required bool editable,
  }) {
    final theme = Theme.of(context);
    final sum = area.breakdown(draft.times);
    final rowProblem = editable ? draft.rowProblem : null;
    final grid = host.mode == ScoreGridMode.compact;
    return LayoutBuilder(
      builder: (context, box) {
        // On a phone the fields share the width, two or three to a line.
        final columns = ((box.maxWidth + _gap) / (110 + _gap)).floor().clamp(
          1,
          3,
        );
        final width = grid
            ? (box.maxWidth - _gap * (columns - 1)) / columns
            : fieldWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: _gap,
              runSpacing: 6,
              children: [
                for (final line in sum.lines)
                  SizedBox(
                    width: width,
                    child: _attempt(context, line, labels, editable),
                  ),
              ],
            ),
            if (rowProblem != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    key: ValueKey(host.keyOf('attempts-total')),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error,
                        size: 18,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          rowProblem.textIn(AppLocalizations.of(context)),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _attempt(
    BuildContext context,
    AttemptLine line,
    bool labels,
    bool editable,
  ) {
    final words = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final i = line.number - 1;
    final time = line.time;
    final empty = draft.texts[i].trim().isEmpty;
    // A mistake shows on a closed field too; an empty one just stays empty.
    final problem = draft.problemAt(i);
    final zero = time == 0 && problem == null;
    final typing = _nodes[i].hasFocus;
    final last = line.number == area.attemptCount;
    final (title, unit) = attemptHeading(words, area, i);
    final note = _note(words, line, problem, typing);
    final spoken = words.scoreAttemptSemantics(
      title,
      host.pilotName,
      problem != null
          ? problem.textIn(words)
          : empty
          ? words.scoreAttemptSemEmpty
          : zero
          ? words.scoreAttemptSemZero
          : time != null && line.counted < time
          ? '${area.clock(time)}, '
                '${words.scoreAttemptCounts(TimeEntry.clock(line.counted))}'
          : area.clock(time!),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labels)
          ExcludeSemantics(
            child: scoreCellLabel(context, '$title · $unit', true),
          ),
        Semantics(
          label: spoken,
          child: field(
            context,
            key: ValueKey(host.keyOf('attempt-${line.number}')),
            controller: _controllers[i],
            node: _nodes[i],
            enabled: editable,
            type: const TextInputType.numberWithOptions(decimal: true),
            formatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,:]')),
            ],
            onChanged: (text) => _onChanged(i, text),
            onSubmitted: (_) => _onEnter(i),
            keepsFocus: true,
            large: true,
            hint: typing ? null : '–',
            fill: zero ? scheme.surfaceContainerHigh : null,
            bold: zero,
            invalid: problem != null,
            order: line.number.toDouble(),
            badge: last ? '${line.number}↵ ✓' : '${line.number}↵',
          ),
        ),
        ExcludeSemantics(
          child: caption(
            context,
            note?.text,
            error: problem != null,
            icon: note?.icon,
            minHeight: 20,
          ),
        ),
      ],
    );
  }

  /// What a field says under it.
  ({String text, IconData? icon})? _note(
    AppLocalizations words,
    AttemptLine line,
    AttemptProblem? problem,
    bool typing,
  ) {
    if (_askedNotFlown == line.number - 1) {
      return (
        text: words.scoreAttemptNotFlownAsk(draft.filled),
        icon: Icons.keyboard_return,
      );
    }
    if (problem != null) return (text: problem.textIn(words), icon: null);
    final time = line.time;
    if (time == null) return null;
    if (time == 0) {
      return (text: words.scoreAttemptScoredZero, icon: Icons.block);
    }
    final capped = line.counted < time;
    final counted = TimeEntry.clock(line.counted);
    if (typing) {
      final read = area.clock(time);
      return (
        text: capped
            ? words.scoreAttemptReadsCounts(read, counted)
            : words.scoreAttemptReads(read),
        icon: Icons.visibility_outlined,
      );
    }
    if (area.matchesByLength) {
      final target = TimeEntry.clock(line.most!);
      return (
        text: capped
            ? words.scoreAttemptMatchedCounts(target, counted)
            : words.scoreAttemptMatched(target),
        icon: Icons.link,
      );
    }
    return capped
        ? (text: words.scoreAttemptCounts(counted), icon: Icons.south)
        : null;
  }

  // What the frame shows about the attempts.

  @override
  String? rawNote(AppLocalizations words, {required bool dirty}) {
    if (area.previewOf(draft) == null) return null;
    final sum = area.breakdown(draft.times);
    if (sum.isLimited) return words.scoreRawFrom(sum.sum.toStringAsFixed(1));
    return dirty ? words.scoreNotSavedNote : null;
  }

  @override
  List<(IconData, String)> statusNotes(
    AppLocalizations words, {
    required bool saved,
  }) {
    if (!saved) return const [];
    final entered = draft.times.nonNulls.length;
    if (draft.needsZeroConfirmation) {
      return [
        (
          Icons.block,
          area.isCredited
              ? words.scoreZeroStatusCredited
              : words.scoreZeroStatusConfirmed,
        ),
      ];
    }
    return [
      if (!area.isCredited && entered < area.attemptCount)
        (
          Icons.info_outline,
          words.scoreAttemptsEntered(entered, area.attemptCount),
        ),
    ];
  }

  // The panel.

  @override
  bool get panelBesidePenalties => true;

  @override
  List<Widget> notes(BuildContext context, {required bool enabled}) => const [];

  @override
  List<Widget> panel(BuildContext context, {required bool enabled}) => [
    AttemptsSumTable(area: area, draft: draft, saved: host.isSavedAsTyped),
  ];

  @override
  List<Widget> buttons(BuildContext context, {required bool enabled}) => [
    FocusStep(
      order: 11.5,
      child: TextButton.icon(
        key: ValueKey(host.keyOf('clear-attempts')),
        onPressed: enabled && !draft.fieldsBlank
            ? () {
                _askedNotFlown = null;
                _askedZero = false;
                draft.clearAttempts();
                focusFirst();
              }
            : null,
        icon: const Icon(Icons.backspace_outlined, size: 18),
        label: Text(AppLocalizations.of(context).scoreClearAttempts),
      ),
    ),
  ];

  @override
  Widget? penaltyGuidance(BuildContext context) => const PenaltyGuidance();

  @override
  Widget? comparison(
    BuildContext context, {
    required Map<String, Object?> mine,
    required Map<String, Object?>? theirs,
  }) => AttemptsComparison(area: area, mine: mine, theirs: theirs ?? const {});

  @override
  String zeroReason(AppLocalizations words) => area.isCredited
      ? words.scoreAttemptsZeroCredited(host.pilotName)
      : draft.fieldsBlank
      ? words.scoreAttemptsZeroNone(host.pilotName)
      : words.scoreAttemptsZeroAll(host.pilotName);

  @override
  String enterHint(AppLocalizations words) => area.attemptCount == 1
      ? words.scoreAttemptsEnterHintOne
      : words.scoreAttemptsEnterHint;
}

/// The name of the attempt at [index] and the line under it: its target in a
/// ladder, else how a time is written.
(String, String) attemptHeading(
  AppLocalizations words,
  AttemptsEntryArea area,
  int index,
) => (
  area.isCredited
      ? words.scoreAttemptCredited(index + 1)
      : words.scoreAttemptLabel(index + 1),
  area.hasLadder
      ? words.scoreAttemptTarget(
          TimeEntry.clock(area.task.attemptMaxSeconds![index]),
        )
      : area.matchesByLength
      ? words.scoreAttemptAnyOrder
      : area.timeDecimals == 0
      ? words.scoreAttemptFormatWhole
      : words.scoreAttemptFormat,
);

/// The table's second heading line for a round of attempts: a heading over
/// each field, and where they are not known yet, that the task sets them.
class AttemptsHeadingLine extends StatelessWidget {
  const AttemptsHeadingLine({super.key, required this.headings});

  final List<(String, String)> headings;

  /// The headings of [area], empty for an area without a line of its own.
  static List<(String, String)> of(
    AppLocalizations words,
    ScoreEntryArea area,
  ) => switch (area) {
    AttemptsEntryArea() => [
      for (var i = 0; i < area.attemptCount; i++)
        attemptHeading(words, area, i),
    ],
    NoTaskEntryArea() => [
      (words.scoreAttemptsHeading, words.scoreAttemptsHeadingNoTask),
    ],
    DurationEntryArea() => const [],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.35,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: AttemptsEntryFields._gap,
        children: [
          for (final (title, unit) in headings)
            SizedBox(
              width: AttemptsEntryFields.fieldWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: small?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(unit, style: small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A row of a round without a task: no fields, and why.
class NoTaskEntryFields extends ScoreEntryFields {
  NoTaskEntryFields(super.host);

  @override
  bool update(ScoreEntryArea area, ScoreEntryDraft draft) =>
      area is NoTaskEntryArea;
  @override
  void sync() {}
  @override
  void dispose() {}
  @override
  void focusFirst() {}
  @override
  void focusField(String field) {}
  @override
  bool get hasOwnLine => true;
  @override
  List<ScoreEntryCell> cells(
    BuildContext context,
    MediumColumns medium, {
    required bool labels,
    required bool editable,
  }) => const [];

  @override
  Widget line(
    BuildContext context, {
    required bool labels,
    required bool editable,
  }) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.lock_outline, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            AppLocalizations.of(context).scoreNoTaskRow(host.taskRound),
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  @override
  List<Widget> notes(BuildContext context, {required bool enabled}) => const [];
  @override
  List<Widget> panel(BuildContext context, {required bool enabled}) => const [];
  @override
  String zeroReason(AppLocalizations words) => '';
  @override
  String enterHint(AppLocalizations words) => '';
}
