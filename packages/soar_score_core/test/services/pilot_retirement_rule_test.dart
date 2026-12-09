import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  group('PilotRetirementRule', () {
    test('no entry retires from round 1', () {
      expect(PilotRetirementRule.roundAfterLastEntry(const []), 1);
      expect(PilotRetirementRule.lastEntryRound(const []), isNull);
    });

    test('the round after the last entry', () {
      expect(PilotRetirementRule.roundAfterLastEntry(const [1, 2, 3]), 4);
      expect(PilotRetirementRule.lastEntryRound(const [1, 2, 3]), 3);
    });

    test('a gap does not move the rule back', () {
      expect(PilotRetirementRule.roundAfterLastEntry(const [1, 3]), 4);
    });

    test('order and re-flight repeats do not matter', () {
      expect(PilotRetirementRule.roundAfterLastEntry(const [3, 1, 3, 2]), 4);
    });
  });

  group('PilotRetirementAudit actor mark', () {
    ContestParticipation participation(int? retired) => ContestParticipation(
      id: Id.create(),
      contestId: Id.create(),
      participantProfileId: Id.create(),
      roleId: SystemRoles.pilotId,
      roleName: 'Pilot',
      roleType: RoleType.pilot,
      participantNumber: 12,
      scoringUuid: ScoringUuid.create(),
      retiredAtRound: retired,
    );

    AuditEvent? event(int? was, int? now, PilotRetirementActor by) {
      final before = participation(was);
      return PilotRetirementAudit.event(
        id: Id.create(),
        before: before,
        after: before.withRetiredAtRound(now),
        metadata: MutationMetadata(
          clientMutationId: 'm',
          authority: Authority.participant,
          clientTime: DateTime.utc(2026, 12, 7),
        ),
        at: DateTime.utc(2026, 12, 7),
        by: by,
      );
    }

    test('the director has no mark', () {
      final e = event(null, 3, PilotRetirementActor.director)!;
      expect(e.reason, 'retire: pilot 12; from round 3');
      expect(PilotRetirementAudit.parse(e)!.by, PilotRetirementActor.director);
    });

    test('a pilot or helper is named and read back', () {
      for (final by in [
        PilotRetirementActor.pilot,
        PilotRetirementActor.helper,
      ]) {
        final e = event(null, 3, by)!;
        expect(e.reason, 'retire: pilot 12; from round 3; by ${by.name}');
        final ref = PilotRetirementAudit.parse(e)!;
        expect(ref.by, by);
        expect(ref.round, 3);
        expect(ref.pilot, 12);
        expect(ref.kind, PilotRetirementKind.retire);
      }
    });

    test('no change leaves no event', () {
      expect(event(3, 3, PilotRetirementActor.pilot), isNull);
    });
  });
}
