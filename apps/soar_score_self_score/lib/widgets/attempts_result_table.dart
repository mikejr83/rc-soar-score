import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/zero_reason_label.dart';
import '../models/group_result_row.dart';
import '../models/group_results.dart';
import '../models/round_task.dart';
import '../services/task_text.dart';
import 'status_chip.dart';

/// The group results of a round with a task: the name, the raw score and the
/// score on one line and the attempts under them, so that nothing scrolls
/// sideways on a phone.
class AttemptsResultTable extends StatelessWidget {
  const AttemptsResultTable({
    required this.results,
    required this.task,
    super.key,
  });

  final GroupResults results;
  final RoundTask task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final heading = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: scheme.surfaceContainerHigh,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: _Columns(
            name: Text(l10n.groupPilotAndAttempts, style: heading),
            raw: Text(l10n.groupRawColumn, style: heading),
            score: Text(l10n.groupScoreColumn, style: heading),
          ),
        ),
        for (final row in results.rows)
          AttemptsResultTile(
            row: row,
            task: task,
            timeDecimals: results.timeDecimals,
            scoreDecimals: results.scoreDecimals,
          ),
        const SizedBox(height: 12),
        const _Key(),
      ],
    );
  }
}

/// A name and the two scores, whose columns grow with the text. The name goes
/// above the scores when they leave too little room for it. That depends only
/// on the width and the text size, so the heading and every pilot change
/// together and the columns stay in line.
class _Columns extends StatelessWidget {
  const _Columns({required this.name, required this.raw, required this.score});

  final Widget name;
  final Widget raw;
  final Widget score;

  /// Wide enough for "from 598.5".
  static const _rawWidth = 68.0;

  /// Has room for a re-flight indicator after the score.
  static const _scoreWidth = 66.0;
  static const _gap = 8.0;

  /// The least a name gets beside the scores: about one long word.
  static const _leastNameWidth = 80.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    Widget number(double width, Widget child) => Container(
      width: scaler.scale(width),
      alignment: Alignment.topRight,
      child: child,
    );
    final rawColumn = number(_rawWidth, raw);
    final scoreColumn = number(_scoreWidth, score);
    final needed =
        scaler.scale(_leastNameWidth) +
        _gap +
        scaler.scale(_rawWidth) +
        scaler.scale(_scoreWidth);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= needed
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: name),
                const SizedBox(width: _gap),
                rawColumn,
                scoreColumn,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                name,
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(child: rawColumn),
                    Flexible(child: scoreColumn),
                  ],
                ),
              ],
            ),
    );
  }
}

/// One pilot in an [AttemptsResultTable].
class AttemptsResultTile extends StatelessWidget {
  const AttemptsResultTile({
    required this.row,
    required this.task,
    this.timeDecimals,
    this.scoreDecimals,
    super.key,
  });

  final GroupResultRow row;
  final RoundTask task;
  final int? timeDecimals;
  final int? scoreDecimals;

