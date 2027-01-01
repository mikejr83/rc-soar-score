import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/landing_result.dart';
import '../../services/flight_time_input.dart';
import '../../services/score_components.dart';
import '../../session/score_draft_store.dart';
import '../landing_control.dart';
import 'entry_number_field.dart';
import 'entry_toggle_row.dart';
import 'score_entry_area.dart';
import 'time_hint.dart';

/// One time, a landing and, in some disciplines, a launch height and switches:
/// F5J, F3J, ALES, Thermal Duration, F3L and F5L. The fields shown follow what
/// the server asks for.
class DurationEntryArea extends ScoreEntryArea {
  DurationEntryArea(super.data, super.host);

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

  @override
  void restore(ScoreDraft draft) {
    _time.text = draft.time;
    _height.text = draft.height;
    _penalty.text = draft.penalty;
    _noLandingBonus = draft.noLandingBonus && data.hasNoLandingBonus;
    _lateLanding = draft.lateLanding;
    _motorRestart = draft.motorRestart && data.hasMotorRestart;
    _outOfBounds = draft.outOfBounds;
    _noAltitude = draft.noAltitude;
    _overflight = draft.overflight;
    _over30Late = draft.over30Late;
    _limiterInvalid = draft.limiterInvalid;
    _landing = [
      for (final option in data.landingTable)
        if (option.id == draft.landingId) option,
    ].firstOrNull;
  }

  @override
  void showStored(Map<String, Object?> components) {
    final c = components;
    final seconds = c['time_flown'];
    final height = c['launch_height'];
    final penalty = c['flight_penalty'];
    if (seconds is num) {
      _time.text = FlightTimeInput.typed(
        seconds.toDouble(),
        decimals: _decimalsFor(seconds.toDouble()),
      );
    }
    if (height is num) _height.text = '${height.round()}';
    if (penalty is num) _penalty.text = '${penalty.round()}';
    _noLandingBonus = c['no_landing_bonus'] == true;
    _lateLanding = c['late_landing'] == true;
    _motorRestart = c['motor_restart'] == true;
    _outOfBounds = c['out_of_bounds'] == true;
    _noAltitude = c['no_altitude_recorded'] == true;
    _overflight = c['overflight_gt_one_min'] == true;
    _over30Late = c['overflight_gt_30s'] == true;
    _limiterInvalid = c['limiter_invalid'] == true;
    _landing = [
      for (final option in data.landingTable)
        if (option.id == c['landing']) option,
    ].firstOrNull;
  }

  @override
  ScoreDraft draft({PendingSubmission? pending}) => ScoreDraft(
    time: _time.text,
    height: _height.text,
    penalty: _penalty.text,
    landingId: _landing?.id,
    noLandingBonus: _noLandingBonus,
    lateLanding: _lateLanding,
    motorRestart: _motorRestart,
    outOfBounds: _outOfBounds,
    noAltitude: _noAltitude,
    overflight: _overflight,
    over30Late: _over30Late,
    limiterInvalid: _limiterInvalid,
    pending: pending,
  );

  @override
  void dispose() {
    _time.dispose();
    _height.dispose();
    _penalty.dispose();
  }

  /// Out of bounds, motor restart, over-flight, a landing over 30 seconds late,
  /// an invalid launch limiter and no altitude recorded each score the flight as
  /// zero, so time, height and landing are cleared and disabled.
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
  /// stored value has more, so the read-only form never rounds it.
  int _decimalsFor(double seconds) {
    final fraction = seconds.toStringAsFixed(3).split('.').last;
    final stored = fraction.replaceFirst(RegExp(r'0+$'), '').length;
    return stored > _decimals ? stored : _decimals;
  }

  FlightTimeInput get _timeInput =>
      FlightTimeInput.parse(_time.text, decimals: _decimals);
  int? get _heightValue => int.tryParse(_height.text.trim());
  int? get _penaltyValue => int.tryParse(_penalty.text.trim());

  String? get _heightError {
    if (_zeroed || _height.text.trim().isEmpty) return null;
    final value = _heightValue;
    return value == null || value <= 0
        ? 'Enter whole metres above zero.'
        : null;
  }

  String? get _penaltyError =>
      _penalty.text.trim().isNotEmpty && (_penaltyValue ?? -1) < 0
      ? 'Enter whole points, zero or more.'
      : null;

  @override
  bool get isComplete {
    if (_penaltyValue == null || _penaltyError != null) return false;
    if (_zeroed) return true;
    if (!_timeInput.isValid || !_underWorkingTime) return false;
    if (data.hasLaunchHeight && (_heightValue ?? 0) <= 0) return false;
    return _lateLanding || _noLandingBonus || _landing != null;
  }

  String _summary(AppLocalizations words) {
    // Penalty is rare, so it is named only when one is entered.
    final penalty = (_penaltyValue ?? 0) > 0 ? 'Penalty entered' : null;
    if (_zeroed) {
      return [
        'Zero for the flight: ${_zeroReason(words)}',
        ?penalty,
      ].join(' · ');
    }
    final parts = <String>[
      if (_timeInput.seconds case final seconds?)
        FlightTimeInput.format(seconds, decimals: _decimals),
      if (data.hasLaunchHeight && _heightValue != null) '$_heightValue m',
      if (_lateLanding)
        'late landing'
      else if (_noLandingBonus)
        'no landing bonus'
      else if (_landing != null)
        'landing ${_landing!.points}',
      ?penalty,
    ];
    return parts.join(' · ');
  }

