# Soar Score Core Test Suite Assessment — `packages/soar_score_core/test/`

Method: full filename scan (163 `.dart` files incl. 13 helper files), grep-counted every `test(`/`group(`, per-file LOC estimated from last-top-level-`}` line numbers, 20+ files read in depth across all areas. Counts below are measured; LOC are ±10% estimates.

## 1. INVENTORY

| Area            | Files                    | ~LOC        | ~Tests     | Description                                                                                                                                                          |
| --------------- | ------------------------ | ----------- | ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `models/`       | 52 (51 test + 1 helper)  | 5,200       | ~340       | Domain entity invariants: state exclusivity, validation, enum text pinned to `plan/`, sync scope, defensive copies                                                   |
| `scoring/`      | 47 (40 test + 7 support) | 8,300       | 466        | Scoring engine: per-discipline rules (Thermal/F3J/F5J/ALES), recalculation pipeline, standings, GliderScore parity                                                   |
| `services/`     | 40                       | 9,600       | 528        | Contests/config/lifecycle services, GliderScore import mappers, matrix draw engine, pilot import matcher, CSV reader, sync poller/versions/archive, invitation codec |
| `architecture/` | 3                        | 390         | ~12        | Guard-rails: lib purity, publication privacy field list, sync scope table                                                                                            |
| `sync/`         | 3                        | ~250        | 12         | Reason codes, protocol fingerprint guard, client version parsing                                                                                                     |
| `examples/`     | 2 (+3 support)           | ~250        | 57         | 51-entity catalog round-trip of `plan/data-model/examples` rows                                                                                                      |
| `fixtures/`     | 2                        | ~820        | ~70        | GliderScore fixture integrity + PII-scrub verification; scrub-script run in temp dir                                                                                 |
| `time/`         | 1                        | 170         | ~10        | IANA zone labels, DST, local-date logic                                                                                                                              |
| `preferences/`  | 2                        | ~90         | 7          | Locale number formatting, country/locale resolution                                                                                                                  |
| `repositories/` | 2                        | ~110        | 8          | Sync contract value-equality, mutation metadata                                                                                                                      |
| `errors/`       | 1                        | ~25         | 1          | Pilot-limit constant + error code                                                                                                                                    |
| `support/`      | 6                        | ~600        | 0          | Helpers: memory repos, example registry/files, discipline docs                                                                                                       |
| **Total**       | **163**                  | **~25,700** | **~1,510** | Pure Dart, no Flutter, no DB                                                                                                                                         |

## 2. VALUE ASSESSMENT

