# Unit Test Audit — Soar Score Monorepo

Date: 2026-12-23. Scope: unit tests only (`test/` directories); E2E (`integration_test/`) excluded per request. No code was changed; no tests were run (the worktree is not bootstrapped), so all findings are static analysis plus the per-area deep catalogs in `details/`.

## 1. Executive summary

The test suite is **genuinely valuable, not coverage theater**. Across 10 Dart projects there are 853 unit test files, ~182k lines of test code, and ~8,100 `test()`/`testWidgets()` cases, plus 17 vitest files (~1.3k lines) on the Next.js site. The evidence for real value:

- Tests are **actively maintained with features**: 1,753 of 2,884 commits in the repo's history touch test files; recent feature commits consistently land with matching test updates.
- The repo has a **fakes-over-mocks culture**: zero mockito/mocktail classes repo-wide; all doubles are hand-written and behavior-faithful.
- **Determinism is engineered in**: injected clocks, seeded RNGs (`SeededRandom`, `Random(42)`), fixed UTC fixtures, in-process HTTP fakes, no golden-file drift in CI, no unseeded randomness found anywhere.
- The highest-value suites guard **real invariants**: sync acceptor authorization and race correctness (data package), the engine↔server wire contract (server sync_slice — the only layer testing real engine + real handler + real DBs together), GliderScore parity against external ground truth (core), account-isolation/token-binding (contest app platform tests), email-takeover races and CORS/proxy trust (api_handlers), migration upgrade/rollback/idempotence (data schema tests).
- Coverage-padding is **confined to a small, identifiable set** (~60-90 tests total): `widget_test.dart` smokes in both Flutter apps, `app_theme_test.dart` duplicates, provider-wiring smokes, `dto/health_dto_test.dart`, server `handler_test.dart`, per-endpoint client error-path repeats, and geometry trivia. The feared json_serializable round-trip epidemic largely does not exist (core model tests are ~85% hand-written invariants).

The problems are **structural, not volumetric**:

1. **Every server slice test runs twice** (SQLite + PostgreSQL) in CI — ~730 static tests become ~1,300 executions, each Postgres leg paying `CREATE DATABASE` + schema + seed + `DROP ... WITH (FORCE)` per test. The Postgres leg only adds signal for a backend-sensitive subset (locks/gates, DB-backed throttle, publication, statement budgets). This is the single biggest CI-time lever found: **est. 40-55% of server test wall time**.
2. **Cross-layer overlap at the server/sync seam** — several server `sync_slice` files re-assert acceptor decision logic that the data package already owns (data-agent estimate: 5-8 of 22 files, ~1,500-2,500 LOC). The server analysis rates `sync_slice` HIGH because it is the only real engine↔server wire layer, so each flagged file needs case-by-case adjudication: keep the wiring assertions, retire the duplicated acceptor semantics. Server discipline-slice arithmetic tests (~600-800 LOC) duplicating core scoring tests are a clean removal.
3. **Duplicated test families within core `scoring/recalculation/`** — the same scenarios re-run per discipline profile (~2,200 LOC, ~75 tests).
4. **Wall-clock waits** — ~50s of `Future.delayed` settles in contest-app `platform/` tests, fixed-duration gate waits in data sync tests, 5ms/10ms/50ms real-time windows in sync engine and api_handlers tests. These are the realistic flake sources.
5. **Harness duplication** — ~15 server api_slice files repeat a ~60-line fixture and ~33 copy the backend-loop boilerplate; ~15 contest-app files copy-paste the embedded-server+temp-dir+teardown block; ~10 near-identical repository harnesses in self-score; `clientFor`/`body()` boilerplate across ~15 api client test files; `forEachBackend` implemented twice verbatim; two parallel in-memory repository stacks (core `Memory*` vs api_handlers `Stub*`, 30 classes).
6. **CI blindness** — no coverage collection, no `dart_test.yaml`/`flutter_test_config.dart` anywhere (no concurrency/retry/tag tuning), PostgreSQL legs silently skip on laptops ("a skip is not a pass" is documented but not enforced), leaked `soar_slice_*`/`soar_sync_slice_*` databases are never reaped, and the IndexedDB contract suite never runs in CI.