  String _zeroReason(AppLocalizations words) => [
    if (_outOfBounds) 'out of bounds',
    if (_motorRestart) 'motor restart',
    if (_noAltitude) 'no altitude recorded',
    if (_overflight) 'over-flight of more than one minute',
    if (_over30Late) words.zeroReasonOver30Late,
    if (_limiterInvalid) words.zeroReasonLimiterInvalid,
  ].join(', ');

  /// The pilot has acted on the over-flight refusal, whose instruction is the
  /// form's message.
  void _clearOverflightRefusal() =>
      host.clearRefusal('overflight_gt_one_min', withMessage: true);

  void _setZeroing({
    bool? outOfBounds,
    bool? motorRestart,
    bool? noAltitude,
    bool? overflight,
    bool? over30Late,
    bool? limiterInvalid,
  }) {
    host.edit(() {
      // One zero reason at a time: only one status is sent, so turning one
      // on replaces the previous one instead of leaving a switch on that
      // the score would not record.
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
      _clearOverflightRefusal();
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
  Map<String, Object?> get components => buildScoreComponents(
    seconds: _timeInput.seconds,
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
    penalty: _penaltyValue,
  );

  @override
  String? refusalText(Set<String> fields, AppLocalizations words) =>
      fields.contains('overflight_gt_one_min')
      ? words.entryOverflightRefused
      : null;

  String? _landingReason(AppLocalizations words) {
    if (_zeroed) {
      return 'The flight scores zero (${_zeroReason(words)}), so landing is not '
          'scored.';
    }
    if (_lateLanding) return 'Late landing is on, so landing is cleared.';
    if (_noLandingBonus) {
      return words.landingClearedNoBonus;
    }
    return null;
  }

  @override
  List<Widget> buildFields(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final editable = host.isEditable;
    final timeSeconds = _timeInput.seconds;
    // A stored score is only shown, so it is never called wrong.
    final timeError =
        _timeInput.error ??
        (host.isSubmitted
            ? null
            : workingTimeError(
                l10n,
                seconds: timeSeconds,
                workingTime: data.workingTime,
              ));
    return [
      EntryNumberField(
        label: 'Time flown',
        controller: _time,
        enabled: editable && !_zeroed,
        allowDecimal: true,
        onChanged: (_) => host.edit(() {
          host.clearRefusal('time_flown');
          _clearOverflightRefusal();
        }),
        errorText:
            timeError ??
            (host.isRefused('time_flown') ? l10n.scoreFieldRefused : null),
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
          onChanged: (_) => host.edit(() => host.clearRefusal('launch_height')),
          errorText:
              _heightError ??
              (host.isRefused('launch_height') ? l10n.scoreFieldRefused : null),
          hint: _zeroed
              ? 'The flight scores zero, so no height is needed.'
              : 'Whole metres. Zero is not valid.',
        ),
        const SizedBox(height: 18),
      ],
      Text(
        'Landing',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 6),
      LandingControl(
        table: data.landingTable,
        selected: _landing,
        disabledReason: !editable
            ? (host.isSubmitted ? 'Submitted.' : 'Waiting to send.')
            : _landingReason(l10n),
        onChanged: (value) => host.edit(() => _landing = value),
      ),
      const SizedBox(height: 18),
      if (data.hasNoLandingBonus)
        EntryToggleRow(
          label: l10n.entryNoLandingBonusLabel,
          hint: data.hasLimiterInvalid
              ? l10n.entryNoLandingBonusHintF5l
              : l10n.entryNoLandingBonusHintF3l,
          value: _noLandingBonus,
          onChanged: editable && !_zeroed && !_lateLanding
              ? (value) => host.edit(() {
                  _noLandingBonus = value;
                  if (value) _landing = null;
                })
              : null,
        ),
      if (data.hasLateLanding)
        EntryToggleRow(
          label: 'Late landing',
          hint: data.usesLandingZone ? l10n.entryLateLandingHint : null,
          value: _lateLanding,
          onChanged: editable && !_zeroed
              ? (value) => host.edit(() {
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
          value: _overflight,
          onChanged: editable
              ? (value) => _setZeroing(overflight: value)
              : null,
        ),
      if (data.hasOver30Late)
        EntryToggleRow(
          label: l10n.entryOver30LateLabel,
          hint: l10n.entryOver30LateHint,
          value: _over30Late,
          onChanged: editable
              ? (value) => _setZeroing(over30Late: value)
              : null,
        ),
      if (data.hasLimiterInvalid)
        EntryToggleRow(
          label: l10n.entryLimiterInvalidLabel,
          hint: l10n.entryLimiterInvalidHint,
          value: _limiterInvalid,
          onChanged: editable
              ? (value) => _setZeroing(limiterInvalid: value)
              : null,
        ),
      if (data.hasNoAltitude)
        EntryToggleRow(
          label: 'No altitude recorded',
          hint: 'Time, height and landing are zeroed.',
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
        onChanged: (_) => host.edit(() {}),
        errorText: _penaltyError,
        hint:
            'For an infraction on this flight, such as flying outside '
            'your group. Dropped if this round is dropped.',
      ),
    ];
  }

  @override
  List<Widget> buildSummary(BuildContext context, {ScoreDetails? stored}) => [
    Text(
      _summary(AppLocalizations.of(context)),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  ];
}