  /// [value] with the contest's [decimals], or as the page shows other scores
  /// when they are not known.
  static String? _fixed(num? value, int? decimals, String? formatted) =>
      value == null || decimals == null
      ? formatted
      : value.toStringAsFixed(decimals);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final struck = row.counts ? null : TextDecoration.lineThrough;
    final numbers = BrandTypography.numbers.copyWith(
      fontWeight: row.isYou ? FontWeight.w700 : null,
      decoration: struck,
    );
    final attempts = row.attempts ?? const <AttemptResult>[];
    final sum =
        attempts.fold(0, (sum, a) => sum + (a.countedSeconds * 1000).round()) /
        1000;
    final raw = _fixed(row.rawValue, timeDecimals, row.rawScore);
    final isLimited = row.rawValue != null && sum > row.rawValue!;
    final score = _fixed(row.scoreValue, scoreDecimals, row.score);
    Widget value(String? text, String says) => Semantics(
      container: true,
      label: says,
      excludeSemantics: true,
      child: Text(text ?? '–', textAlign: TextAlign.right, style: numbers),
    );
    final tile = Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
          left: row.isYou
              ? BorderSide(color: scheme.onSurface, width: 4)
              : BorderSide.none,
        ),
      ),
      padding: EdgeInsets.fromLTRB(row.isYou ? 4 : 8, 10, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (row.reFlightGranted) ...[
            _name(context, struck, muted),
            const SizedBox(height: 4),
            Text(
              l10n.reFlightGrantedToPilot,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else
            _Columns(
              name: _name(context, struck, muted),
              raw: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  value(
                    raw,
                    raw == null ? l10n.groupNoRaw : l10n.groupRawSays(raw),
                  ),
                  if (isLimited)
                    Text(
                      l10n.groupRawFrom(sum.toStringAsFixed(timeDecimals ?? 1)),
                      textAlign: TextAlign.right,
                      style: muted,
                    ),
                ],
              ),
              score: value(
                score == null
                    ? null
                    : [score, ?row.indicator?.symbol].join(' '),
                score == null
                    ? l10n.groupNoScoreYet
                    : l10n.groupScoreSays(score),
              ),
            ),
          ..._notes(l10n, style: muted),
          if (!row.reFlightGranted && attempts.isNotEmpty) ...[
            const SizedBox(height: 6),
            _Attempts(
              attempts: attempts,
              count:
                  task.rules?.attemptCount ??
                  attempts.map((a) => a.number).reduce((a, b) => a > b ? a : b),
              decimals: timeDecimals ?? 1,
            ),
          ],
        ],
      ),
    );
    // Struck through and greyed: both, so the state never rests on colour
    // alone.
    return row.counts ? tile : Opacity(opacity: 0.55, child: tile);
  }

  Widget _name(BuildContext context, TextDecoration? struck, TextStyle? muted) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        if (row.isYou) const Icon(Icons.star_outline, size: 18),
        Text(
          row.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: row.isYou ? FontWeight.w700 : FontWeight.w600,
            decoration: struck,
          ),
        ),
        if (row.isYou)
          Text(
            l10n.groupYou,
            style: muted?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          )
        else if (row.pilotNumber case final number?)
          Text(l10n.teamPilotNumber(number), style: muted),
      ],
    );
  }

  /// What a chip and a few words say about the flight.
  List<Widget> _notes(AppLocalizations l10n, {required TextStyle? style}) {
    final isCredited = task.rules?.letter == 'E';
    final reason = zeroReasonLabel(l10n, row.zeroReason);
    Widget note(StatusChip? chip, String? text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          ?chip,
          if (text != null) Text(text, style: style),
        ],
      ),
    );
    return [
      switch (row.kind) {
        GroupRowKind.scored => null,
        GroupRowKind.zero => note(
          StatusChip(
            label: reason == null
                ? l10n.groupZeroRecorded
                : l10n.groupZeroWithReason(reason),
            icon: Icons.block,
            style: StatusChipStyle.tonal,
          ),
          row.attempts?.isEmpty ?? false
              ? (isCredited
                    ? l10n.creditedNoneEntered
                    : l10n.attemptsNoneEntered)
              : null,
        ),
        GroupRowKind.noScore => note(
          StatusChip(
            label: l10n.groupNoScoreYet,
            icon: Icons.schedule,
            style: StatusChipStyle.quiet,
          ),
          l10n.groupNoScoreNote,
        ),
        GroupRowKind.retired => note(
          StatusChip(
            label: l10n.teamRetired,
            icon: Icons.person_off_outlined,
            style: StatusChipStyle.quiet,
          ),
          l10n.groupRetiredNote,
        ),
      },
      if (!row.counts) note(null, l10n.reFlightNotCounted),
      if (row.reviewPending)
        note(
          StatusChip(
            label: l10n.groupReviewPending,
            icon: Icons.rate_review_outlined,
          ),
          l10n.groupReviewNote,
        ),
    ].nonNulls.toList();
  }
}

/// The attempts of one flight, each in its own fifth of the width, or on more
/// lines where large text on a narrow screen does not fit in that.
class _Attempts extends StatelessWidget {
  const _Attempts({
    required this.attempts,
    required this.count,
    required this.decimals,
  });

  final List<AttemptResult> attempts;
  final int count;
  final int decimals;

