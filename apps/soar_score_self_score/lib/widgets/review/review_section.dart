import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../data/self_score_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../models/score_review.dart';
import '../../router.dart';
import '../status_chip.dart';

/// The review card under a submitted score (#1174): the Request review button
/// when the director takes requests and the score is open to one, or where a
/// request stands. It loads on its own: a progress indicator while loading, a
/// message with Try again when the load fails, and nothing when no review can
/// be requested and none exists. A failed load never hides the score.
class ReviewSection extends StatefulWidget {
  const ReviewSection({
    required this.contestId,
    required this.pilotId,
    required this.round,
    required this.flight,
    this.onLoaded,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final int round;
  final int flight;

  /// Called when a load ends, well or not: the card may now have another
  /// height.
  final VoidCallback? onLoaded;

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  Future<ScoreReview>? _review;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _review ??= _load();
  }

  // async, so a repository that throws before returning a future still lands
  // in the error state.
  Future<ScoreReview> _load() async {
    try {
      return await context.repository.scoreReview(
        widget.contestId,
        widget.pilotId,
        widget.round,
        flight: widget.flight,
      );
    } finally {
      if (mounted) widget.onLoaded?.call();
    }
  }

  void _retry() {
    final next = _load();
    setState(() {
      _review = next;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ScoreReview>(
    future: _review,
    builder: (context, snapshot) {
      final l10n = AppLocalizations.of(context);
      if (snapshot.connectionState != ConnectionState.done) {
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.loading),
          ),
        );
      }
      if (snapshot.hasError) {
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.reviewStatusLoadFailed),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _retry,
                    child: Text(l10n.reviewStatusRetry),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final review = snapshot.data!;
      final request = review.request;
      // A decided request is shown until the pilot can ask again.
      if (request == null && !review.available) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final open = request?.isOpen ?? false;
      final canRequest = review.available && !open;
      final path = reviewPath(
        widget.contestId,
        widget.pilotId,
        '${widget.round}',
        flight: widget.flight,
      );
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.reviewSectionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (request != null) ...[
                  StatusChip(
                    label: switch (request.status) {
                      ReviewStatus.open => l10n.reviewPendingTitle,
                      ReviewStatus.approved => l10n.reviewApprovedTitle,
                      ReviewStatus.rejected => l10n.reviewRejectedTitle,
                      ReviewStatus.superseded => l10n.reviewSupersededTitle,
                    },
                    icon: Icons.rate_review_outlined,
                    style: open
                        ? StatusChipStyle.filled
                        : StatusChipStyle.tonal,
                  ),
                  const SizedBox(height: 8),
                ],
                if (request == null || canRequest)
                  Text(
                    l10n.reviewSectionIntro,
                    style: theme.textTheme.bodyMedium,
                  ),
                if (review.locked && review.available) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.reviewLockedNote,
                    key: const ValueKey('review-locked-note'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 12),
                if (canRequest)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => context.go(path),
                    icon: const Icon(Icons.rate_review_outlined, size: 20),
                    label: Text(l10n.reviewRequestAction),
                  )
                else
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => context.go(path),
                    icon: const Icon(Icons.visibility_outlined, size: 20),
                    label: Text(l10n.reviewViewAction),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
