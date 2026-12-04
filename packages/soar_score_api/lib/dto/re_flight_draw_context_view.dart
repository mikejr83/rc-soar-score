import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 're_flight_draw_context_view.g.dart';

/// One pilot of [ReFlightDrawContextView].
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class ReFlightDrawPilotView {
  const ReFlightDrawPilotView({
    required this.participationId,
    this.group,
    this.teamId,
    this.exclusion,
    this.claimBlock,
    this.reFlightId,
  });

  factory ReFlightDrawPilotView.of(ReFlightDrawPilot pilot) =>
      ReFlightDrawPilotView(
        participationId: pilot.participationId,
        group: pilot.group,
        teamId: pilot.teamId,
        exclusion: pilot.exclusion,
        claimBlock: pilot.claimBlock,
        reFlightId: pilot.reFlightId,
      );

  factory ReFlightDrawPilotView.fromJson(Map<String, dynamic> json) =>
      _$ReFlightDrawPilotViewFromJson(json);

  final Id participationId;
  final int? group;
  final Id? teamId;
  final ExcludedReason? exclusion;
  final String? claimBlock;
  final Id? reFlightId;

  ReFlightDrawPilot toPilot() => ReFlightDrawPilot(
    participationId: participationId,
    group: group,
    teamId: teamId,
    exclusion: exclusion,
    claimBlock: claimBlock,
    reFlightId: reFlightId,
  );

  Map<String, dynamic> toJson() => _$ReFlightDrawPilotViewToJson(this);
}

/// The answer of `GET /api/v1/contests/{id}/re-flights/draw-context`: what a
/// drawn re-flight group of a round can be made of.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  explicitToJson: true,
)
class ReFlightDrawContextView {
  const ReFlightDrawContextView({
    required this.recommendedSize,
    required this.maximumSize,
    required this.pilots,
  });

  factory ReFlightDrawContextView.fromJson(Map<String, dynamic> json) =>
      _$ReFlightDrawContextViewFromJson(json);

  final int recommendedSize;
  final int maximumSize;
  final List<ReFlightDrawPilotView> pilots;

  Map<String, dynamic> toJson() => _$ReFlightDrawContextViewToJson(this);
}