Estimated consolidation headroom: **~4,000-5,500 LOC and ~150-200 test cases** unconditionally (roughly 2-3% of test code), plus up to ~2,500 LOC more pending the sync_slice adjudication, plus the 40-55% server wall-time reduction from backend gating. The savings are concentrated where CI time is actually spent. The suite should be trimmed and de-duplicated, not rewritten.

## 2. Method and caveats

- Inventory: file/line/case counts measured by script per project; test-case names scanned by grep per area.
- Deep catalogs: eight parallel read-only analyses (contest services, contest UI, self-score, server, api+handlers, core, data, sync+ui+ui_storage), each with file:line evidence. Stored in `details/`.
- Cross-cutting: flakiness-signal grep matrix, test-double census, lib-vs-test surface comparison, CI workflow review, git churn analysis.
- Caveats: LOC figures are ±10-20% estimates; no runtime timing was collected (CI wall-time per suite is unknown — measuring it is recommendation R1); "coverage" here means behavioral coverage assessed by reading, not line coverage (no coverage data exists in CI).

## 3. Suite at a glance

| Project                          | Test files | ~LOC  | ~Cases                                  | Value verdict                                                                                                 | Main issue                                                                                         |
| -------------------------------- | ---------- | ----- | --------------------------------------- | ------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| apps/soar_score_contest          | 351        | 62.3k | ~3,100 (1,585 test + 1,520 testWidgets) | HIGH overall; padding confined to ~20 cases                                                                   | Wall-clock settles in platform tests; pumpAndSettle volume (1,510); embedded-server API duplicates |
| apps/soar_score_self_score       | 43         | 10.8k | ~441                                    | HIGH (best-disciplined app suite)                                                                             | Duplicated harness boilerplate (~300 LOC); inline JSON vs shared fixtures                          |
| apps/soar_score_server           | 72         | 28.5k | ~732 static (~1,300 CI executions)      | HIGH (sync_slice = unique wire layer; auth/config/mail tight); discipline arithmetic + handler_test low value | Dual-backend ×2 execution (biggest CI cost); per-test PG DDL churn; ~15-file setup duplication     |
| packages/soar_score_api          | 29         | 4.4k  | ~247                                    | HIGH for client; dto/ mixed                                                                                   | Per-endpoint error-path repeats; generated-model round-trips                                       |
| packages/soar_score_api_handlers | 55         | 10.5k | ~584                                    | HIGH (security middleware, auth races)                                                                        | Stub-stack drift risk vs real repositories                                                         |
| packages/soar_score_core         | 146        | 22.4k | ~1,440                                  | HIGH (crown jewel: scoring + parity)                                                                          | Per-profile duplication in recalculation families                                                  |
| packages/soar_score_data         | 142        | 41.6k | ~1,470                                  | HIGH (real-DB acceptor/schema/migration)                                                                      | PG per-test DB churn; fixed-duration gate waits; silent local PG skip                              |
| packages/soar_score_sync         | 13         | 1.9k  | ~101                                    | HIGHEST quality-per-LOC in repo                                                                               | 5ms real-time window in scheduler test                                                             |
| packages/soar_score_ui           | 2          | 0.2k  | ~10                                     | MEDIUM (small but real)                                                                                       | Nearly untested surface vs its own mandate                                                         |
| packages/soar_score_ui_storage   | 4          | 0.2k  | ~36                                     | HIGH design (contract suite)                                                                                  | IndexedDB half never runs in CI                                                                    |
| apps/soar_score_web (vitest)     | 17         | 1.3k  | ~90                                     | HIGH (pure logic, fixed UTC dates)                                                                            | Results rules ported and tested twice (Flutter + TS) by design                                     |

## 4. What provides real value (protect these)

