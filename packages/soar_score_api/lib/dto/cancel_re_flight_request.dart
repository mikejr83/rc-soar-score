import 'package:json_annotation/json_annotation.dart';

part 'cancel_re_flight_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/re-flights/{reFlightId}/cancel`:
/// cancels a re-flight as if it had never been awarded.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
class CancelReFlightRequest {
  const CancelReFlightRequest({required this.reason});

  factory CancelReFlightRequest.fromJson(Map<String, dynamic> json) =>
      _$CancelReFlightRequestFromJson(json);

  final String reason;

  Map<String, dynamic> toJson() => _$CancelReFlightRequestToJson(this);
}
