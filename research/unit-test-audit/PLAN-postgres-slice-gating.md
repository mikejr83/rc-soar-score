# Implementation Plan — Gate the Postgres Slice Leg (R2, the 40-55% server CI win)

Status: plan only, no code changed. Companion to `SUMMARY.md` §5 row 1, §6 item 1, §8 R2.

## 1. Goal

Stop executing every server slice test on both database backends in CI. Today the `test` matrix job starts PostgreSQL for all four matrix jobs and every server slice file loops over both backends, so ~730 static tests become ~1,300 executions — each PostgreSQL leg paying `CREATE DATABASE` + schema + seed + `DROP DATABASE ... WITH (FORCE)` per test (`apps/soar_score_server/test/api_slice/slice_client.dart:42-58`, `test/sync_slice/sync_slice_support.dart:226-242`). The Postgres leg only adds signal where backend semantics differ (locks/gates, DB-backed throttle, publication projection, statement budgets). Expected: **40-55% of server test wall time**, no loss of meaningful coverage.

## 2. Current state (verified)

- **33 api_slice test files** each copy-paste the same loop: `for (final backend in SliceBackend.values) { group(backend.name, () => _tests(backend), skip: postgres && postgresMissing …) }` (e.g. `participant_scores_slice_test.dart:31-40`). No shared helper.
- **21 sync_slice test files** use one shared helper, `forEachSyncSliceBackend` (`sync_slice_support.dart:41-47`), same skip semantics. Better factored, but still runs everything twice.
- `SliceClient.open` opens a **fresh admin PG connection per test** for CREATE/DROP; leaked `soar_slice_*` / `soar_sync_slice_*` databases are **never reaped** after a crash.
- `handler_test.dart:70` additionally uses the environment's **default** database (cross-file interference risk).
- **CI** (`.github/workflows/ci.yml`): the `test` job starts the runner PostgreSQL for **all four** matrix jobs; grep confirms **zero** `PostgresConfig`/`POSTGRES_` references in contest-app tests and in all six packages-job scopes — the service is started unnecessarily for the `contest-app` and `packages` jobs.
- The data package's `forEachBackend` (`packages/soar_score_data/test/support/backends.dart:16-27`) uses the same dual-backend pattern for ~120 of 142 files — **out of scope here** (see §8), but the mechanism and skip-reporting idiom should be mirrored.

## 3. Design decision

> **Option B adopted.** §9 (scenario script, zero test-file changes) supersedes items 3-4 below. Implementation plan: `PLAN-test-scenario-runner.md`.

Two controls, both cheap:

1. **Per-file opt-in (primary).** A shared helper runs the SQLite leg always and the Postgres leg only when the file declares itself backend-sensitive. This is the real saving and lives with the test, so it is reviewable in diffs.
2. **Force-all env flag (secondary).** `SOAR_FORCE_ALL_SLICE_BACKENDS=1` (name TBD) makes the helper run both legs for _every_ file regardless of opt-in. Used by a nightly/scheduled or `workflow_dispatch` job so a hidden PostgreSQL dependency in a "wiring-only" file still gets caught regularly, and available for local full-matrix runs.

Developers without a local PostgreSQL keep the current behavior (PG group skipped with an explicit reason — "a skip is not a pass" reporting from `backends.dart` stays). No new local-setup burden.

Rejected alternative: `dart test` `@Tags` + `--exclude-tags`. Tags are per-file and would work, but melos arg pass-through is less direct than the existing env/helper idiom, and the opt-in needs to live next to the test anyway.

## 4. Work items (ordered)

1. **Baseline measurement (before any change).** Capture server-suite wall time locally (`melos test --scope="soar_score_server" -c 2` with and without `POSTGRES_PASSWORD` set) and from CI run annotations. Record current execution count (~1,300 legs). This validates the 40-55% estimate later (R1).
2. **One-off backend-sensitivity audit** of the 33 api_slice + 21 sync_slice files. Classify each: _sensitive_ (keep PG leg), _wiring-only_ (SQLite-only), or _explicitly SQLite-only_. Initial sensitive list (to confirm/narrow in the audit):
   - `score_locks_slice_test.dart`, `promote_submission_slice_test.dart`, `participant_links_slice_test.dart` (concurrency groups), `invitations_slice_test.dart` (DB-backed `request_throttles`), `director_review_decision_slice_test.dart`, `contest_completion_slice_test.dart`, `statement_count_test.dart` (per-backend budgets) — from the server catalog.
   - The five files `apps/soar_score_server/AGENTS.md` explicitly documents as running "on SQLite and PostgreSQL": `invitations_slice_test`, `participant_retirement_slice_test`, `participant_links_slice_test`, `account_links_slice_test`, `account_sessions_slice_test`. Changing these requires the AGENTS.md update in item 9, so either keep them sensitive or consciously re-document them.
   - `cross_contest_authorization_test.dart` → explicitly SQLite-only (catalog §5.3: middleware is already proven with stubs in api_handlers; the server file only proves wiring).
   - Audit question per file: does it assert locking, transaction visibility, DDL/column-type behavior, sequence/constraint refusals, or query-plan shape that SQLite does not reproduce? If yes → sensitive.
