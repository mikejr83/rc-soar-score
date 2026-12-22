# ADR 0008: Shared scoring for F3L and F5L

- Status: proposed; the joint release (decision 5) was accepted on 2026-12-22
- Date: 2026-12-22
- Decision issue: none yet

## Context

F3L and F5L use the same scoring with different numbers ([findings](../../plan/research/f3l-f5l/findings.md)). Both have a target time inside a longer working time. The current profiles have one or the other: ALES and Thermal Duration have a target, F3J and F5J have a working time.

`DisciplineType` and the database checks already allow `F3L` but not `F5L`. The service only synchronizes with clients on its own schema version. A client that does not know a discipline cannot read or score its contests.

## Decision

1. **One shared base, two profiles.** An abstract `ResProfile` extends `DurationScoringProfile` and holds the fields, validation and calculation. `F3lProfile` and `F5lProfile` supply the defaults, and F5L adds its limiter flag. Each has its own rules version and calculation version, because FAI may change one class without the other.
2. **Two time settings.** The profiles use the existing keys `target_time` (shown as "Maximum Flight Time") and `working_time`. Points come from the existing `TargetTimeRules`. The profile checks the working time itself.
3. **A new zero flag, `overflight_gt_30s`,** measured from the end of the working time. `overflight_gt_one_min` keeps its meaning and is not reused.
4. **`F5L` is added to `DisciplineType`** in schema version 8, with a migration that preserves data on SQLite and PostgreSQL.
5. **Both classes ship in the same release as schema version 8.** Clients must then upgrade before they synchronize, so an older app never receives an F3L contest it cannot score. Shipping F3L alone on version 7 would allow that.
6. **Defaults come from the profile.** `drop_after_rounds` moves into the profile's `default_options`, and the wizard reads it from there. F3J and F5J keep their current default of round 6.

## Alternatives considered

- **Thermal Duration with overrides.** Rejected: it zeroes flights more than a minute over the target, has no working time and no late landing.
- **One "RES" discipline with a launch option.** Rejected: FAI treats them as separate classes with separate rules, and results must name the right one.
- **Adding a working time to Thermal Duration.** Rejected: published profiles are immutable, and it would change a discipline directors already use.

## Consequences

- The service and all clients must upgrade together, as for versions 2 to 7. The Windows app must pass Store certification before the server is deployed.
- Director score entry gets two more disciplines in lists that already need care. Reading the available fields from the profile, as self-scoring does, is the better direction, and this work should do it where it can.
- F3L and F5L are provisional. A rule change needs a new profile version, never an edit of the published one.
