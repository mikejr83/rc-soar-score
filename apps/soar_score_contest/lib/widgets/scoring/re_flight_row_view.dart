import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/re_flight_link.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/scoring/scoring_row.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import 'group_name.dart';

/// Whether one of two compared flights supplies the pilot's round score.
enum ReFlightFlightState { counts, notCounted, waiting, notFlown }

/// One of the two flights compared for a pilot who flies again without having
/// been granted the re-flight.
class ReFlightComparison {
  const ReFlightComparison({
    required this.name,
    required this.score,
    required this.state,
  });

  final String name;

  /// The score in the flight's own group, or null before it is calculated.
  final double? score;
  final ReFlightFlightState state;
}

/// What one scoring row shows about the re-flight its flight takes part in,
/// in the page's words.
class ReFlightRowView {
  const ReFlightRowView({
    required this.role,
    required this.title,
    required this.text,
    required this.reason,
    this.claimWhere,
    this.mark,
    this.markIcon,
    this.comparison = const [],
    this.counts,
    this.goLabel,
    this.onGo,
    this.offersCancel = false,
    this.cancelNote,
    this.cancelNoteLocked = false,
    this.onCancel,
  });

  /// The view of [row], or null when no re-flight touches it. [onGo] opens
  /// the group the claimant flies in, and [onCancel] cancels a move.
  static ReFlightRowView? of({
    required AppLocalizations words,
    required ScoringPageData data,
    required Round round,
    required ScoringRow row,
    required RoundResults? results,
    required ValueChanged<int> onGo,
    required ValueChanged<ReFlight> onCancel,
  }) {
    final link = row.link;
    if (link == null) return null;
    final reFlight = link.reFlight;
    final pilot = row.pilot.name;
    String groupName(int group) => words.scoreToolbarGroupChoice(
      scoringGroupName(words, data, round, group),
    );
    final here = groupName(row.assignment.group);
    final there = groupName(link.other.group);
    final moved = reFlight.type == ReFlightType.moveToGroup;

    RoundFlightResult? flightOf(MatrixAssignment a) => results?.flights
        .where(
          (f) =>
              f.participationId == a.contestParticipationId &&
              f.group == a.group &&
              f.flightSequence == a.flightSequence,
        )
        .firstOrNull;

    final comparison = <ReFlightComparison>[];
    bool? counts;
    if (link.isBetterOfTwo) {
      final own = flightOf(row.assignment);
      final other = flightOf(link.other);
      final both = own != null && other != null;
      ReFlightComparison line(
        MatrixAssignment a,
        String name,
        RoundFlightResult? f,
      ) => ReFlightComparison(
        name: name,
        score: f?.result.groupScore,
        state: both
            ? f!.result.isSelected
                  ? ReFlightFlightState.counts
                  : ReFlightFlightState.notCounted
            : data.slotOf(a.id)?.officialScore == null
            ? ReFlightFlightState.notFlown
            : ReFlightFlightState.waiting,
      );
      final lines = [
        line(row.assignment, here, own),
        line(link.other, there, other),
      ];
      // The original first, whichever row is open.
      comparison.addAll(
        link.role == ReFlightRole.acceptedOriginal ? lines : lines.reversed,
      );
      if (both) counts = own.result.isSelected;
    }

    final (String title, String text) = switch (link.role) {
      ReFlightRole.claimedOriginal => (
        words.reFlyBandGrantedTitle,
        words.reFlyBandOriginalText(pilot, there, round.ordinal, here),
      ),
      ReFlightRole.claimedFlight => (
        words.reFlyBandGrantedTitle,
        words.reFlyBandFlightText(pilot, round.ordinal, there),
      ),
      ReFlightRole.acceptedOriginal => (
        words.reFlyBandBetterTitle,
        words.reFlyBandBetterText(pilot, there, round.ordinal),
      ),
      ReFlightRole.acceptedFlight => (
        words.reFlyBandBetterTitle,
        words.reFlyBandBetterText(pilot, here, round.ordinal),
      ),
    };
    final (String? mark, IconData? icon) = switch (link.role) {
      // A moved pilot's flight is marked with the group it came from.
      ReFlightRole.claimedFlight when !moved => (
        words.reFlyMarkGranted,
        Icons.replay,
      ),
      ReFlightRole.acceptedFlight => (
        words.reFlyMarkAccepted,
        Icons.how_to_reg,
      ),
      _ => (null, null),
    };
    final claimedOriginal = link.role == ReFlightRole.claimedOriginal;
    // A move has no group of its own, so its rows carry the cancel action.
    final offersCancel =
        moved && (claimedOriginal || link.role == ReFlightRole.claimedFlight);
    final block = offersCancel ? data.cancelBlock(reFlight) : null;
    return ReFlightRowView(
      role: link.role,
      title: title,
      text: text,
      reason: words.reFlyStripReason(reFlight.reason),
      claimWhere: !claimedOriginal
          ? null
          : moved
          ? words.reFlyRowFliesInRound(NextStepText.group(link.other.group))
          : words.reFlyRowFliesIn(there),
      mark: mark,
      markIcon: icon,
      comparison: comparison,
      counts: counts,
      goLabel: claimedOriginal ? words.reFlyBandGo(there) : null,
      onGo: claimedOriginal ? () => onGo(link.other.group) : null,
      offersCancel: offersCancel,
      cancelNote: cancelReFlightNote(words, block),
      cancelNoteLocked:
          block == CancelReFlightBlock.locked ||
          block == CancelReFlightBlock.scoreLocked,
      onCancel: offersCancel && block == null ? () => onCancel(reFlight) : null,
    );
  }

