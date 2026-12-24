import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../data/score_changes.dart';
import '../../data/self_score_repository.dart';
import '../../data/self_score_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/re_flight_labels.dart';
import '../../models/entry_context.dart';
import '../../models/landing_result.dart';
import '../../models/score_submission.dart';
import '../../router.dart';
import '../../services/entered_by_label.dart';
import '../../services/flight_time_input.dart';
import '../../services/score_components.dart';
import '../../services/score_values.dart';
import '../../session/guest_session_scope.dart';
import '../../session/score_draft_store.dart';
import '../landing_control.dart';
import '../review/review_section.dart';
import '../status_chip.dart';
import 'entry_number_field.dart';
import 'entry_toggle_row.dart';
import 'time_hint.dart';

/// The score entry form for one flight of F5J, F3J, ALES, Thermal Duration, F3L
/// or F5L; the fields shown follow what the server asks for. Submit is final: the
/// form then becomes read-only and the button goes away.
class ScoreEntryForm extends StatefulWidget {
  const ScoreEntryForm({
    required this.contestId,
    required this.pilotId,
    required this.data,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final EntryContext data;

  @override
  State<ScoreEntryForm> createState() => _ScoreEntryFormState();
}

/// Where the flight's score is in its way to the server.
enum _Phase {
  /// The pilot is typing.
  editing,

  /// Sent, no answer yet.
  sending,

  /// The server could not be reached. The score is kept and sent again.
  queued,

  /// The server has the score; the form is read-only.
  accepted,
}

class _ScoreEntryFormState extends State<ScoreEntryForm> {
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
  _Phase _phase = _Phase.editing;
  PendingSubmission? _pending;

  /// The server's own calculation, once it accepted the score.
  String? _flightScore;
  bool _alreadyThere = false;
  ScoreDetails? _details;

  /// Why the server refused the last send, in words for the pilot.
  String? _rejection;
  Set<String> _rejectedFields = const {};
  Timer? _retryTimer;
  bool _restored = false;

  /// Keys the places the page scrolls to after a refusal or an accept.
  final _scroll = ScrollController();
  final _bannerKey = GlobalKey();
  final _queuedKey = GlobalKey();
  final _groupResultsKey = GlobalKey();

  bool get _submitted => _phase == _Phase.accepted;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restored) return;
    _restored = true;
    if (widget.data.alreadySubmitted) {
      // The server has a score, so any draft left from an earlier send that
      // it did answer is stale.
      context.scoreDrafts.clear(
        widget.contestId,
        widget.pilotId,
        widget.data.round,
        flight: widget.data.flight,
      );
      _phase = _Phase.accepted;
      if (widget.data.submittedScore case final stored?) _showStored(stored);
      return;
    }
    final draft = context.scoreDrafts.read(
      widget.contestId,
      widget.pilotId,
      widget.data.round,
      flight: widget.data.flight,
    );
    if (draft == null) return;
    _time.text = draft.time;
    _height.text = draft.height;
    _penalty.text = draft.penalty;
    _noLandingBonus = draft.noLandingBonus && widget.data.allowsNoLandingBonus;
    _lateLanding = draft.lateLanding;
    _motorRestart = draft.motorRestart && widget.data.hasMotorRestart;
    _outOfBounds = draft.outOfBounds;
    _noAltitude = draft.noAltitude;
    _overflight = draft.overflight;
    _over30Late = draft.over30Late;
    _limiterInvalid = draft.limiterInvalid;
    _landing = [
      for (final option in widget.data.landingTable)
        if (option.id == draft.landingId) option,
    ].firstOrNull;
    _pending = draft.pending;
    if (_pending != null) {
      // The last send never got an answer: send it again with the same id.
      _phase = _Phase.sending;
      WidgetsBinding.instance.addPostFrameCallback((_) => _send());
    }
  }

