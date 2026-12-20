# Discipline final check (ALES, F3J, F5J, Thermal Duration)

Where each scoreable discipline is exercised end to end, and what is still left to a person. Two kinds of check are listed, and only one runs in CI:

- **CI** (`melos test`): the server slice tests and the unit and widget tests run on every pull request.
- **Run by hand**: the contest-app integration journeys (`apps/soar_score_contest/integration_test/`, excluded from CI) and the self-scoring journey (`apps/soar_score_self_score/integration_test/`). A green CI run does not mean these passed. Run them with `scripts/e2e-contest.*` and `scripts/e2e-score.*` before a release.

Rules and fixtures: `plan/business-requirements/disciplines/`.

## The four disciplines

CI rows are slice tests; by-hand rows are journeys.

| Step                                                                          | F5J                                                                                                                                | F3J                                                                         | ALES                                                                        | Thermal Duration                                                            |
| ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| Create, configure, draw, director entry, officialize, standings (contest app) | by hand: `contest_lifecycle_journey_test.dart`                                                                                     | by hand: `f3j_contest_journey_test.dart`                                    | by hand: `ales_contest_journey_test.dart`                                   | by hand: `thermal_contest_journey_test.dart`                                |
| Same path through the server API, publish, read publicly                      | CI: `f5j_slice_test.dart`; also by hand: the hosted lifecycle journey                                                              | CI: `f3j_slice_test.dart`                                                   | CI: `ales_slice_test.dart`                                                  | CI: `thermal_slice_test.dart`                                               |
| Participant entry context, submission, preliminary vs official, results       | CI: `participant_disciplines_slice_test.dart` covers F3J, ALES and Thermal only; by hand: `self_score_lifecycle_journey_test.dart` | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 |
| Scored demo contest                                                           | CI: demo seeding tests (#592)                                                                                                      | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               |

Slice tests are in `apps/soar_score_server/test/api_slice/` and run on SQLite and, where a database is configured, PostgreSQL.

## What the checks assert

- The score breakdown carries the discipline's own components: F5J launch height, F3J late landing and its fixed 30 point penalty, ALES motor restart and over-flight, Thermal over-flight and the landing tape.
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J or Thermal). The contest app suggests the over-flight status when a time is more than a minute past the target time.
- A submitted attempt reads as preliminary and never as official until it is accepted; public standings equal the director's standings pilot for pilot.
- A profile with no scoring support (F3B, F3K, F3L) is listed in the New Contest wizard as "Not supported yet" and cannot be selected, so no apparently working scoring path exists for it.

## Left for a person

- Compare a real scored contest of each discipline with the numbers in the discipline fixtures when a pilot reports a mismatch; record any rule or display difference as its own issue.
- Hosted checks (deployed server, real sign-in, QR scan) cannot run in cloud sessions: see `docs/deploying.md`.
- Deeper per-discipline quick references for the public help are tracked in #165. Until then the help documents F5J in full and says how the other disciplines differ.
