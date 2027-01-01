# Test Value Analysis: soar_score_sync, soar_score_ui, soar_score_ui_storage

## 1. INVENTORY

### packages/soar_score_sync (client sync engine; lib = 957-LOC `sync_engine.dart` + 14 small files)

| Area                 | Files  | LOC        | Tests    | Description                                                                                                                                                                                                          |
| -------------------- | ------ | ---------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `test/engine/`       | 8      | 1,955      | 86       | pull/push ordering (360/20), promotion intents (384/15), batching & first-upload (546/16), failure kinds (201/14), logging hygiene (141/6), system data + conflicts (134/8), refresh/dismiss (104/5), discard (85/2) |
| `test/` root         | 4      | 253        | 15       | scheduler debounce/backoff (149/7), outbox dependency order (50/5), outcomes stream (25/1), DTO mappers (29/2)                                                                                                       |
| `test/architecture/` | 1      | 37         | 2        | pubspec deps + forbidden imports (Flutter/data/dart:io) boundary check                                                                                                                                               |
| `test/support/`      | 4      | 503        | —        | `FakeSyncStore` (enforces real store rules), `FakeGateway` (scriptable), `FakeApplier` (aggregate + receipt settlement), `Rig` fixture with injectable clock                                                         |
| **Total**            | **17** | **~2,750** | **~103** |                                                                                                                                                                                                                      |

### packages/soar_score_ui (shared theme + 1 widget; lib = 7 files, ~450 LOC)

| Area            | Files | LOC | Tests | Description                                                                                                                                                              |
| --------------- | ----- | --- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `test/theme/`   | 1     | 104 | 6     | BrandTheme light/dark palette, prefixed font families, theme-merge behavior, 3 app themes == BrandTheme, BrandLogo asset selection + brightness follow, tonal containers |
| `test/widgets/` | 1     | 75  | 4     | ScoreCard: title/subtitle/trailing/body rendering, title-only, onTap fires, onTap inert without handler                                                                  |

### packages/soar_score_ui_storage (per-account UI key-value store; lib = 11 files)

| Area                                        | Files | LOC | Tests | Description                                                                                                                                                                                                |
| ------------------------------------------- | ----- | --- | ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `test/support/local_ui_store_contract.dart` | 1     | 141 | 11    | Shared contract: defaults, round-trip, replace, remove, account namespacing, key-version migration, unreadable-value handling, reopen persistence, watch                                                   |
| `test/sqlite_local_ui_store_test.dart`      | 1     | 58  | 11+3  | Contract over **real sqlite3** (`package:sqlite3`, temp dir per test) + own-table check + `openLocalUiStore` memory fallback + db-file creation                                                            |
| `test/memory_local_ui_store_test.dart`      | 1     | 14  | 11    | Contract over `MemoryLocalUiBackend`                                                                                                                                                                       |
| `test/indexed_db_local_ui_store_test.dart`  | 1     | 22  | 11    | Contract over **real IndexedDB in Chrome** (`@TestOn('browser')` — **skipped by `melos test`**, never runs in CI)                                                                                          |
| `test/backend_failure_test.dart`            | 1     | 85  | 5     | Broken backend never throws into UI (get→default, set/remove→false), encode failure contained, failed writes not announced to watchers, close ends watch streams, close ignores unlistened/paused watchers |

## 2. VALUE ASSESSMENT

### soar_score_sync — HIGH across the board; no coverage-padding found

