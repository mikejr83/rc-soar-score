# Discipline final check (ALES, F3J, F5J, Thermal Duration, F3L, F5L)

Where each scoreable discipline is exercised end to end, and what is still left to a person. Two kinds of check are listed, and only one runs in CI:

- **CI** (`melos test`): the server slice tests and the unit and widget tests run on every pull request.
- **Run by hand**: the contest-app integration journeys (`apps/soar_score_contest/integration_test/`, excluded from CI) and the self-scoring journey (`apps/soar_score_self_score/integration_test/`). A green CI run does not mean these passed. Run them with `scripts/e2e-contest.*` and `scripts/e2e-score.*` before a release.

Rules and fixtures: `plan/business-requirements/disciplines/`.

## The six disciplines

CI rows are slice tests; by-hand rows are journeys.

| Step                                                                          | F5J                                                                                                                         | F3J                                                                         | ALES                                                                        | Thermal Duration                                                            | F3L                                                                                | F5L                                                                                |
| ----------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Create, configure, draw, director entry, officialize, standings (contest app) | by hand: `contest_lifecycle_journey_test.dart`                                                                              | by hand: `f3j_contest_journey_test.dart`                                    | by hand: `ales_contest_journey_test.dart`                                   | by hand: `thermal_contest_journey_test.dart`                                | by hand: `res_contest_journey_test.dart`                                           | by hand: `res_contest_journey_test.dart`                                           |
| Same path through the server API, publish, read publicly                      | CI: `f5j_slice_test.dart`; also by hand: the hosted lifecycle journey                                                       | CI: `f3j_slice_test.dart`                                                   | CI: `ales_slice_test.dart`                                                  | CI: `thermal_slice_test.dart`                                               | CI: `res_slice_test.dart`                                                          | CI: `res_slice_test.dart`                                                          |
| Participant entry context, submission, preliminary vs official, results       | CI: `participant_disciplines_slice_test.dart` covers the other five only; by hand: `self_score_lifecycle_journey_test.dart` | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10        | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10        |
| Scored demo contest                                                           | CI: demo seeding tests (#592)                                                                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: `demo_res_scores_test.dart` and, in all three APIs, `demo_res_slice_test.dart` | CI: `demo_res_scores_test.dart` and, in all three APIs, `demo_res_slice_test.dart` |

Slice tests are in `apps/soar_score_server/test/api_slice/` and run on SQLite and, where a database is configured, PostgreSQL.

## What the checks assert

- The score breakdown carries the discipline's own components: F5J launch height, F3J late landing and its fixed 30 point penalty, ALES motor restart and over-flight, Thermal over-flight and the landing tape, F3L and F5L two points per second with the late landing (no landing points, no penalty) and the over-30-seconds zero, and F5L the launch limiter zero.
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J, Thermal, F3L or F5L). The switches of F3L and F5L are also checked by `scoring_res_test.dart` and, against the real service, `res_scoring_embedded_test.dart`. The contest app suggests the over-flight status when a time is more than a minute past the target time.
- A submitted attempt reads as preliminary and never as official until it is accepted; public standings equal the director's standings pilot for pilot.
- A profile with no scoring support (F3B, F3K) is listed in the New Contest wizard as "Not supported yet" and cannot be selected, so no apparently working scoring path exists for it.

## Compared with the rules documents (2026-12-22)

Checked against `plan/business-requirements/disciplines/`, using the engine tests and seeded data (no real scored contest was available):

- ALES: the worked example (target 480 s: 1030, 1025, 1035 in Time mode; 975, 965, 1000 in Normalized mode) and the 602 s on a 600 s target gives 598 example are encoded in `ales_scoring_test.dart` and `recalculate_ales_contest_test.dart`.
- F3J: the system landing tables equal the documented distance table (100 to 0.2 m, one point per further 0.2 m to 91 at 2 m, 90, 85, then 5 per metre to 30 at 15 m), and the late landing rule (no bonus, 30 point penalty) is in `f3j_scoring_test.dart`.
- Thermal Duration: the 100 inch tape table, the over-target penalty and the zero statuses follow the document.
- F3L and F5L: the worked examples of both documents are in `recalculate_res_contest_test.dart`, and `res_contest_journey_test.dart` enters flights of both classes and checks the contest scores and their order by hand-computed numbers.
- Mismatches filed: #1245 (a time equal to the F3J working time: decided it stays refused, rules document corrected) and #1246 (the spec asked for an error on a time over a minute past the target; decided to keep the app's suggestion and correct the rules documents).

Thermal and F3J have no worked numeric example in their documents, so a real scored contest of each, compared by hand, is still worth doing.

## Real GliderScore contests (2026-12-22)

Six real scored contests from the sample GliderScore file were run through Soar Score's scoring and compared with what GliderScore stored (`packages/soar_score_core/test/scoring/gliderscore_parity_test.dart`, numbers-only fixture). F3J: contests 1 and 20. Thermal Duration (DurGeneral): contests 2, 4 and 12. ALES: contest 23. About 1,600 flights.

- Raw scores, group scores and the totals of every pilot who flew all rounds match, including drops, the F3J late landing (30 points), the over-target penalty, the "Time" group score mode of the ALES contest and the cumulative penalty.
- GliderScore rounds the raw score to the group score decimals before normalising. Soar keeps the unrounded raw score, as the rules document says. Decided (Mike, 2026-12-22): Soar's rule stays. It only shows when times have more decimals than group scores (contest 20, two against one): up to 0.2 points on a group score.
- Contest 1, round 1 was scored with a 9:00 working time and later changed to 10:00. F3J flights over the working time lose points twice over in that round. Soar refuses such a time, so round 1 is out of the comparison. Decided (Mike, 2026-12-22): one working or target time per contest stays; a time that changes between rounds is not supported unless directors ask for it.
- Contest 12 has one flight with no landing that GliderScore scored 10 points lower than its time. Nothing in the file explains it; the group score is unaffected.
- Contest 4 has a flight moved into a later round and credited to an earlier one. Soar's move works differently, so that pilot's total is not compared.

GliderScore stores no totals or places, so those are compared with the sum of its stored group scores.

## Hosted checks (needs a person with network access)

Cloud sessions cannot reach `api.rcsoarscore.com`, so run these once after the release deploy:

1. In the contest app, create an F3J, an ALES, a Thermal Duration, an F3L and an F5L contest from the wizard, draw one round and enter three flights each (include an over-flight in ALES, a late landing in F3J and F3L, a flight over the maximum flight time in F3L and an invalid launch limiter in F5L). Mark them official.
2. Publish each contest and open its public link on `rcsoarscore.com`. Check the discipline name, the score parts and that the standings match the contest app.
3. Invite a pilot to each contest, open the link on `score.rcsoarscore.com`, submit a flight and check it reads as preliminary until the director accepts it.
4. Open the F5J demo contest and repeat steps 2 and 3 to confirm F5J still works.

## Left for a person

- Compare a real scored contest of each discipline with the numbers in the discipline fixtures when a pilot reports a mismatch; record any rule or display difference as its own issue.
- Deeper per-discipline quick references for the public help are tracked in #165. Until then the help documents F5J in full and lists the fields of each discipline under Scoring, Entering a score, Fields by discipline.
