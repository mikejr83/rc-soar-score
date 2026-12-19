import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'sync_info_dto.g.dart';

/// Response of `GET /api/v1/sync/info`: the version ranges the service
/// accepts and its clock.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
class SyncInfoDto {
  const SyncInfoDto({
    required this.protocolVersion,
    required this.minProtocolVersion,
    required this.minSchemaVersion,
    required this.maxSchemaVersion,
    required this.serverTime,
    this.capabilities = const [],
    this.minClientVersion,
    this.latestClientVersion,
  });

  factory SyncInfoDto.fromJson(Map<String, dynamic> json) =>
      _$SyncInfoDtoFromJson(json);

  /// The newest protocol version the service speaks.
  final int protocolVersion;
  final int minProtocolVersion;
  final int minSchemaVersion;
  final int maxSchemaVersion;
  final DateTime serverTime;

  /// The optional operations the service implements (`promote_score`). A
  /// client sends an operation only when it is listed here.
  @JsonKey(defaultValue: <String>[])
  final List<String> capabilities;

  /// The oldest app release (`major.minor.patch`) the service accepts, or
  /// null for no limit. An older service does not send it.
  final String? minClientVersion;

  /// The newest app release, so a compatible app can offer the update.
  final String? latestClientVersion;

  /// Whether the service implements [capability].
  bool supports(String capability) => capabilities.contains(capability);

  /// Whether a client at these versions can sync.
  bool accepts({required int protocol, required int schema}) =>
      protocol >= minProtocolVersion &&
      protocol <= protocolVersion &&
      schema >= minSchemaVersion &&
      schema <= maxSchemaVersion;

  /// How a client at these versions stands with the service: it must update
  /// ([ClientUpdateStatus.required]) when the protocol or schema is outside
  /// the accepted range or its release is below [minClientVersion], may
  /// update ([ClientUpdateStatus.available]) when a newer release exists, and
  /// is otherwise [ClientUpdateStatus.current].
  ///
  /// A schema above the service's maximum is not "update the app": the
  /// service is the older side and the app waits for it.
  ClientUpdateStatus updateStatus({
    required int protocol,
    required int schema,
    required String clientVersion,
  }) {
    final client = ClientVersion.tryParse(clientVersion);
    final minimum = ClientVersion.tryParse(minClientVersion);
    final latest = ClientVersion.tryParse(latestClientVersion);
    if (protocol < minProtocolVersion ||
        protocol > protocolVersion ||
        schema < minSchemaVersion ||
        (client != null && minimum != null && client < minimum)) {
      return ClientUpdateStatus.required;
    }
    if (client != null && latest != null && client < latest) {
      return ClientUpdateStatus.available;
    }
    return ClientUpdateStatus.current;
  }

  Map<String, dynamic> toJson() => _$SyncInfoDtoToJson(this);
}

/// What [SyncInfoDto.updateStatus] concludes about the running app.
enum ClientUpdateStatus {
  /// The app can use the service and is not behind.
  current,

  /// The app works, and a newer release exists.
  available,

  /// The app cannot use the service until it is updated.
  required,
}
