# Shared Discipline Scoring Pipeline — Phase 1 Investigation & Phase 2 Plan

Status: Phase 1 (investigation) complete. This document is the handoff for Phase 2 (design and implementation).

Follows PR #1192 (ALES brought to F5J backend parity). Contributes to issues #132 (more disciplines) and #472 (shared non-F5J results pipeline).

## 1. Scope and goal

Refactor the F5J and ALES backend scoring implementations onto one shared duration-scoring pipeline and one centralized, version-aware discipline dispatch, so that Thermal Duration and F3J can be enabled without duplicating contest recalculation logic and without touching unrelated services.

Requirements to satisfy (source of truth):

- `plan/architecture-requirements/discipline-scoring.md` — profile contract, calculation pipeline, recalculation and change management.
- `plan/business-requirements/disciplines/{f5j,ales,thermal,f3j}.md` — the discipline rules.
- `docs/architecture/scoring-lifecycle.md` — score lifecycle invariants this refactor must not disturb.

Out of scope for Phase 2: implementing Thermal Duration and F3J results end-to-end (registry registration, demo data, E2E). The refactor must make that follow-up cheap: register a profile, give it a calculation version, wire the demo seeder.

## 2. Investigation findings

All references are `file:line` in this checkout.

### 2.1 Current pipeline

Per discipline, today the stack is:

```
service switch on discipline
  → {F5j,Ales}ResultsInput.build(...)        (services/, 240/207 lines, identical)
  → recalculate{F5j,Ales}Contest(...)         (scoring/recalculation/, 199/218 lines, ~95% identical)
        → {F5j,Ales}Profile().calculate(...)  (per-discipline)
        → calculateGroupScores(...)           (shared, scoring/group/)
        → selectRoundFlight(...)              (shared, scoring/recalculation/)
        → calculateContestTotal(...)          (shared, scoring/totals/)
        → rankPilots / rankTeams              (shared, scoring/standings/)
  → stored via ResultsService._store(...)     (shared mapping, services/results_service.dart:332-437)
```

### 2.2 Duplicated orchestration inventory

