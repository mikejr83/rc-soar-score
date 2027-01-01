import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/preferences/director_time.dart';
import '../../services/scoring/director_review_controller.dart';
import '../../services/scoring/score_components_text.dart';

/// What the director did in the review dialog: the decision, and how the
/// service answered. `null` from [showReviewDecisionDialog] is a cancel.
typedef ReviewDialogResult = ({
  ReviewDecisionOutcome decision,
  ReviewDecisionStatus result,

  /// Whether the decision was made but the public update after it failed and
  /// stays pending on the service (#1187).
  bool publicUpdatePending,
});

/// The most the director's message may hold, as on the service.
const reviewMessageLimit = 500;

/// Opens the dialog in which the director decides [review]: the score now
/// beside the proposed one, the requester's message, and Approve / Reject with
/// a message back. A request whose score moved since can only be closed.
/// On a locked score Approve is off until the director unlocks it; Reject and
/// Close request change no score and keep working.
///
/// The dialog sends the decision itself through [controller], so a refusal is
/// shown in it and the director can try again. It returns once the decision
/// was made, or the review turned out not to be open any more.
Future<ReviewDialogResult?> showReviewDecisionDialog(
  BuildContext context, {
  required DirectorReviewController controller,
  required DirectorReviewDto review,
  required String pilotName,
  required String groupName,
  required List<LandingResult> landings,
  required bool scoreLocked,
  required bool groupLocked,
  required bool retired,
  double latePenaltyPoints = 0,
  bool attempts = false,
}) => showDialog<ReviewDialogResult>(
  context: context,
  builder: (context) => ReviewDecisionDialog(
    controller: controller,
    review: review,
    pilotName: pilotName,
    groupName: groupName,
    landings: landings,
    scoreLocked: scoreLocked,
    groupLocked: groupLocked,
    retired: retired,
    latePenaltyPoints: latePenaltyPoints,
    attempts: attempts,
  ),
);

class ReviewDecisionDialog extends StatefulWidget {
  const ReviewDecisionDialog({
    super.key,
    required this.controller,
    required this.review,
    required this.pilotName,
    required this.groupName,
    required this.landings,
    required this.scoreLocked,
    required this.groupLocked,
    required this.retired,
    this.latePenaltyPoints = 0,
    this.attempts = false,
  });

  /// Whether the contest scores attempts, where no values are a zero.
  final bool attempts;

  final DirectorReviewController controller;
  final DirectorReviewDto review;
  final String pilotName;

  /// What follows "Round N," for the flight: "group A".
  final String groupName;
  final List<LandingResult> landings;

  /// The score has its own lock (cleared from the row menu).
  final bool scoreLocked;

  /// A group or round lock covers the score (cleared from the group menu).
  final bool groupLocked;
  final bool retired;

  /// The discipline's fixed late-landing penalty, shown in a late landing's
  /// breakdown; 0 for the disciplines that deduct none.
  final double latePenaltyPoints;

  bool get locked => scoreLocked || groupLocked;

  @override
  State<ReviewDecisionDialog> createState() => _ReviewDecisionDialogState();
}

class _ReviewDecisionDialogState extends State<ReviewDecisionDialog> {
  final _message = TextEditingController();
  late DirectorReviewDto _review = widget.review;

  /// Whether a decision or reload is out. The route's pop permission follows
  /// it at once (see [_PopWhileIdle]), not on the next rebuild, so an outside
  /// tap or Escape cannot close the dialog in between.
  bool get _busy => !_popGate.canPop.value;
  final _popGate = _PopWhileIdle();
  ModalRoute<Object?>? _route;

  void _setBusy(bool busy) => _popGate.canPop.value = !busy;

  /// A stale answer arrived and the review could not be read again.
  bool _reloadNeeded = false;
  String? _error;

  /// The service said the score moved while the dialog was open.
  bool _staleNow = false;