3. **Extract `forEachSliceBackend` for api_slice**, mirroring `forEachSyncSliceBackend`, with the opt-in parameter; replace the 33 copy-pasted loops. Add the same opt-in parameter (and force-all flag support) to the existing sync helper. Preserve skip-reason strings.
4. **Implement the force-all env flag** in both helpers (shared logic if feasible; package boundaries allow it inside the server app's `test/support/`).
5. **CI changes** (`.github/workflows/ci.yml`):
   - Server matrix job: keep the PostgreSQL service; default behavior becomes sensitive-files-only (no flag needed).
   - Add a scheduled (`cron`) or `workflow_dispatch` job running the server suite with `SOAR_FORCE_ALL_SLICE_BACKENDS=1` for the full matrix sweep.
   - Add a guard step/fail-fast check: when PostgreSQL is configured and expected, fail if no PostgreSQL group ran ("skip is not a pass" enforcement; also covers R1's data-package concern for this job).
   - Optional cleanup in the same PR: scope the "Start runner PostgreSQL" step to the `data` and `server` jobs only (verified safe: zero PG references in contest-app and packages-job tests).
6. **Connection churn + leak cleanup (for opted-in files):** share one PG admin connection per test file in `SliceClient`/`SyncSliceServer` (CREATE/DROP through it) instead of one connection per test; add a stale-database reaper (`soar_slice_*`, `soar_sync_slice_*` older than the run) at suite start or as a CI step.
7. **Fix `handler_test.dart:70`** to use a dedicated database like every other suite (it currently mutates the shared default DB). Fold the one server-unique assertion (`schemaRevision == database.schemaVersion`) into an existing slice test and delete the duplicated tests (catalog §5.2) — this file shrinks regardless of the gating decision.
8. **Validation:**
   - Local: server suite without `POSTGRES_PASSWORD` (all SQLite, green), with it (sensitive PG legs run, others skip with reasons), with the force-all flag (everything twice, green).
   - CI: compare wall time against the item-1 baseline; confirm the sensitive files' PG groups appear in the run output.
   - One full force-all run in the scheduled job to prove nothing regressed.
9. **Docs:** update `apps/soar_score_server/AGENTS.md` (Testing section: slice backend policy, how to run the full matrix, the force-all flag), the five "runs on SQLite and PostgreSQL" mentions if any of those files become wiring-only, and mark R2 implemented in `research/unit-test-audit/SUMMARY.md`.

## 5. Expected shape of the saving

| Suite                 | Today                                  | After (initial list)                                    | After (audit may narrow) |
| --------------------- | -------------------------------------- | ------------------------------------------------------- | ------------------------ |
| api_slice (33 files)  | 66 legs                                | ~43 legs (10 sensitive ×2 + 23 ×1)                      | fewer                    |
| sync_slice (21 files) | 42 legs                                | audit; likely ~25 legs (SQLite default + few sensitive) | fewer                    |
| Per-test PG cost      | CREATE + schema + seed + DROP per test | unchanged for sensitive legs; eliminated for the rest   |                          |

Consistent with the 40-55% server wall-time estimate; the dominant cost is per-test PostgreSQL DDL, not test logic.

## 6. Risks and mitigations

| Risk                                                                                         | Mitigation                                                                                                                                                       |
| -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A "wiring-only" file has a hidden PostgreSQL dependency and stops getting PG coverage in PRs | Item-2 audit with an explicit question per file; nightly force-all sweep; data-package repository tests still cover PostgreSQL semantics for shared repositories |
| Skips become invisible / green-but-unverified                                                | Keep explicit skip-reason strings; item-5 CI guard fails when PG was configured but no PG group ran                                                              |
| AGENTS.md documents dual-backend runs for five slice files                                   | Item 9 updates the docs in the same PR; decision made explicitly in the audit                                                                                    |
| Force-all flag drifts from reality                                                           | Flag behavior documented in the workflow comment and AGENTS.md; the scheduled job exercises it weekly                                                            |
| Reaper drops a database another run is using                                                 | Reaper only drops databases older than the run start / matching the stale-name pattern, and CI runs serialize per job via `concurrency`                          |

## 7. Out of scope (separate decisions)

- **Data package dual-backend runs** (`forEachBackend`, ~120 of 142 files): larger blast radius; schema/migration tests must stay dual-backend per root AGENTS.md ("keep versioned SQLite and PostgreSQL schema snapshots and test upgrades, rollback, and compatibility"). If gated later, only repository/service files not named in requirements documents would be candidates. Separate ticket.
- **Contest-app platform `settle()` sleeps** (R4) and other flake work — independent of this change.
- **Statement-budget maintenance** (`statement_count_test` 10-minute timeout): kept sensitive; its cost is acknowledged in the audit (§6 item 4).

## 8. Suggested sequencing

Items 1-2 (measurement + audit) can proceed immediately and inform 3-5; items 6-7 are independent small fixes that can land first; item 8 gates the merge; item 9 is same-PR. Estimated diff size: one new helper (~80-120 LOC), 33 small loop replacements, ~10 opt-in flags, ~25 lines of CI YAML, doc updates.

## 9. Design option B — scenario script instead of per-file opt-in (recommended alternative)

Instead of per-file opt-in flags plus a force-all env flag (items 3-4 above), add a thin scenario runner (a Dart script in `scripts/`, cross-platform for Windows devs and ubuntu CI) that becomes the entry point for CI and local test runs, wrapping `dart test`/`flutter test` per package. `melos test` stays available as the full-fidelity escape hatch; melos remains for `bootstrap`/`analyze`/`format`.

Why it is simpler for gating — **zero test-file changes**:

- `server-fast` scenario: run all server tests with **no `POSTGRES_PASSWORD` in the environment** → every PG group auto-skips through the existing skip logic in the 33 copy-pasted loops and `forEachSyncSliceBackend`.
- `server-pg` scenario: run only the sensitive files (item-2 audit output) **with PG configured** → total PG legs equal the sensitive set.
- The sensitivity list then lives in the script's scenario definition (versioned, reviewed like any file) instead of opt-in flags scattered across tests. Add a script-side check warning on new unclassified slice files so the list cannot drift.

Additional capabilities melos cannot express (verified: `melos test` is package-scoped `--scope`/`--ignore`/`-c` orchestration forwarding `--concurrency` only):

1. **Skip guard**: parse `dart test --reporter json` and fail when a PG group skipped while PG was configured (item 5's guard, as a script byproduct).
2. **Per-suite timing**: every run emits suite durations (item 1's measurement becomes permanent, built-in).
3. **Sharding**: split a package's files across multiple CI runners (e.g. the contest app's 351 files over 2-4 runners) — a CI-time lever beyond this plan; melos parallelizes only across packages.
4. **One home** for local UX (`tool/test.ps1 server` / `server-pg` / `all`), the stale-DB reaper (item 6), and local PG lifecycle (`scripts/test-postgres.ps1` already exists).

What the script must rebuild (costs):

- **Per-package cwd correctness** — the critical one. Many tests are CWD-sensitive: `plan/` upward-walk (core `support/example_files.dart`), `File('pubspec.yaml')` (architecture tests), `Directory('email')` (server mail), `../../packages/soar_score_api/fixtures/...` (self-score). The script must run each package from its own directory exactly like melos; repo-root invocation would break them.
- Flutter-vs-Dart detection per package (`flutter test` vs `dart test`).
- Cross-package parallelism, output aggregation, failure propagation (melos `-c 2` today).
- Docs: root/app AGENTS.md, READMEs, and CI reference `melos test`; update them, and keep `melos test` documented as the full-fidelity path (a dev with local PG gets everything, twice).

Under option B, the work items reduce to: item 1 (measurement — partially subsumed by the script's timing output), item 2 (audit → `server-pg` file list), scenario definitions + CI wiring + guard, items 6-7 (reaper, `handler_test` fix), item 9 (docs). Items 3-4 (helper extraction, env flag) are dropped; item 5's CI YAML shrinks to invoking the script.

Same caveats as option A: per-test DDL churn remains for sensitive legs, wall-clock waits and harness duplication are separate items, and the data package's dual-backend runs stay a separate decision (schema/migration PG legs are AGENTS.md-mandated; they would live in a `data-full` scheduled scenario rather than the PR default).