**`scoring/` — HIGH (the crown jewel).** Canonical scoring-rule ownership lives here (`lib/scoring/` profiles + `recalculateContest`); no other package reimplements rules (verified: data/server/contest tests all consume core profiles; contest app's `score_preview.dart:56` calls `F5jProfile().calculate` directly). Highlights:

- `scoring/gliderscore_parity_test.dart` (176 LOC) — real scored contests (F3J/Dur/ALES) compared flight-by-flight against GliderScore's stored values, with the one known discrepancy asserted explicitly (lines 112–124). This is external ground truth, rare and valuable.
- `scoring/fixtures/invariants_test.dart` — seeded property tests (`Random(42/7/99)`, 2000+ iterations): non-negative, finite, deterministic, group bounded 0–1000.
- `scoring/recalculation/recalculate_thermal_contest_test.dart` (735 LOC) — worked examples traced to `plan/business-requirements/disciplines/thermal.md` with arithmetic in comments (lines 235–299).
- Data-driven fixtures (`scoring/fixtures/flight_fixtures_test.dart` etc.) externalize expectations to `test/fixtures/f5j/*.json`.
- Caveat: significant internal duplication (see §5).

**`services/` — HIGH.** The GliderScore mappers are the largest, highest-value files: `glider_score_contest_mapper_test.dart` (1,068 LOC, 57 tests), `glider_score_restore_mapper_test.dart` (714 LOC, ~60), `glider_score_draw_mapper_test.dart` (579), `glider_score_pilot_mapper_test.dart` (301) — they encode real-world import quirks (ZZ test users, packed times, IOC codes, motor-restart option NULL vs 0/1/2, golden drafts). Matrix draw suite (12 files) tests seeded reproducibility, fairness statistics, team protection, acceptance table math — all deterministic. `sync_poller_test.dart` injects clock/timer/random (lines 36–51) — exemplary. Lower-value pockets: `contests_service_test.dart` (2 tests), `calculated_flight_test.dart` (4), `contest_scores_test.dart` (5) — but these are wire-compat guards for sync (old records parse), so still purposeful.

**`models/` — MEDIUM-HIGH, not coverage-padding.** Contrary to the json_serializable-padding hypothesis: of ~340 tests, only ~45–55 (≈15%) are pure round-trip/equality checks (typically the first test per file, e.g. `models/teams/teams_test.dart:8`, `models/landing/landing_test.dart:25`). The remaining ~85% are hand-written invariants: state-field exclusivity (`round_and_group_test.dart:77` "lock fields are set exactly when locked"), actor rules (`official_score_test.dart:54–68`), defensive copies (`official_score_test.dart:83–88`), enum text pinned to documents, UTC-only timestamps (`contest_test.dart:50`). These are _not_ generated-code tests — the `.g.dart` files are never directly asserted. Thin files exist (`contest_config_test.dart` 36 LOC, `result_stamps_test.dart` 49, `system_roles_test.dart` 43) but each still pins documented constants.

**`architecture/` — HIGH value per byte (386 LOC, ~12 tests).** `library_boundaries_test.dart` enforces the pure-domain boundary (no `dart:io`/network in lib) — the package's core promise. `publication_privacy_test.dart` keeps private fields out of publication models via hand-kept field lists (lines 11–62) plus content leakage checks (`isNot(contains('email'))`, line 128). `scope_table_test.dart` pins all 51 entities' sync scopes against `plan/data-model/README.md`. Cheap, high regression value.

**`fixtures/` + `examples/` — MEDIUM-HIGH.** `gliderscore_fixtures_test.dart` (663 LOC) is a data-governance guard: every fixture cell must match an allowlisted pattern, no real emails (`@example.test`), fixture size ceiling, re-import semantics. `scrub_gliderscore_script_test.dart` actually executes `scripts/scrub_gliderscore_pilots.dart` in a temp dir. `examples_test.dart` round-trips the 51 plan-catalog rows through models and enforces catalog completeness (no stray/missing entities).

**`sync/`, `time/`, `preferences/`, `repositories/`, `errors/` — MEDIUM.** Small, mostly doc-pinning. `errors/pilot_limit_error_test.dart` is a single assertion of a constant (cap 300) — borderline trivial, but cheap. `sync_payload_contract_test.dart` is a high-value change-detector (see §3 caveat).

## 3. FLAKINESS RISKS

Overall this suite is unusually disciplined: **zero `DateTime.now()` and zero unseeded `Random()` in any test file** (verified by grep); all clocks/tamers/randomness injected (`sync_poller_test.dart:39–49`, `invariants_test.dart:25`); time tests use fixed UTC instants with pure-Dart `timezone` data, so host timezone is irrelevant.

Residual risks, in descending order:

1. **Monorepo-layout coupling (medium).** `support/example_files.dart:25–32` and `support/discipline_documents.dart:9–16` walk up from `Directory.current` to find `plan/`; `sync/sync_payload_contract_test.dart:33–37` assumes sibling `packages/soar_score_api/lib/dto` exists. Both fail hard ("plan/data-model not found above …") if the package is ever tested outside this checkout layout (published-package smoke test, unusual CWD). Fine under `melos test`; fragile otherwise.
2. **Fingerprint test false positives (medium friction, not time-flakiness).** `sync_payload_contract_test.dart:110–132` hashes comment/whitespace-stripped content of every `lib/enums`, `lib/models`, `lib/sync` file + api DTOs. Any semantic-adjacent edit fails CI until someone runs `UPDATE_SYNC_CONTRACT=1`. By design, but it converts unrelated model churn into a red build; the normalization (lines 72–76) mitigates formatting-only changes.
3. **Golden-file tests (low).** `glider_score_contest_mapper_test.dart:147–150`, `glider_score_restore_mapper_test.dart:638–642`, `glider_score_draw_mapper_test.dart:176–182` write checked-in goldens only under `UPDATE_GOLDEN=1`; reads use relative paths (CWD-dependent, safe under `dart test`). `gliderscore_parity_test.dart:16–18` reads its fixture at `main()` top level — a missing fixture crashes file load rather than failing one test.
4. **`Id.create` burst ordering (low, currently safe).** `models/id_test.dart:71–76` asserts 2000 generated IDs sort in creation order. This passes only because `lib/models/id.dart:42` forces a monotonic `_lastTimestamp`; a refactor to random sub-millisecond tie-breaks would make it flaky. Worth a comment, not a change.
5. **Subprocess/script test (low).** `fixtures/scrub_gliderscore_script_test.dart:9–12` runs a repo script against `Directory.systemTemp` — isolated, but path-dependent (`../../scripts/...`) and the slowest pattern in the suite.
6. **No order dependence found.** No shared mutable state across tests; `addTearDown(poller.dispose)` used; memory repos are per-`setUp`.

## 4. QUALITY OBSERVATIONS

- **Assertion strength: excellent.** Exact-value expectations, `closeTo(…, 1e-9)`, sorted error-code list comparison (`flight_fixtures_test.dart:28–31`), defensive-copy mutation checks, "same input → identical result" equality (`recalculate_thermal_contest_test.dart:89–91`), and negative tests that assert the _reason_ (`throwsA(isA<ScoringValidationError>())` with issue codes), not just "throws". No `doesNotThrow`-style padding found.
- **Naming: excellent.** Sentential, behavior-revealing names ("an automatic selection has no actor and others must have one", "the wait varies by no more than the jitter"). Test names double as living documentation of the rules.
- **Setup reuse: good, with one gap.** Per-family `support.dart` harnesses (`scoring/thermal/support.dart`, `standings/support.dart`, etc.), `test/support/memory_repositories.dart` (fakes with `noSuchMethod` guards, lines 51–53), `models/*/fixtures.dart`, `models/sync/ids.dart`. Gap: the reflight/options-change/recalculate harnesses (`fly`/`run`/`flightOf`/`total`) are copy-pasted across 4+4+4 files with only the profile/options swapped (§5).
- **Golden-file discipline** is consistent (`UPDATE_GOLDEN`, `UPDATE_SYNC_CONTRACT` env gates).
- **Doc traceability** is a strength: tests cite `plan/...` documents and assert against example documents at runtime (`system_discipline_profiles_test.dart:90`, `scope_table_test.dart`).

## 5. CONSOLIDATION CANDIDATES

**No cross-package scoring duplication exists.** `soar_score_data` tests (acceptor harness, `thermal_results_service_test`, etc.) and `soar_score_server/test/api_slice/*` exercise scoring _through_ core profiles as integration tests; `apps/soar_score_contest/test/services/scoring/score_preview_parity_test.dart` is a deliberate app-vs-server parity check. These are layered, not duplicated — keep.

Duplication is **within `scoring/recalculation/`**, same scenarios re-run per profile:

| Family                             | Files                                                                                                                                                     | Shared test names                                                                                                                                                                                                                                                                                       | Est. reduction                                                                                                                                                       |
| ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Re-flight selection                | `reflight_selection_test.dart` (F5J, 489), `thermal_reflight_test.dart` (390), `f3j_reflight_test.dart` (447), `ales_reflight_test.dart` (388) — 56 tests | ~10–12 of 12–18 names identical per file ("a claimant with a worse re-flight still takes the re-flight", "a re-flight of a re-flight: the last claimed flight counts", …); `thermal_reflight_test.dart:6–8` even says the rules are "the shared duration rules, verified here with the Thermal profile" | Parameterize into one profile-driven suite + thin per-profile delta files: **−~1,000 LOC, −~30 tests**                                                               |
| Options-change results             | `options_change_results_test.dart` (F5J, 161) + thermal (291) / f3j (308) / ales (192) — 35 tests                                                         | 7–10 names identical across all four; harness duplicated                                                                                                                                                                                                                                                | Same treatment: **−~450 LOC, −~15 tests**                                                                                                                            |
| Pipeline runs                      | `recalculate_{thermal,f3j,ales,f5j}_contest_test.dart` (735/452/562/197)                                                                                  | 8–9 shared names ("runs the whole pipeline on a two round contest", "a scoped run equals the tail of a full run", …)                                                                                                                                                                                    | Keep profile-specific boundary/worked-example tests (thermal 235–735, f3j late-landing); merge the shared 8–9 into one parameterized test: **−~700 LOC, −~25 tests** |
| `scoring/flight_penalty_test.dart` | 72 LOC, 6 tests = 3 identical pairs per discipline                                                                                                        | trivial                                                                                                                                                                                                                                                                                                 | Fold into the parameterized suite: −40 LOC                                                                                                                           |

Estimated total: **−~2,200 LOC, −~75 tests (~16% of scoring, ~5% of suite)**. Honest CI impact: modest — these are pure-Dart compute tests; the savings are mostly maintenance surface and compile time, not runtime. The suite's runtime is likely dominated by matrix-draw seed loops (`basic_draw_test.dart`, `draw_engine_test.dart`, `back_to_back_test.dart`) — deterministic, so no flakiness motivation to cut.

Minor: fold `contests_service_test.dart` (2 tests) into `contests_service_write_test.dart`; the `errors/` single test could live with participant-limit tests in `soar_score_data` — both cosmetic.

## 6. NOTABLE GAPS

Core `lib/services/` has ~90 files; core tests directly cover ~30. Most others are covered _elsewhere_ (verified by grep): `ScoresService`/`SyncAcceptorService`/`InstallationSyncService` via `soar_score_data/test/sync/acceptor/*` (40+ files) and `soar_score_server/test/api_slice/*`; `ScoreHistory`, `ReflightClaims`, `PreliminaryResultsService`, `ReportDataService`, `ScoreCorrectionAudit`, `ContestTransitionAudit`, `AccountPreferencesService` via data-layer tests; `ScoreLockService`, `DirectoryLookupService` via server slices; sync mutation pipeline via `soar_score_sync/test/engine/*`.

Symbols with **no direct test reference found in core, data, or apps** (may only be exercised indirectly — worth confirming or adding cheap unit tests):

- `lib/services/sync/json_equality.dart` (conflict detection core primitive)
- `lib/services/scoring_profile_resolver.dart`
- `lib/services/sync/sync_scope_guard.dart`
- `lib/services/sync/pilot_link_collisions.dart`
- `lib/services/account_claims_service.dart` (app-side `local_account_claimer` is tested, the service itself not found)
- `lib/services/sync/conflict_resolver.dart` — only lock _ordering_ is tested (`services/sync/conflict_resolver_lock_test.dart`, 1 test); merge/decision logic untested at core level (data-layer conflict tests exist but via DB).
- `lib/services/teams_service.dart`, `participations_service.dart`, `roles_service.dart` — `roles_service_usage_test` exists in data; teams/participations service logic not found in any test grep (contest-app `embedded_server_teams_test` and participant tests touch them indirectly through handlers).

`lib/enums/` has no dedicated tests — acceptable: enum wire text is pinned by model tests ("values match the documents") and `soar_score_data/test/schema/enum_values_test.dart`.

**Bottom line:** this is a high-quality, low-flakiness suite with almost no coverage-padding (the model round-trip hypothesis does not hold — ~15% serialization tests, the rest are invariants). The actionable items are (a) parameterizing the four duplicated recalculation test families, (b) decoupling `plan/`-lookup and sibling-package assumptions from test execution, and (c) closing the handful of genuinely untested sync/services primitives listed above.
