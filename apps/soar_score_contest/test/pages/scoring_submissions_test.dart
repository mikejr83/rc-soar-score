import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

const _flight = {'time_flown': 540, 'launch_height': 120};
const _theirs = {'time_flown': 500, 'launch_height': 100};

Id _id(int n) =>
    Id.parse('019c0000-0000-7000-8000-000d${n.toString().padLeft(8, '0')}');

Finder _key(String key) => find.byKey(ValueKey(key));

WaitingSubmissionDto _waiting(int pilot, {String? actor = 'Sam Lee'}) =>
    WaitingSubmissionDto(
      attemptId: _id(pilot),
      assignmentId: scoringAssignmentId(1, pilot),
      roundId: _id(900),
      round: 1,
      group: 1,
      subjectParticipationId: scoringParticipationId(pilot),
      subjectName: 'Pilot $pilot',
      state: ScorePlaceholderState.submitted,
      authority: Authority.participant,
      actorId: _id(800 + pilot),
      actorName: actor,
      enteredAt: DateTime.utc(2026, 10, 17, 15, 30),
      components: _flight,
    );

SubmissionConflictDto _conflict(
  int pilot, {
  Id? id,
  Map<String, Object?> yours = _flight,
  Map<String, Object?> theirs = _theirs,
}) => SubmissionConflictDto(
  id: id ?? _id(100 + pilot),
  reasonCode: 'director_over_participant',
  createdAt: DateTime.utc(2026, 10, 17, 16),
  assignmentId: scoringAssignmentId(1, pilot),
  round: 1,
  group: 1,
  participationId: scoringParticipationId(pilot),
  pilotName: 'Pilot $pilot',
  accepted: SubmissionConflictSideDto(components: yours),
  competing: SubmissionConflictSideDto(
    actorName: 'Sam Lee',
    at: DateTime.utc(2026, 10, 17, 15, 45),
    components: theirs,
  ),
);

