import 'dart:convert';
import 'dart:io';

import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('fixtures/self_scoring/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// Decodes a fixture, re-encodes it and expects the same JSON back.
void _roundTrips<T>(String name, T Function(Map<String, dynamic>) decode) {
  test('$name fixture decodes and round-trips', () {
    final json = _fixture(name);
    final dto = decode(json);
    expect(jsonDecode(jsonEncode(dto)), json);
  });
}

void main() {
  _roundTrips('resolve_invitation_request', ResolveInvitationRequest.fromJson);
  _roundTrips(
    'resolve_invitation_response',
    ResolveInvitationResponse.fromJson,
  );
  _roundTrips(
    'resolve_invitation_response_cookie',
    ResolveInvitationResponse.fromJson,
  );
  _roundTrips('participant_overview', ParticipantOverviewDto.fromJson);
  _roundTrips('participant_overview_reflight', ParticipantOverviewDto.fromJson);
  _roundTrips('entry_context', ParticipantEntryContextDto.fromJson);
  _roundTrips('entry_context_reflight', ParticipantEntryContextDto.fromJson);
  _roundTrips('submit_request', SubmitParticipantScoreRequest.fromJson);
  _roundTrips('submit_response', SubmitParticipantScoreResponse.fromJson);
  _roundTrips('retire_request', RetireParticipantRequest.fromJson);
  _roundTrips('retirement_preview', ParticipantRetirementDto.fromJson);
  _roundTrips('retirement', ParticipantRetirementDto.fromJson);
  _roundTrips('retirement_no_entry', ParticipantRetirementDto.fromJson);
  _roundTrips('review_request', RequestParticipantReviewRequest.fromJson);
  _roundTrips('review_response', RequestParticipantReviewResponse.fromJson);
  _roundTrips('review_state', ParticipantReviewDto.fromJson);
  _roundTrips('review_state_rejected', ParticipantReviewDto.fromJson);
  _roundTrips('review_state_locked', ParticipantReviewDto.fromJson);
  _roundTrips('error_review_already_open', ParticipantErrorDto.fromJson);
  _roundTrips('error_score_already_submitted', ParticipantErrorDto.fromJson);
  _roundTrips('error_validation_failed', ParticipantErrorDto.fromJson);
  _roundTrips('error_invalid_invitation', ParticipantErrorDto.fromJson);
  _roundTrips('group_results', ParticipantGroupResultsDto.fromJson);
  _roundTrips('group_results_reflight', ParticipantGroupResultsDto.fromJson);
  _roundTrips(
    'group_results_original_with_reflight',
    ParticipantGroupResultsDto.fromJson,
  );
  _roundTrips('overall_results', ParticipantOverallResultsDto.fromJson);
  _roundTrips('team_overview', ParticipantTeamOverviewDto.fromJson);

  group('rounds with a task', () {
    _roundTrips('participant_overview_task', ParticipantOverviewDto.fromJson);
    _roundTrips('entry_context_task', ParticipantEntryContextDto.fromJson);
    _roundTrips(
      'entry_context_task_not_set',
      ParticipantEntryContextDto.fromJson,
    );
    _roundTrips('team_overview_task', ParticipantTeamOverviewDto.fromJson);
    _roundTrips('submit_request_task', SubmitParticipantScoreRequest.fromJson);
    _roundTrips(
      'submit_response_task',
      SubmitParticipantScoreResponse.fromJson,
    );
    _roundTrips('group_results_task', ParticipantGroupResultsDto.fromJson);
    _roundTrips('review_state_task', ParticipantReviewDto.fromJson);
    _roundTrips('error_task_changed', ParticipantErrorDto.fromJson);
    _roundTrips('error_task_not_set', ParticipantErrorDto.fromJson);

    test('a task is built from the catalogue', () {
      for (final task in f3kTaskCatalogue) {
        final dto = ParticipantTaskDto.of(task);
        expect(dto.code, task.code);
        expect(dto.attemptCount, task.definition.scoreFields.length);
        expect(
          ParticipantTaskDto.fromJson(
            jsonDecode(jsonEncode(dto)) as Map<String, dynamic>,
          ).toJson(),
          dto.toJson(),
        );
      }
      expect(
        jsonDecode(jsonEncode(ParticipantTaskDto.of(f3kTaskForCode('G')!))),
        _fixture('entry_context_task')['task'],
      );
    });

    test('an unknown selection decodes as null, not an error', () {
      final task = Map<String, dynamic>.of(
        _fixture('entry_context_task')['task'] as Map<String, dynamic>,
      )..['selection'] = 'something_new';
      expect(ParticipantTaskDto.fromJson(task).selection, isNull);
    });
  });

  test('an unknown officialization rule decodes as null, not an error', () {
    final group = Map<String, dynamic>.of(_fixture('group_results'))
      ..['scores_become_official'] = 'EndOfSeason';
    expect(
      ParticipantGroupResultsDto.fromJson(group).scoresBecomeOfficial,
      isNull,
    );
    final overall = Map<String, dynamic>.of(_fixture('overall_results'))
      ..['scores_become_official'] = 'EndOfSeason';
    expect(
      ParticipantOverallResultsDto.fromJson(overall).scoresBecomeOfficial,
      isNull,
    );
    final absent = Map<String, dynamic>.of(_fixture('group_results'))
      ..remove('scores_become_official');
    expect(
      ParticipantGroupResultsDto.fromJson(absent).scoresBecomeOfficial,
      isNull,
    );
    expect(
      ParticipantGroupResultsDto.fromJson(_fixture('group_results'))
          .scoresBecomeOfficial,
      OfficializationMode.endOfRound,
    );
  });

  test('overview marks exactly one round as next to score', () {
    final overview = ParticipantOverviewDto.fromJson(
      _fixture('participant_overview'),
    );
    expect(overview.rounds.where((r) => r.isNextToScore).single.round, 2);
    expect(overview.rounds.first.state, ParticipantScoreState.submitted);
    expect(overview.rounds[1].state, ParticipantScoreState.notEntered);
  });

  test('score_already_submitted carries the accepted score', () {
    final error = ParticipantErrorDto.fromJson(
      _fixture('error_score_already_submitted'),
    );
    expect(error.code, ParticipantErrorCodes.scoreAlreadySubmitted);
    expect(error.acceptedScore?.revision, 1);
  });

  test('an invalid invitation reveals nothing about the contest', () {
    final text = File('fixtures/self_scoring/error_invalid_invitation.json')
        .readAsStringSync();
    expect(text, isNot(contains('Summer Heater')));
    expect(
      ParticipantErrorDto.fromJson(jsonDecode(text) as Map<String, dynamic>)
          .code,
      ParticipantErrorCodes.invalidInvitation,
    );
  });

  test('the entry context never offers a cumulative penalty', () {
    final context = ParticipantEntryContextDto.fromJson(
      _fixture('entry_context'),
    );
    expect(
      context.fields.map((f) => f.key),
      isNot(contains('cumulative_penalty')),
    );
  });

  test('the entry context carries the target and the working time', () {
    final plain = _fixture('entry_context');
    final f5l = ParticipantEntryContextDto.fromJson(
      Map<String, dynamic>.of(plain)
        ..['target_time'] = 390
        ..['working_time'] = 540,
    );
    expect(f5l.targetTime, 390);
    expect(f5l.workingTime, 540);

    // A server from before F3L and F5L sends neither.
    final older = ParticipantEntryContextDto.fromJson(
      Map<String, dynamic>.of(plain)
        ..remove('target_time')
        ..remove('working_time'),
    );
    expect(older.targetTime, isNull);
    expect(older.workingTime, isNull);
  });

  test('a missing credential fails to decode', () {
    expect(() => ResolveInvitationRequest.fromJson({}), throwsA(anything));
  });
}
