# F3K: Rules, GliderScore and Gaps

Research date: 2026-12-22. It covers what the FAI rules require, how GliderScore 6 scores F3K, and what Soar Score is missing.

## Summary

- F3K is scored as time only, normalized in the group. There is no landing bonus, launch height or over-target deduction.
- Two things are new: **a task for each round**, and **up to five attempts in one score**.
- The 14 tasks reduce to one calculation: cap each attempt, add them up, limit the total. Only Task H sorts first. Most of the variety is in which attempts the scorer writes down.
- The draw, group scores, re-flights, drops, cumulative penalties and rankings can be reused.
- Most of the effort is in the interfaces, which assume one time per score and the same columns in every round.
- The previous [f3k.md](../../business-requirements/disciplines/f3k.md) had several errors against the rules and has been rewritten.

## Rule sources

| Source                                                                                                                                                    | Status | Used for |
| --------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ | -------- |
| [SC4 Volume F3, June 2026](https://www.fai.org/sites/default/files/2026-06/CIAM-F3-soaring-2026-June.pdf), effective 1 June 2026 (official FAI file), F3K | Read   | Baseline |

F3K is an official class. Its rules can next change for January 2028. The 2025 change allowed both 7 and 10 minutes for Task L.

### Corrections made to the earlier requirements

| Topic               | Was                                   | Rules                                                                     |
| ------------------- | ------------------------------------- | ------------------------------------------------------------------------- |
| Task A              | Said both "longest" and "last" flight | Last flight                                                               |
| Highest scores      | 600 for D, G, H, I and K, 900 for M   | Limited to working time minus the number of scored flights (F3K.7)        |
| Tasks A and B       | 10 minutes only                       | Also 7 minutes; B is then capped at 180 s per flight                      |
| Task C              | 3 flights in 10 minutes               | 3 to 5 launches, each with its own window                                 |
| Task E              | 10 minutes only                       | Also 15 minutes, and the "end of working time" call                       |
| Model               | 750 g and a wing loading limit        | 600 g, no wing loading limit                                              |
| Safety area contact | Zero                                  | 100 or 300 penalty points                                                 |
| Mid-air collision   | Re-flight                             | Only when a model was still climbing from its launch                      |
| Not covered         | —                                     | Time precision, rounding, penalties, ties, teams, fly-off, landing window |

### What the rules leave open

| Topic                                               | Used in Soar Score                                                                         |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| What the "end of working time" call is worth        | The time flown to the end of the working time. Decided 2026-12-22                          |
| What happens when a total is over the limit         | The score is limited. Entries that add up to more than the working time itself are refused |
| Number of launches in Task C ("3 to 5", "3 (or 5)") | 3, 4 or 5                                                                                  |
| Whether a round zero can be the dropped round       | It can                                                                                     |
| Whether fewer attempts than required is a fault     | No. The missing ones score nothing                                                         |

## How GliderScore scores it

GliderScore 6 stores one task code for each round and only the attempts that count.

- It has the same variants as our catalogue: A and L with two working times, B with two, C with 3, 4 or 5 launches, and E with 10 or 15 minutes.
- A time over the maximum for the attempt shows a warning and scores **the whole round zero** until corrected in most tasks. The scorer is expected to type the capped time. Soar Score accepts the measured time and caps it.
- For most tasks it also zeroes a round whose total is over the working time minus the number of attempts. Soar Score limits the score instead.
- It records no reason for a zero attempt.
- It offers tasks that are not in the FAI rules: an older ladder, a five-target poker, and two free tasks. These are out of scope.

New F3K contests default to group scores rounded to 1 decimal and times to 0.1 s, which matches the rules.

### Reference data

The local database has one F3K competition with 10 pilots and four flown rounds. Three use current tasks and can check the arithmetic: G, A and F, with 30 scored rows. The fourth is the old non-FAI ladder. It was timed in whole seconds and rounded to 0 decimals, so it does not test tenths. **The other tasks have no reference**, so a scored contest from a director is still needed.

## Gaps in Soar Score

Sizes are relative: S is a few files, M is a pull request of its own, L is several.

### Scoring and data

| #   | Gap                                                                                                                                                          | Where                                                                                 | Size |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------- | ---- |
| 1   | No place for a round's task. Unknown core options are not part of the model, and discipline settings accept single values only                               | `core_options.dart`, `discipline_config_validator.dart`                               | M    |
| 2   | Discipline settings are fixed when the contest starts running. No rule compares a setting round by round                                                     | `contest_configuration_rules.dart`, `config_change_classifier.dart`                   | M    |
| 3   | Results, preliminary results, score entry, the participant API, contest import and the entry preview refuse a profile that is not a `DurationScoringProfile` | `recalculate_contest.dart`, `results_service.dart`, `scores_service.dart`, and others | L    |
| 4   | One set of options is used for every round of a recalculation                                                                                                | `recalculate_contest.dart`                                                            | S    |
| 5   | No F3K profile, task catalogue or system data                                                                                                                | `scoring/`, `system_discipline_profiles.dart`, `system_seed.dart`                     | M    |
| 6   | The second tie-breaker adds raw scores of different tasks                                                                                                    | `rank_pilots.dart`                                                                    | S    |
| 7   | Older apps would receive contests they cannot score                                                                                                          | `sync_protocol.dart`, `contest_importer.dart`                                         | M    |

### Apps

| #   | Gap                                                                                                                                         | Where                                                                   | Size |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- | ---- |
| 8   | No screen to plan or change tasks, and the wizard lists F3K as not supported                                                                | `wizard_discipline.dart`, configuration page                            | L    |
| 9   | The director's entry row holds one time, one landing and one height                                                                         | `score_row_draft.dart`, `score_entry_settings.dart`, `widgets/scoring/` | L    |
| 10  | Self-scoring refuses a flight that names a task. The server always sends no task                                                            | `entry_context.dart`, `participant_views.dart`                          | L    |
| 11  | The overview has room for a task but none is sent                                                                                           | `participant_overview_dto.dart`                                         | S    |
| 12  | Score cards, scoring sheets and the matrix choose columns once per contest. F3K needs them per round, and a pilot card has up to five times | `services/reports/`                                                     | L    |
| 13  | CSV export and the standings details expect one time                                                                                        | `csv_export/`, `standings_table.dart`                                   | M    |
| 14  | The public site shows one time per flight and no task                                                                                       | `published-contest.ts`, `flight-group-table.tsx`                        | M    |
| 15  | Nothing warns about groups under 5 pilots, repeated tasks or fewer than 5 rounds                                                            | Draw and completion pages                                               | S    |
| 16  | The Flight Penalty is shown for every discipline and would deduct seconds                                                                   | Entry forms, cards, reports                                             | S    |

### Around them

| #   | Gap                                                                       | Size             |
| --- | ------------------------------------------------------------------------- | ---------------- |
| 17  | Demo contest, slice tests on both databases and end-to-end journeys       | M                |
| 18  | GliderScore import skips F3K                                              | M                |
| 19  | No combined ranking of preliminary rounds and fly-off, for any discipline | Separate feature |
| 20  | No countdown or signal timing                                             | Separate feature |

### What already works

Normalization, rounding to 0.1, one dropped round, cumulative penalties that survive a drop, all-zero groups, the draw, the three re-flight methods and their scoring rule, team totals and team tie-breaks, review, publishing and synchronization.

## Decisions

| #   | Question                                                                     | Outcome                                                                                                     |
| --- | ---------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| 1   | Record every attempt, or only those that count?                              | **Decided 2026-12-22: only those that count**                                                               |
| 2   | Where does a round's task live?                                              | **Decided 2026-12-22: the contest configuration**, locked per round at its first score                      |
| 3   | Which tasks are in the first release?                                        | **Decided 2026-12-22: all 14**                                                                              |
| 4   | What does "end of working time" score in poker?                              | **Decided 2026-12-22: the time flown**, if the model is still flying when the working time ends             |
| 5   | What are the launches inside a score called?                                 | **Decided 2026-12-22: "Attempt"** for users, `FlightAttempt` in the data model                              |
| 6   | Remove the Flight Penalty from F3K?                                          | Proposed: yes. A pilot or helper could otherwise deduct seconds by mistake                                  |
| 7   | Is the tie-breaker on by default, with only the dropped score?               | Proposed: yes, as in F3K.10.2                                                                               |
| 8   | Is a total over the limit reduced, or refused?                               | Proposed: reduced, and refused only above the working time                                                  |
| 9   | Who can review this as an F3K pilot or director, and share a scored contest? | Needed before release. The [roadmap](../../roadmaps/long-term-goals.md) asks for a design partner for F3K   |
| 10  | Record why an attempt or a round scored zero?                                | **Decided 2026-12-28: no.** An attempt is entered as 0, and a round is zeroed by clearing it and confirming |
