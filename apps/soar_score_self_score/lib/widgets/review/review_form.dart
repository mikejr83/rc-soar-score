import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MaxLengthEnforcement;
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_core/soar_score_core.dart'
    show reviewMessageMaxLength;

import '../../data/score_changes.dart';
import '../../data/self_score_repository.dart';
import '../../data/self_score_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import '../../models/landing_result.dart';
import '../../models/score_review.dart';
import '../../router.dart';
import '../../services/score_values.dart';
import '../../services/flight_time_input.dart';
import '../../session/guest_session_scope.dart';
import '../entry/changed_label.dart';
import '../entry/entry_number_field.dart';
import '../entry/entry_toggle_row.dart';
import '../entry/time_hint.dart';
import '../landing_control.dart';
import 'review_status_card.dart';

/// The review request of one flight (#1174): the score's form prefilled with
/// the stored values, where the pilot (or a helper) changes what looks wrong
/// and sends it to the director.
///
/// It has four looks. With no request and a review available it is editable,
/// and Send stays off until a value differs from the score as entered. With an
/// open request it is read-only with a marker on each value that differs, and
/// says the score is under review. A decided request shows the decision, the
/// director's message when it was rejected, and the values asked for. With no
/// request and none available it says why and shows the score.
class ReviewForm extends StatefulWidget {
  const ReviewForm({
    required this.contestId,
    required this.pilotId,
    required this.data,
    required this.review,
    required this.onReload,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final EntryContext data;
  final ScoreReview review;

  /// Loads the page's data again, after a refusal that says the score or its
  /// review changed.
  final VoidCallback onReload;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

enum _Phase { editing, sending, queued, sent }

class _ReviewFormState extends State<ReviewForm> {
  final _time = TextEditingController();
  final _height = TextEditingController();
  final _penalty = TextEditingController(text: '0');
  final _message = TextEditingController();

  LandingResult? _landing;
  bool _lateLanding = false;
  bool _motorRestart = false;
  bool _outOfBounds = false;
  bool _noAltitude = false;
  bool _overflight = false;
  bool _noLandingBonus = false;
  bool _over30Late = false;
  bool _limiterInvalid = false;

  _Phase _phase = _Phase.editing;

  /// The id of the send in flight; a retry reuses it so the server never
  /// stores the request twice.
  String? _mutationId;
  Timer? _retryTimer;

  /// The request the server holds: the one the page loaded, or the one this
  /// page just sent.
  ScoreReviewRequest? _request;

  /// Why the last send was refused, and whether looking again can help.
  String? _refusal;
  bool _refusalNeedsReload = false;

  /// The score as entered, in the form's terms.
  late final ScoreValues _baseline;

  /// The time the field was filled with, and the exact seconds behind it. The
  /// field types tenths only, but a stored time can have more places, so an
  /// untouched field keeps the stored seconds instead of the rounded text.
  String _loadedTimeText = '';
  double? _loadedSeconds;

  /// Where the page scrolls to: the request's status card, and the queued
  /// notice (both can be on screen together, so they need their own keys).
  final _statusKey = GlobalKey();
  final _queuedKey = GlobalKey();
  final _refusalKey = GlobalKey();
  final _noteKey = GlobalKey();
  final _scroll = ScrollController();

  /// Fields the server named in its last refusal; cleared when edited.
  Set<String> _refusedFields = const {};

  /// Who and what the loaded answer is for, taken when the form is built so a
  /// retry can never send these values under another route's identity.
  late final String _contestId = widget.contestId;
  late final String _pilotId = widget.pilotId;
  late final int _round = widget.data.round;
  late final int _flight = widget.data.flight;

  @override
  void initState() {
    super.initState();
    _baseline = ScoreValues.fromComponents(widget.review.components);
    _request = widget.review.request;
    final onView = _request;
    // The form starts from the score as entered; a request on view shows its
    // own values and note instead.
    if (onView != null && !_editable) {
      _load(ScoreValues.fromComponents(onView.components));
      _message.text = onView.message ?? '';
    } else {
      _load(_baseline);
    }
  }

  /// Whether the pilot can write a request now: a review is available and none
  /// is open or just sent.
  bool get _editable =>
      widget.review.available &&
      !(_request?.isOpen ?? false) &&
      _phase != _Phase.sent;

  void _load(ScoreValues values) {
    final seconds = values.seconds;
    _time.text = seconds == null
        ? ''
        : FlightTimeInput.typed(seconds, decimals: _decimalsFor(seconds));
    _loadedTimeText = _time.text;
    _loadedDecimals = seconds == null ? _decimals : _decimalsFor(seconds);
    _loadedSeconds = seconds;
    _height.text = values.height == null ? '' : '${values.height}';
    _penalty.text = '${values.penalty}';
    _noLandingBonus = widget.data.allowsNoLandingBonus && values.noLandingBonus;
    _lateLanding = values.lateLanding;
    _motorRestart = values.motorRestart && widget.data.hasMotorRestart;
    _outOfBounds = values.outOfBounds;
    _noAltitude = values.noAltitude;
    _overflight = values.overflight;
    _over30Late = values.over30Late;
    _limiterInvalid = values.limiterInvalid;
    _landing = [
      for (final option in widget.data.landingTable)
        if (option.id == values.landingId) option,
    ].firstOrNull;
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _time.dispose();
    _height.dispose();
    _penalty.dispose();
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _zeroed =>
      _outOfBounds ||
      _motorRestart ||
      _noAltitude ||
      _overflight ||
      _over30Late ||
      _limiterInvalid;

  int get _decimals => widget.data.timeDecimalPlaces;

  /// Whether the typed time is under the working time, when the server names
  /// one; a time of the working time or more is refused.
  bool get _underWorkingTime =>
      (_timeInput.seconds ?? 0) < (widget.data.workingTime ?? double.infinity);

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
    penalty: _penaltyValue ?? 0,
  );

  /// The values the markers compare with the score as entered: the form's
  /// while editing, the request's when read-only.
  ScoreValues get _shown => _editable
      ? _values
      : ScoreValues.fromComponents(
          _request?.components ?? widget.review.components,
        );

  bool get _hasChange => !mapEquals(_values.components, _baseline.components);

  bool get _noteTooLong => reviewNoteTooLong(_message.text);

  bool get _valid {
    if (_noteTooLong) return false;
    if (_penaltyValue == null || _penaltyInvalid) return false;
    if (_zeroed) return true;
    if (!_timeInput.isValid || !_underWorkingTime) return false;
    if (widget.data.hasLaunchHeight && (_heightValue ?? 0) <= 0) return false;
    return _lateLanding || _noLandingBonus || _landing != null;
  }

  bool get _canSend =>
      _editable && _phase == _Phase.editing && _hasChange && _valid;

  /// Markers show where the request differs from the score as entered. A
  /// request that was approved has become the score, so it has none.
  bool get _showMarkers => switch (_request?.status) {
    null => _editable,
    // A superseded request that cannot be replaced (the score is locked) is
    // read-only, and its proposal differs from the score as entered.
    ReviewStatus.open ||
    ReviewStatus.rejected ||
    ReviewStatus.superseded => true,
    ReviewStatus.approved => _editable,
  };

  void _update(VoidCallback change) => setState(() {
    _refusal = null;
    // The over-flight refusal is about the time and the switch: editing
    // either takes it away.
    _refusedFields = {..._refusedFields}..remove('overflight_gt_one_min');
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
    _update(() {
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

  void _submit() {
    if (!_canSend) return;
    _mutationId = newReviewMutationId(_pilotId, _round);
    setState(() {
      _refusal = null;
      _phase = _Phase.sending;
    });
    _send();
  }

  /// The proposal being sent, frozen at the first attempt so a retry sends the
  /// same values under the same id.
  Map<String, Object?>? _sending;
  String? _sendingMessage;

  Future<void> _send() async {
    final id = _mutationId;
    if (id == null) return;
    _retryTimer?.cancel();
    final sessions = context.guestSessions;
    final repository = context.repository;
    final components = _sending ??= _values.components;
    final message = _sendingMessage ??= _message.text.trim().isEmpty
        ? null
        : _message.text.trim();
    try {
      final result = await repository.requestReview(
        ReviewSubmission(
          contestId: _contestId,
          pilotId: _pilotId,
          round: _round,
          flight: _flight,
          clientMutationId: id,
          baseScoreRevision: widget.review.scoreRevision,
          components: components,
          message: message,
        ),
      );
      if (!mounted) return;
      switch (result) {
        case ReviewAccepted(:final request):
          scoreChanges.value++;
          setState(() {
            _phase = _Phase.sent;
            _request = request;
            _mutationId = null;
            _sending = null;
            _sendingMessage = null;
            // Read-only now: show what the server holds, not what was typed.
            _load(ScoreValues.fromComponents(request.components));
            _message.text = request.message ?? '';
          });
          _scrollTo(_statusKey);
        case ReviewRefused(:final code, :final fields):
          if (code == 'session_invalid') {
            sessions.clear();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) context.go(homePath);
            });
          }
          setState(() {
            _phase = _Phase.editing;
            _mutationId = null;
            _sending = null;
            _sendingMessage = null;
            _refusedFields = fields;
            // A note the server refused is explained beside its field.
            final onlyNote =
                code == 'validation_failed' &&
                fields.length == 1 &&
                fields.contains('message');
            _refusal = onlyNote
                ? null
                : code == 'validation_failed' &&
                      fields.contains('overflight_gt_one_min')
                ? AppLocalizations.of(context).entryOverflightRefused
                : _refusalText(code);
            _refusalNeedsReload = _reloadHelps(code);
          });
          if (_refusal == null) {
            _scrollTo(_noteKey, top: false);
          } else {
            _scrollTo(_refusalKey);
          }
      }
    } on SelfScoreOfflineException {
      if (!mounted) return;
      setState(() => _phase = _Phase.queued);
      _scrollTo(_queuedKey);
      _retryTimer = Timer(const Duration(seconds: 10), () {
        if (mounted && _phase == _Phase.queued) {
          setState(() => _phase = _Phase.sending);
          _send();
        }
      });
    } on SelfScoreLoadException catch (error) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.editing;
        _mutationId = null;
        _sending = null;
        _sendingMessage = null;
        _refusal = error.message;
        _refusalNeedsReload = false;
      });
      _scrollTo(_refusalKey);
    }
  }

  /// Brings an outcome into view. The list builds lazily and the outcome
  /// cards sit above the fields, so a pilot who has just tapped Send is far
  /// from them: go to the top first so the list builds the card, then settle
  /// on it. [top] false is for a target near the Send button, already built.
  void _scrollTo(GlobalKey key, {bool top = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (top && _scroll.hasClients) _scroll.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = key.currentContext;
        if (!mounted || target == null || !target.mounted) return;
        Scrollable.ensureVisible(
          target,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
        );
      });
    });
  }

  /// Codes after which the score or its review is no longer what the page
  /// showed, so loading them again is the next step.
  static bool _reloadHelps(String code) => const {
    'score_changed',
    'review_already_open',
    'review_closed',
    'score_locked',
    'group_locked',
    'round_locked',
    'contest_locked',
    'review_requests_disabled',
  }.contains(code);

  String _refusalText(String code) {
    final l10n = AppLocalizations.of(context);
    return switch (code) {
      'review_requests_disabled' => l10n.reviewRefusedDisabled,
      'review_already_open' => l10n.reviewRefusedOpen,
      'review_closed' => l10n.reviewRefusedClosed,
      'score_locked' ||
      'group_locked' ||
      'round_locked' ||
      'contest_locked' => l10n.reviewRefusedLocked,
      'score_changed' => l10n.reviewRefusedChanged,
      'no_change' => l10n.reviewRefusedNoChange,
      'validation_failed' => l10n.reviewRefusedValidation,
      'scoring_closed' => l10n.reviewRefusedClosedScoring,
      'session_invalid' => l10n.reviewRefusedSession,
      _ => l10n.reviewRefusedOther,
    };
  }

  String _unavailableText(AppLocalizations l10n) =>
      switch (widget.review.unavailable) {
        ReviewUnavailable.disabled => l10n.reviewRefusedDisabled,
        ReviewUnavailable.locked => l10n.reviewRefusedLocked,
        ReviewUnavailable.closed => l10n.reviewRefusedClosed,
        _ => l10n.reviewUnavailableNotice,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final editable = _editable && _phase == _Phase.editing;
    final shown = _shown;
    final baseline = _baseline;
    bool changed(bool Function(ScoreValues a, ScoreValues b) differs) =>
        _showMarkers && differs(shown, baseline);
    final timeSeconds = _timeInput.seconds;
    final request = _request;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        if (request != null)
          ReviewStatusCard(key: _statusKey, request: request)
        else if (!widget.review.available)
          ReviewNoticeCard(text: _unavailableText(l10n)),
        if (request != null || !widget.review.available)
          const SizedBox(height: 16),
        if (widget.review.locked && widget.review.available) ...[
          ReviewNoticeCard(text: l10n.reviewLockedNote),
          const SizedBox(height: 16),
        ],
        if (_editable) ...[
          Text(l10n.reviewFormIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
        ],
        if (_refusal case final text?) ...[
          Semantics(
            key: _refusalKey,
            liveRegion: true,
            child: Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: scheme.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_refusalNeedsReload) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: widget.onReload,
                        child: Text(l10n.reviewReload),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_phase == _Phase.queued) ...[
          Semantics(
            key: _queuedKey,
            liveRegion: true,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reviewQueuedTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.reviewQueuedBody,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        setState(() => _phase = _Phase.sending);
                        _send();
                      },
                      child: Text(l10n.reviewRetryNow),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        EntryNumberField(
          label: 'Time flown',
          controller: _time,
          enabled: editable && !_zeroed,
          allowDecimal: true,
          changed: changed((a, b) => a.seconds != b.seconds),
          onChanged: (_) => _update(() {}),
          errorText: editable
              ? _timeInput.error ??
                    workingTimeError(
                      l10n,
                      seconds: timeSeconds,
                      workingTime: widget.data.workingTime,
                    )
              : null,
          hint: timeFlownHint(
            l10n,
            decimals: _decimals,
            seconds: timeSeconds,
            maximum: widget.data.targetTime,
          ),
        ),
        const SizedBox(height: 18),
        if (widget.data.hasLaunchHeight) ...[
          EntryNumberField(
            label: 'Launch height (m)',
            controller: _height,
            enabled: editable && !_zeroed,
            changed: changed((a, b) => a.height != b.height),
            onChanged: (_) => _update(() {}),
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
          table: widget.data.landingTable,
          selected: _landing,
          disabledReason: !editable
              ? (_phase == _Phase.editing ? '' : 'Waiting to send.')
              : _zeroed
              ? 'The flight scores zero, so landing is not scored.'
              : _lateLanding
              ? 'Late landing is on, so landing is cleared.'
              : _noLandingBonus
              ? l10n.landingClearedNoBonus
              : null,
          onChanged: (value) => _update(() => _landing = value),
        ),
        const SizedBox(height: 18),
        if (widget.data.allowsNoLandingBonus)
          EntryToggleRow(
            label: l10n.entryNoLandingBonusLabel,
            hint: widget.data.hasLimiterInvalid
                ? l10n.entryNoLandingBonusHintF5l
                : l10n.entryNoLandingBonusHintF3l,
            changed:
                _showMarkers &&
                _noLandingBonus !=
                    (widget.data.allowsNoLandingBonus &&
                        _baseline.noLandingBonus),
            value: _noLandingBonus,
            onChanged: editable && !_zeroed && !_lateLanding
                ? (value) => _update(() {
                    _noLandingBonus = value;
                    if (value) _landing = null;
                  })
                : null,
          ),
        if (widget.data.hasLateLanding)
          EntryToggleRow(
            label: 'Late landing',
            hint: widget.data.usesLandingZone
                ? l10n.entryLateLandingHint
                : null,
            changed: changed((a, b) => a.lateLanding != b.lateLanding),
            value: _lateLanding,
            onChanged: editable && !_zeroed
                ? (value) => _update(() {
                    _lateLanding = value;
                    if (value) {
                      _landing = null;
                      _noLandingBonus = false;
                    }
                  })
                : null,
          ),
        if (widget.data.hasMotorRestart)
          EntryToggleRow(
            label: 'Motor restart',
            hint: 'Time, height and landing are zeroed.',
            changed: changed((a, b) => a.motorRestart != b.motorRestart),
            value: _motorRestart,
            onChanged: editable
                ? (value) => _setZeroing(motorRestart: value)
                : null,
          ),
        if (widget.data.hasOutOfBounds)
          EntryToggleRow(
            label: 'Out of bounds',
            hint: widget.data.usesLandingZone
                ? l10n.entryOutOfBoundsZoneHint
                : 'Landed more than 75 m from the marker.',
            changed: changed((a, b) => a.outOfBounds != b.outOfBounds),
            value: _outOfBounds,
            onChanged: editable
                ? (value) => _setZeroing(outOfBounds: value)
                : null,
          ),
        if (widget.data.hasOverflight)
          EntryToggleRow(
            label: l10n.entryOverflightLabel,
            hint: l10n.entryOverflightHint,
            errorText: _refusedFields.contains('overflight_gt_one_min')
                ? l10n.entryOverflightRefused
                : null,
            changed: changed((a, b) => a.overflight != b.overflight),
            value: _overflight,
            onChanged: editable
                ? (value) => _setZeroing(overflight: value)
                : null,
          ),
        if (widget.data.hasOver30Late)
          EntryToggleRow(
            label: l10n.entryOver30LateLabel,
            hint: l10n.entryOver30LateHint,
            changed: changed((a, b) => a.over30Late != b.over30Late),
            value: _over30Late,
            onChanged: editable
                ? (value) => _setZeroing(over30Late: value)
                : null,
          ),
        if (widget.data.hasLimiterInvalid)
          EntryToggleRow(
            label: l10n.entryLimiterInvalidLabel,
            hint: l10n.entryLimiterInvalidHint,
            changed: changed((a, b) => a.limiterInvalid != b.limiterInvalid),
            value: _limiterInvalid,
            onChanged: editable
                ? (value) => _setZeroing(limiterInvalid: value)
                : null,
          ),
        if (widget.data.hasNoAltitude)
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
          onChanged: (_) => _update(() {}),
          errorText: editable && _penaltyInvalid
              ? l10n.reviewPenaltyInvalid
              : null,
          hint:
              'For an infraction on this flight, such as flying outside '
              'your group. Dropped if this round is dropped.',
        ),
        const SizedBox(height: 18),
        if (_editable || (request?.message?.isNotEmpty ?? false)) ...[
          Text(
            l10n.reviewMessageLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            key: _noteKey,
            controller: _message,
            enabled: editable,
            // The server counts Unicode code points, not the grapheme
            // clusters the field counts, so the limit is checked here.
            maxLength: reviewMessageMaxLength,
            maxLengthEnforcement: MaxLengthEnforcement.none,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => Text(
                  '${_message.text.trim().runes.length}/$reviewMessageMaxLength',
                  style: _noteTooLong ? TextStyle(color: scheme.error) : null,
                ),
            maxLines: 4,
            minLines: 2,
            decoration: InputDecoration(
              hintText: l10n.reviewMessageHint,
              border: const OutlineInputBorder(),
              errorText:
                  editable &&
                      (_noteTooLong || _refusedFields.contains('message'))
                  ? l10n.reviewNoteTooLong(reviewMessageMaxLength)
                  : null,
            ),
            onChanged: (_) => _update(() => _refusedFields = const {}),
          ),
          const SizedBox(height: 12),
        ],
        if (_editable) ...[
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _canSend ? _submit : null,
            child: Text(
              _phase == _Phase.editing ? l10n.reviewSubmit : l10n.reviewSending,
            ),
          ),
          if (!_hasChange) ...[
            const SizedBox(height: 8),
            Text(
              l10n.reviewNoChangeHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Whether a note is over the limit, counted as the server counts it: Unicode
/// code points of the trimmed text, not the grapheme clusters a text field
/// counts.
@visibleForTesting
bool reviewNoteTooLong(String note) =>
    note.trim().runes.length > reviewMessageMaxLength;

final _random = Random();

/// A fresh id for one review request attempt. The random bound is a literal:
/// `1 << 32` is 0 in a browser build.
@visibleForTesting
String newReviewMutationId(String pilotId, int round, {Random? random}) =>
    'review-$pilotId-$round-${DateTime.now().microsecondsSinceEpoch}-'
    '${(random ?? _random).nextInt(0x100000000)}';