| Duplication           | F5J side                                                                                                                           | ALES side                                                                                                      | Difference                                                                                                                                                                                                                                                                |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Engine function       | `recalculateF5jContest` `scoring/recalculation/recalculate_f5j_contest.dart:38`                                                    | `recalculateAlesContest` `scoring/recalculation/recalculate_ales_contest.dart:38`                              | profile instantiation; ALES all-zero-raw group rule (`recalculate_ales_contest.dart:70-92`); F5J `nonDroppable: f.result.nonDroppable` (`recalculate_f5j_contest.dart:112`) vs ALES hard-coded `false` (`recalculate_ales_contest.dart:131`); output types; version stamp |
| Engine input types    | `F5jFlightEntry`/`F5jRoundInput`/`F5jContestInput` `scoring/recalculation/f5j_contest_input.dart:6,63,97`                          | `AlesFlightEntry`/`AlesRoundInput`/`AlesContestInput` `scoring/recalculation/ales_contest_input.dart:6,63,97`  | names only — components are already discipline-agnostic `Map<String, Object?>`                                                                                                                                                                                            |
| Output types          | `F5jRoundFlight`/`F5jStanding`/`F5jRecalculation` `scoring/recalculation/f5j_recalculation.dart:13,88,123`                         | `AlesRoundFlight`/`AlesStanding`/`AlesRecalculation` `scoring/recalculation/ales_recalculation.dart:13,88,123` | names only; both implement the same shared view interfaces                                                                                                                                                                                                                |
| Results input builder | `F5jResultsInput` `services/f5j_results_input.dart:67`                                                                             | `AlesResultsInput` `services/ales_results_input.dart:26`                                                       | entry/round/input type names only; `ScoredSlot` is already shared (defined in the F5J file, imported by the ALES one)                                                                                                                                                     |
| Test suites           | `test/scoring/recalculation/recalculate_f5j_contest_test.dart`, `reflight_selection_test.dart`, `options_change_results_test.dart` | `recalculate_ales_contest_test.dart`, `ales_reflight_test.dart`, `ales_options_change_results_test.dart`       | ALES suite mirrors the F5J suite (PR #1192 added 40 tests that mirror it)                                                                                                                                                                                                 |

### 2.3 Discipline-specific behavior that must be preserved

These are the only real behavioral differences between the two engines. Every one must survive the consolidation as profile data, not as code in the engine:

1. **Group-score mode defaults** — ALES defaults to `Time`, F5J to `Normalized` (`ales_profile.dart:36`, `f5j_profile.dart:43`). Already profile data.
2. **Time rules** — ALES uses `TargetTimeRules` (target time + over-flight), F5J uses `DurationRules` (working time cap) (`ales_options.dart:77`, `f5j_options.dart:104`). Already profile data in `scoring/duration/`.
3. **Forced-zero statuses** — F5J: motor restart / out of bounds / no altitude recorded; ALES: motor restart / out of bounds / over-flight > 1 min; mutually exclusive per profile (`f5j_profile.dart:122-185`, `ales_profile.dart:96-116`). Already profile data.
4. **ALEs all-zero-raw group rule** — "if all pilots receive zero raw scores the points they are awarded are 0 for the round" (`plan/business-requirements/disciplines/ales.md:72-74`), implemented only in the ALES engine (`recalculate_ales_contest.dart:70-92`). It differs from plain `calculateGroupScores` in `Time` mode when a zero-raw flight carries a landing bonus offset by a flight penalty; the rule zeroes the whole group score regardless of mode. F5J has no such rule. This must become a profile hook (see §3.1).
5. **Non-droppable zero** — F5J motor restart under the `Non-Droppable 0` option produces `F5jFlightResult.nonDroppable` (`f5j_profile.dart:234-236`) consumed by the engine into `RoundScore.nonDroppable`; ALES hard-codes `false`. Must become a field on the shared flight-result contract.
6. **Height penalty** — F5J-only deduction in `PilotRound.deductions` (`f5j_flight_result.dart:65-71`); ALES/F3J/Thermal have none (F3J instead folds its fixed 30-point late-landing penalty into deductions, `f3j_flight_result.dart:49-57`). Already expressed through each result's `toPilotRound`.

### 2.4 Implicit F5J assumptions in shared code

- `F5jSelectionReason` and `F5jFlightCandidate` in `scoring/recalculation/round_flight_selection.dart:2,29` are the shared re-flight selection contract but carry F5J names; the ALES engine consumes them (`recalculate_ales_contest.dart:109-116`).
- `RecalcFlightView.selection` is typed `F5jSelectionReason` (`scoring/recalculation/recalculation_view.dart:74`).
- `CalculatedFlight` has two discipline-specific factories, `fromF5j`/`fromAles` (`services/calculated_flight.dart:23,36`), and `ScoresService._calculate` pattern-matches the profile object to pick one (`services/scores_service.dart:748-759`).
- API handlers use the F5J type name as the null-default even on the ALES path: `packages/soar_score_api_handlers/lib/handlers/participant_results_views.dart:47`, `participant_reflight_views.dart:95`, `participant_views.dart:316` (`const <F5jRoundFlight>[]`), and `participant_reflight_views.dart:79` compares against `F5jSelectionReason.higherScore`.
- `participant_views.dart:226-235` (`participantEntryContext`) branches `profile is AlesProfile` / `profile as F5jProfile` to derive entry-form metadata (motor-restart allowance, fractional seconds).
- `apps/soar_score_contest/lib/services/scoring/score_preview.dart:31,49,75` instantiates `F5jProfile()` / `AlesProfile()` directly, bypassing the registry entirely.

### 2.5 Centralized dispatch today: five hard-coded dispatch points

Every one of these must collapse into the profile resolver:

| #   | Site                                                                | Behavior                                                                                                                                                                                                                                              |
| --- | ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | `services/scoring_profile_resolver.dart:41` `resolveContestProfile` | hard-coded registry `ScoringProfileRegistry([F5jProfile(), AlesProfile()])` — rules-version-pinned to v1 only                                                                                                                                         |
| 2   | `services/scoring_profile_resolver.dart:56` `calculationVersionFor` | hard-coded `switch` on discipline (`f5j-4`, `ales-1`, else `ArgumentError`)                                                                                                                                                                           |
| 3   | `services/results_service.dart:269-319` `recalculate`               | `switch (discipline)` → F5J/ALES input build + engine call; default throws `ContestStateError('discipline_not_supported')`                                                                                                                            |
| 4   | `services/preliminary_results_service.dart:93-139` `calculate`      | same switch (plus `includePreliminaryAttempts: true`)                                                                                                                                                                                                 |
| 5   | `services/scores_service.dart:720-725` and `:748-759`               | f5j/ales allow-list in `_configuration`, then profile pattern-match switch in `_calculate`                                                                                                                                                            |
| +   | `services/glider_score_restore_comparison.dart:57-74`               | `switch (discipline)` instantiating `F5jProfile()`/`AlesProfile()`; default throws `ArgumentError` — so a Thermal/F3J `.rcsoar` restore fails even though both profiles exist (`soar_score_data/lib/repositories/contest_import_repository.dart:686`) |

### 2.6 Where the resolved rules version is discarded

This is the version-awareness gap the task names:

- Services resolve the profile from the stored `DisciplineProfile` row (stored discipline id + rules version, `models/discipline/discipline_profile.dart:56-59`) via `resolveContestProfile`, then throw the profile away: `ResultsService._requireSupported` keeps only `profile.discipline` (`results_service.dart:475-480`); `PreliminaryResultsService` keeps only `profile.discipline` (`preliminary_results_service.dart:80`).
- The engines never receive the resolved profile: `recalculateF5jContest`/`recalculateAlesContest` construct their own `F5jProfile()`/`AlesProfile()` (`recalculate_f5j_contest.dart:51`, `recalculate_ales_contest.dart:51`), so `rulesVersion` never reaches the calculation.
- The calculation version is a discipline-level constant (`scoring/recalculation/calculation_version.dart:6,13`), stamped inside the engines (`:184`, `:203`), and re-mapped independently in `calculationVersionFor` for staleness (`results_service.dart:510-519`). The profile carries no calculation version at all.
- Consequence: registering a rules version 2 of any discipline would fail resolution (`UnknownScoringProfileError` → `discipline_not_supported`) while the engine would still silently calculate with the v1 profile, and no single place maps "rules version" to "calculation version".

### 2.7 Existing shared foundation to build on

Already discipline-agnostic and reusable as-is:

- `ScoringProfile` base (`scoring/profile/scoring_profile.dart:13`) — fields, `validate`/`validateOrThrow`, `resolveOptions` (rejects unknown keys). **Gap:** `calculate` and `options` are not on the base; each concrete profile defines its own returning its own types.
- `ScoringProfileRegistry` (`scoring/profile/scoring_profile_registry.dart:9`) — resolves by `(DisciplineType, rulesVersion)`.
- `DurationRules` / `TargetTimeRules` / `TimePrecision` (`scoring/duration/`) — shared time-to-points rules; F5J/F3J use `DurationRules`, ALES/Thermal use `TargetTimeRules`.
- `GroupScoreOptions` + `calculateGroupScores` (`scoring/group/group_score_calculator.dart:23`) — shared Raw/Normalized/Time group scoring with zero-best safe; final rounding applied once (`final_rounding.dart`).
- `selectRoundFlight` (`scoring/recalculation/round_flight_selection.dart:67`) — shared re-flight selection (F5J-named).
- `calculateContestTotal`/`ContestTotalOptions` (`scoring/totals/`), `rankPilots`/`rankTeams` (`scoring/standings/`) — shared totals and places.
- `RecalculationView`/`RecalcFlightView`/`RecalcStandingView`/`RecalcFlightResult`/`RecalcZeroReason` (`scoring/recalculation/recalculation_view.dart:9-107`) — the shared read-only view; `ResultsService` already maps from these (`results_service.dart:332-437`), so the services are already discipline-agnostic below the switch.
- `RecalculationScope`/`ConfigChange`/`OptionGroup`/`classifyConfigChange` (`scoring/recalculation/`) — discipline-agnostic change classification; every discipline option change is `scoringRules` (`config_change_classifier.dart:31-32`).
- `PilotRound` (`scoring/group/pilot_round.dart`) — the shared pre-group input; every flight result already has a `toPilotRound` mapping (identical shape: flightPoints, landingBonus, deductions, retired).

### 2.8 Downstream consumers (verified across all packages and apps)

- **Services:** `ResultsService` (stores results from `RecalculationView`), `PreliminaryResultsService` (on-read calculation for participant views), `ScoresService` (entry-time validation + `CalculatedFlight` preview), `RecalculationService` (retry wrapper over `ResultsService.recalculate`, no discipline knowledge), `GliderScoreRestoreComparison` (restore gate).
- **API handlers:** `participant_views.dart` (entry context, submitted score), `participant_results_views.dart` (group results), `participant_reflight_views.dart` (re-flight cards, selection reasons).
- **Publication:** `publication_projection_builder.dart` and `publication_re_flights.dart` re-derive `F5jSelectionReason` values from stored scores (`publication_re_flights.dart:151-164`); affected by the rename in §3.6.
- **Flutter app:** only `apps/soar_score_contest/lib/services/scoring/score_preview.dart` touches engine types directly (no app code imports `soar_score_core/scoring/...` otherwise); `apps/soar_score_self_score` and `apps/soar_score_web` have no references.
- **Tests:** core scoring tests (`test/scoring/...`, ~40 ALES recalculation tests mirroring the F5J suite), fixture and invariant tests (`test/scoring/fixtures/`), service tests in `soar_score_data/test/services/` (results, landing, sync acceptors), `soar_score_api_handlers/test/handlers/`, `apps/soar_score_server/test/api_slice/`.

### 2.9 State of F3J and Thermal Duration profiles

`F3jProfile` (`scoring/f3j/f3j_profile.dart:98,139`) and `ThermalProfile` (`scoring/thermal/thermal_profile.dart:128,192`) are **complete at the profile level**: fields, validation, `calculate`, `options` (F3J builds `DurationRules` with working time; Thermal builds `TargetTimeRules`), and both flight results already have `toPilotRound`. What is missing to wire them in is exactly the duplicated machinery:

- not in the production registry (`scoring_profile_resolver.dart:41`),
- no recalculation engine (no `recalculate*Contest`), no `*ResultsInput` builder, no calculation-version constant,
- `F3jFlightResult`/`ThermalFlightResult` do not implement `RecalcFlightResult` (`f3j_flight_result.dart:8`, `thermal_flight_result.dart:8`),
- `ScoresService`, both results services, the restore gate, and `score_preview.dart` all refuse them.

The shared duration pipeline is precisely the machinery their enablement needs. `test/models/discipline/system_profiles_engine_test.dart` already checks all four shipped system data rows against the engine profiles, so data/engine parity is established.

### 2.10 Graphify note

An existing graph (`graphify-out/graph.json`) was used for initial orientation. Its community labels for the scoring files were noisy (recalculation sources labeled under unrelated communities), so all findings above were verified against source; the graph was navigational, not evidentiary.

## 3. Phase 2 design (proposed architecture)

### 3.1 Profile contract

Introduce a duration-family extension of the profile base. `ScoringProfile` stays the generic contract (multi-task F3K/F3L profiles extend it later); the duration pipeline hooks live one level down:

```dart
abstract class DurationScoringProfile extends ScoringProfile {
  /// One flight, computed under this profile's rules and [overrides].
  DurationFlightResult calculate(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
  });

  /// The shared pre-group round for one flight (the existing per-class
  /// toPilotRound moves to the interface).
  PilotRound toPilotRound(DurationFlightResult result, String pilotId, {bool retired = false});

  /// Group scores for one group's flights. Default: calculateGroupScores.
  /// ALES overrides with the all-zero-raw rule.
  List<GroupScoreEntry> groupScores(List<DurationGroupEntry> group, GroupScoreOptions options);

  /// The calculation logic version stamped on results computed by this
  /// profile's engine.
  String get calculationVersion;
}
```

`DurationFlightResult` is a shared interface extending `RecalcFlightResult` with the fields the shared consumers need:

```dart
abstract interface class DurationFlightResult implements RecalcFlightResult {
  double get flightPoints;
  bool get lateLanding;      // false for ALES/Thermal/F3J (F3J keeps it)
  double get heightPenalty;  // 0 for ALES/Thermal/F3J
  bool get nonDroppable;     // F5J motor-restart option; false elsewhere
}
```

- `F5jFlightResult`, `AlesFlightResult` implement it (they already implement `RecalcFlightResult`; add the four getters). `F3jFlightResult`/`ThermalFlightResult` will implement it in the follow-up.
- `toPilotRound` moves from each result class to the profile (single place defining the deductions mapping). The per-class methods can be deleted or kept as delegates; the engine and services call the profile's.
- The ALES all-zero-raw rule becomes `AlesProfile.groupScores` override, so the engine contains no discipline logic at all.
- `calculate`/`options` return types: keep the per-profile `options` (typed options classes stay — they carry duration rules and mode-specific fields) but the engine only needs `profile.options(overrides).groupScore` for the group step, which can be exposed on the profile (e.g. `GroupScoreOptions groupScoreOptions(Map<String, Object?> options)`).

### 3.2 Shared engine types

Replace the F5J/ALES type pairs with one set:

| New (in `scoring/recalculation/`)                                                                                                                                                    | Replaces                                                        |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------- |
| `ContestInput`, `RoundInput`, `FlightEntry`                                                                                                                                          | `F5jContestInput`/`F5jRoundInput`/`F5jFlightEntry` + Ales twins |
| `Recalculation` (implements `RecalculationView`), `Standing` (implements `RecalcStandingView`), `RoundFlight` (implements `RecalcFlightView`, `flight` typed `DurationFlightResult`) | `F5jRecalculation`/`F5jStanding`/`F5jRoundFlight` + Ales twins  |

`FlightEntry` keeps every current field, including the never-set-in-production `underReview` (test-used) and `cumulativePenalty`.

### 3.3 Single engine function

```dart
Recalculation recalculateContest(
  ContestInput input, {
  required DurationScoringProfile profile,
  required Map<String, Object?> options,
  required int completedRounds,
  List<int> dropAfterRounds = const [],
  bool tieBreakerEnabled = false,
  int? teamPilotCount,
  RecalculationScope? scope,
});
```

Body is the existing F5J/ALES loop unified: per group, `profile.calculate` → `profile.groupScores(...)` → `selectRoundFlight` → `RoundScore` with `nonDroppable` from the flight result → totals/drops/tie-breaker/teams. The ALES zero-raw block disappears into the profile. The resolved profile (carrying `rulesVersion`) is the only profile the engine ever sees, and `calculationVersion` is read from it — closing the §2.6 gap.

### 3.4 Single results-input builder

Merge `F5jResultsInput`/`AlesResultsInput` into one `ContestResultsInput` implementation (e.g. `ResultsInput` with `static Future<ResultsInput> build(repository, {...})`); the builder is already profile-agnostic (it reads raw component maps, landing bonuses, claims, retirements). `ScoredSlot` moves out of the F5J file into its own file (or `contest_results_input.dart`).

### 3.5 Centralized, version-aware dispatch

- `resolveContestProfile` stays the single entry point. Add a canonical registry factory (e.g. `ScoringProfileRegistry.standard()`) returning the currently supported profiles (`F5jProfile()`, `AlesProfile()`); `resolveContestProfile` uses it. Thermal/F3J join the registry in their follow-up PRs.
- `ResultsService.recalculate` and `PreliminaryResultsService.calculate`: resolve profile → `ResultsInput.build` → `recalculateContest(input, profile: profile, ...)` → store. The `switch (discipline)` and the default-throws disappear; the `ContestStateError('discipline_not_supported')` behavior is preserved by the registry resolution itself.
- `ScoresService`: drop the f5j/ales allow-list in `_configuration`; `_calculate` becomes `CalculatedFlight.from(profile.calculate(...))` with a single factory (see §3.7).
- `GliderScoreRestoreComparison.check`: take the resolved `DurationScoringProfile` (caller resolves) instead of `DisciplineType`; unsupported disciplines surface as the registry error, mapped to the gate's existing `ArgumentError`.
- `calculationVersionFor` is deleted; staleness in `ResultsService._calculationVersionOf` reads `profile.calculationVersion`.
- The `f5jCalculationVersion`/`alesCalculationVersion` constants keep their string values (`f5j-4`, `ales-1`) — stored result stamps depend on them — and become the values the profiles return from `calculationVersion`.

### 3.6 Renames (mechanical, repo-wide)

- `F5jSelectionReason` → `FlightSelectionReason` (keep the six values; they are not persisted — stored `FlightResult` keeps only `isSelected`; the publication service re-derives reasons from stored scores).
- `F5jFlightCandidate` → `FlightCandidate`.
- Update `RecalcFlightView.selection`, the publication re-flight views (`publication_re_flights.dart:151-164`), the API handlers, and all tests.

### 3.7 `CalculatedFlight`

Replace `fromF5j`/`fromAles` with one `CalculatedFlight.from(DurationFlightResult)` using the shared interface fields (§3.1). Keep the JSON shape identical (`toJson` unchanged) — it is part of the score-entry API response.

### 3.8 Entry context and app preview

- `participant_views.dart:224-235`: derive `allowsMotorRestart` and `fractionalSeconds` through the profile contract (e.g. a small `EntryFormHints` value returned by the profile for the resolved options: `timeDecimals` from the duration/target-time rules, `motorRestartAllowed` null/true/false), removing the `is AlesProfile`/`as F5jProfile` branches.
- `apps/soar_score_contest/lib/services/scoring/score_preview.dart`: resolve via the standard registry instead of constructing profiles; preview stays `null` for unregistered disciplines (unchanged behavior).

### 3.9 What must not change (behavioral contract)

- **Stored data and schema:** no schema change, no migration. `FlightResult`/`ParticipationStanding`/`TeamStanding` keep their stamps (`configRevisionId`, `matrixRevisionId`, `calculationVersion` strings). The rules version is already derivable via `configRevisionId → DisciplineProfile`.
- **Engine outputs:** bit-identical F5J and ALES results for all existing inputs (golden fixtures in `test/scoring/fixtures/` must pass unchanged).
- **Discipline behaviors** §2.3: ALES all-zero-raw rule, F5J non-droppable, zero-reason sets, over-flight boundary, one final rounding, cumulative-penalty ordering, dropped rounds, team totals, re-flight selection semantics.
- **API surface:** no route, DTO, or error-code changes. `discipline_not_supported` is still thrown for Thermal/F3J in every place it is today.
- **`ResultsService.engineOptions` merge** (`results_service.dart:458-468`): core keys `group_score_mode`/`rounding_mode`/`decimal_places` laid over discipline options, passed to `profile.options`. Kept as-is; every profile's `defaultOptions` already defines those keys, so `resolveOptions`' unknown-key rejection stays satisfied.
- **Preliminary vs official:** `includePreliminaryAttempts` remains a builder flag; nothing built with attempts is ever stored.

### 3.10 Follow-up shape for Thermal/F3J (design check)

After Phase 2, enabling a discipline is: (1) make its result implement `DurationFlightResult` and add `toPilotRound`/`nonDroppable`/`groupScores` (no-op default) to the profile, (2) give it `calculationVersion`, (3) register it in `ScoringProfileRegistry.standard()`, (4) extend the demo seeder per #591, (5) run the E2E suite and update the lifecycle journey. No service changes.

## 4. Implementation plan (suggested order)

Each step keeps the suite green; all in `packages/soar_score_core` except step 6.

1. **Profile contract.** Add `DurationFlightResult`, `DurationScoringProfile` (with default `groupScores` and `groupScoreOptions`), and `calculationVersion`. Make `F5jProfile`/`AlesProfile` implement it (their `calculate`/`options` already exist; add the getters and move `toPilotRound`).
2. **Shared engine types + engine.** Add `ContestInput`/`RoundInput`/`FlightEntry`, `Recalculation`/`Standing`/`RoundFlight`, `recalculateContest`. Port `recalculate_f5j_contest_test.dart` and `recalculate_ales_contest_test.dart` to it; add an ALES all-zero-raw invariant test pinning the Time-mode edge case. Delete the two old engines and the old type pairs (tests of `selectRoundFlight` and options-change tests re-pointed).
3. **Shared input builder.** Merge the two `*ResultsInput` classes into one; re-point `f5j_results_input_landing_test.dart`.
4. **Dispatch.** Update `ResultsService`, `PreliminaryResultsService`, `ScoresService`, `GliderScoreRestoreComparison`, `scoring_profile_resolver` (standard registry, delete `calculationVersionFor`).
5. **Consumers.** Rename `F5jSelectionReason`/`F5jFlightCandidate` repo-wide (including publication re-flight views and handlers); `CalculatedFlight.from`; entry-context hints; `score_preview.dart`.
6. **Test consolidation.** Where the F5J/ALES recalculation suites mirror each other, parameterize the shared parts over the two profiles; keep discipline-specific assertions (zero reasons, non-droppable, zero-raw rule) per discipline.
7. **Verify.** `melos analyze`; `dart test` in `soar_score_core`, `soar_score_data`, `soar_score_api_handlers`; golden fixtures and invariants green; `npx prettier --check "**/*.md"`; contest-app E2E headless (`scripts/e2e-contest.ps1 -Device web`) — no UI/label changes are expected, so journeys should pass unmodified; if any label or widget key changed, update the affected journey in the same PR per AGENTS.md.

## 5. Risks and mitigations

| Risk                                                                                                           | Mitigation                                                                                                           |
| -------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| ALES all-zero-raw edge case (Time mode, zero raw with landing bonus offset by flight penalty) silently changes | Dedicated invariant test in step 2; existing ALES tests re-pointed, not rewritten                                    |
| Broad rename (`FlightSelectionReason`) touches publication and handlers                                        | Mechanical; full `dart test` across core/data/api_handlers plus the server `api_slice` tests                         |
| `resolveOptions` unknown-key rejection breaks the merged `engineOptions` map                                   | Keep the exact merge in `ResultsService.engineOptions`; every profile's `defaultOptions` defines the three core keys |
| Stored result staleness broken by version-stamp change                                                         | Calculation-version strings unchanged (`f5j-4`, `ales-1`); only the source of the stamp moves into the profile       |
| `ScoredSlot` import coupling (`ContestResultsInput` importing the F5J file)                                    | Move `ScoredSlot` to its own file in step 3                                                                          |
| Behavior drift in re-flight/penalty ordering                                                                   | `selectRoundFlight`, `calculateContestTotal`, totals/standings are untouched shared code                             |
| Demo data / E2E regressions                                                                                    | No demo or UI changes; run the E2E suite as verification                                                             |

## 6. Open design decisions (recommended answers)

1. **Where `calculate` lives:** new `DurationScoringProfile` subclass rather than the base `ScoringProfile` — keeps the duration-specific hooks (time rules, zero-raw group rule, non-droppable) out of the multi-task contract F3K/F3L will use. (Recommended)
2. **Keep or delete old types:** delete them in one PR and re-point all consumers in-repo; no public package consumers exist outside this repo. (Recommended)
3. **Keep `f5jCalculationVersion`/`alesCalculationVersion` constants:** keep them (tests and result-stamp tests reference them) and have the profiles reference them from `calculationVersion`. (Recommended)
4. **Wire Thermal/F3J in the same PR:** no — separate follow-up issue; the pipeline design (§3.10) makes it registration + result-contract + demo data. (Recommended)
5. **Naming:** `FlightSelectionReason`, `FlightCandidate`, `ContestInput`, `ResultsInput`, `Recalculation` (finalize in Phase 2).

## 7. Acceptance criteria

- One engine function (`recalculateContest`), one input builder, one recalculation type set; `recalculateF5jContest`, `recalculateAlesContest`, `F5jResultsInput`, `AlesResultsInput` and their type twins are gone.
- No `switch` on `DisciplineType` or profile object type remains in any scoring path (services, restore gate, entry context, preview).
- The resolved profile (discipline id + rules version) is the profile the engine calculates with; `calculationVersion` comes from the profile.
- All existing F5J/ALES test assertions pass re-pointed; golden fixtures unchanged; new invariant test for the ALES zero-raw rule.
- Thermal/F3J: profile-level tests still pass; every discipline-refusal path still returns the same errors as today.
- `melos analyze` clean; `dart test` green in all affected packages; E2E suite green with unmodified journeys.
- No schema change, no migration, no API/DTO change.