  /// How many attempts a line can have, the first that fits.
  static const _columnChoices = [5, 3, 2, 1];
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byNumber = {for (final a in attempts) a.number: a};
    final cellWidth = _widestCell(context) + _gap;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnChoices.firstWhere(
          (columns) => cellWidth * columns <= constraints.maxWidth,
          orElse: () => 1,
        );
        return Column(
          children: [
            for (var first = 1; first <= count; first += columns)
              Padding(
                padding: EdgeInsets.only(top: first == 1 ? 0 : 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = first; i < first + columns; i++)
                      Expanded(
                        child: i > count
                            ? const SizedBox()
                            : _cell(l10n, i, byNumber[i]),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// The width of the widest attempt at the reader's text size. A usual time
  /// is always measured, so that the pilots of a group line up.
  double _widestCell(BuildContext context) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final base = DefaultTextStyle.of(context).style;
    double width(String text, TextStyle style) {
      painter
        ..text = TextSpan(text: text, style: base.merge(style))
        ..layout();
      return painter.width;
    }

    var widest = 0.0;
    for (final (time, most) in [
      (60, 60),
      for (final a in attempts) (a.enteredSeconds, a.countedSeconds.round()),
    ]) {
      widest = [
        widest,
        width(fixedClock(time, decimals), AttemptMark.style),
        width(wholeClock(most), AttemptMark.cappedStyle) +
            AttemptMark.cappedIndent,
      ].reduce(max);
    }
    painter.dispose();
    return widest;
  }

  Widget _cell(AppLocalizations l10n, int number, AttemptResult? attempt) {
    final time = attempt?.enteredSeconds;
    final isCapped = attempt != null && attempt.countedSeconds < time!;
    final most = isCapped ? wholeClock(attempt.countedSeconds.round()) : null;
    return Semantics(
      container: true,
      label: [
        l10n.attemptLabel(number),
        switch (time) {
          null => l10n.attemptSaysNotFlown,
          0 => l10n.attemptSaysZero,
          _ when most != null => l10n.attemptSaysCounts(
            fixedClock(time, decimals),
            most,
          ),
          _ => fixedClock(time, decimals),
        },
      ].join(', '),
      excludeSemantics: true,
      child: switch (time) {
        null => const AttemptMark.notFlown(),
        0 => const AttemptMark.zero(),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fixedClock(time, decimals), style: AttemptMark.style),
            if (most != null) AttemptMark.capped(most),
          ],
        ),
      },
    );
  }
}

/// How an attempt that does not simply count looks, in the rows and the key.
class AttemptMark extends StatelessWidget {
  const AttemptMark.notFlown({super.key}) : _text = '–', _kind = 0;
  const AttemptMark.zero({super.key}) : _text = '0', _kind = 1;
  const AttemptMark.capped(this._text, {super.key}) : _kind = 2;

  final String _text;
  final int _kind;

  static final style = BrandTypography.numbers.copyWith(
    fontSize: 15,
    height: 1.35,
  );
  static final cappedStyle = style.copyWith(fontSize: 14);

  static const _arrowSize = 14.0;
  static const _arrowGap = 2.0;

  /// How far the arrow moves a capped time in.
  static const double cappedIndent = _arrowSize + _arrowGap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (_kind) {
      1 => Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            _text,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      2 => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.arrow_downward,
            size: _arrowSize,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: _arrowGap),
          Text(
            _text,
            style: cappedStyle.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
      _ => Text(_text, style: style.copyWith(color: scheme.onSurfaceVariant)),
    };
  }
}

/// What the marks in the attempts mean.
class _Key extends StatelessWidget {
  const _Key();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
      children: [
        for (final (mark, text) in [
          (const AttemptMark.capped('2:00'), l10n.groupKeyCapped),
          (const AttemptMark.zero(), l10n.groupKeyZero),
          (const AttemptMark.notFlown(), l10n.groupKeyNotFlown),
        ])
          TableRow(
            children: [
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, bottom: 6),
                  child: mark,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(text, style: style),
              ),
            ],
          ),
      ],
    );
  }
}
