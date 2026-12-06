// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_re_flight_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelReFlightRequest _$CancelReFlightRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CancelReFlightRequest', json, ($checkedConvert) {
  final val = CancelReFlightRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CancelReFlightRequestToJson(
  CancelReFlightRequest instance,
) => <String, dynamic>{'reason': instance.reason};
