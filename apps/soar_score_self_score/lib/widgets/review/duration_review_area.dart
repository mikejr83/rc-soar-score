import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/landing_result.dart';
import '../../services/flight_time_input.dart';
import '../../services/score_values.dart';
import '../entry/changed_label.dart';
import '../entry/entry_number_field.dart';
import '../entry/entry_toggle_row.dart';
import '../entry/time_hint.dart';
import '../landing_control.dart';
import 'review_area.dart';

/// The review of one time, a landing and, in some disciplines, a launch height
/// and switches: F5J, F3J, ALES, Thermal Duration, F3L and F5L.
class DurationReviewArea extends ReviewArea {
  DurationReviewArea(super.data, super.host, {required super.entered});

  final _time = TextEditingController();
  final _height = TextEditingController();
  final _penalty = TextEditingController(text: '0');

  LandingResult? _landing;
  bool _lateLanding = false;
  bool _motorRestart = false;
  bool _outOfBounds = false;
  bool _noAltitude = false;
  bool _overflight = false;
  bool _noLandingBonus = false;
  bool _over30Late = false;
  bool _limiterInvalid = false;

  /// The score as entered, in the form's terms.
  late final ScoreValues _baseline = ScoreValues.fromComponents(entered);

  /// The time the field was filled with, and the exact seconds behind it. The
  /// field types tenths only, but a stored time can have more places, so an
  /// untouched field keeps the stored seconds instead of the rounded text.
  String _loadedTimeText = '';
  double? _loadedSeconds;

  @override
  void load(Map<String, Object?> components) {
    final values = ScoreValues.fromComponents(components);
    final seconds = values.seconds;
    _time.text = seconds == null
        ? ''
        : FlightTimeInput.typed(seconds, decimals: _decimalsFor(seconds));
    _loadedTimeText = _time.text;
    _loadedDecimals = seconds == null ? _decimals : _decimalsFor(seconds);
    _loadedSeconds = seconds;
    _height.text = values.height == null ? '' : '${values.height}';
    _penalty.text = '${values.penalty}';
    _noLandingBonus = values.noLandingBonus;
    _lateLanding = values.lateLanding;
    _motorRestart = values.motorRestart && data.hasMotorRestart;
    _outOfBounds = values.outOfBounds;
    _noAltitude = values.noAltitude;
    _overflight = values.overflight;
    _over30Late = values.over30Late;
    _limiterInvalid = values.limiterInvalid;
    _landing = [
      for (final option in data.landingTable)
        if (option.id == values.landingId) option,
    ].firstOrNull;
  }

  @override
  void dispose() {
    _time.dispose();
    _height.dispose();
    _penalty.dispose();
  }

  bool get _zeroed =>
      _outOfBounds ||
      _motorRestart ||
      _noAltitude ||
      _overflight ||
      _over30Late ||
      _limiterInvalid;

  int get _decimals => data.timeDecimalPlaces;

  /// Whether the typed time is under the working time, when the server names
  /// one; a time of the working time or more is refused.
  bool get _underWorkingTime =>
      (_timeInput.seconds ?? 0) < (data.workingTime ?? double.infinity);

  /// The places to show a stored time with: the contest's, or more when the
  /// stored value has more, so the form never rounds the score as entered.
  int _decimalsFor(double seconds) {
    final fraction = seconds.toStringAsFixed(3).split('.').last;
    final stored = fraction.replaceFirst(RegExp(r'0+$'), '').length;
    return stored > _decimals ? stored : _decimals;
  }

  /// The places the field was filled with, which an untouched field keeps
  /// even when the stored time has more than the contest times to.
  int _loadedDecimals = 1;

  FlightTimeInput get _timeInput => FlightTimeInput.parse(
    _time.text,
    decimals: _time.text == _loadedTimeText ? _loadedDecimals : _decimals,
  );

  /// The time the form holds: the stored seconds while the field is as it was
  /// filled, else what was typed.
  double? get _seconds =>
      _time.text == _loadedTimeText ? _loadedSeconds : _timeInput.seconds;
  int? get _heightValue => int.tryParse(_height.text.trim());
  int? get _penaltyValue => int.tryParse(_penalty.text.trim());

  bool get _heightInvalid {
    if (_zeroed || _height.text.trim().isEmpty) return false;
    final value = _heightValue;
    return value == null || value <= 0;
  }

  bool get _penaltyInvalid =>
      _penalty.text.trim().isNotEmpty && (_penaltyValue ?? -1) < 0;