1. **Sync correctness stack** — data `sync/acceptor/` (~306 tests: authorization, idempotent replay, promotion/publish races, submission-review trust boundary), data `sync/` storage gates, sync engine tests (exact event logs, byte-exact batching), server sync_slice wiring (the only real engine↔server layer). This is the most business-critical and best-tested area in the repo.
2. **Scoring rules** — core `scoring/` with GliderScore parity against external ground truth, seeded property tests, worked examples traced to `plan/` documents. Canonical ownership verified: no other layer reimplements scoring math.
3. **Schema migrations** — data `schema/`: upgrade from every version × both profiles × both backends, data preservation, rollback on mid-migration failure, idempotence. Exactly what AGENTS.md mandates.
4. **Security and account isolation** — contest app `platform/` auth-epoch/token-binding tests ("B's token never rides A's request"), api_handlers middleware (CORS exact-origin, proxy trust, throttles, log-forgery protection, secret-hiding 500s), auth profile-refresher email-takeover races, server auth0 JWT verification (alg confusion rejection), config secret non-leakage, SNS tamper rejection.
5. **Server-only wiring** — invitations/guest sessions/SES feedback/DB-backed throttle/`publishingEnabled` behavior, real-socket server lifecycle tests (`server_test`, `healthcheck_test`), mail templates, Turnstile verification.
6. **Contract layers** — api client request-shaping tests, 26 self-scoring wire fixtures (the only recorded API shapes), handler error-code/body/side-effect assertions, l10n workflow guards, demo-coverage enforcement test.
7. **Guard-rail tests with high value-per-byte** — core architecture tests (library boundaries, publication privacy, scope table), sync package boundary test, `demo_coverage_test`, web `security.txt` expiry test, `web_closure_test`.

## 5. What is low-value or overlapping (trim candidates)

Full detail with file:line evidence in each `details/` file. Aggregate:

| #   | Target                                                                                                                                                                                         | Est. reduction                            | Where                                                                                    |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------- | ---------------------------------------------------------------------------------------- |
| 1   | Server: stop dual-backend execution for non-backend-sensitive slices; gate PG leg behind env flag for the sensitive subset                                                                     | 40-55% of server wall time (not LOC)      | details/server-app.md §5.1                                                               |
| 2   | Server `sync_slice` files re-asserting acceptor decision logic (lane conflicts, access, upload, pilot-link) — **adjudicate per file**; slice layer should own wiring only                      | 5-8 files, ~1,500-2,500 LOC (conditional) | details/data-package.md §5.1 vs details/server-app.md §2                                 |
| 3   | Server discipline-slice arithmetic (ales/thermal/f3j boundary tests) duplicating core scoring; `handler_test.dart` shrink; `log_setup_test` relocate to core                                   | ~700-900 LOC, ~22 tests                   | details/server-app.md §5.2, §5.4, §5.6                                                   |
| 4   | Core `scoring/recalculation/` per-profile duplication (reflight selection, options-change, pipeline runs, flight penalty) → parameterized suites                                               | ~2,200 LOC, ~75 tests                     | details/core-package.md §5                                                               |
| 5   | Contest app `test/widget_test.dart` smoke cases + `app_theme_test.dart` + provider smokes                                                                                                      | ~20 cases, ~300 LOC                       | details/contest-app-services.md §5, details/contest-app-ui.md §5                         |
| 6   | Api client per-endpoint error-path repeats + `dto/health_dto_test.dart` + generated round-trip downgrades                                                                                      | ~40-60 tests, ~500-700 LOC                | details/api-packages.md §5                                                               |
| 7   | Self-score duplicated repository harness + inline JSON duplicating package fixtures                                                                                                            | ~400-500 LOC (no test loss)               | details/self-score-app.md §5                                                             |
| 8   | Contest app directory-lookup triplication + remembered-preference quintuplicates + layout-matrix duplication + embedded-server API duplicates + two_installations trio + auth navigation merge | ~40 cases, ~7 files, ~700-800 LOC         | details/contest-app-ui.md §5, details/contest-app-services.md §5                         |
| 9   | Data sync write-path trio merge (`unit_of_work`/`append_only`/`conditional_write`) + cursor-monotonicity double-ownership + `outcomes_test` merge + sync handler/negotiation merge             | ~250-350 LOC                              | details/data-package.md §5, details/sync-ui-packages.md §5, details/api-packages.md §5.3 |

## 6. Flakiness and CI-time risks (ranked)

