import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/matrix/draw_form_check.dart';
import '../../services/scoring/re_flight_row.dart';

/// A pilot's round when a re-flight is involved: every flight with its
/// normalized score, which one counted and whether the pilot claimed the
/// re-flight, then the round's re-flights, pending and cancelled ones
/// included (they are left out of the list of groups).
class ReFlightDetailDialog extends StatelessWidget {
  const ReFlightDetailDialog({
    super.key,
    required this.pilot,
    required this.detail,
    required this.decimals,
  });

  final String pilot;
  final ReFlightDetail detail;

  /// How many decimals a score shows.
  final int decimals;

  String _group(int group) => DrawFormCheck.groupLetter(group - 1);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      key: const ValueKey('re-flight-detail-dialog'),
      title: Text(words.reFlightDetailTitle(detail.round, pilot)),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                words.reFlightDetailFlightsHeading,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              if (detail.flights.isEmpty)
                Text(words.reFlightDetailNoFlights)
              else
                for (final flight in detail.flights) _flight(words, flight),
              const SizedBox(height: 16),
              Text(
                words.reFlightDetailReFlightsHeading,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              for (final reFlight in detail.reFlights)
                _reFlight(words, reFlight),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.commonClose),
        ),
      ],
    );
  }

  Widget _flight(AppLocalizations words, ReFlightDetailFlight flight) {
    final name = flight.isReFlight
        ? words.reFlightDetailReFlight(flight.groupLetter)
        : words.reFlightDetailOriginalFlight(flight.groupLetter);
    final facts = [
      words.reFlightDetailScore(flight.score.toStringAsFixed(decimals)),
      flight.counts
          ? words.reFlightDetailCounts
          : words.reFlightDetailNotCounted,
      if (flight.isReFlight)
        flight.claimed
            ? words.reFlightDetailClaimed
            : words.reFlightDetailNotClaimed,
    ].join(' · ');
    return Padding(
      key: ValueKey('re-flight-detail-flight-${flight.flightSequence}'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: ': $facts'),
          ],
        ),
      ),
    );
  }

  Widget _reFlight(AppLocalizations words, RoundReFlight reFlight) {
    final flown = _group(reFlight.flownGroup);
    final kind = switch (reFlight.type) {
      ReFlightType.moveToGroup => words.reFlightTypeMoveToGroup(flown),
      ReFlightType.reflyEntireGroup => words.reFlightTypeReflyGroup(flown),
      ReFlightType.randomDraw => words.reFlightTypeRandomDraw(flown),
    };
    final status = switch (reFlight.status) {
      ReFlightStatus.cancelled => words.reFlightStatusCancelled,
      ReFlightStatus.readyToFly => words.reFlightStatusReady,
      ReFlightStatus.finalized => words.reFlightStatusFinalized,
      _ => words.reFlightStatusPending,
    };
    final mine = detail.claimedBy.contains(reFlight.id);
    return Padding(
      key: ValueKey('re-flight-detail-${reFlight.id.value}'),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        [
          '${words.reFlightDetailLine(_group(reFlight.sourceGroup), reFlight.sequence)}: $kind',
          status,
          if (mine) words.reFlightDetailPilotClaimed,
        ].join(' · '),
        style: reFlight.isCancelled
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
    );
  }
}