  /// What the form holds now.
  ScoreValues get _values => ScoreValues(
    seconds: _seconds,
    height: _heightValue,
    landingId: _landing?.id,
    lateLanding: _lateLanding,
    motorRestart: _motorRestart,
    outOfBounds: _outOfBounds,
    noAltitude: _noAltitude,
    overflight: _overflight,
    over30Late: _over30Late,
    limiterInvalid: _limiterInvalid,
    noLandingBonus: _noLandingBonus,
    penalty: _penaltyValue ?? 0,
  );

  @override
  Map<String, Object?> get components => _values.components;

  @override
  bool get hasChange => !mapEquals(components, _baseline.components);

  @override
  bool get isComplete {
    if (_penaltyValue == null || _penaltyInvalid) return false;
    if (_zeroed) return true;
    if (!_timeInput.isValid || !_underWorkingTime) return false;
    if (data.hasLaunchHeight && (_heightValue ?? 0) <= 0) return false;
    return _lateLanding || _noLandingBonus || _landing != null;
  }

  @override
  String? refusalText(Set<String> fields, AppLocalizations words) =>
      fields.contains('overflight_gt_one_min')
      ? words.entryOverflightRefused
      : null;

  void _edit(VoidCallback change) => host.edit(() {
    // The over-flight refusal is about the time and the switch: editing
    // either takes it away.
    host.clearRefusal('overflight_gt_one_min');
    change();
  });

  void _setZeroing({
    bool? outOfBounds,
    bool? motorRestart,
    bool? noAltitude,
    bool? overflight,
    bool? over30Late,
    bool? limiterInvalid,
  }) {
    _edit(() {
      // One zero reason at a time: the request carries a single reason, so
      // turning one on replaces the previous one instead of leaving a flag
      // on that the proposal would drop.
      if (outOfBounds ??
          motorRestart ??
          noAltitude ??
          overflight ??
          over30Late ??
          limiterInvalid ??
          false) {
        _outOfBounds = false;
        _motorRestart = false;
        _noAltitude = false;
        _overflight = false;
        _over30Late = false;
        _limiterInvalid = false;
      }
      _outOfBounds = outOfBounds ?? _outOfBounds;
      _motorRestart = motorRestart ?? _motorRestart;
      _noAltitude = noAltitude ?? _noAltitude;
      _overflight = overflight ?? _overflight;
      _over30Late = over30Late ?? _over30Late;
      _limiterInvalid = limiterInvalid ?? _limiterInvalid;
      if (_zeroed) {
        _time.clear();
        _height.clear();
        _landing = null;
        _noLandingBonus = false;
        _lateLanding = false;
      }
    });
  }

