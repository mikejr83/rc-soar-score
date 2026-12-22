# F3L and F5L: Rules, GliderScore and Gaps

Research date: 2026-12-22. It covers what the FAI rules require, how GliderScore 6 scores the two classes, and what Soar Score is missing.

## Summary

- F3L and F5L are one scoring model with different numbers. One shared implementation covers both.
- It is close to Thermal Duration (target time, normalized with landing) but adds a working time that is separate from the target. **No current profile has both.**
- The scoring engine work is small. Most of the effort is wiring a discipline into the apps, reports, public site, demo data and tests.
- F3L needs no schema change. **F5L needs a schema version**, because it is missing from the discipline enumeration and its database checks.
- GliderScore has no F3L or F5L scoring logic. It uses its general duration calculation with preset numbers, and leaves several FAI rules to the director.

## Rule sources

| Source                                                                                                                                                                        | Status | Used for                                             |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ | ---------------------------------------------------- |
| [SC4 Volume F3, June 2026](https://www.fai.org/sites/default/files/2026-06/CIAM-F3-soaring-2026-June.pdf), Ver. 2.0, effective 1 June 2026 (official FAI file)                | Read   | F3L baseline                                         |
| SC4 Volume F3, 2026, effective 1 January 2026 ([copy](http://www.jmaf.jp/glider/rule/sc4_vol_f3_soaring_26.pdf), Japanese federation)                                         | Read   | Compared with June: section F3L has the same wording |
| SC4 Volume F5, 2026 edition 2, effective 1 June 2026 ([copy](https://echf5jfrance2026.fr/wp-content/uploads/2026/07/CIAM-F5-Electric-26-June.pdf), F5J European Championship) | Read   | F5L baseline                                         |
| [F5L 2024](https://respilot.de/wp-content/uploads/2024/06/fai-rules-f5l-2024.pdf), and the 2024 and 2025 editions of Volume F3                                                | Read   | What changed                                         |

Both classes are listed as provisional. The rule freeze that protects official classes does not hold provisional classes still, so expect yearly changes.

The official F5 file, listed on the [FAI Sporting Code page](https://www.fai.org/page/sporting-code), is identical to the linked copy (same SHA-256, checked 2026-12-22).

**To do:** check the 2027 volumes when they are published.

### Changes since 2024

- Both classes dropped "not airworthy after landing" as a reason for a zero landing. Older summaries still list it.
- Both dropped the ban on protrusions under the model. This does not affect scoring.
- Times, points, the landing table and dropped rounds did not change.

### Rules compared

| Rule                     | F3L                                 | F5L                  |
| ------------------------ | ----------------------------------- | -------------------- |
| Maximum flight time      | 360 s                               | 390 s                |
| Working time             | 540 s                               | 540 s                |
| Points per second        | 2                                   | 2                    |
| Time precision           | Full seconds                        | Full seconds         |
| Over the maximum         | Excess is deducted from the maximum | Same                 |
| Landing                  | 100 to 30 within 15 m               | Same                 |
| Late by up to 30 s       | Landing is zero                     | Same                 |
| Late by more than 30 s   | Flight is zero                      | Same                 |
| Outside the landing zone | Flight is zero, unless relaunched   | Same                 |
| Normalization            | Flight + landing, to 1000           | Same                 |
| Dropped round            | One, above 4 rounds                 | One, above 5 rounds  |
| Fly-off                  | At least 2 rounds                   | At least 2 rounds    |
| Launch                   | Hi-start                            | Motor, 30 s and 90 m |

### What the rules leave open

- Rounding of the normalized score.
- How a re-flight group is filled, and whose score counts.
- Tie-breaks, and how many pilots reach the fly-off.
- The penalty for restarting the motor in flight (F5L).

## How GliderScore scores them

GliderScore 6 scores both classes as general duration contests, with no rules specific to F3L or F5L. For a flight:

1. If the time is over the target, twice the excess is subtracted. 6:05 on a 6:00 target counts as 5:55.
2. The result is multiplied by points per second.
3. Landing points are added. They come from the selected landing table; a value not in the table scores 0.
4. A negative raw score becomes 0.
5. The raw score is normalized to 1000 in the group, then rounded.

This arithmetic matches the FAI rules, and Soar Score's `TargetTimeRules` already does the same.

### GliderScore defaults

| Setting           | F3L                                                            | F5L        | FAI rules                            |
| ----------------- | -------------------------------------------------------------- | ---------- | ------------------------------------ |
| Target time       | 360                                                            | 390        | Match                                |
| Points per second | 2                                                              | 2          | Match                                |
| Group score       | Normalized                                                     | Normalized | Match                                |
| Rounding          | Round, 0 decimals                                              | Same       | Not specified                        |
| Drop a round at   | **99 (never)**                                                 | 6          | F3L should be 5                      |
| Landing table     | Keeps the previous selection and asks the director to check it | Same       | FAI table exists as "F3J Enter Dist" |

### What GliderScore does not do

- It has no working time for these classes, so it cannot refuse a time beyond 9:00.
- It has no late landing, out of bounds or limiter flag. The director types a zero, and the reason is lost.
- It does not drop a round in F3L unless the director sets it.

Matching GliderScore's results is therefore a good check of the arithmetic, not of the full rules.

### Reference data

The local database has one F3L competition (55 score rows) and one F5L competition (62 score rows). **Neither has any scores**, so there is no real contest to compare against yet. A scored F3L or F5L file from a director is needed.

## Gaps in Soar Score

Sizes are relative: S is a few files, M is a pull request of its own.

### Scoring and data

| #   | Gap                                                                                                                                                    | Where                                                                               | Size |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------- | ---- |
| 1   | No scoring profile for either class. The registry holds only F5J, F3J, ALES and Thermal                                                                | `scoring_profile_registry.dart`                                                     | M    |
| 2   | No profile has a target time and a working time together. `TargetTimeRules` accepts a time of any length; `DurationRules` has no target                | `scoring/duration/`                                                                 | S    |
| 3   | The over-flight zero is one minute past the **target**. These classes need 30 seconds past the **working time**. It needs a new field, not a new value | `thermal_profile.dart`, `ales_profile.dart`                                         | S    |
| 4   | `F5L` is not a `DisciplineType`, and is not allowed by the database checks on `discipline_profiles.type` and `publication_projections.discipline_type` | `discipline_type.dart`, `enum_values.dart`                                          | M    |
| 5   | No system profiles or RES-named landing tables. The system seed sequence (4) must rise or existing installations never receive them                    | `system_discipline_profiles.dart`, `system_landing_tables.dart`, `system_seed.dart` | S    |
| 6   | The contest import accepts files by schema version and must accept version 7 files after the upgrade                                                   | `contest_importer.dart`                                                             | S    |
| 6a  | Apps older than schema version 8 reject the `F5L` value, so the accepted schema floor must rise to 8. This is a breaking synchronization release       | `sync_protocol.dart`, `docs/releasing.md`                                           | S    |

### Apps

| #   | Gap                                                                                                                                                 | Where                                               | Size |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------- | ---- |
| 7   | The wizard lists F3L as "Rules not defined yet", and has no F5L                                                                                     | `wizard_discipline.dart`                            | S    |
| 8   | The dropped-round default is hard-coded to round 6 for F3J and F5J. A profile's own `drop_after_rounds` is ignored                                  | `scoring_settings.dart`                             | S    |
| 9   | Director entry decides fields from lists of disciplines, and caps time for F3J and F5J only. An unlisted discipline gets no cap and no late landing | `score_entry_settings.dart`, `score_row_draft.dart` | M    |
| 10  | The out of bounds text says "more than 75 m" in both apps. These classes use the director's landing zone                                            | `arb_en_scoring_1.arb`, `score_entry_form.dart`     | S    |
| 11  | Self-scoring shows fields the server names, but knows a fixed list. It refuses a flight with an unknown field, so the new flags must be added       | `entry_context.dart`, `score_components.dart`       | M    |
| 12  | Standings details drop the height line for F3J only. Every other discipline shows an empty height, ALES and Thermal included                        | `standings_table.dart`                              | S    |
| 13  | The public site shows landings only for a fixed list of disciplines                                                                                 | `apps/soar_score_web/src/lib/results/paths.ts`      | S    |
| 14  | The participant API maps disciplines to text in a fixed list                                                                                        | `participant_views.dart`                            | S    |

### Around them

| #   | Gap                                                                                             | Size             |
| --- | ----------------------------------------------------------------------------------------------- | ---------------- |
| 15  | Demo contests, slice tests on both databases, and end-to-end journeys for each class            | M                |
| 16  | GliderScore import skips both as out of scope. It should follow #575                            | M                |
| 17  | No combined ranking of qualifying rounds and fly-off, for any discipline. The rules require one | Separate feature |

### What already works

Normalization, flight and cumulative penalties, one dropped round, all-zero groups, the draw, re-flights, teams, review, publishing and synchronization do not depend on the discipline.

## Until it is built

A director can approximate F3L with **Thermal Duration**: target time 6:00 (6:30 for F5L), 2 points per second, the F3J distance table, and one dropped round after round 5 (6 for F5L).

It is not exact. A flight more than one minute over the target scores zero instead of losing points, and nothing checks the 9 minute working time.

## Decisions needed

| #   | Question                                                                               | Recommendation                                                                                                                     |
| --- | -------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Release F3L first, or both together?                                                   | **Decided 2026-12-22: together**, with schema version 8. See [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md)            |
| 2   | Rounding of the group score, 0 or 1 decimal?                                           | **Decided 2026-12-22: 0**, to match GliderScore                                                                                    |
| 3   | Is the roadmap still right to place F5L in wave 3, for its "different scoring method"? | **Decided 2026-12-22: moved to wave 1.** It shares F3L's scoring, and the F5 volume itself says only the launch differs (5.5.12.1) |
| 4   | Should the timing check (over 3 seconds) have its own flag?                            | No, until a director asks for it                                                                                                   |
| 5   | Who can review this as an F3L or F5L pilot or director, and share a scored contest?    | Needed before release                                                                                                              |