1. **PostgreSQL churn** (server + data jobs): every PG test does CREATE/DROP DATABASE under concurrent file execution — ~600 DDL pairs per server CI run alone; connection-pool contention is a real timeout/flake source. `DROP ... WITH (FORCE)` pins PG ≥ 13. Leaked `soar_slice_*` databases are never reaped after a crash. `handler_test.dart:70` additionally uses the environment's _default_ database (one new test away from cross-file interference).
2. **Wall-clock waits** (flake + time cost): contest `platform/` `settle()` 2s × 13 tests and 1s × 10 tests (~40-50s pure waiting); data `contest_gate_test` 100/300ms negative-assertion windows (can pass vacuously); api_handlers `in_flight_requests_test` 50ms drain window; sync `scheduler_test` 5ms window (the only true timing flake in that suite); `account_profile_refresher_test` 5s lingering timer (wall-time only).
3. **pumpAndSettle volume** (contest app): 1,510 calls; the latent 10-minute hang if any test settles against an indeterminate spinner is handled today by dedicated no-settle helpers, but the pattern is a CI-time bomb for future tests.
4. **`statement_count_test.dart`**: 10-minute timeout, seeds two large contests per backend — deterministic but a CI-time sink and a maintenance trap (statement budgets fail on any query-plan change, by design).
5. **Microtask-drain brittleness** (not time-flaky): ~50 `Future.delayed(Duration.zero)` drains in `scoring_promotion_retry_test.dart` — any added `await` in implementation breaks tests confusingly.
6. **Order-brittle harnesses**: data `acceptor_harness.dart` hand-rolled dependency ranking; `Id.create` burst-ordering test safe only due to a monotonic-timestamp implementation detail.
7. **Environment coupling**: CWD-relative `plan/`, sibling-package, and `email/` fixture lookups (core, server mail); Windows temp-dir deletion with open DB handles (local only); literal "MDT" assertion depends on the environment tz database.
8. **Isolate draw timing**: `isolate_draw_runner_test` 20s wall-clock bound — generous, but loaded runners are the classic failure mode.
9. **Nothing found**: no unseeded randomness, no goldens in CI, no skipped-on-failure patterns, no cross-file shared mutable state, no retry loops.

## 7. Coverage gaps worth knowing about

Highest-value gaps (from the catalogs):

1. **No real-client↔handler contract test in CI** — `ApiClient` against `createServerHandler` over in-memory SQLite; today field-name/path drift is caught only by E2E or coincidence (api-packages §5.6).
2. **No end-to-end valid-JWT test through the real auth composition** — all server slices use `fixedPrincipal`; `bearerAuth` + `Auth0TokenVerifier` + `AccountPrincipalResolver` is only exercised for the rejected path (server-app §6). Startup recovery wiring (`startServer` → `recoverAll()` ordering) is likewise unproven.
3. **Self-score `SampleData` ↔ package fixtures contract test** — the sample repository underwrites ~15 page-test files; drift would keep tests green while breaking the real app (self-score §6).
4. **PG-only suites silently skip on laptops** — `forPostgresOnly` files never run locally; local green ≠ PG-verified (data §6).
5. **Web storage branch has zero CI coverage** — IndexedDB contract is `@TestOn('browser')`, never run in CI; a compile break in `open_web.dart` would pass (sync-ui §6).
6. **`DelayedDrawRunner`** — the only fully untested production class found repo-wide (api-packages §6).
7. **Untested sync/services primitives in core** — `json_equality.dart`, `sync_scope_guard.dart`, `pilot_link_collisions.dart`, `conflict_resolver.dart` decision logic, `account_claims_service.dart` (core §6).
8. **Contest app configuration/participants widget libraries** — 38 widget files with only indirect page-test coverage (contest-ui §6).
9. **Data sync mappers/placeholders** — `table_mapper.dart`, `sql_placeholders.dart`, `mutation_payload.dart` have no named test home; regressions surface as obscure acceptor failures (data §6).
10. **Server `/public/support` route and `MailConfig.parse`** untested at this layer (server-app §6).

## 8. Recommendations

Ordered by value/effort:

