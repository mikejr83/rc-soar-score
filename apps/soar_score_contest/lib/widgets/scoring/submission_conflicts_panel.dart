import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/preferences/director_time.dart';
import '../../services/scoring/score_components_text.dart';
import '../../services/scoring/submission_review_controller.dart';

/// The Scoring page card that lists the participant entries the director's
/// official score won over, each with both values and an Acknowledge button
/// (#1129). It is empty, and so draws nothing, when none waits.
class SubmissionConflictsPanel extends StatelessWidget {
  const SubmissionConflictsPanel({
    super.key,
    required this.controller,
    required this.groupName,
    this.landings = const [],
    this.latePenaltyPoints = 0,
    this.attempts = false,
  });

  /// Whether the contest scores attempts, where no values are a zero.
  final bool attempts;

  final SubmissionReviewController controller;

  /// The contest's landing results, to show a landing by its label.
  final List<LandingResult> landings;

  /// What follows "group" for a conflict's group of a round.
  final String Function(int round, int group) groupName;

  /// The discipline's fixed late-landing penalty, shown in a late landing's
  /// breakdown; 0 for the disciplines that deduct none.
  final double latePenaltyPoints;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (!controller.available) return const SizedBox.shrink();
      final words = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final pending = controller.pending;
      if (pending.isEmpty && controller.conflictLoadFailure == null) {
        return const SizedBox.shrink();
      }
      final time = DirectorTime.of(context);
      return Card(
        key: const ValueKey('submission-conflicts-panel'),
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: ExpansionTile(
          initiallyExpanded: true,
          leading: const Icon(Icons.compare_arrows),
          title: Text(
            words.submissionConflictsTitle(pending.length),
            style: theme.textTheme.titleSmall,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (controller.conflictLoadFailure != null)
              Padding(
                key: const ValueKey('submission-conflicts-load-failed'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(words.submissionConflictsLoadFailed)),
                    TextButton(
                      onPressed: controller.load,
                      child: Text(words.scoreRefresh),
                    ),
                  ],
                ),
              ),
            if (pending.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  words.submissionConflictsIntro,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (controller.acknowledgeFailure case final failure?)
              Padding(
                key: const ValueKey('submission-conflicts-ack-failed'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  failure.sentence,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            for (final conflict in pending)
              _entry(context, words, theme, time, conflict),
          ],
        ),
      );
    },
  );

  Widget _entry(
    BuildContext context,
    AppLocalizations words,
    ThemeData theme,
    TimeText time,
    SubmissionConflictDto conflict,
  ) {
    final yours = conflict.accepted.components;
    final theirs = conflict.competing;
    final values = ScoreComponentsText.describe(
      theirs.components ?? const {},
      landings: landings,
      latePenaltyPoints: latePenaltyPoints,
      attempts: attempts && theirs.components != null,
      words: words,
    );
    final at = theirs.at ?? conflict.createdAt;
    final who = theirs.actorName;
    final busy = controller.isAcknowledging(conflict.id);
    final round = conflict.round;
    final group = conflict.group;
    return Padding(
      key: ValueKey('submission-conflict-${conflict.id.value}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  round == null || group == null
                      ? conflict.pilotName ?? ''
                      : words.submissionConflictWhere(
                          conflict.pilotName ?? '',
                          round,
                          groupName(round, group),
                        ),
                  style: theme.textTheme.titleSmall,
                ),
                if (yours != null)
                  Text(
                    words.submissionConflictYours(
                      ScoreComponentsText.describe(
                        yours,
                        landings: landings,
                        latePenaltyPoints: latePenaltyPoints,
                        attempts: attempts,
                        words: words,
                      ),
                    ),
                  ),
                Text(
                  who == null
                      ? words.submissionConflictTheirsUnknown(time(at), values)
                      : words.submissionConflictTheirs(who, time(at), values),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: words.submissionConflictAcknowledgeTooltip,
            child: OutlinedButton(
              key: ValueKey('submission-conflict-ack-${conflict.id.value}'),
              onPressed: busy
                  ? null
                  : () => unawaited(controller.acknowledge(conflict)),
              child: Text(words.submissionConflictAcknowledge),
            ),
          ),
        ],
      ),
    );
  }
}
