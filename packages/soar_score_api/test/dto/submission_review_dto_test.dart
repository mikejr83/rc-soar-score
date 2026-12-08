import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  test('a kept submission serializes each side with its own attribution', () {
    final pilot = Id.create();
    final director = Id.create();
    final conflict = SubmissionConflict(
      record: ConflictRecord(
        id: Id.create(),
        contestId: Id.create(),
        entityType: 'OfficialScore',
        entityId: Id.create(),
        competingMutationId: Id.create(),
        reasonCode: 'director_over_participant',
        requiresAction: false,
        resolution: ConflictResolution.automatic,
        createdAt: DateTime.utc(2026, 10, 14, 11),
      ),
      accepted: SubmissionConflictSide(
        authority: Authority.director,
        actorId: director,
        at: DateTime.utc(2026, 10, 14, 10),
        payload: const {},
      ),
      competing: SubmissionConflictSide(
        authority: Authority.participant,
        actorId: Id.create(),
        actorParticipationId: pilot,
        actorName: 'Pat Lee',
        at: DateTime.utc(2026, 10, 14, 9),
        payload: const {},
      ),
    );

    final json = SubmissionConflictDto.from(conflict).toJson();
    final back = SubmissionConflictDto.fromJson(
      Map<String, dynamic>.from(json),
    );

    expect(back.accepted.actorParticipationId, isNull);
    expect(back.accepted.actorName, isNull);
    expect(back.accepted.authority, Authority.director);
    expect(back.competing.actorParticipationId, pilot);
    expect(back.competing.actorName, 'Pat Lee');
    expect(back.acknowledgedAt, isNull);
  });
}