- **engine/pull_push, promotion, batching, failures — HIGH.** These verify the engine's actual contracts: pull-before-push (`pull_push_test.dart:22-33` asserts the exact 9-event log), cursor never advances past a failed apply (`:209-219`), idempotent client-mutation resend after a lost response (`:159-180`), dependency ordering on the wire (`:49-61`), byte-exact request sizing including multibyte UTF-8 and the envelope margin (`batching_test.dart:52-91, 247-277`), first-upload open/finish protocol (`:279-430`), operation-atomicity across batches (`:432-532`), capability-gated promotion intents with crash-healing via pull (`promotion_test.dart:123-141`) and re-issue under new ids after a service downgrade (`:199-263`). Every test asserts observable behavior (store state, engine state, event log, gateway exchanges), not internals.
- **scheduler_test — HIGH.** Debounce coalescing, per-scope timers, exponential backoff to cap (`scheduler_test.dart:103-108` asserts the exact delay sequence `[1s, 2s, 4s, 4s]`), offline-waits-for-connectivity, dispose safety. Uses a `ManualTimer` seam (`timerFactory`), so no real waiting.
- **architecture/boundaries_test — HIGH for its cost.** Enforces the AGENTS.md boundary (no Flutter/data/sqlite3 in the sync package) mechanically.
- **sync_mappers_test — MEDIUM.** Only 2 tests for a 41-line mapper: covers `changeFromDto` (incl. `deleted:true`), but `mutationToDto` and `scopeToDto` (including the `SystemScopeKey` ArgumentError branch, `sync_mappers.dart:33-41`) have no direct test. Both are exercised indirectly through the engine, so this is thin, not padding.
- **outcomes_test — MEDIUM.** Single 25-line test; valid but marginal — it overlaps the state-stream test in `failures_test.dart:164-176` (see consolidation).
- **outbox_order_test — HIGH.** Pure function, 5 crisp edge cases incl. cycle safety (`outbox_order_test.dart:44-49`).

### soar_score_ui — MEDIUM (small but real); lib surface mostly covered

- Theme tests are exact-value assertions (palette constants, `packages/soar_score_ui/Archivo` prefixed family names — the exact footgun AGENTS.md warns about, `brand_theme_test.dart:14-18`), merge-not-replace behavior, and the "all three app themes are BrandTheme" invariant. Genuinely valuable.
- ScoreCard tests cover every parameter slot and both tap paths. No padding, but coverage is shallow (see gaps).

### soar_score_ui_storage — HIGH design, but IndexedDB half is dead in CI

- The **contract-suite pattern is the best thing in these three packages**: 11 behavior tests run against memory, real SQLite, and (manually) real IndexedDB, plus reopen-persistence and watch semantics. `backend_failure_test` verifies the package's core invariant ("calls never throw into the UI", AGENTS.md) including subtle watcher semantics.
- **IndexedDB contract: zero CI value** (`@TestOn('browser')`, skipped by `melos test` per the package AGENTS.md). It only runs via the manual `dart test -p chrome` command. Not padding — but not signal either, unless CI grows a browser job.

## 3. FLAKINESS RISKS

| Risk                                                                                                                                                                                                                                                                                                 | Evidence                                          | Severity                                                                                                                 |
| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Real-time waits after manually fired scheduler timers: test fires the debounce timer, then `await Future.delayed(5ms)` and reads `active().single.delay` — if the engine's sync + retry rescheduling hasn't completed within 5 ms on a loaded runner, `single` throws (StateError), failing the test | `scheduler_test.dart:99-100`, also `:68`, `:119`  | **Medium** — the only true timing dependency in the sync suite; deterministic on idle machines, vulnerable under CI load |
| Single event-loop flush to collect stream emissions: `await Future.delayed(Duration.zero)` then assert the outcomes/states list — if the engine emits after an extra `await` hop, the list is short                                                                                                  | `outcomes_test.dart:20`, `failures_test.dart:171` | Low-Medium                                                                                                               |
| Vacuous-pass window (not a failure risk): `failures_test.dart:193` waits 10 ms for the second `syncScope` to reach the gated exchange; if it never starts in time, `peak == 1` passes even if serialization broke in a way that delays the second call                                               | `failures_test.dart:178-198`                      | Low (weak assertion, not flaky)                                                                                          |
| 1-second real timeouts on `close()` completion                                                                                                                                                                                                                                                       | `backend_failure_test.dart:65, 74`                | Low — in-process, fast paths                                                                                             |
| Real native deps: sqlite3 native library + temp dirs (`sqlite_local_ui_store_test.dart:15-16`); deterministic but environment-sensitive (native lib must load on the CI runner)                                                                                                                      | `sqlite_local_ui_store_test.dart`                 | Low                                                                                                                      |
| IndexedDB suite needs Chrome; excluded from CI, so no CI flake — but also no CI coverage                                                                                                                                                                                                             | `indexed_db_local_ui_store_test.dart:1`           | n/a                                                                                                                      |
| Global `Logger.root.level` mutation per file (`logging_test.dart:17`) — safe only because `dart test` isolates files                                                                                                                                                                                 | `logging_test.dart:15-20`                         | Low                                                                                                                      |
| Architecture test uses CWD-relative `File('pubspec.yaml')` / `Directory('lib')` — breaks if a runner invokes tests from the repo root instead of the package dir (melos runs per-package, so currently safe)                                                                                         | `boundaries_test.dart:9, 29`                      | Low                                                                                                                      |
| Fake-store `recordOutcome` indexes without a bounds check (`mutations[index]`, index −1 → RangeError) — test-harness crash, not a product flake                                                                                                                                                      | `fake_store.dart:75-76`                           | Informational                                                                                                            |