  /// Fills the read-only form with the score the server holds.
  void _showStored(SubmittedScore stored) {
    final c = stored.components;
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
    _noLandingBonus =
        widget.data.allowsNoLandingBonus &&
        ScoreValues.fromComponents(c).noLandingBonus;
    _lateLanding = c['late_landing'] == true;
    _motorRestart = c['motor_restart'] == true;
    _outOfBounds = c['out_of_bounds'] == true;
    _noAltitude = c['no_altitude_recorded'] == true;
    _overflight = c['overflight_gt_one_min'] == true;
    _over30Late = c['overflight_gt_30s'] == true;
    _limiterInvalid = c['limiter_invalid'] == true;
    _landing = [
      for (final option in widget.data.landingTable)
        if (option.id == c['landing']) option,
    ].firstOrNull;
    _flightScore = stored.flightScore;
    _details = stored.details;
  }

  /// [setState] that also keeps the draft on this phone.
  void _update(VoidCallback change) {
    setState(change);
    _saveDraft();
  }

  void _saveDraft() {
    if (_submitted) return;
    context.scoreDrafts.write(
      widget.contestId,
      widget.pilotId,
      widget.data.round,
      flight: widget.data.flight,
      ScoreDraft(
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
        pending: _pending,
      ),
    );
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _scroll.dispose();
    _time.dispose();
    _height.dispose();
    _penalty.dispose();
    super.dispose();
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

  int get _decimals => widget.data.timeDecimalPlaces;

  /// Whether the typed time is under the working time, when the server names
  /// one; a time of the working time or more is refused.
  bool get _underWorkingTime =>
      (_timeInput.seconds ?? 0) < (widget.data.workingTime ?? double.infinity);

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

  bool get _canSubmit {
    if (_phase != _Phase.editing ||
        _penaltyValue == null ||
        _penaltyError != null) {
      return false;
    }
    if (_zeroed) return true;
    if (!_timeInput.isValid || !_underWorkingTime) return false;
    if (widget.data.hasLaunchHeight && (_heightValue ?? 0) <= 0) return false;
    return _lateLanding || _noLandingBonus || _landing != null;
  }

  String get _summary {
    // Penalty is rare, so it is named only when one is entered.
    final penalty = (_penaltyValue ?? 0) > 0 ? 'Penalty entered' : null;
    if (_zeroed) {
      return ['Zero for the flight: $_zeroReason', ?penalty].join(' · ');
    }
    final parts = <String>[
      if (_timeInput.seconds case final seconds?)
        FlightTimeInput.format(seconds, decimals: _decimals),
      if (widget.data.hasLaunchHeight && _heightValue != null)
        '$_heightValue m',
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

  String get _zeroReason => [
    if (_outOfBounds) 'out of bounds',
    if (_motorRestart) 'motor restart',
    if (_noAltitude) 'no altitude recorded',
    if (_overflight) 'over-flight of more than one minute',
    if (_over30Late) AppLocalizations.of(context).zeroReasonOver30Late,
    if (_limiterInvalid) AppLocalizations.of(context).zeroReasonLimiterInvalid,
  ].join(', ');

  /// Takes the over-flight refusal away, the banner that carries its
  /// instruction too: the pilot has acted on it. Other refusals stay.
  void _clearOverflightRefusal() {
    if (!_rejectedFields.contains('overflight_gt_one_min')) return;
    _rejectedFields = {..._rejectedFields}..remove('overflight_gt_one_min');
    _rejection = null;
  }

  void _setZeroing({
    bool? outOfBounds,
    bool? motorRestart,
    bool? noAltitude,
    bool? overflight,
    bool? over30Late,
    bool? limiterInvalid,
  }) {
    _update(() {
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

  String _newMutationId() =>
      newEntryMutationId(widget.pilotId, widget.data.round);

  void _submit() {
    if (!_canSubmit) return;
    // One id per attempt; a retry reuses it so the server never stores the
    // score twice.
    _pending = PendingSubmission(
      mutationId: _newMutationId(),
      matrixRevision: widget.data.matrixRevision,
    );
    _rejection = null;
    _rejectedFields = const {};
    _update(() => _phase = _Phase.sending);
    _send();
  }

  Map<String, Object?> get _components => buildScoreComponents(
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
    penalty: _penaltyValue,
  );

  Future<void> _send() async {
    final pending = _pending;
    if (pending == null) return;
    _retryTimer?.cancel();
    final repository = context.repository;
    final drafts = context.scoreDrafts;
    final sessions = context.guestSessions;
    final components = _components;
    try {
      final result = await repository.submitScore(
        ScoreSubmission(
          contestId: widget.contestId,
          pilotId: widget.pilotId,
          round: widget.data.round,
          matrixRevision: pending.matrixRevision,
          clientMutationId: pending.mutationId,
          components: components,
          flight: widget.data.flight,
        ),
      );
      if (!mounted) return;
      switch (result) {
        case ScoreAccepted(:final flightScore, :final details):
          _accept(flightScore, details, alreadyThere: false);
        case ScoreAlreadySubmitted(:final flightScore, :final details):
          _accept(flightScore, details, alreadyThere: true);
        case ScoreRejected(:final code):
          // The server ended the session: drop it so nothing routes from it.
          if (code == 'session_invalid') {
            sessions.clear();
            // The draft stays stored; opening the link again restores it.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) context.go(homePath);
            });
          }
          // Nothing was stored. The next try is a new attempt with a new id.
          setState(() {
            _pending = null;
            _phase = _Phase.editing;
            _rejection = _rejectionText(result);
            _rejectedFields = result.fields.toSet();
          });
          _saveDraft();
          // A dead session goes home, so there is nothing to scroll to.
          if (code != 'session_invalid') {
            _scrollTo(bottom: false, key: _bannerKey);
          }
      }
      if (_submitted) {
        drafts.clear(
          widget.contestId,
          widget.pilotId,
          widget.data.round,
          flight: widget.data.flight,
        );
      }
    } on SelfScoreOfflineException {
      if (!mounted) return;
      setState(() => _phase = _Phase.queued);
      _scrollTo(bottom: false, key: _queuedKey);
      _retryTimer = Timer(const Duration(seconds: 10), () {
        if (mounted && _phase == _Phase.queued) {
          setState(() => _phase = _Phase.sending);
          _send();
        }
      });
    } on SelfScoreLoadException catch (error) {
      if (!mounted) return;
      setState(() {
        _pending = null;
        _phase = _Phase.editing;
        _rejection = error.message;
      });
      _saveDraft();
      _scrollTo(bottom: false, key: _bannerKey);
    }
  }

  void _accept(
    String? flightScore,
    ScoreDetails? details, {
    required bool alreadyThere,
  }) {
    setState(() {
      _phase = _Phase.accepted;
      _pending = null;
      _flightScore = flightScore;
      _details = details;
      _alreadyThere = alreadyThere;
      _rejection = null;
    });
    scoreChanges.value++;
    _scrollTo(bottom: true, key: _groupResultsKey);
  }

  /// Moves the page once the new layout is built. A refusal adds a banner
  /// above the fields and an accept swaps Submit for the group results
  /// button; either leaves the old scroll offset pointing at nothing. The
  /// list builds lazily, so the target widget may not exist yet: scroll by
  /// offset first, then settle on the widget.
  void _scrollTo({required bool bottom, required GlobalKey key}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scroll.hasClients) return;
      final animate = !MediaQuery.disableAnimationsOf(context);
      final offset = bottom ? _scroll.position.maxScrollExtent : 0.0;
      if (animate) {
        await _scroll.animateTo(
          offset,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(offset);
      }
      if (!mounted) return;
      final target = key.currentContext;
      if (target == null || !target.mounted) return;
      await Scrollable.ensureVisible(
        target,
        alignment: bottom ? 1 : 0,
        duration: animate ? const Duration(milliseconds: 100) : Duration.zero,
      );
    });
  }

  /// What the server made of the score, in its own numbers.
  String _acceptedLine(AppLocalizations l10n) {
    final score = _flightScore;
    if (_alreadyThere) {
      return score == null
          ? l10n.scoreAlreadyThere
          : l10n.scoreAlreadyThereWith(score);
    }
    if (score == null) return l10n.scoreAcceptedNoValue;
    // Only an official score is called official; until then it is the
    // server's calculation and can still change.
    return _details?.official ?? false
        ? l10n.scoreAcceptedLine(score)
        : l10n.scoreCalculatedLine(score);
  }

  /// The numbers the server kept with the score, one per line.
  List<String> _detailLines(AppLocalizations l10n) {
    final details = _details;
    if (details == null) return const [];
    return [
      if (details.rawScore case final value?) l10n.scoreRawLine(value),
      if (details.roundScore case final value?) l10n.scoreRoundLine(value),
      if (details.cumulativePenalty case final value?)
        l10n.scorePenaltyLine(value),
      if (details.enteredBy case final name?)
        enteredByLabel(l10n, name, details.enteredAt, isYou: false),
    ];
  }

  String _rejectionText(ScoreRejected rejected) {
    final l10n = AppLocalizations.of(context);
    return switch (rejected.code) {
      'validation_failed' =>
        rejected.fields.contains('overflight_gt_one_min')
            ? l10n.entryOverflightRefused
            : l10n.scoreRejectedValidation,
      'scoring_closed' => l10n.scoreRejectedClosed,
      'score_locked' => l10n.scoreRejectedLocked,
      'out_of_order' => l10n.scoreRejectedOutOfOrder,
      'stale_matrix' => l10n.scoreRejectedStaleDraw,
      'session_invalid' => l10n.scoreRejectedSession,
      _ => l10n.scoreRejectedOther,
    };
  }

  String? get _landingReason {
    if (_zeroed) {
      return 'The flight scores zero ($_zeroReason), so landing is not '
          'scored.';
    }
    if (_lateLanding) return 'Late landing is on, so landing is cleared.';
    if (_noLandingBonus) {
      return AppLocalizations.of(context).landingClearedNoBonus;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final timeSeconds = _timeInput.seconds;
    final l10n = AppLocalizations.of(context);
    // A stored score is only shown, so it is never called wrong.
    final timeError =
        _timeInput.error ??
        (_submitted
            ? null
            : workingTimeError(
                l10n,
                seconds: timeSeconds,
                workingTime: widget.data.workingTime,
              ));
    final editable = _phase == _Phase.editing;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 44),
            alignment: Alignment.centerLeft,
            foregroundColor: scheme.primary,
          ),
          onPressed: () =>
              context.go(pilotPath(widget.contestId, widget.pilotId)),
          icon: const Icon(Icons.format_list_bulleted, size: 20),
          label: Text('All rounds for ${widget.data.pilotName}'),
        ),
        Text(
          'Rounds you have scored show View. Submitted scores are '
          'read-only. Review requests are made from View.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (widget.data.reFlight != null) ...[
          Row(
            children: [
              StatusChip(
                label: l10n.reFlightChip,
                icon: Icons.replay,
                style: StatusChipStyle.filled,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reFlightGroup(widget.data.reFlight!),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.reFlightEntryNotice,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_submitted) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(
              label: 'Submitted',
              icon: Icons.check_circle_outline,
              style: StatusChipStyle.tonal,
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (_rejection case final message?) ...[
          Semantics(
            key: _bannerKey,
            liveRegion: true,
            child: Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: scheme.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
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
                      l10n.scoreQueuedTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.scoreQueuedBody,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        _update(() => _phase = _Phase.sending);
                        _send();
                      },
                      child: Text(l10n.scoreRetryNow),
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
          onChanged: (_) => _update(() {
            _rejectedFields = {..._rejectedFields}..remove('time_flown');
            _clearOverflightRefusal();
          }),
          errorText:
              timeError ??
              (_rejectedFields.contains('time_flown')
                  ? l10n.scoreFieldRefused
                  : null),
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
            onChanged: (_) => _update(
              () =>
                  _rejectedFields = {..._rejectedFields}
                    ..remove('launch_height'),
            ),
            errorText:
                _heightError ??
                (_rejectedFields.contains('launch_height')
                    ? l10n.scoreFieldRefused
                    : null),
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
          table: widget.data.landingTable,
          selected: _landing,
          disabledReason: !editable
              ? (_submitted ? 'Submitted.' : 'Waiting to send.')
              : _landingReason,
          onChanged: (value) => _update(() => _landing = value),
        ),
        const SizedBox(height: 18),
        if (widget.data.allowsNoLandingBonus)
          EntryToggleRow(
            label: l10n.entryNoLandingBonusLabel,
            hint: widget.data.hasLimiterInvalid
                ? l10n.entryNoLandingBonusHintF5l
                : l10n.entryNoLandingBonusHintF3l,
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
            value: _outOfBounds,
            onChanged: editable
                ? (value) => _setZeroing(outOfBounds: value)
                : null,
          ),
        if (widget.data.hasOverflight)
          EntryToggleRow(
            label: l10n.entryOverflightLabel,
            hint: l10n.entryOverflightHint,
            errorText: _rejectedFields.contains('overflight_gt_one_min')
                ? l10n.entryOverflightRefused
                : null,
            value: _overflight,
            onChanged: editable
                ? (value) => _setZeroing(overflight: value)
                : null,
          ),
        if (widget.data.hasOver30Late)
          EntryToggleRow(
            label: l10n.entryOver30LateLabel,
            hint: l10n.entryOver30LateHint,
            value: _over30Late,
            onChanged: editable
                ? (value) => _setZeroing(over30Late: value)
                : null,
          ),
        if (widget.data.hasLimiterInvalid)
          EntryToggleRow(
            label: l10n.entryLimiterInvalidLabel,
            hint: l10n.entryLimiterInvalidHint,
            value: _limiterInvalid,
            onChanged: editable
                ? (value) => _setZeroing(limiterInvalid: value)
                : null,
          ),
        if (widget.data.hasNoAltitude)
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
          onChanged: (_) => _update(() {}),
          errorText: _penaltyError,
          hint:
              'For an infraction on this flight, such as flying outside '
              'your group. Dropped if this round is dropped.',
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _submitted ? 'Submitted score' : 'Check before you submit',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.data.alreadySubmitted &&
                    widget.data.submittedScore == null)
                  Text(
                    l10n.scoreExistingReadOnly,
                    style: theme.textTheme.titleMedium,
                  )
                else ...[
                  Text(
                    _summary,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (_submitted) ...[
                    const SizedBox(height: 8),
                    Text(
                      _acceptedLine(l10n),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    for (final line in _detailLines(l10n))
                      Text(line, style: theme.textTheme.bodyMedium),
                  ],
                ],
                const SizedBox(height: 8),
                Text(
                  _submitted
                      ? 'This flight is read-only.'
                      : 'Submit is final. After you submit, this flight '
                            'is read-only.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_submitted)
          ReviewSection(
            contestId: widget.contestId,
            pilotId: widget.pilotId,
            round: widget.data.round,
            flight: widget.data.flight,
          ),
        if (!_submitted) ...[
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _canSubmit ? _submit : null,
            child: Text(
              _phase == _Phase.editing ? 'Submit score' : l10n.scoreSending,
            ),
          ),
        ] else ...[
          const SizedBox(height: 16),
          FilledButton(
            key: _groupResultsKey,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () => context.go(
              groupResultsPath(
                widget.contestId,
                widget.pilotId,
                '${widget.data.round}',
                // The results are those of the group of the flight being
                // viewed, the original's too: without it the counting
                // flight's group is shown, which a re-flight can make another.
                flight: widget.data.flight,
              ),
            ),
            child: Text(l10n.seeGroupResults),
          ),
        ],
      ],
    );
  }
}

final _random = Random();

/// A fresh id for one submit attempt.
///
/// The random bound is written as a literal: `1 << 32` is 0 in a browser
/// build, where shifts are 32-bit, and `nextInt(0)` throws there.
@visibleForTesting
String newEntryMutationId(String pilotId, int round, {Random? random}) =>
    'entry-$pilotId-$round-${DateTime.now().microsecondsSinceEpoch}-'
    '${(random ?? _random).nextInt(0x100000000)}';
