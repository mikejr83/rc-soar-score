# ADR 0008: Shared scoring for F3L and F5L

- Status: proposed; the joint release (decision 5) was accepted on 2026-12-22
- Date: 2026-12-22
- Decision issue: [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)

## Context

F3L and F5L use the same scoring with different numbers ([findings](../../plan/research/f3l-f5l/findings.md)). Both have a target time inside a longer working time. The current profiles have one or the other: ALES and Thermal Duration have a target, F3J and F5J have a working time.

`DisciplineType` and the database checks already allow `F3L` but not `F5L`. The service accepts clients from `SyncProtocol.minSchemaVersion` (now 6) up to its own schema version. An app that does not know a discipline type cannot read a synchronized profile or contest that uses it, and one without the scoring profile cannot score it.

## Decision

1. **One shared base, two profiles.** An abstract `ResProfile` extends `DurationScoringProfile` and holds the fields, validation and calculation. `F3lProfile` and `F5lProfile` supply the defaults, and F5L adds its limiter flag. Each has its own rules version and calculation version, because FAI may change one class without the other.
2. **Two time settings.** The profiles use the existing keys `target_time` (shown as "Maximum Flight Time") and `working_time`. Points come from the existing `TargetTimeRules`. The profile checks the working time itself.
3. **A new zero flag, `overflight_gt_30s`,** measured from the end of the working time. `overflight_gt_one_min` keeps its meaning and is not reused. A status flag, `no_landing_bonus`, records a landing that earns no bonus for a reason other than distance or lateness. It keeps the flight points, like `late_landing`, and excludes it and every zero flag.
4. **`F5L` is added to `DisciplineType`** in schema version 8, with a migration that preserves data on SQLite and PostgreSQL.
5. **Both classes ship in the same release as schema version 8.** That release raises `SyncProtocol.minSchemaVersion` to 8, because `F5L` is a value older apps reject. Older apps must then update before they synchronize, so none receives an F3L contest it cannot score. Shipping both together needs only one such breaking release.
6. **Defaults come from the profile.** `drop_after_rounds` moves into the profile's `default_options`, and the wizard reads it from there. F3J and F5J keep their current default of round 6.

## Alternatives considered

- **Thermal Duration with overrides.** Rejected: it zeroes flights more than a minute over the target, has no working time and no late landing.
- **One "RES" discipline with a launch option.** Rejected: FAI treats them as separate classes with separate rules, and results must name the right one.
- **Adding a working time to Thermal Duration.** Rejected: published profiles are immutable, and it would change a discipline directors already use.

## Consequences

- This is a breaking synchronization change. Follow the order in [Sync compatibility](../releasing.md#sync-compatibility): certify the Store build without releasing it, deploy the server with the raised floor, then release the Store build. The current release tooling cannot hold the build back, so installed Windows apps could not synchronize for up to 3 days unless that changes first. They keep working offline.
- Director score entry gets two more disciplines in lists that already need care. Reading the available fields from the profile, as self-scoring does, is the better direction, and this work should do it where it can.
- F3L and F5L are provisional. A rule change needs a new profile version, never an edit of the published one.
