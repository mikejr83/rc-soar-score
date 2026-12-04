import 'package:soar_score_core/soar_score_core.dart';

/// Answer of `GET /api/v1/contests/{id}/re-flights`: every re-flight of the
/// contest, cancelled ones included, and who claimed each that stands.
class ReFlightList {
  const ReFlightList({required this.reFlights, this.claimants = const {}});

  factory ReFlightList.fromJson(Map<String, dynamic> json) => ReFlightList(
    reFlights: [
      for (final item in json['re_flights'] as List<dynamic>)
        ReFlight.fromJson(item as Map<String, dynamic>),
    ],
    claimants: {
      for (final MapEntry(:key, :value)
          in (json['claimants'] as Map<String, dynamic>? ?? const {}).entries)
        Id.parse(key): {
          for (final item in value as List<dynamic>) Id.parse(item as String),
        },
    },
  );

  final List<ReFlight> reFlights;

  /// The participations awarded each re-flight, by re-flight id. A claimant
  /// gets the re-flight's result; the others who fly it keep the better of
  /// their two scores.
  final Map<Id, Set<Id>> claimants;

  Map<String, dynamic> toJson() => {
    're_flights': [for (final reFlight in reFlights) reFlight.toJson()],
    'claimants': {
      for (final MapEntry(:key, :value) in claimants.entries)
        key.value: [for (final id in value) id.value],
    },
  };
}
