import 'package:soar_score_core/soar_score_core.dart' as core;

/// One re-flight the demo awards in a scored round.
class DemoReFlight {
  const DemoReFlight({
    required this.type,
    required this.round,
    required this.group,
    this.claimants = 1,
    this.targetGroup,
    this.groupSize,
    this.reason,
  });

  final core.ReFlightType type;

  /// The round's ordinal, from 1, and the regular group that was re-flown.
  final int round;
  final int group;

  /// How many pilots of the group, from its first slot, are granted the
  /// re-flight (all of them for the whole group).
  final int claimants;

  /// The group a [core.ReFlightType.moveToGroup] re-flight moves to.
  final int? targetGroup;

  /// The size of a [core.ReFlightType.randomDraw] group.
  final int? groupSize;

  final String? reason;
}
