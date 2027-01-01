import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/score_entry_draft.dart';
import '../../../services/scoring/score_row_draft.dart';
import '../../../services/scoring/time_entry.dart';
import '../../page_states/page_banner.dart';
import '../focus_step.dart';
import '../score_grid_columns.dart';
import '../score_landing_chips.dart';
import '../score_row_banners.dart';
import '../score_toggle_tile.dart';
import '../status_chips.dart';
import 'score_entry_fields.dart';

/// The entry widgets of the duration disciplines: time, launch height (F5J
/// only) and landing in the row, so the quick path never leaves the line, and
/// the landing choice and the statuses in the panel.
class DurationEntryFields extends ScoreEntryFields {
  DurationEntryFields(this.area, ScoreEntryDraft draft, super.host)
    : draft = draft as ScoreRowDraft {
    _timeNode.addListener(_onTimeFocus);
    _heightNode.addListener(_onHeightFocus);
    _landingNode.addListener(_onLandingFocus);
    sync();
  }

  DurationEntryArea area;
  ScoreRowDraft draft;

  final _time = TextEditingController();
  final _height = TextEditingController();
  final _landing = TextEditingController();
  final _timeNode = FocusNode();
  final _heightNode = FocusNode();
  final _landingNode = FocusNode();

  /// The launch height is checked only once the director has touched it.
  bool _heightTouched = false;

  /// True while the Landing field has focus; the chip strip follows it.
  bool _landingFocused = false;

  /// Only F5J records a launch height, so the other disciplines' rows leave
  /// the field out.
  bool get _showHeight => area.settings.hasLaunchHeight;

  static List<ScoreEntryHeading> headings(
    DurationEntryArea area,
    ScoreGridMode mode,
    MediumColumns medium,
  ) {
    final wide = mode == ScoreGridMode.wide;
    return [
      (
        title: 'Time flown',
        unit: 'm:ss',
        width: wide ? ScoreGridColumns.time : medium.time,
      ),
      if (area.settings.hasLaunchHeight)
        (
          title: 'Launch height',
          unit: 'metres',
          width: wide ? ScoreGridColumns.height : medium.height,
        ),
      (
        title: 'Landing · flags',
        unit: 'points',
        width: wide ? ScoreGridColumns.land : medium.land,
      ),
    ];
  }

  @override
  bool update(ScoreEntryArea area, ScoreEntryDraft draft) {
    if (area is! DurationEntryArea || draft is! ScoreRowDraft) return false;
    this.area = area;
    if (!identical(draft, this.draft)) {
      this.draft = draft;
      sync();
    }
    return true;
  }

  @override
  void sync() {
    if (_time.text != draft.timeText) _time.text = draft.timeText;
    if (_height.text != draft.heightText) _height.text = draft.heightText;
    final shown = _landingDisplay(draft);
    if (_landing.text != shown) _landing.text = shown;
  }

  @override
  void dispose() {
    _timeNode.removeListener(_onTimeFocus);
    _heightNode.removeListener(_onHeightFocus);
    _landingNode.removeListener(_onLandingFocus);
    for (final c in [_time, _height, _landing]) {
      c.dispose();
    }
    for (final n in [_timeNode, _heightNode, _landingNode]) {
      n.dispose();
    }
  }

  /// Leaving the time field shows a valid time as m:ss.
  void _onTimeFocus() {
    if (_timeNode.hasFocus) return;
    final t = draft.time;
    if (t.isValid && t.display != null && t.display != draft.timeText) {
      draft.setTime(t.display!);
    }
  }

  void _onHeightFocus() {
    if (!_heightNode.hasFocus && !_heightTouched) {
      _heightTouched = true;
      host.rebuild();
    }
  }

  void _onLandingFocus() {
    if (_landingFocused != _landingNode.hasFocus) {
      _landingFocused = _landingNode.hasFocus;
      host.rebuild();
    }
  }

