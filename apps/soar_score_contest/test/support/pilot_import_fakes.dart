import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// A GliderScore snapshot with the given `Pilots` rows.
GliderScoreImportResult pilotsSnapshot(List<Map<String, Object?>> rows) =>
    GliderScoreImportResult(
      id: Id.create(),
      sourceDbFile: 'Contest.mdb',
      tables: [
        GliderScoreTable(
          name: 'Pilots',
          rows: rows,
          rowCount: rows.length,
          rowCapExceeded: false,
        ),
      ],
    );

ParticipantProfile profile({
  required String first,
  required String last,
  String? email,
  String? club,
  int revision = 0,
  Id? id,
}) => ParticipantProfile(
  id: id ?? Id.create(),
  ownerAccountId: Id.create(),
  firstName: first,
  lastName: last,
  email: email,
  club: club,
  createdAt: DateTime.utc(2026, 10),
  updatedAt: DateTime.utc(2026, 10),
  revision: revision,
);

/// An in-memory [PilotImportStore] that records what it was asked to save.
class FakePilotImportStore implements PilotImportStore, PilotImportLinkStore {
  FakePilotImportStore(this.profiles);

  List<ParticipantProfile> profiles;
  List<PilotImportLink> links = [];

  @override
  Set<PilotImportSource> sources = PilotImportSource.values.toSet();
  @override
  Future<List<PilotImportLink>> existingLinks() async => links;

  /// The pilot numbers an import holds back.
  Set<int> underReview = {};
  @override
  Future<Set<int>> pilotsUnderReview() async => underReview;

  /// Whether another installation manages the links.
  bool managedElsewhere = false;
  @override
  Future<bool> linksManagedElsewhere() async => managedElsewhere;

  /// Whether each applied import remembered its links.
  final rememberedLinks = <bool>[];
  final applied = <List<PilotImportSelection>>[];
  final appliedRevisions = <Map<Id, int>>[];
  Object? applyError;

  @override
  Future<List<ParticipantProfile>> existing() async => profiles;

  @override
  Future<PilotImportOutcome> apply(
    List<PilotImportSelection> selections, {
    required Map<Id, int> reviewedRevisions,
    bool rememberLinks = true,
  }) async {
    if (applyError != null) throw applyError!;
    rememberedLinks.add(rememberLinks);
    applied.add(selections);
    appliedRevisions.add(reviewedRevisions);
    var added = <ParticipantProfile>[], updated = <ParticipantProfile>[];
    var unchanged = 0, skipped = 0;
    for (final s in selections) {
      switch (s.choice) {
        case PilotImportChoice.skip:
          skipped++;
        case PilotImportChoice.add:
          added.add(
            profile(
              id: s.newProfileId,
              first: s.match.draft.firstName,
              last: s.match.draft.lastName,
              email: s.match.draft.email,
            ),
          );
        case PilotImportChoice.update:
          if (s.match.isUnchanged) {
            unchanged++;
          } else {
            updated.add(
              profile(
                id: s.targetProfileId ?? s.match.candidateIds.single,
                first: 'x',
                last: 'y',
              ),
            );
          }
      }
    }
    if (rememberLinks) _remember(selections);
    return PilotImportOutcome(
      added: added,
      updated: updated,
      unchanged: unchanged,
      skipped: skipped,
    );
  }

  void _remember(List<PilotImportSelection> selections) {
    final now = DateTime.utc(2026);
    for (final s in selections) {
      final no = s.match.draft.sourcePilotNo;
      if (no == null || s.choice == PilotImportChoice.skip) continue;
      links = [
        for (final link in links)
          if (link.sourcePilotNo != no) link,
        PilotImportLink(
          id: Id.create(),
          ownerAccountId: Id.create(),
          sourcePilotNo: no,
          participantProfileId: s.choice == PilotImportChoice.add
              ? s.newProfileId
              : s.targetProfileId ?? s.match.candidateIds.single,
          sourceValues: PilotImportMatcher.sourceValues(s.match.draft),
          createdAt: now,
          updatedAt: now,
        ),
      ];
    }
  }
}
