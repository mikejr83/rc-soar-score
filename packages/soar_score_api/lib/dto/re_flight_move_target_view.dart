import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 're_flight_move_target_view.g.dart';

/// One group of `GET /api/v1/contests/{id}/re-flights/move-targets`: how it
/// suits the pilot as a place to fly a re-flight.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
class ReFlightMoveTargetView {
  const ReFlightMoveTargetView({
    required this.group,
    required this.fit,
    required this.pilots,
    required this.capacity,
    this.code,
    this.freeLanes,
  });

  factory ReFlightMoveTargetView.fromJson(Map<String, dynamic> json) =>
      _$ReFlightMoveTargetViewFromJson(json);

  final int group;
  final ReFlightMoveFit fit;

  /// Why the group is not open, such as `group_full` or `team_conflict`.
  final String? code;

  final int pilots;
  final int capacity;

  /// The lanes nobody holds; null in a contest without lanes.
  final List<int>? freeLanes;

  Map<String, dynamic> toJson() => _$ReFlightMoveTargetViewToJson(this);
}
