import 'dart:async';
import 'dart:math';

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
import '../../models/score_review.dart';
import '../../router.dart';
import '../../session/guest_session_scope.dart';
import '../entry/typing_bars.dart';
import 'review_area.dart';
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
///
/// This is the frame: the notices, the note, Send, sending and trying again.
/// The values between them are a [ReviewArea], chosen from what the server asks
/// for, so the frame never asks which discipline it is.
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

class _ReviewFormState extends State<ReviewForm>
    with WidgetsBindingObserver
    implements ReviewHost {
  final _message = TextEditingController();

  late final ReviewArea _area = ReviewArea.of(
    widget.data,
    this,
    entered: widget.review.components,
  );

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
    WidgetsBinding.instance.addObserver(this);
    _request = widget.review.request;
    final onView = _request;
    // The form starts from the score as entered; a request on view shows its
    // own values and note instead.
    if (onView != null && !_editable) {
      _area.load(onView.components);
      _message.text = onView.message ?? '';
    } else {
      _area.load(widget.review.components);
    }
  }

  /// Whether the pilot can write a request now: a review is available and none
  /// is open or just sent.
  bool get _editable =>
      widget.review.available &&
      !(_request?.isOpen ?? false) &&
      _phase != _Phase.sent;

  /// The keyboard opened or closed, which changes how much of the page shows.
  @override
  void didChangeMetrics() => _area.reveal();

  @override
  void didUpdateWidget(ReviewForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _area.data = widget.data;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retryTimer?.cancel();
    _area.dispose();
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // What the review area asks of the frame.

  @override
  bool get isEditable => _editable && _phase == _Phase.editing;

  @override
  bool get isWaiting => _phase != _Phase.editing;

  @override
  bool isRefused(String field) => _refusedFields.contains(field);

  @override
  void clearRefusal(String field) =>
      _refusedFields = {..._refusedFields}..remove(field);

  @override
  void edit(VoidCallback change) => setState(() {
    _refusal = null;
    change();
  });

  @override
  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void showSummary() {
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  bool get _noteTooLong => reviewNoteTooLong(_message.text);

  bool get _canSend =>
      isEditable && _area.hasChange && _area.isComplete && !_noteTooLong;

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
    final components = _sending ??= _area.components;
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
            _area.load(request.components);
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
                : (code == 'validation_failed'
                          ? _area.refusalText(
                              fields,
                              AppLocalizations.of(context),
                            )
                          : null) ??
                      _refusalText(code);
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
    final aid = _area.typingAid(context);
    return Column(
      children: [
        if (aid != null) TypingStrip(aid),
        Expanded(
          key: const ValueKey('review-form'),
          child: _buildForm(context),
        ),
        if (aid != null) TypingBar(aid),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final editable = isEditable;
    final request = _request;
    return ListView(
      controller: _scroll,
      // The way from the last attempt to Send has to be built to go there.
      scrollCacheExtent: widget.data.task == null
          ? null
          : const ScrollCacheExtent.pixels(3000),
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
        ..._area.buildFields(
          context,
          shown: _editable
              ? null
              : _request?.components ?? widget.review.components,
          showMarkers: _showMarkers,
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
            onChanged: (_) => edit(() => _refusedFields = const {}),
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
          if (!_area.hasChange) ...[
            const SizedBox(height: 8),
            Text(
              _area.noChangeHint(l10n),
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
