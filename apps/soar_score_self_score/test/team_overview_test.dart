import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_self_score/data/api_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localizations.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/models/team_pilot.dart';
import 'package:soar_score_self_score/pages/team_page.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:go_router/go_router.dart';

const _a = '01900000-0000-7000-8000-000000000001';
const _b = '01900000-0000-7000-8000-000000000002';
const _c = '01900000-0000-7000-8000-000000000003';
const _d = '01900000-0000-7000-8000-000000000004';

ParticipantTeamOverviewDto _dto({
  bool noFurther = false,
  int? held,
  bool preliminary = false,
}) => ParticipantTeamOverviewDto(
  teamName: 'Team A',
  noFurtherFlightDrawn: noFurther,
  standingsAsOfRound: 3,
  heldAtRound: held,
  preliminary: preliminary,
  standings: const [
    ParticipantTeamStandingDto(
      place: 1,
      teamName: 'Team B',
      score: 1990.5,
      isYourTeam: false,
    ),
    ParticipantTeamStandingDto(
      place: 2,
      teamName: 'Team A',
      score: 1800,
      isYourTeam: true,
      tied: true,
    ),
  ],
  pilots: [
    TeamOverviewPilotDto(
      participationId: Id.parse(_a),
      pilotName: 'Up Now',
      pilotNumber: 4,
      indicator: TeamPilotIndicator.upNow,
      isRetired: false,
      justFlown: false,
      nextRound: 4,
      nextGroup: 'B',
      nextLane: 2,
      upRound: 4,
      upGroup: 'B',
      upLane: 2,
    ),
    TeamOverviewPilotDto(
      participationId: Id.parse(_b),
      pilotName: 'Both',
      pilotNumber: 5,
      indicator: TeamPilotIndicator.upNext,
      isRetired: false,
      justFlown: true,
      nextRound: 3,
      nextGroup: 'A',
      nextLane: 1,
      upRound: 4,
      upGroup: 'C',
    ),
    TeamOverviewPilotDto(
      participationId: Id.parse(_c),
      pilotName: 'Gone',
      indicator: TeamPilotIndicator.none,
      isRetired: true,
      justFlown: false,
    ),
    TeamOverviewPilotDto(
      participationId: Id.parse(_d),
      pilotName: 'Later',
      pilotNumber: 9,
      indicator: TeamPilotIndicator.none,
      isRetired: false,
      justFlown: false,
      nextRound: 5,
      nextGroup: 'D',
    ),
  ],
);

ApiSelfScoreRepository _repository(ParticipantTeamOverviewDto dto) {
  final sessions = MemoryGuestSessionStore()
    ..write(
      GuestSession(
        contestId: 'c',
        contestName: 'Summer Heater 2026',
        pilotId: _a,
        pilotName: 'Helper',
        role: 'helper',
        token: 's',
        expiresAt: DateTime.utc(2099),
      ),
    );
  return ApiSelfScoreRepository(
    ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/self-scoring/team');
        return http.Response(
          jsonEncode(dto.toJson()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      tokenProvider: () async => 's',
    ),
    sessions,
  );
}

void main() {
  test('maps indicators, flights, retirement and standings', () async {
    final overview = await _repository(_dto(held: 2, preliminary: true))
        .teamOverview('c');

    expect(overview.contestName, 'Summer Heater 2026');
    expect(overview.teamName, 'Team A');
    expect(overview.heldAtRound, 2);
    expect(overview.preliminary, isTrue);
    final [upNow, both, gone, later] = overview.pilots;
    expect(upNow.state, TeamPilotState.upNow);
    expect(upNow.id, _a);
    expect(upNow.flight!.round, 4);
    expect(upNow.flight!.lane, 2);
    expect(upNow.justFlown, isFalse);
    expect(upNow.needsScoreRound, isNull);
    // Up next and just flown at once: the up flight is shown, the score is
    // asked for the earlier one.
    expect(both.state, TeamPilotState.upNext);
    expect(both.flight!.group, 'C');
    expect(both.flight!.lane, isNull);
    expect(both.justFlown, isTrue);
    expect(both.needsScoreRound, '3');
    expect(gone.state, TeamPilotState.retired);
    expect(gone.flight, isNull);
    expect(gone.number, isNull);
    expect(later.state, TeamPilotState.scheduled);
    expect(later.flight!.round, 5);
    expect(overview.standings.map((line) => line.place), ['1', '2=']);
    expect(overview.standings.last.isYou, isTrue);
  });

  Future<void> pump(WidgetTester tester, ParticipantTeamOverviewDto dto) async {
    // Tall enough that the lazy list builds every row.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const TeamPage(contestId: 'c'),
        ),
      ],
    );
    await tester.pumpWidget(
      SelfScoreScope(
        repository: _repository(dto),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says when no further flight is drawn', (tester) async {
    await pump(tester, _dto(noFurther: true));
    expect(
      find.text('No further flight is drawn for your team.'),
      findsOneWidget,
    );
    expect(find.text('Round 4 · Group B · Lane 2'), findsOneWidget);
    expect(find.text('Up now'), findsOneWidget);
    expect(find.text('Just flown'), findsOneWidget);
    expect(find.text('Retired'), findsOneWidget);
    expect(find.text('(your team)'), findsOneWidget);
  });

  testWidgets('omits the notes when nothing is hidden or preliminary', (
    tester,
  ) async {
    await pump(tester, _dto());
    expect(find.byKey(const ValueKey('team-no-further-flight')), findsNothing);
    expect(find.byKey(const ValueKey('team-standings-held')), findsNothing);
    expect(find.byKey(const ValueKey('preliminary-note')), findsNothing);
  });

  testWidgets('notes held and preliminary standings', (tester) async {
    await pump(tester, _dto(held: 2, preliminary: true));
    expect(find.byKey(const ValueKey('team-standings-held')), findsOneWidget);
    expect(find.byKey(const ValueKey('preliminary-note')), findsOneWidget);
  });
}
