import '../models/pilot_round.dart';
import 'app_localizations.dart';

/// The words the pilot app uses for re-flights (`reflights.md`).
extension ReFlightLabels on AppLocalizations {
  /// The card text of a granted or selected re-flight, as the spec words it.
  String reFlightCard(PilotReFlight reFlight) => switch (reFlight.kind) {
    // A move claimant flies an ordinary group of the round.
    ReFlightKind.moveToGroup => reFlightCardMove(reFlight.group ?? ''),
    _ when reFlight.role == ReFlightRole.claimant => reFlightCardClaimed(
      reFlight.sourceGroup,
    ),
    _ => reFlightCardSelected(reFlight.sourceGroup),
  };

  /// The name of the group a re-flight is flown in: "Group B Re-Flight 1" for
  /// a group of its own, "Group C" for a move.
  String reFlightGroup(PilotReFlight reFlight) => reFlight.hasGroupOfItsOwn
      ? reFlightGroupHeading(reFlight.sourceGroup, reFlight.number)
      : reFlightGroupName(reFlight.group ?? '');

  /// The legend line of [indicator].
  String indicatorLegend(RoundIndicator indicator) => switch (indicator) {
    RoundIndicator.claimed => roundIndicatorClaimedLegend,
    RoundIndicator.improved => roundIndicatorImprovedLegend,
  };

  /// What a screen reader says for [indicator] on the rounds [rounds].
  String indicatorSemantics(RoundIndicator indicator, List<int> rounds) {
    final list = rounds.join(', ');
    return switch (indicator) {
      RoundIndicator.claimed => roundIndicatorClaimedSemantics(list),
      RoundIndicator.improved => roundIndicatorImprovedSemantics(list),
    };
  }
}