  bool get _stale => _review.stale || _staleNow;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.unregisterPopEntry(_popGate);
      _route = route;
      _route?.registerPopEntry(_popGate);
    }
  }

  @override
  void dispose() {
    _route?.unregisterPopEntry(_popGate);
    _popGate.canPop.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _decide(ReviewDecisionOutcome decision) async {
    // The first submission keeps the busy state until it finishes: a second
    // callback before the disabled buttons rebuild must not touch it.
    if (_busy) return;
    final words = AppLocalizations.of(context);
    setState(() {
      _setBusy(true);
      _error = null;
    });
    final result = await widget.controller.decide(
      _review,
      decision,
      message: _message.text,
    );
    if (!mounted) return;
    switch (result) {
      case ReviewDecisionStatus.decided || ReviewDecisionStatus.notOpen:
        Navigator.of(context).pop((
          decision: decision,
          result: result,
          publicUpdatePending: widget.controller.publicUpdateWarning != null,
        ));
      case ReviewDecisionStatus.stale:
        await _reloadAfterStale(decision);
      case ReviewDecisionStatus.hostedOnly:
        setState(() {
          _setBusy(false);
          _error = words.reviewNeedsHostedService;
        });
      case ReviewDecisionStatus.failed:
        setState(() {
          _setBusy(false);
          _error =
              widget.controller.decisionFailure?.sentence ??
              words.reviewLoadFailed;
        });
    }
  }

  /// The service said the score moved. Read the review again so the dialog
  /// shows the score that closing the request will keep. Close request stays
  /// off until that read succeeds, and a replacement request (another id) is
  /// never closed from here: the original is treated as closed, so the
  /// replacement can be opened and decided on its own.
  Future<void> _reloadAfterStale(ReviewDecisionOutcome decision) async {
    final words = AppLocalizations.of(context);
    setState(() {
      _setBusy(true);
      _error = null;
    });
    await widget.controller.load();
    if (!mounted) return;
    if (widget.controller.loadFailure != null) {
      setState(() {
        _setBusy(false);
        _reloadNeeded = true;
        _staleNow = true;
        _error = words.reviewLoadFailed;
      });
      return;
    }
    final fresh = widget.controller.reviewFor(_review.assignmentId);
    if (fresh == null || fresh.id != widget.review.id) {
      Navigator.of(context).pop((
        decision: decision,
        result: ReviewDecisionStatus.notOpen,
        publicUpdatePending: false,
      ));
      return;
    }
    setState(() {
      _setBusy(false);
      _reloadNeeded = false;
      _review = fresh;
      // The service decides: a request it now lists as current can be
      // approved or rejected again, with the values it just sent.
      _staleNow = fresh.stale;
      _error = fresh.stale ? words.reviewNowStale : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final review = _review;
    final time = DirectorTime.of(context);
    final requestedAt = time(review.requestedAt);
    final proposed = ScoreComponentsText.describe(
      review.proposedComponents,
      landings: widget.landings,
      latePenaltyPoints: widget.latePenaltyPoints,
      attempts: widget.attempts,
      words: words,
    );
    final current = review.currentComponents.isEmpty && !widget.attempts
        ? words.reviewNoCurrentScore
        : ScoreComponentsText.describe(
            review.currentComponents,
            landings: widget.landings,
            latePenaltyPoints: widget.latePenaltyPoints,
            attempts: widget.attempts,
            words: words,
          );
    final message = review.message?.trim();
    final canDecide = !_busy;
    final canApprove = canDecide && !widget.locked;
    // The decision is out while busy: closing then would skip the refresh
    // that follows it, whatever the service decides.
    return AlertDialog(
      key: const ValueKey('review-dialog'),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words.reviewDialogTitle(widget.pilotName)),
          Text(
            words.reviewDialogWhere(review.round, widget.groupName),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.requestedBy == 'helper'
                    ? words.reviewRequestedByHelper(requestedAt)
                    : words.reviewRequestedByPilot(requestedAt),
                key: const ValueKey('review-requested-by'),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              _labelled(
                theme,
                words.reviewCurrentLabel,
                current,
                const ValueKey('review-current'),
              ),
              const SizedBox(height: 8),
              _labelled(
                theme,
                words.reviewProposedLabel,
                proposed,
                const ValueKey('review-proposed'),
              ),
              if (message != null && message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  words.reviewMessageHeading,
                  style: theme.textTheme.labelMedium,
                ),
                Text(
                  message,
                  key: const ValueKey('review-participant-message'),
                ),
              ],
              if (_stale) ...[
                const SizedBox(height: 12),
                Text(
                  words.reviewStaleNote,
                  key: const ValueKey('review-stale-note'),
                ),
                Text(
                  words.reviewBaseRevision(
                    review.baseScoreRevision,
                    review.scoreRevision,
                  ),
                  key: const ValueKey('review-base-revision'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (widget.locked) ...[
                const SizedBox(height: 12),
                Text(
                  _lockedNote(words),
                  key: const ValueKey('review-locked-note'),
                ),
              ],
              if (widget.retired) ...[
                const SizedBox(height: 12),
                Text(
                  words.reviewRetiredNote,
                  key: const ValueKey('review-retired-note'),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('review-decision-message'),
                controller: _message,
                enabled: !_busy,
                maxLength: reviewMessageLimit,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(
                  labelText: words.reviewDecisionMessageLabel,
                  helperText: words.reviewDecisionMessageHelper,
                  helperMaxLines: 2,
                ),
              ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error,
                    key: const ValueKey('review-error'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('review-cancel'),
          onPressed: _busy
              ? null
              : () {
                  // The live state, not the last frame's: a tap can run
                  // between starting a decision and the rebuild.
                  if (_busy) return;
                  Navigator.of(context).pop();
                },
          child: Text(words.cancelButton),
        ),
        if (_reloadNeeded)
          TextButton(
            key: const ValueKey('review-reload'),
            onPressed: _busy
                ? null
                : () {
                    // The live state: a second tap before the rebuild
                    // must not start a second read that pops again.
                    if (_busy) return;
                    unawaited(
                      _reloadAfterStale(ReviewDecisionOutcome.supersede),
                    );
                  },
            child: Text(words.scoreRefresh),
          ),
        if (_stale)
          Tooltip(
            message: words.reviewCloseTooltip,
            child: FilledButton(
              key: const ValueKey('review-supersede'),
              onPressed: canDecide && !_reloadNeeded
                  ? () => _decide(ReviewDecisionOutcome.supersede)
                  : null,
              child: Text(words.reviewClose),
            ),
          )
        else ...[
          Tooltip(
            message: words.reviewRejectTooltip,
            child: OutlinedButton(
              key: const ValueKey('review-reject'),
              onPressed: canDecide
                  ? () => _decide(ReviewDecisionOutcome.reject)
                  : null,
              child: Text(words.reviewReject),
            ),
          ),
          Tooltip(
            message: words.reviewApproveTooltip,
            child: FilledButton(
              key: const ValueKey('review-approve'),
              onPressed: canApprove
                  ? () => _decide(ReviewDecisionOutcome.approve)
                  : null,
              child: Text(words.reviewApprove),
            ),
          ),
        ],
      ],
    );
  }

  /// What the director does about the lock: only the actions that exist. A
  /// stale request can only be closed, so it says nothing about approving.
  String _lockedNote(AppLocalizations words) {
    if (_stale) return words.reviewLockedNoteStale;
    if (widget.scoreLocked && widget.groupLocked) {
      return words.reviewLockedNoteBoth;
    }
    return widget.groupLocked
        ? words.reviewLockedNoteGroup
        : words.reviewLockedNote;
  }

  Widget _labelled(ThemeData theme, String label, String value, Key key) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(value, key: key, style: theme.textTheme.bodyLarge),
        ],
      );
}

/// Pop permission for the dialog's route that changes the moment a decision
/// starts or ends. `PopScope.canPop` only reaches the route when the widget
/// rebuilds, so an outside tap or Escape could still close the dialog first.
class _PopWhileIdle extends PopEntry<Object?> {
  final canPop = ValueNotifier<bool>(true);

  @override
  ValueListenable<bool> get canPopNotifier => canPop;
}
