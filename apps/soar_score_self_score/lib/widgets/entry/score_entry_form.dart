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
import '../../models/score_submission.dart';
import '../../router.dart';
import '../../services/entered_by_label.dart';
import '../../session/guest_session_scope.dart';
import '../../session/score_draft_store.dart';
import '../review/review_section.dart';
import '../status_chip.dart';
import 'score_entry_area.dart';

/// The score entry form for one flight. Submit is final: the form then becomes
/// read-only and the button goes away.
///
/// This is the frame: the notices, the summary card, Submit, sending and
/// trying again. The fields between them are a [ScoreEntryArea], chosen from
/// what the server asks for, so the frame never asks which discipline it is.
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

class _ScoreEntryFormState extends State<ScoreEntryForm>
    implements ScoreEntryHost {
  late final ScoreEntryArea _area = ScoreEntryArea.of(widget.data, this);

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
    _area.restore(draft);
    _pending = draft.pending;
    if (_pending != null) {
      // The last send never got an answer: send it again with the same id.
      _phase = _Phase.sending;
      WidgetsBinding.instance.addPostFrameCallback((_) => _send());
    }
  }

  @override
  void didUpdateWidget(ScoreEntryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _area.data = widget.data;
  }

  /// Fills the read-only form with the score the server holds.
  void _showStored(SubmittedScore stored) {
    _area.showStored(stored.components);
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
      _area.draft(pending: _pending),
    );
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _scroll.dispose();
    _area.dispose();
    super.dispose();
  }

  // What the entry area asks of the frame.

  @override
  bool get isEditable => _phase == _Phase.editing;

  @override
  bool get isSubmitted => _submitted;

  @override
  bool isRefused(String field) => _rejectedFields.contains(field);

  @override
  void edit(VoidCallback change) => _update(change);

  @override
  void clearRefusal(String field, {bool withMessage = false}) {
    if (!isRefused(field)) return;
    _rejectedFields = {..._rejectedFields}..remove(field);
    if (withMessage) _rejection = null;
  }

  bool get _canSubmit => isEditable && _area.isComplete;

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

  Future<void> _send() async {
    final pending = _pending;
    if (pending == null) return;
    _retryTimer?.cancel();
    final repository = context.repository;
    final drafts = context.scoreDrafts;
    final sessions = context.guestSessions;
    final components = _area.components;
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
        _area.refusalText(rejected.fields.toSet(), l10n) ??
            l10n.scoreRejectedValidation,
      'scoring_closed' => l10n.scoreRejectedClosed,
      'score_locked' => l10n.scoreRejectedLocked,
      'out_of_order' => l10n.scoreRejectedOutOfOrder,
      'stale_matrix' => l10n.scoreRejectedStaleDraw,
      'session_invalid' => l10n.scoreRejectedSession,
      _ => l10n.scoreRejectedOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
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
        ..._area.buildFields(context),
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
                  ..._area.buildSummary(context),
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
