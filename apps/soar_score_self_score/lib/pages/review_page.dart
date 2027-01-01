import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/self_score_repository.dart';
import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/entry_context.dart';
import '../models/score_review.dart';
import '../router.dart';
import '../widgets/loadable_scaffold.dart';
import '../widgets/review/review_form.dart';
import '../widgets/self_score_app_bar.dart';

/// The review request of one flight (#1174): the stored score as a form the
/// pilot or a helper can change and send to the director, or the request that
/// was already sent and what became of it. Only an F5J flight has the form.
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    required this.contestId,
    required this.pilotId,
    required this.roundId,
    this.flight,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final String roundId;
  final int? flight;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  /// Bumped to load the page's data again.
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    final repository = context.repository;
    final l10n = AppLocalizations.of(context);
    final round = int.tryParse(widget.roundId) ?? 0;
    final flight = widget.flight ?? 1;
    final back = scoreEntryPath(
      widget.contestId,
      widget.pilotId,
      widget.roundId,
      flight: widget.flight,
    );
    // Keyed by the route identity: a direct switch to another pilot's review
    // (same route, new parameters) must not keep the previous pilot's answer
    // on screen, with its form and retry timer, while the new one loads.
    return KeyedSubtree(
      key: ValueKey((
        widget.contestId,
        widget.pilotId,
        widget.roundId,
        widget.flight,
      )),
      child: _scaffold(context, repository, l10n, round, flight, back),
    );
  }

  Widget _scaffold(
    BuildContext context,
    SelfScoreRepository repository,
    AppLocalizations l10n,
    int round,
    int flight,
    String back,
  ) {
    return LoadableScaffold<(EntryContext, ScoreReview)>(
      load: () async {
        final entry = await repository.entryContext(
          widget.contestId,
          widget.pilotId,
          round,
          flight: flight,
        );
        final review = await repository.scoreReview(
          widget.contestId,
          widget.pilotId,
          round,
          flight: flight,
        );
        return (entry, review);
      },
      reloadKey: (
        repository,
        widget.contestId,
        widget.pilotId,
        widget.roundId,
        flight,
        _generation,
      ),
      appBar: (context, data) => SelfScoreAppBar(
        title: l10n.reviewPageTitle,
        contextLine: data == null
            ? null
            : [
                data.$1.pilotNumber == null
                    ? data.$1.pilotName
                    : l10n.reviewContextPilot(
                        data.$1.pilotName,
                        data.$1.pilotNumber!,
                      ),
                l10n.reviewContextRound(data.$1.round),
              ].join(' · '),
        onBack: () => context.go(back),
        backLabel: l10n.reviewBackToScore,
        showAccount: false,
      ),
      builder: (context, data) {
        final (entry, review) = data;
        if (!entry.reviewSupported) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.reviewUnavailableNotice,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          );
        }
        return ReviewForm(
          // Keyed by the loaded answer, not the generation: while a reload
          // runs the page still shows the previous answer, and a form built
          // from it must not be reused for the refreshed one (its fields and
          // baseline would be the old score's under the new revision).
          key: ObjectKey(review),
          contestId: widget.contestId,
          pilotId: widget.pilotId,
          data: entry,
          review: review,
          onReload: () => setState(() => _generation++),
        );
      },
    );
  }
}
