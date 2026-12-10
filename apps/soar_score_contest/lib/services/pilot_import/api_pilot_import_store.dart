import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'pilot_import.dart';

/// Reads and saves a director's participants through the API, for a build
/// with no local database (the web build).
///
/// The pilots are read and matched on this device; saving sends the choices
/// to `POST /participants/import`, which stores them in one transaction.
/// Remembered links belong to the GliderScore import and are not used.
class ApiPilotImportStore implements PilotImportStore {
  ApiPilotImportStore(this._client);

  final ApiClient _client;

  /// A browser cannot read a GliderScore database; only CSV files are read.
  @override
  Set<PilotImportSource> get sources => const {PilotImportSource.csv};

  @override
  Future<List<ParticipantProfile>> existing() => _client.participants();

  @override
  Future<PilotImportOutcome> apply(
    List<PilotImportSelection> selections, {
    required Map<Id, int> reviewedRevisions,
    bool rememberLinks = true,
  }) async {
    final chosen = [
      for (final s in selections)
        if (s.choice != PilotImportChoice.skip) s,
    ];
    final skipped = selections.length - chosen.length;
    if (chosen.isEmpty) {
      return PilotImportOutcome(
        added: const [],
        updated: const [],
        unchanged: 0,
        skipped: skipped,
      );
    }
    final request = ImportPilotsRequest(
      selections: [for (final s in chosen) _selection(s)],
      reviewedRevisions: {
        for (final e in reviewedRevisions.entries) e.key.value: e.value,
      },
    );
    try {
      final response = await _client.importPilots(request);
      return PilotImportOutcome(
        added: response.added,
        updated: response.updated,
        unchanged: response.unchanged,
        skipped: skipped,
      );
    } on ApiHttpError catch (e) {
      // Both refusals mean the list changed under the review.
      if (e.statusCode == 409 &&
          const {
            'import_review_changed',
            'stale_revision',
          }.contains(e.error?.code)) {
        throw PilotImportReviewChangedError([
          for (final s in chosen)
            if (s.choice == PilotImportChoice.update &&
                s.targetProfileId != null)
              s.targetProfileId!,
        ]);
      }
      rethrow;
    }
  }

  static ImportPilotSelection _selection(PilotImportSelection s) {
    final draft = s.match.draft;
    final isAdd = s.choice == PilotImportChoice.add;
    final target = isAdd
        ? null
        : s.targetProfileId ??
              (s.match.candidateIds.length == 1
                  ? s.match.candidateIds.single
                  : throw ArgumentError(
                      'choose which participant to update for '
                      '${draft.firstName} ${draft.lastName}',
                    ));
    return ImportPilotSelection(
      choice: isAdd ? 'add' : 'update',
      newProfileId: isAdd ? s.newProfileId : null,
      targetProfileId: target,
      expectedRevision: isAdd
          ? null
          : s.expectedRevision ?? s.match.candidateRevisions[target],
      // Same rule as the native service: a pilot the director linked from the
      // Maybe list keeps the registration numbers already stored.
      keepRegistrationNumbers:
          !isAdd &&
          s.match.defaultAction == PilotImportAction.ask &&
          !s.match.remembered,
      pilot: ImportedPilot(
        firstName: draft.firstName,
        lastName: draft.lastName,
        email: draft.email,
        faiNumber: draft.faiNumber,
        nationalOrgId: draft.nationalOrgId,
        club: draft.club,
        city: draft.city,
        state: draft.state,
        country: draft.country,
      ),
    );
  }
}
