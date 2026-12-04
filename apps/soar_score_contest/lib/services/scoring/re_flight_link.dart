import 'package:soar_score_core/soar_score_core.dart';

/// How a flight stands in a re-flight that has not been cancelled.
enum ReFlightRole {
  /// The pilot was granted a re-flight of this flight: they fly again
  /// elsewhere, and that flight is their round score.
  claimedOriginal,

  /// The flight the pilot was granted: their round score.
  claimedFlight,

  /// This flight is flown again by a pilot who was not granted the re-flight;
  /// the better of the two scores counts.
  acceptedOriginal,

  /// The second flight of such a pilot.
  acceptedFlight,
}

/// What ties one flight of a pilot to the other flight of a re-flight.
class ReFlightLink {
  const ReFlightLink({
    required this.role,
    required this.reFlight,
    required this.other,
  });

  final ReFlightRole role;
  final ReFlight reFlight;

  /// The other flight: the re-flight of an original, the original of a
  /// re-flight.
  final MatrixAssignment other;

  /// Whether both flights are compared for the pilot's round score.
  bool get isBetterOfTwo =>
      role == ReFlightRole.acceptedOriginal ||
      role == ReFlightRole.acceptedFlight;
}

/// Why a re-flight cannot be cancelled.
enum CancelReFlightBlock {
  contestCompleted,
  administrationLocked,

  /// The round or the re-flight's group is locked.
  locked,
  scoreLocked,
  finalized,

  /// A later re-flight follows it or one of its flights.
  followUp,

  /// A flight of it has a score; cancelling needs a score correction.
  hasScores,
}
