import 'package:equatable/equatable.dart';

import '../models/id.dart';
import '../models/results/flight_result.dart';

/// One flight of a round: its result and the group it flew in.
///
/// For a re-flight round it also says which flight of the pilot's round this
/// is and whether the pilot claimed it, so a result can be marked `†` (the
/// claimant's score) or `‡` (a non-claimant whose round score improved
/// because the re-flight counted) without a second read.
class RoundFlightResult extends Equatable {
  const RoundFlightResult({
    required this.group,
    required this.result,
    this.flightSequence = 1,
    this.reFlightId,
    this.claimed = false,
  });

  factory RoundFlightResult.fromJson(Map<String, Object?> json) =>
      RoundFlightResult(
        group: json['group']! as int,
        result: FlightResult.fromJson(json['result']! as Map<String, Object?>),
        // Servers from before re-flight display leave these out.
        flightSequence: json['flight_sequence'] as int? ?? 1,
        reFlightId: json['re_flight_id'] == null
            ? null
            : Id.parse(json['re_flight_id']! as String),
        claimed: json['claimed'] as bool? ?? false,
      );

  final int group;
  final FlightResult result;

  /// The pilot's flight number in the round: 1 for the original flight.
  final int flightSequence;

  /// The re-flight this flight belongs to; `null` for an original flight.
  final Id? reFlightId;

  /// The pilot was awarded this re-flight (the claimant).
  final bool claimed;

  Id get participationId => result.contestParticipationId;

  /// This flight is a re-flight.
  bool get isReFlight => reFlightId != null;

  /// The mark this flight puts on the pilot's round score when it is the
  /// flight that counts: `†` for a claimed re-flight, `‡` for a re-flight the
  /// pilot did not claim, none for an original flight.
  RoundScoreMark get mark {
    if (!isReFlight || !result.isSelected) return RoundScoreMark.none;
    return claimed ? RoundScoreMark.claimant : RoundScoreMark.improved;
  }

  Map<String, Object?> toJson() => {
    'group': group,
    'result': result.toJson(),
    'flight_sequence': flightSequence,
    're_flight_id': reFlightId?.value,
    'claimed': claimed,
  };

  @override
  List<Object?> get props => [
    group,
    result,
    flightSequence,
    reFlightId,
    claimed,
  ];
}

/// The footer indicator on a round score that involved a re-flight (see
/// `reflights.md`, Round score indicators).
enum RoundScoreMark {
  /// No re-flight counted, or the original flight scored at least as high.
  none,

  /// `†`: the score the pilot received as the claimant of a re-flight.
  claimant,

  /// `‡`: a non-claimant whose round score improved because the re-flight
  /// score was higher and counted.
  improved,
}