  /// What the Landing field shows: the points typed, else the points of the
  /// chosen band; 0 when the flight scores 0, and nothing for a late landing
  /// or one without a bonus.
  String _landingDisplay(ScoreRowDraft d) {
    if (d.measurementsOffReason != null) return '0';
    if (d.lateLanding || d.noLandingBonus) return '';
    if (d.landingText.isNotEmpty) return d.landingText;
    for (final l in area.landings) {
      if (l.entryKey == d.landing) return '${l.pointValue}';
    }
    return '';
  }

  @override
  void focusFirst() {
    if (draft.measurementsOffReason == null) {
      _timeNode.requestFocus();
    } else {
      host.penaltyNode.requestFocus();
    }
  }

  @override
  void focusField(String field) =>
      (field == 'launch_height' ? _heightNode : _timeNode).requestFocus();

  @override
  List<ScoreEntryCell> cells(
    BuildContext context,
    MediumColumns medium, {
    required bool labels,
    required bool editable,
  }) {
    final widths = headings(area, host.mode, medium);
    return [
      (width: widths.first.width, child: _timeCell(context, labels, editable)),
      if (_showHeight)
        (width: widths[1].width, child: _heightCell(context, labels, editable)),
      (
        width: widths.last.width,
        child: _landingCell(context, labels, editable),
      ),
    ];
  }