  @override
  List<Widget> buildFields(
    BuildContext context, {
    required Map<String, Object?>? shown,
    required bool showMarkers,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final editable = host.isEditable;
    final values = shown == null ? _values : ScoreValues.fromComponents(shown);
    bool changed(bool Function(ScoreValues a, ScoreValues b) differs) =>
        showMarkers && differs(values, _baseline);
    final timeSeconds = _timeInput.seconds;
    return [
      EntryNumberField(
        label: 'Time flown',
        controller: _time,
        enabled: editable && !_zeroed,
        allowDecimal: true,
        changed: changed((a, b) => a.seconds != b.seconds),
        onChanged: (_) => _edit(() {}),
        errorText: editable
            ? _timeInput.error ??
                  workingTimeError(
                    l10n,
                    seconds: timeSeconds,
                    workingTime: data.workingTime,
                  )
            : null,
        hint: timeFlownHint(
          l10n,
          decimals: _decimals,
          seconds: timeSeconds,
          maximum: data.targetTime,
        ),
      ),
      const SizedBox(height: 18),
      if (data.hasLaunchHeight) ...[
        EntryNumberField(
          label: 'Launch height (m)',
          controller: _height,
          enabled: editable && !_zeroed,
          changed: changed((a, b) => a.height != b.height),
          onChanged: (_) => _edit(() {}),
          errorText: editable && _heightInvalid
              ? l10n.reviewHeightInvalid
              : null,
          hint: _zeroed
              ? 'The flight scores zero, so no height is needed.'
              : 'Whole metres. Zero is not valid.',
        ),
        const SizedBox(height: 18),
      ],
      ChangedLabel(
        label: 'Landing',
        changed: changed((a, b) => a.landingId != b.landingId),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      LandingControl(
        table: data.landingTable,
        selected: _landing,
        disabledReason: !editable
            ? (host.isWaiting ? 'Waiting to send.' : '')
            : _zeroed
            ? 'The flight scores zero, so landing is not scored.'
            : _lateLanding
            ? 'Late landing is on, so landing is cleared.'
            : _noLandingBonus
            ? l10n.landingClearedNoBonus
            : null,
        onChanged: (value) => _edit(() => _landing = value),
      ),
      const SizedBox(height: 18),
      if (data.hasNoLandingBonus)
        EntryToggleRow(
          label: l10n.entryNoLandingBonusLabel,
          hint: data.hasLimiterInvalid
              ? l10n.entryNoLandingBonusHintF5l
              : l10n.entryNoLandingBonusHintF3l,
          changed: changed((a, b) => a.noLandingBonus != b.noLandingBonus),
          value: _noLandingBonus,
          onChanged: editable && !_zeroed && !_lateLanding
              ? (value) => _edit(() {
                  _noLandingBonus = value;
                  if (value) _landing = null;
                })
              : null,
        ),
      if (data.hasLateLanding)
        EntryToggleRow(
          label: 'Late landing',
          hint: data.usesLandingZone ? l10n.entryLateLandingHint : null,
          changed: changed((a, b) => a.lateLanding != b.lateLanding),
          value: _lateLanding,
          onChanged: editable && !_zeroed
              ? (value) => _edit(() {
                  _lateLanding = value;
                  if (value) {
                    _landing = null;
                    _noLandingBonus = false;
                  }
                })
              : null,
        ),
      if (data.hasMotorRestart)
        EntryToggleRow(
          label: 'Motor restart',
          hint: 'Time, height and landing are zeroed.',
          changed: changed((a, b) => a.motorRestart != b.motorRestart),
          value: _motorRestart,
          onChanged: editable
              ? (value) => _setZeroing(motorRestart: value)
              : null,
        ),
      if (data.hasOutOfBounds)
        EntryToggleRow(
          label: 'Out of bounds',
          hint: data.usesLandingZone
              ? l10n.entryOutOfBoundsZoneHint
              : 'Landed more than 75 m from the marker.',
          changed: changed((a, b) => a.outOfBounds != b.outOfBounds),
          value: _outOfBounds,
          onChanged: editable
              ? (value) => _setZeroing(outOfBounds: value)
              : null,
        ),
      if (data.hasOverflight)
        EntryToggleRow(
          label: l10n.entryOverflightLabel,
          hint: l10n.entryOverflightHint,
          errorText: host.isRefused('overflight_gt_one_min')
              ? l10n.entryOverflightRefused
              : null,
          changed: changed((a, b) => a.overflight != b.overflight),
          value: _overflight,
          onChanged: editable
              ? (value) => _setZeroing(overflight: value)
              : null,
        ),
      if (data.hasOver30Late)
        EntryToggleRow(
          label: l10n.entryOver30LateLabel,
          hint: l10n.entryOver30LateHint,
          changed: changed((a, b) => a.over30Late != b.over30Late),
          value: _over30Late,
          onChanged: editable
              ? (value) => _setZeroing(over30Late: value)
              : null,
        ),
      if (data.hasLimiterInvalid)
        EntryToggleRow(
          label: l10n.entryLimiterInvalidLabel,
          hint: l10n.entryLimiterInvalidHint,
          changed: changed((a, b) => a.limiterInvalid != b.limiterInvalid),
          value: _limiterInvalid,
          onChanged: editable
              ? (value) => _setZeroing(limiterInvalid: value)
              : null,
        ),
      if (data.hasNoAltitude)
        EntryToggleRow(
          label: 'No altitude recorded',
          hint: 'Time, height and landing are zeroed.',
          changed: changed((a, b) => a.noAltitude != b.noAltitude),
          value: _noAltitude,
          onChanged: editable
              ? (value) => _setZeroing(noAltitude: value)
              : null,
        ),
      const SizedBox(height: 18),
      EntryNumberField(
        label: 'Flight penalty (points)',
        controller: _penalty,
        enabled: editable,
        changed: changed((a, b) => a.penalty != b.penalty),
        onChanged: (_) => _edit(() {}),
        errorText: editable && _penaltyInvalid
            ? l10n.reviewPenaltyInvalid
            : null,
        hint:
            'For an infraction on this flight, such as flying outside '
            'your group. Dropped if this round is dropped.',
      ),
    ];
  }
}