void main() {
  testWidgets('a waiting submission says who entered it and when', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..submissionReview = true
      ..seedPendingSubmission(first, _flight)
      ..waitingSubmissions.add(_waiting(1));
    await pumpScoringPage(tester, server, round: 1, group: 1);

    final line = tester.widget<Text>(_key('score-entered-by-${first.value}'));
    expect(line.data, startsWith('Entered by Sam Lee · '));
  });

  testWidgets('a submission with no known actor shows only the time', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..submissionReview = true
      ..seedPendingSubmission(first, _flight)
      ..waitingSubmissions.add(_waiting(1, actor: null));
    await pumpScoringPage(tester, server, round: 1, group: 1);

    final line = tester.widget<Text>(_key('score-entered-by-${first.value}'));
    expect(line.data, startsWith('Entered '));
    expect(line.data, isNot(contains('by')));
  });

  testWidgets('an installation without the service shows nothing extra', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(_key('score-indicator-pilot-entry-${first.value}'), findsOneWidget);
    expect(_key('score-entered-by-${first.value}'), findsNothing);
    expect(_key('submission-conflicts-panel'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an installation shows who entered but keeps no conflict card', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..submissionReview = true
      ..conflictsKept = false
      ..seedPendingSubmission(first, _flight)
      ..waitingSubmissions.add(_waiting(1));
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(_key('score-entered-by-${first.value}'), findsOneWidget);
    expect(_key('submission-conflicts-panel'), findsNothing);
  });

  testWidgets('a pending conflict shows a badge and the panel entry', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..submissionReview = true
      ..seedScore(first, _flight)
      ..submissionConflicts.add(_conflict(1));
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(_key('score-indicator-conflict-${first.value}'), findsOneWidget);
    expect(_key('submission-conflicts-panel'), findsOneWidget);
    expect(find.text(_l10n.submissionConflictsTitle(1)), findsOneWidget);
    expect(find.textContaining('Pilot 1 · Round 1, group A'), findsOneWidget);
    expect(find.textContaining('Entered by Sam Lee · '), findsOneWidget);
  });

  testWidgets('a late landing names the F3J penalty in both sides', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    const lateYours = {'time_flown': 540, 'late_landing': true};
    const lateTheirs = {'time_flown': 500, 'late_landing': true};
    final server =
        ScoringServer(disciplineProfileId: SystemDisciplineProfiles.f3jId)
          ..submissionReview = true
          ..seedScore(first, lateYours)
          ..submissionConflicts.add(
            _conflict(1, yours: lateYours, theirs: lateTheirs),
          );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.textContaining('Late landing penalty 30'), findsNWidgets(2));
  });

  testWidgets(
    'a late landing the scorer zeroed shows no penalty on either side',
    (tester) async {
      final first = scoringAssignmentId(1, 1);
      const noTime = {'late_landing': true};
      const oob = {
        'out_of_bounds': true,
        'late_landing': true,
        'time_flown': 599,
      };
      final server =
          ScoringServer(disciplineProfileId: SystemDisciplineProfiles.f3jId)
            ..submissionReview = true
            ..seedScore(first, noTime)
            ..submissionConflicts.add(_conflict(1, yours: noTime, theirs: oob));
      await pumpScoringPage(tester, server, round: 1, group: 1);

      expect(find.textContaining('Late landing penalty'), findsNothing);
    },
  );

  testWidgets('acknowledging removes the conflict, badge and panel', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final conflict = _conflict(1);
    final server = ScoringServer()
      ..submissionReview = true
      ..seedScore(first, _flight)
      ..submissionConflicts.add(conflict);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('submission-conflict-ack-${conflict.id.value}'));
    await tester.pumpAndSettle();

    expect(server.acknowledgedConflicts, [conflict.id]);
    expect(_key('score-indicator-conflict-${first.value}'), findsNothing);
    expect(_key('submission-conflicts-panel'), findsNothing);
  });

  testWidgets('a failed acknowledge keeps the entry and says so', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final conflict = _conflict(1);
    final server = ScoringServer()
      ..submissionReview = true
      ..acknowledgeStatus = 500
      ..seedScore(first, _flight)
      ..submissionConflicts.add(conflict);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('submission-conflict-ack-${conflict.id.value}'));
    await tester.pumpAndSettle();

    expect(_key('submission-conflicts-ack-failed'), findsOneWidget);
    expect(_key('submission-conflict-${conflict.id.value}'), findsOneWidget);
  });

  testWidgets('both values show landings by their label, not their key', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..submissionReview = true
      ..seedScore(first, _flight)
      ..submissionConflicts.add(
        _conflict(
          1,
          yours: {..._flight, 'landing': 'within_1m'},
          theirs: {..._theirs, 'landing': 'within_5m'},
        ),
      );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.textContaining('Within 1 m'), findsOneWidget);
    expect(find.textContaining('Within 5 m'), findsOneWidget);
    expect(find.textContaining('within_1m'), findsNothing);
    expect(find.textContaining('within_5m'), findsNothing);
  });

  testWidgets('acknowledging again after a failure works', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final conflict = _conflict(1);
    final server = ScoringServer()
      ..submissionReview = true
      ..acknowledgeStatus = 500
      ..seedScore(first, _flight)
      ..submissionConflicts.add(conflict);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('submission-conflict-ack-${conflict.id.value}'));
    await tester.pumpAndSettle();
    expect(_key('submission-conflicts-ack-failed'), findsOneWidget);

    server.acknowledgeStatus = 200;
    await tester.tap(_key('submission-conflict-ack-${conflict.id.value}'));
    await tester.pumpAndSettle();

    expect(server.acknowledgeRequests, 2);
    expect(_key('submission-conflicts-panel'), findsNothing);
  });

  testWidgets('a second tap while the request is out sends nothing', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final conflict = _conflict(1);
    final gate = Completer<void>();
    final server = ScoringServer()
      ..submissionReview = true
      ..holdAcknowledge = gate
      ..seedScore(first, _flight)
      ..submissionConflicts.add(conflict);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    final button = _key('submission-conflict-ack-${conflict.id.value}');
    await tester.tap(button);
    await tester.pump();
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();

    expect(server.acknowledgeRequests, 1);
  });

  group('each read answers on its own', () {
    ScoringServer server({
      required bool waitingFails,
      required bool conflictsFail,
    }) {
      final first = scoringAssignmentId(1, 1);
      return ScoringServer()
        ..submissionReview = true
        ..failWaitingRead = waitingFails
        ..failConflictsRead = conflictsFail
        ..seedPendingSubmission(first, _flight)
        ..waitingSubmissions.add(_waiting(1))
        ..submissionConflicts.add(_conflict(1));
    }

    final first = scoringAssignmentId(1, 1);

    testWidgets('both answer: entered-by text and the conflict', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        server(waitingFails: false, conflictsFail: false),
        round: 1,
        group: 1,
      );
      expect(_key('score-entered-by-${first.value}'), findsOneWidget);
      expect(_key('submission-conflicts-panel'), findsOneWidget);
      expect(_key('submission-conflicts-load-failed'), findsNothing);
    });

    testWidgets('only the waiting read fails: the panel does not say so', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        server(waitingFails: true, conflictsFail: false),
        round: 1,
        group: 1,
      );
      expect(_key('score-entered-by-${first.value}'), findsNothing);
      expect(_key('submission-conflicts-panel'), findsOneWidget);
      expect(find.text(_l10n.submissionConflictsTitle(1)), findsOneWidget);
      expect(_key('submission-conflicts-load-failed'), findsNothing);
    });

    testWidgets('only the conflicts read fails: the panel says so', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        server(waitingFails: false, conflictsFail: true),
        round: 1,
        group: 1,
      );
      expect(_key('score-entered-by-${first.value}'), findsOneWidget);
      expect(_key('submission-conflicts-panel'), findsOneWidget);
      expect(_key('submission-conflicts-load-failed'), findsOneWidget);
    });

    testWidgets('both fail: no entered-by text, the panel says so', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        server(waitingFails: true, conflictsFail: true),
        round: 1,
        group: 1,
      );
      expect(_key('score-entered-by-${first.value}'), findsNothing);
      expect(_key('submission-conflicts-load-failed'), findsOneWidget);
    });
  });
}
