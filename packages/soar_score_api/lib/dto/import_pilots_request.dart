import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'import_pilots_request.g.dart';

/// Body of `POST /api/v1/participants/import`: the pilots a director chose to
/// import from a reviewed file (CSV), saved in one transaction.
///
/// The file is read and matched on the director's own device; this carries the
/// result of that review. A request takes 1 to [maxSelections] selections
/// (more is a 400). Repeating a request is safe: a new profile keeps the id
/// its selection was given.
///
/// [reviewedRevisions] holds the revision of every participant the review saw.
/// When the director's participants differ from it (one was added, removed or
/// edited, whether or not the import touches it) nothing is saved and the
/// answer is a 409 `import_review_changed`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
class ImportPilotsRequest {
  const ImportPilotsRequest({
    required this.selections,
    required this.reviewedRevisions,
  });

  factory ImportPilotsRequest.fromJson(Map<String, dynamic> json) =>
      _$ImportPilotsRequestFromJson(json);

  /// The most selections one request takes: the rows one CSV import accepts.
  static const int maxSelections = CsvPilotReader.maxRows;

  final List<ImportPilotSelection> selections;

  /// Participant id (UUID) to the revision the review saw.
  final Map<String, int> reviewedRevisions;

  Map<String, dynamic> toJson() => _$ImportPilotsRequestToJson(this);
}

/// What to do with one pilot of an [ImportPilotsRequest]. A pilot the director
/// left out is not sent.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
@IdConverter()
class ImportPilotSelection {
  const ImportPilotSelection({
    required this.choice,
    required this.pilot,
    this.newProfileId,
    this.targetProfileId,
    this.expectedRevision,
    this.keepRegistrationNumbers = false,
  });

  factory ImportPilotSelection.fromJson(Map<String, dynamic> json) =>
      _$ImportPilotSelectionFromJson(json);

  /// `add` or `update`.
  final String choice;

  /// For `add`: the id of the new profile, chosen by the caller.
  final Id? newProfileId;

  /// For `update`: the profile to update.
  final Id? targetProfileId;

  /// For `update`: the revision of the target the review saw.
  final int? expectedRevision;

  /// For `update`: the pilot was linked from the "maybe the same person" list,
  /// so an FAI number or national ID the target already has is kept and only
  /// a missing one is filled in.
  @JsonKey(defaultValue: false)
  final bool keepRegistrationNumbers;

  final ImportedPilot pilot;

  Map<String, dynamic> toJson() => _$ImportPilotSelectionToJson(this);
}

/// The values of one imported pilot.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ImportedPilot {
  const ImportedPilot({
    required this.firstName,
    required this.lastName,
    this.email,
    this.faiNumber,
    this.nationalOrgId,
    this.club,
    this.city,
    this.state,
    this.country,
  });

  factory ImportedPilot.fromJson(Map<String, dynamic> json) =>
      _$ImportedPilotFromJson(json);

  final String firstName;
  final String lastName;
  final String? email;
  final String? faiNumber;
  final String? nationalOrgId;
  final String? club;
  final String? city;
  final String? state;
  final String? country;

  Map<String, dynamic> toJson() => _$ImportedPilotToJson(this);
}

/// Answer of `POST /api/v1/participants/import`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
class ImportPilotsResponse {
  const ImportPilotsResponse({
    required this.added,
    required this.updated,
    required this.unchanged,
  });

  factory ImportPilotsResponse.fromJson(Map<String, dynamic> json) =>
      _$ImportPilotsResponseFromJson(json);

  final List<ParticipantProfile> added;
  final List<ParticipantProfile> updated;

  /// Pilots whose profile already held everything the file has.
  final int unchanged;

  Map<String, dynamic> toJson() => _$ImportPilotsResponseToJson(this);
}