No `fake_async` usage anywhere; promotion/backoff timing uses an injected `clock` (`fixtures.dart:77, 84`) — well done.

## 4. QUALITY OBSERVATIONS

**Strengths**

- Fakes are behavior-faithful, not stubs: `FakeSyncStore` enforces the real store's monotonic-cursor rule (`fake_store.dart:134-136`), `FakeApplier` mimics duplicate-change no-op (`fake_applier.dart:34-35`) and settles receipts inside `applyAggregate` "as the real applier does in the same transaction" (`:17-19`).
- Strongest assertion style in the repo sample: exact ordered event logs (`pull_push_test.dart:23-33`), exact backoff sequences, exact request byte lengths (`batching_test.dart:276`), "secret never leaks into logs" assertions (`logging_test.dart:71, 126, 138`).
- Test names are behavior sentences; comments carry the "why" and link regressions to issues (`failures_test.dart:108-110` → #90 characterization; app-side `sync_failed_page_revision_test.dart:7-12` → #875).
- ui_storage contract suite + `_BrokenBackend`/`_CountingBackend` (`backend_failure_test.dart:8-21, 80-85`) test the failure envelope precisely.

**Weaknesses**

- `sync_mappers_test.dart` covers 1 of 3 mapper functions; the `scopeToDto` ArgumentError branch is untested directly.
- `outcomes_test.dart` crams two scenarios into one test and duplicates the state-stream concern of `failures_test.dart:164-176`.
- UI package: no test pumps `ScoreCard` under `BrandTheme.dark` despite the AGENTS.md "must work with either app theme" rule; no semantics/accessibility assertions; `BrandTypography`'s custom styles (`numbers` tabular figures, `stencilHero`, `eyebrow`) and `registerBrandFontLicenses` are untested.
- `batching_test.dart` (546 LOC) recomputes request envelopes inline three times (`:52-76`, `:210-231`, `:481-511`) — a small helper would cut duplication, though each variant tests a distinct boundary.

## 5. CONSOLIDATION CANDIDATES

Checked for duplication at three layers (sync package fakes vs `soar_score_data/test/sync` 50 files vs app tests):

| Candidate pair                                                                                                                                                                                    | Verdict                                                                                                                                                                                                                                                                                                                                            |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| sync pkg engine tests vs `soar_score_data/test/sync` (17 root + 33 acceptor)                                                                                                                      | **No overlap.** Data tests exercise the server-side acceptor and Drift store/applier against real SQLite; the sync package tests client-engine logic against fakes. The only touch point is a comment in `data/test/support/acceptor_harness.dart:121` referencing `inDependencyOrder` as a contract it relies on. Complementary, not duplicative. |
| `apps/soar_score_contest/test/platform/sync_failed_page_revision_test.dart` (real engine + real drift DB + fake gateway, #875 regression) vs `pull_push_test.dart:240-255` (same behavior, fakes) | **Keep both.** Different layers: the app test proves the real `DriftReplicatedChangeApplier` + `DriftSyncStore` replay behavior with real entity types (Role create/delete); the package test isolates engine bookkeeping. The sync package may not depend on `soar_score_data` (AGENTS.md boundary), so the app test cannot move down.            |
| `engine_app_sync_conflict_test.dart` (app) vs `system_data_and_conflict_test.dart` (sync pkg)                                                                                                     | **Keep both.** App test covers the `EngineAppSync` wrapper's "accepted decision survives a failed follow-up sync" logic; pkg test covers the engine's outcome mapping. Partial thematic overlap only.                                                                                                                                              |
| Server `test/sync_slice/` (22 files, real engine + real `ApiClientSyncGateway` + shelf handlers) vs sync pkg tests                                                                                | Complementary integration layer; e.g. `batch_partial_rejection_test.dart` re-tests partial rejection over real HTTP. Worth a follow-up glance by whoever owns that suite, but not removable from here.                                                                                                                                             |
| `outcomes_test.dart` (25 LOC, 1 test) vs `failures_test.dart:164-176` (state-stream test)                                                                                                         | **Merge** into `failures_test.dart`: same engine, same fakes, same stream-subscription pattern. Saves one suite startup and one import block (~20 LOC).                                                                                                                                                                                            |
| ui_storage memory vs sqlite contract runs                                                                                                                                                         | **Not duplication** — that is the point of the shared contract. No action.                                                                                                                                                                                                                                                                         |

**Estimated reduction:** ~1 file / ~25 LOC (merge `outcomes_test`). These suites are already lean; the CI-time lever is elsewhere (per-file `flutter test` startup for the UI package, and the heavy app-level engine tests, which are out of scope).

## 6. NOTABLE GAPS

**soar_score_sync**

- `ApiClientSyncGateway` (36-LOC delegation, `api_client_sync_gateway.dart`) has no in-package test; it is only exercised indirectly via `apps/soar_score_contest/test/platform/account_bound_sync_gateway_test.dart:51` and `apps/soar_score_server/test/sync_slice/sync_slice_support.dart:330`. Acceptable, but a wire-shape regression would surface far from the package.
- `scopeToDto`'s `SystemScopeKey` ArgumentError branch (`sync_mappers.dart:36-40`) untested directly.
- Cross-scope concurrency: `failures_test.dart:178-198` proves same-scope serialization only; whether syncs of _different_ scopes may run concurrently (the `_tail` chain, `sync_engine.dart:71`) is untested in either direction.
- Discard path has 2 tests vs promotion's 15; discard-specific failure/reissue behavior (e.g. refusal re-issue, capability-downgrade hold) is untested, though `discard_test.dart:37-84` covers the happy aggregate path.
- `outbox_batches.dart` has no direct unit test (covered only through `batching_test`).

**soar_score_ui** (nearly untested surface relative to its AGENTS.md mandate "widget tests for all exported widgets")

- `registerBrandFontLicenses` (`licenses/brand_font_licenses.dart:17-27`) — untested, including its idempotence guard.
- `BrandTypography.numbers` / `stencilHero` / `eyebrow` (`brand_typography.dart:25-48`) — untested (tabular-figures feature, tracking value).
- `ScoreCard` under dark theme, and semantics (card reads as one label? tap target size?) — untested.
- `BrandColors`/`BrandLogos` are constant maps asserted only via theme/logo tests — fine.

**soar_score_ui_storage**

- The entire web branch (`open_web.dart` via conditional import, `open_local_ui_store.dart:6`) gets **no CI coverage**: the IndexedDB contract is browser-skipped and `openLocalUiStore`'s web path is never exercised. A compile break in `open_web.dart` would pass CI.
- `openLocalUiStore` fallback is tested only for the native/SQLite failure (`sqlite_local_ui_store_test.dart:38-47`); the web-side fallback is untested.
