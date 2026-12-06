import 'package:equatable/equatable.dart';

import '../enums/re_flight_status.dart';
import '../enums/re_flight_type.dart';
import '../models/id.dart';

/// A re-flight that credits a round, for the detail view: pending and
/// cancelled ones included, which the flight lists leave out.
class RoundReFlight extends Equatable {
  RoundReFlight({
    required this.id,
    required this.sequence,
    required this.type,
    required this.status,
    required this.sourceGroup,
    required this.flownGroup,
    Iterable<Id> claimants = const [],
    Iterable<Id> claimedSources = const [],
  }) : claimants = List.unmodifiable(claimants),
       claimedSources = List.unmodifiable(claimedSources);

  factory RoundReFlight.fromJson(Map<String, Object?> json) {
    List<Id> ids(String key) => [
      for (final item in json[key]! as List<Object?>) Id.parse(item! as String),
    ];
    return RoundReFlight(
      id: Id.parse(json['id']! as String),
      sequence: json['sequence']! as int,
      type: ReFlightType.values.firstWhere((type) => type.name == json['type']),
      status: ReFlightStatus.values.firstWhere(
        (status) => status.name == json['status'],
      ),
      sourceGroup: json['source_group']! as int,
      flownGroup: json['flown_group']! as int,
      claimants: ids('claimants'),
      claimedSources: ids('claimed_sources'),
    );
  }

  final Id id;

  /// The re-flight number for the source group, from 1.
  final int sequence;
  final ReFlightType type;
  final ReFlightStatus status;
  final int sourceGroup;

  /// The group it is flown in (for a move, the destination group).
  final int flownGroup;

  /// The participations awarded the re-flight.
  final List<Id> claimants;

  /// The flights the claimants' re-flights re-fly: the assignments whose row
  /// reads "Re-Flight granted to pilot".
  final List<Id> claimedSources;

  bool get isCancelled => status == ReFlightStatus.cancelled;

  /// Not cancelled and not yet ready to fly (still being arranged).
  bool get isPending =>
      status != ReFlightStatus.cancelled &&
      status != ReFlightStatus.readyToFly &&
      status != ReFlightStatus.finalized;

  Map<String, Object?> toJson() => {
    'id': id.value,
    'sequence': sequence,
    'type': type.name,
    'status': status.name,
    'source_group': sourceGroup,
    'flown_group': flownGroup,
    'claimants': [for (final id in claimants) id.value],
    'claimed_sources': [for (final id in claimedSources) id.value],
  };

  @override
  List<Object?> get props => [
    id,
    sequence,
    type,
    status,
    sourceGroup,
    flownGroup,
    claimants,
    claimedSources,
  ];
}