  Widget _timeCell(BuildContext context, bool labels, bool editable) {
    final d = draft;
    final off = d.measurementsOffReason;
    final t = d.time;
    final words = AppLocalizations.of(context);
    // A disabled field (retired, locked, queued) shows no entry hints.
    final missing = !editable
        ? null
        : d.problems
              .where((p) => p.field == 'time_flown' && t.error == null)
              .map((p) => p.message)
              .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        scoreCellLabel(context, words.scoreTimeLabel, labels),
        field(
          context,
          key: ValueKey(host.keyOf('time')),
          controller: _time,
          node: _timeNode,
          enabled: editable && off == null,
          type: const TextInputType.numberWithOptions(decimal: true),
          formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,:]'))],
          onChanged: d.setTime,
          // Time goes on to Height where the row has one. Without a height it
          // goes where Height would have gone: Landing, or Flight penalty
          // when the landing is off (a late landing).
          onSubmitted: (_) =>
              (_showHeight
                      ? _heightNode
                      : d.landingOffReason == null
                      ? _landingNode
                      : host.penaltyNode)
                  .requestFocus(),
          invalid: t.error != null || missing != null,
          order: 1,
          badge: '1↵',
        ),
        caption(
          context,
          off != null
              ? 'Scores 0'
              : (t.error != null
                    ? TimeEntry.outOfRange
                    : (missing ?? t.display)),
          error: (t.error != null || missing != null) && off == null,
        ),
      ],
    );
  }

  Widget _heightCell(BuildContext context, bool labels, bool editable) {
    final d = draft;
    final off = d.measurementsOffReason;
    final words = AppLocalizations.of(context);
    final problem = d.problems
        .where((p) => p.field == 'launch_height')
        .map((p) => p.message)
        .firstOrNull;
    // Nothing is checked until the field has been touched. Then an empty
    // field is Required, and a typed value is checked.
    final touched = _heightTouched || d.heightText.trim().isNotEmpty;
    final String? shown;
    // A saved score (a zero entered without a height) has nothing missing,
    // but typed input is still checked.
    final saved = host.isEntered && !d.editedSinceLoad;
    if (!editable || !touched || d.zeroing) {
      shown = null;
    } else if (d.heightText.trim().isEmpty) {
      shown = saved ? null : 'Required';
    } else if (problem != null && !d.heightZero) {
      shown = problem;
    } else {
      shown = null;
    }
    final penalty = area.heightPenalty(d.height);
    final note = shown == null && penalty != null && problem == null
        ? words.scorePointsNote(_points(penalty))
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        scoreCellLabel(context, words.scoreHeightLabel, labels),
        field(
          context,
          key: ValueKey(host.keyOf('height')),
          controller: _height,
          node: _heightNode,
          enabled: editable && off == null,
          type: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: d.setHeight,
          onSubmitted: (_) =>
              (d.landingOffReason == null ? _landingNode : host.penaltyNode)
                  .requestFocus(),
          invalid: shown != null,
          suffix: 'm',
          order: 2,
          badge: '2↵',
        ),
        caption(
          context,
          off != null ? 'Scores 0' : (shown ?? note),
          error: shown != null && off == null,
        ),
      ],
    );
  }

  /// 250 as "250", 62.5 as "62.5".
  static String _points(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  /// The landing band whose points are [text], or null.
  LandingResult? _bandFor(String text) {
    final points = int.tryParse(text.trim());
    if (points == null) return null;
    for (final l in area.landings) {
      if (l.pointValue == points) return l;
    }
    return null;
  }

  /// Up and Down step one band through the table; the first press picks the
  /// best band (Up) or the last (Down).
  KeyEventResult _landingKey(KeyEvent event) {
    if (event is! KeyDownEvent || area.landings.isEmpty) {
      return KeyEventResult.ignored;
    }
    final up = event.logicalKey == LogicalKeyboardKey.arrowUp;
    final down = event.logicalKey == LogicalKeyboardKey.arrowDown;
    if (!up && !down) return KeyEventResult.ignored;
    final d = draft;
    if (d.landingOffReason != null) return KeyEventResult.handled;
    final last = area.landings.length - 1;
    var at = -1;
    for (var i = 0; i <= last; i++) {
      if (area.landings[i].entryKey == d.landing) at = i;
    }
    final next = at < 0
        ? (up ? 0 : last)
        : (up ? at - 1 : at + 1).clamp(0, last);
    final band = area.landings[next];
    d.setLandingEntry('${band.pointValue}', band.entryKey);
    return KeyEventResult.handled;
  }

  /// The Landing field: table points typed on the keypad, with a live caption
  /// naming the band they select.
  Widget _landingCell(BuildContext context, bool labels, bool editable) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final d = draft;
    final off = d.landingOffReason;
    final focused = _landingFocused && off == null;
    final points = area.landings.map((l) => l.pointValue).toList();
    final hint = points.length < 2
        ? points.join(', ')
        : '${points[0]}, ${points[1]} … ${points.last}';
    String? text;
    IconData? icon;
    Color? color;
    var error = false;
    LandingResult? chosen;
    for (final l in area.landings) {
      if (l.entryKey == d.landing) chosen = l;
    }
    if (d.measurementsOffReason != null) {
      text = '0';
      icon = Icons.block;
    } else if (d.lateLanding) {
      text = words.scoreLandingLate;
      icon = Icons.timer_off;
    } else if (d.noLandingBonus) {
      text = words.scoreLandingNoBonus;
      icon = Icons.block;
    } else if (area.landings.isEmpty) {
      text = words.scoreNoLandingTable;
      icon = Icons.block;
    } else if (d.landingBad) {
      text = words.scoreLandingBad(d.landingText.trim(), hint);
      icon = Icons.error;
      error = true;
    } else if (focused && chosen == null) {
      text = words.scoreLandingTypeHint(hint);
      icon = Icons.keyboard;
      color = scheme.primary;
    } else if (focused && chosen != null) {
      text = words.scoreLandingSelected(chosen.displayValue, chosen.pointValue);
      icon = Icons.arrow_right_alt;
      color = scheme.primary;
    } else if (chosen != null) {
      text = words.scoreLandingBand(chosen.displayValue, chosen.pointValue);
    } else {
      text = '—';
    }
    final flags = <(IconData, String)>[
      if (d.lateLanding) (Icons.timer_off, words.scoreFlagLateLanding),
      if (d.noLandingBonus) (Icons.block, words.scoreFlagNoLandingBonus),
      if (d.motorRestart) (Icons.settings, words.scoreFlagMotorRestart),
      if (d.outOfBounds) (Icons.wrong_location, words.scoreFlagOutOfBounds),
      if (d.noAltitude) (Icons.height, words.scoreFlagNoAltitude),
      if (d.overflight) (Icons.flight, words.scoreFlagOverflight),
      if (d.overThirty) (Icons.alarm_off, words.scoreFlagOverThirty),
      if (d.limiterInvalid) (Icons.power_off, words.scoreFlagLimiterInvalid),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labels)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              words.scoreLandingLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: focused ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        field(
          context,
          key: ValueKey(host.keyOf('landing')),
          controller: _landing,
          node: _landingNode,
          enabled: editable && off == null && area.landings.isNotEmpty,
          type: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) {
            final band = _bandFor(value);
            d.setLandingEntry(value, band?.entryKey);
          },
          onSubmitted: (_) => host.penaltyNode.requestFocus(),
          invalid: d.landingBad,
          suffix: 'pts',
          order: 3,
          badge: '3↵',
          onKey: _landingKey,
        ),
        caption(
          context,
          text,
          error: error,
          icon: icon,
          color: color,
          bold: true,
        ),
        for (final (flagIcon, flagText) in flags)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: StatusChip(icon: flagIcon, label: flagText, dense: true),
          ),
      ],
    );
  }

  @override
  List<Widget> notes(BuildContext context, {required bool enabled}) {
    final words = AppLocalizations.of(context);
    return [
      if (draft.time.error != null && !draft.zeroing)
        ScoreErrorBanner(
          key: const ValueKey('score-time-error'),
          text: draft.time.error!,
        ),
      if (draft.heightUnusual)
        ScoreInlineNote(
          icon: Icons.help_outline,
          kind: PageBannerKind.status,
          text: words.scoreHighLaunch(draft.height!),
        ),
      if (draft.heightZero)
        ScoreInlineNote(
          icon: Icons.help_outline,
          kind: PageBannerKind.status,
          text: words.scoreZeroHeight,
          actionLabel: words.scoreTurnOnNoAltitude,
          onAction: enabled ? () => draft.setNoAltitude(true) : null,
        ),
      if (draft.overflightSuggested)
        ScoreInlineNote(
          icon: Icons.help_outline,
          kind: PageBannerKind.status,
          text: words.scoreOverflightHint,
          actionLabel: words.scoreTurnOnOverflight,
          onAction: enabled ? () => draft.setOverflight(true) : null,
        ),
    ];
  }

  @override
  String enterHint(AppLocalizations words) => words.scoreEnterHint;

  @override
  String zeroReason(AppLocalizations words) =>
      draft.lateLanding && !draft.zeroing && draft.timeText.trim().isEmpty
      ? words.scoreZeroWhyLateNoTime
      : draft.noLandingBonus && !draft.zeroing && draft.timeText.trim().isEmpty
      ? words.scoreZeroWhyNoBonusNoTime
      : draft.landing != null && !draft.zeroing && draft.timeText.trim().isEmpty
      ? words.scoreZeroWhyLandingNoTime
      : draft.isBlank
      ? words.scoreZeroWhyBlank
      : words.scoreZeroWhy;

  @override
  List<Widget> panel(BuildContext context, {required bool enabled}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final settings = draft.settings;
    final landingReason = draft.landingOffReasonIn(words);
    var step = 3;
    Widget toggle(
      String name,
      String label,
      bool value,
      String? off,
      String note,
      ValueChanged<bool> set,
    ) {
      step++;
      return SizedBox(
        width: 236,
        child: FocusStep(
          order: step.toDouble(),
          badge: host.focusOrder ? '$step' : null,
          corner: FocusBadgeCorner.topLeft,
          child: ScoreToggleTile(
            key: ValueKey(host.keyOf(name)),
            label: label,
            value: value,
            offReason: off,
            note: note,
            enabled: enabled,
            onChanged: set,
          ),
        ),
      );
    }

    return [
      // Landing.
      const SizedBox(height: 6),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 4,
        children: [
          Text(
            words.scoreLandingHeading,
            style: theme.textTheme.labelLarge?.copyWith(fontSize: 14),
          ),
          if (area.landingTableName != null)
            Text(area.landingTableName!, style: theme.textTheme.bodySmall),
          if (_landingFocused && landingReason == null)
            Container(
              key: const ValueKey('landing-follows-tag'),
              padding: const EdgeInsets.fromLTRB(6, 2, 10, 2),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.keyboard, size: 16, color: scheme.onPrimary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      words.scoreLandingFollows,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (landingReason != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block, size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(landingReason, style: theme.textTheme.bodySmall),
              ],
            ),
        ],
      ),
      const SizedBox(height: 8),
      if (area.landings.isEmpty)
        Text(words.scoreNoLandingTableBand, style: theme.textTheme.bodySmall)
      else
        ScoreLandingChoice(
          landings: area.landings,
          selected: draft.landing,
          enabled: enabled && landingReason == null,
          keyPrefix: host.keyOf('landing'),
          followsField: _landingFocused && landingReason == null,
          onSelected: (landing) =>
              draft.setLandingEntry('${landing.pointValue}', landing.entryKey),
        ),
      // Toggles, the ones the discipline scores.
      const SizedBox(height: 14),
      Wrap(
        spacing: 12,
        runSpacing: 10,
        children: [
          if (settings.lateLandingAvailable)
            toggle(
              'late',
              words.scoreLateLanding,
              draft.lateLanding,
              draft.lateLandingOffReasonIn(words),
              words.scoreLateLandingNote,
              draft.setLateLanding,
            ),
          if (settings.noLandingBonusAvailable)
            toggle(
              'nobonus',
              words.scoreNoLandingBonus,
              draft.noLandingBonus,
              draft.noLandingBonusOffReasonIn(words),
              words.scoreNoLandingBonusNote,
              draft.setNoLandingBonus,
            ),
          if (settings.motorRestartAvailable && settings.restartsAllowed)
            toggle(
              'restart',
              words.scoreMotorRestart,
              draft.motorRestart,
              draft.motorRestartOffReason,
              settings.restartsNonDroppable
                  ? words.scoreMotorRestartNonDroppable
                  : words.scoreMotorRestartZero,
              draft.setMotorRestart,
            ),
          if (settings.overflightAvailable)
            toggle(
              'overflight',
              words.scoreOverflight,
              draft.overflight,
              draft.overflightOffReason,
              words.scoreOverflightNote,
              draft.setOverflight,
            ),
          toggle(
            'oob',
            words.scoreOutOfBounds,
            draft.outOfBounds,
            draft.outOfBoundsOffReasonIn(words),
            settings.isRes
                ? words.scoreOutOfBoundsZoneNote
                : words.scoreOutOfBoundsNote,
            draft.setOutOfBounds,
          ),
          if (settings.overThirtyAvailable)
            toggle(
              'over30',
              words.scoreOverThirty,
              draft.overThirty,
              draft.overThirtyOffReasonIn(words),
              words.scoreOverThirtyNote,
              draft.setOverThirty,
            ),
          if (settings.limiterAvailable)
            toggle(
              'limiter',
              words.scoreLimiterInvalid,
              draft.limiterInvalid,
              draft.limiterInvalidOffReasonIn(words),
              words.scoreLimiterInvalidNote,
              draft.setLimiterInvalid,
            ),
          // Only F5J records a launch height, so only F5J can record its
          // absence.
          if (settings.hasLaunchHeight)
            toggle(
              'noalt',
              words.scoreNoAltitude,
              draft.noAltitude,
              draft.noAltitudeOffReason,
              words.scoreNoAltitudeNote,
              draft.setNoAltitude,
            ),
        ],
      ),
    ];
  }
}
