import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'pages/account_page.dart';
import 'pages/app_info_page.dart';
import 'pages/contests_page.dart';
import 'pages/details_page.dart';
import 'pages/group_results_page.dart';
import 'pages/home_page.dart';
import 'pages/invitation_page.dart';
import 'pages/pilot_overview_page.dart';
import 'pages/results_page.dart';
import 'pages/review_page.dart';
import 'pages/score_entry_page.dart';
import 'pages/team_page.dart';
import 'session/guest_session_scope.dart';

/// Routes follow `plan/ui/participant-scoring/participant-scoring.md`.
const homePath = '/';
const contestsPath = '/contests';
const appInfoPath = '/app-info';
const detailsPath = '/details';
const accountPath = '/account';

/// The details page, told to come back to the account page after a save
/// (the only place it returns to besides the contests).
const detailsFromAccountPath = '$detailsPath?from=account';

/// The address an invitation link carries. Matches `/invitations/{credential}`
/// in the participant-scoring spec.
String invitationPath(String credential) =>
    '/invitations/${Uri.encodeComponent(credential)}';

String contestPath(String contestId) => '/contests/$contestId';
String teamPath(String contestId) => '/contests/$contestId/team';
String resultsPath(String contestId, {int? asOfRound}) =>
    '/contests/$contestId/results${asOfRound == null ? '' : '?round=$asOfRound'}';
String pilotPath(String contestId, String pilotId) =>
    '/contests/$contestId/pilots/$pilotId';
String _roundPath(String contestId, String pilotId, String roundId) =>
    '/contests/$contestId/pilots/$pilotId/rounds/$roundId';

/// The query that names a flight of a round: 1 is the original, a re-flight
/// is higher. Left out, the page shows the flight the pilot has to score
/// next.
String _flightQuery(int? flight) => flight == null ? '' : '?flight=$flight';

String scoreEntryPath(
  String contestId,
  String pilotId,
  String roundId, {
  int? flight,
}) => '${_roundPath(contestId, pilotId, roundId)}${_flightQuery(flight)}';

/// The review request page of a flight (#1174): the form that asks the
/// director to review the stored score, or the request already sent.
String reviewPath(
  String contestId,
  String pilotId,
  String roundId, {
  int? flight,
}) =>
    '${_roundPath(contestId, pilotId, roundId)}/review${_flightQuery(flight)}';

/// Group results for a round. Not in the spec's route table; the spec shows
/// them under score entry, and this gives them an address. A round with a
/// re-flight has a group for each flight.
String groupResultsPath(
  String contestId,
  String pilotId,
  String roundId, {
  int? flight,
}) => '${_roundPath(contestId, pilotId, roundId)}/group${_flightQuery(flight)}';

final router = GoRouter(
  routes: [
    GoRoute(path: homePath, builder: (context, state) => const HomePage()),
    GoRoute(
      path: detailsPath,
      builder: (context, state) => DetailsPage(
        returnToAccount: state.uri.queryParameters['from'] == 'account',
      ),
    ),
    GoRoute(
      path: accountPath,
      builder: (context, state) => const AccountPage(),
    ),
    GoRoute(
      path: appInfoPath,
      builder: (context, state) => const AppInfoPage(),
    ),
    GoRoute(
      path: '/invitations/:credential',
      // Keyed by the credential: the page keeps the answer for the link it
      // opened with, so another link must build a new page, not reuse it.
      builder: (context, state) {
        final credential = state.pathParameters['credential']!;
        return InvitationPage(
          key: ValueKey(credential),
          credential: credential,
        );
      },
    ),
    GoRoute(
      path: contestsPath,
      builder: (context, state) => const ContestsPage(),
      routes: [
        // The contest entry route sends a pilot to their pilot overview. A
        // pilot's guest session names the pilot; a helper, and anyone without
        // a session, goes to the team page.
        GoRoute(
          path: ':contestId',
          redirect: (context, state) {
            final contestId = state.pathParameters['contestId']!;
            final session = context.guestSessions.read();
            // A guest belongs to one contest. Any page of another contest,
            // at any depth, goes to their own. The server checks the token on
            // every read as well; this keeps a hand-edited address from
            // showing another contest's page shell.
            if (session != null && session.contestId != contestId) {
              return contestPath(session.contestId);
            }
            if (state.uri.pathSegments.length > 2) return null;
            if (session != null && session.role == 'pilot') {
              return pilotPath(contestId, session.pilotId);
            }
            return teamPath(contestId);
          },
          routes: [
            GoRoute(
              path: 'team',
              builder: (context, state) =>
                  TeamPage(contestId: state.pathParameters['contestId']!),
            ),
            GoRoute(
              path: 'results',
              builder: (context, state) => ResultsPage(
                contestId: state.pathParameters['contestId']!,
                asOfRound: int.tryParse(
                  state.uri.queryParameters['round'] ?? '',
                ),
              ),
            ),
            GoRoute(
              path: 'pilots/:pilotId',
              // A guest sees only their own pilot. The server checks the token
              // on every read; this keeps a hand-edited address from showing
              // another pilot's page shell.
              redirect: (context, state) {
                final session = context.guestSessions.read();
                final contestId = state.pathParameters['contestId']!;
                final pilotId = state.pathParameters['pilotId']!;
                // A helper opens any pilot of their team from the team page;
                // the server checks the team on every read, so a hand-edited
                // address shows nothing of another team.
                if (session != null && session.role == 'helper') return null;
                // Any other role than pilot has no pilot page and goes
                // through contest entry.
                if (session != null && session.role != 'pilot') {
                  return contestPath(contestId);
                }
                if (session != null && session.pilotId != pilotId) {
                  return pilotPath(contestId, session.pilotId);
                }
                return null;
              },
              builder: (context, state) => PilotOverviewPage(
                contestId: state.pathParameters['contestId']!,
                pilotId: state.pathParameters['pilotId']!,
              ),
              routes: [
                GoRoute(
                  path: 'rounds/:roundId/review',
                  // Beside the round's page, not under it: the entry page
                  // must not stay in the stack under the review, or it would
                  // keep the review card it read before the request.
                  builder: (context, state) => ReviewPage(
                    contestId: state.pathParameters['contestId']!,
                    pilotId: state.pathParameters['pilotId']!,
                    roundId: state.pathParameters['roundId']!,
                    flight: _flightOf(state),
                  ),
                ),
                GoRoute(
                  path: 'rounds/:roundId',
                  builder: (context, state) => ScoreEntryPage(
                    contestId: state.pathParameters['contestId']!,
                    pilotId: state.pathParameters['pilotId']!,
                    roundId: state.pathParameters['roundId']!,
                    flight: _flightOf(state),
                  ),
                  routes: [
                    GoRoute(
                      path: 'group',
                      builder: (context, state) => GroupResultsPage(
                        contestId: state.pathParameters['contestId']!,
                        pilotId: state.pathParameters['pilotId']!,
                        roundId: state.pathParameters['roundId']!,
                        flight: _flightOf(state),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The flight a round address names, when it names one.
int? _flightOf(GoRouterState state) =>
    int.tryParse(state.uri.queryParameters['flight'] ?? '');