  final ReFlightRole role;
  final String title;
  final String text;
  final String reason;

  /// For a claimed original: where the pilot flies instead.
  final String? claimWhere;

  /// The flag under the pilot's name, such as "Re-Flight granted".
  final String? mark;
  final IconData? markIcon;
  final List<ReFlightComparison> comparison;

  /// For a better-of-two flight with both results: whether this one counts.
  final bool? counts;
  final String? goLabel;
  final VoidCallback? onGo;

  /// Whether the row menu offers to cancel the re-flight.
  final bool offersCancel;
  final String? cancelNote;
  final bool cancelNoteLocked;
  final VoidCallback? onCancel;
}

/// Why a re-flight cannot be cancelled, in the menu's words.
String? cancelReFlightNote(
  AppLocalizations words,
  CancelReFlightBlock? block,
) => switch (block) {
  null => null,
  CancelReFlightBlock.contestCompleted => words.reFlyNoteCompleted,
  CancelReFlightBlock.administrationLocked => words.reFlyNoteAdminLocked,
  CancelReFlightBlock.locked => words.reFlyNoteLocked,
  CancelReFlightBlock.scoreLocked => words.reFlyRowNoteScoreLocked,
  CancelReFlightBlock.finalized => words.reFlyCancelNoteFinalized,
  CancelReFlightBlock.followUp => words.reFlyCancelNoteFollowUp,
  CancelReFlightBlock.hasScores => words.reFlyCancelNoteScores,
};

/// The re-flight block at the top of an open row: what the re-flight means for
/// this flight, both scores where the better one counts, and its reason.
class ReFlightBand extends StatelessWidget {
  const ReFlightBand({super.key, required this.view, required this.rowKey});

  final ReFlightRowView view;

  /// Builds the keys of the row.
  final String Function(String name) rowKey;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: ValueKey(rowKey('refly-band')),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.replay, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${view.title}. ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: view.text),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (view.goLabel case final label?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                key: ValueKey(rowKey('refly-go')),
                onPressed: view.onGo,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(label),
              ),
            ),
          for (final (index, line) in view.comparison.indexed)
            _comparison(context, words, index, line),
          const SizedBox(height: 8),
          Text(view.reason, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _comparison(
    BuildContext context,
    AppLocalizations words,
    int index,
    ReFlightComparison line,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final counted = line.state == ReFlightFlightState.counts;
    final struck = line.state == ReFlightFlightState.notCounted;
    final (IconData icon, String state) = switch (line.state) {
      ReFlightFlightState.counts => (Icons.check_circle, words.reFlyBandCounts),
      ReFlightFlightState.notCounted => (
        Icons.do_not_disturb_on_outlined,
        words.reFlyBandNotCounted,
      ),
      ReFlightFlightState.waiting => (Icons.schedule, words.reFlyBandWaiting),
      ReFlightFlightState.notFlown => (Icons.schedule, words.reFlyBandNotFlown),
    };
    return MergeSemantics(
      child: Container(
        key: ValueKey(rowKey('refly-compare-$index')),
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: counted ? scheme.primaryContainer : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: counted ? scheme.primary : scheme.outlineVariant,
            width: counted ? 2 : 1,
          ),
        ),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(line.name),
            if (line.score case final score?)
              Text(
                score.toStringAsFixed(1),
                style: TextStyle(
                  fontFeatures: const [FontFeature.tabularFigures()],
                  decoration: struck ? TextDecoration.lineThrough : null,
                ),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16),
                const SizedBox(width: 4),
                Flexible(child: Text(state)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