- **R1. Measure before cutting (cheap, unblocks everything).** Add per-suite timing (CI annotations or a local script) and one `melos test --coverage` run to see where wall time actually goes; add a reaper for stale `soar_slice_*`/`soar_sync_slice_*` databases. The consolidation estimates above are static; the biggest CI wins should be confirmed against real numbers. Also add `dart_test.yaml`/`flutter_test_config.dart` where useful (concurrency, and a `--fail-on-skip`-style guard for the PG legs so "Postgres never ran" is loud). _Status: implemented for the timing report, reaper, and skip guard in `scripts/test_scenarios.dart` (per-package and per-file durations, stale-DB cleanup, `--pg` skip guard); coverage remains open._
- **R2. Gate the Postgres slice leg (biggest single CI win).** Default the SQLite leg in the server slice loop; run the PG leg only for the backend-sensitive subset (locks/gates, concurrency groups, DB-backed throttle, publication, statement budgets) behind an env flag or second job. Est. 40-55% of server test wall time; no coverage loss where it matters. Share one PG admin connection per file to cut connection churn. _Status: implemented via the scenario runner's `--pg sensitive` mode and sensitive-file registry (`scripts/test_scenarios.dart`); CI runs it as a second server step and the `full` scenario nightly. The per-file connection-sharing item remains open._
- **R3. Codify the existing layer ownership** (it is ~90% practiced and documented in-test comments): client shaping → `soar_score_api`; routing/validation/error codes → `soar_score_api_handlers` (stub repos); data/service behavior on real DBs → `soar_score_data`; scoring rules → `soar_score_core`; engine bookkeeping → `soar_score_sync`; server wiring and the engine↔server sync contract → `soar_score_server` slices. Write this into the root AGENTS.md testing section, then apply it: retire the duplicated acceptor assertions in sync_slice (adjudicate per file — do not remove the only wire-contract coverage), delete server discipline arithmetic, shrink `handler_test.dart`, relocate `log_setup_test.dart` to core.
- **R4. Kill the wall-clock waits.** Convert contest `platform/` `settle()` sleeps to condition-polling (or `fakeAsync` where the seam exists); replace data gate 100/300ms windows with explicit completion signals; fix the sync scheduler 5ms window and the api_handlers 50ms drain window. Flake reduction with no coverage loss.
- **R5. Parameterize the duplicated families.** Core recalculation (one profile-driven suite + thin per-profile delta files, ~2,200 LOC), data sync write-path trio, api sync handler/negotiation merge, `outcomes_test` merge. ~2,500-3,000 LOC of maintenance surface removed with zero coverage loss.
- **R6. Extract the duplicated harnesses.** Server api_slice `setUpContest()`/`forEachSliceBackend()` (mirroring `sync_slice_support.dart`, ~1.5-2k LOC), contest app embedded-server setup (15 files) + shared sync-race support, self-score repository harness (~10 files), api client `clientFor`/`body()` support (~15 files), shared `forEachBackend` for data↔server. Reduces future test-writing cost and drift.
- **R7. Delete the padding set** (§5 rows 5, 6 — ~60-90 tests). Small CI saving; the real value is removing copy-string brittleness and the misleading `widget_test.dart` files.
- **R8. Close the high-value gaps** (§7 items 1-5) before adding new feature tests: the real-client contract test, the valid-JWT auth-composition test, and the SampleData contract test protect contracts that today drift silently.
- **R9. Keep the E2E/unit boundary honest.** Several unit tests mirror E2E journeys (settings theme/text-size, wizard draft resume, report printing). Per AGENTS.md the E2E suite owns journeys; unit tests should own states. When extending a journey, extend only the E2E file; when covering a state matrix, keep it in unit tests. The duplicate-mirror list is in details/contest-app-ui.md §5.8.

## 9. Directory guide

- `details/contest-app-services.md` — contest app services/platform/server/auth/root (~209 files).
- `details/contest-app-ui.md` — contest app pages/widgets/l10n/support (~167 files + 40 harnesses).
- `details/self-score-app.md` — self-score app (43 files).
- `details/server-app.md` — server app (72 files).
- `details/api-packages.md` — soar_score_api + soar_score_api_handlers (84 files).
- `details/core-package.md` — soar_score_core (146 files).
- `details/data-package.md` — soar_score_data (142 files).
- `details/sync-ui-packages.md` — soar_score_sync + soar_score_ui + soar_score_ui_storage (19 files).
