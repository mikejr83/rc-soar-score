import 'package:material_ui/material_ui.dart';

import '../auth/sign_in_again.dart';
import '../data/self_score_repository.dart';
import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/link_candidate.dart';
import 'is_this_you_card.dart';

/// The "Is this you?" cards of the signed-in account, one per pilot its
/// verified email matches. Loads its own list, so a failure here never takes
/// the contests page with it; a confirmed card calls [onLinked] so the page
/// can show the contests the link brings.
class LinkCandidatesSection extends StatefulWidget {
  const LinkCandidatesSection({this.onLinked, super.key});

  final VoidCallback? onLinked;

  @override
  State<LinkCandidatesSection> createState() => _LinkCandidatesSectionState();
}

class _LinkCandidatesSectionState extends State<LinkCandidatesSection>
    with AutomaticKeepAliveClientMixin {
  Future<List<LinkCandidate>>? _future;
  Object? _repository;
  final _answered = <String>{};
  bool _retrying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repository = context.repository;
    if (_repository != repository) {
      _repository = repository;
      _future = repository.linkCandidates();
    }
  }

  void _retry() {
    if (_retrying) return;
    _retrying = true;
    setState(() {
      _future = context.repository.linkCandidates().whenComplete(() {
        _retrying = false;
      });
    });
  }

  // The section is a lazy list child: a confirmation that finishes after it
  // scrolls away must still reach the page so the new contest shows up.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FutureBuilder<List<LinkCandidate>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // A refused token is the sign-in ending: trying again cannot help.
          final signedOut = snapshot.error is SignedOutException;
          // A retry is out: the new future waits with the old error still
          // shown, so the button is off until it answers.
          final retrying = snapshot.connectionState == ConnectionState.waiting;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    signedOut
                        ? l10n.accountSignInEnded
                        : l10n.isThisYouLoadFailed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (signedOut)
                  TextButton(
                    onPressed: () => signInAgain(context),
                    child: Text(l10n.signInAgainButton),
                  )
                else
                  TextButton(
                    onPressed: retrying ? null : _retry,
                    child: Text(l10n.isThisYouRetry),
                  ),
              ],
            ),
          );
        }
        final shown = [
          for (final candidate in snapshot.data ?? const <LinkCandidate>[])
            if (!_answered.contains(candidate.id)) candidate,
        ];
        if (shown.isEmpty) return const SizedBox.shrink();
        final repository = context.repository;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final candidate in shown) ...[
              IsThisYouCard(
                key: ValueKey(candidate.id),
                candidate: candidate,
                onConfirm: () async {
                  await repository.confirmLinkCandidate(candidate.id);
                  if (!mounted) return;
                  setState(() => _answered.add(candidate.id));
                  widget.onLinked?.call();
                },
                onDecline: () async {
                  await repository.declineLinkCandidate(candidate.id);
                  if (!mounted) return;
                  setState(() => _answered.add(candidate.id));
                },
                onGone: () {
                  if (mounted) setState(() => _answered.add(candidate.id));
                },
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}
