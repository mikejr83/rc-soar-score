# Discipline final check (ALES, F3J, F5J, Thermal Duration)

Where each scoreable discipline is exercised end to end, and what is still left to a person. The check is automated wherever it can be, so it reruns on every change; the manual rows need a hosted deployment or a real device.

Rules and fixtures: `plan/business-requirements/disciplines/`.

## The four disciplines

| Step                                                                          | F5J                                            | F3J                                                            | ALES                                                           | Thermal Duration                                               |
| ----------------------------------------------------------------------------- | ---------------------------------------------- | -------------------------------------------------------------- | -------------------------------------------------------------- | -------------------------------------------------------------- |
| Create, configure, draw, director entry, officialize, standings (contest app) | `contest_lifecycle_journey_test.dart`          | `f3j_contest_journey_test.dart`                                | `ales_contest_journey_test.dart`                               | `thermal_contest_journey_test.dart`                            |
| Same path through the server API, publish, read publicly                      | `contest_lifecycle_journey_test.dart` (hosted) | `f3j_slice_test.dart`                                          | `ales_slice_test.dart`                                         | `thermal_slice_test.dart`                                      |
| Participant entry context, submission, preliminary vs official, results       | `self_score_lifecycle_journey_test.dart`       | `participant_disciplines_slice_test.dart`, self-score phase 10 | `participant_disciplines_slice_test.dart`, self-score phase 10 | `participant_disciplines_slice_test.dart`, self-score phase 10 |
| Scored demo contest                                                           | demo presets (#592)                            | demo presets (#592)                                            | demo presets (#592)                                            | demo presets (#592)                                            |

Contest-app journeys are in `apps/soar_score_contest/integration_test/`, run with `scripts/e2e-contest.*`. The self-scoring journey is in `apps/soar_score_self_score/integration_test/`, run with `scripts/e2e-score.*`. Slice tests are in `apps/soar_score_server/test/api_slice/` and run on SQLite and, where a database is configured, PostgreSQL.

## What the automated check asserts

- The score breakdown carries the discipline's own components: F5J launch height, F3J late landing and its fixed 30 point penalty, ALES motor restart and over-flight, Thermal over-flight and the landing tape.
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J or Thermal). The contest app suggests the over-flight status when a time is more than a minute past the target time.
- A submitted attempt reads as preliminary and never as official until it is accepted; public standings equal the director's standings pilot for pilot.
- A profile with no scoring support (F3B, F3K, F3L) is listed in the New Contest wizard as "Not supported yet" and cannot be selected, so no apparently working scoring path exists for it.

## Left for a person

- Compare a real scored contest of each discipline with the numbers in the discipline fixtures when a pilot reports a mismatch; record any rule or display difference as its own issue.
- Hosted checks (deployed server, real sign-in, QR scan) cannot run in cloud sessions: see `docs/deploying.md`.
- Deeper per-discipline quick references for the public help are tracked in #165. Until then the help documents F5J in full and says how the other disciplines differ.
