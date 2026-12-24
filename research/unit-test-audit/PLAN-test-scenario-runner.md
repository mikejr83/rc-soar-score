# Plan — Test Scenario Runner (replaces `melos test` as the CI/local test entry point)

Status: adopted (option B of `PLAN-postgres-slice-gating.md` §9) and implemented. Phases 1-4 landed: `scripts/test_scenarios.dart` + wrappers, CI cutover (`ci.yml` scenarios + PG service scoped to data/server, `test-nightly.yml` weekly `full`), developer surface (`tasks.json`, `verify.ps1`, AGENTS.md files, `scripts/README.md`), plus the phase-2 `handler_test.dart` scratch-database fix and a CRLF fix in the core sync-payload fingerprint test. Phase 5 (CI sharding of the contest app, `--changed`, coverage pass-through, data-package PG cadence) is deferred; the `--shards`/`--shard` flags already exist in the runner.

## 1. Goal and scope

`melos test` is package-scoped orchestration only (`--scope`/`--ignore`/`-c`, forwarding `--concurrency`). It cannot run file subsets within a package, assert skip behavior, time individual suites, or shard a package across runners. A scenario runner fixes all four, and makes the PostgreSQL slice gating (the 40-55% server CI win) a configuration decision instead of a change to 33 test files.

What changes:

- New scenario runner in `scripts/` (repo convention: paired `.ps1`/`.sh`; `scripts/` already hosts standalone `.dart` files — `generate_licences.dart`, `scrub_gliderscore_pilots.dart`).
- CI `test` job invokes scenarios instead of `melos test`.
- `scripts/verify.ps1` step 4 switches from `melos test -c 3` to the runner (verify.ps1 stays the single verify entry point for agents and Windows developers).
- `.vscode/tasks.json` gains scenario tasks; AGENTS.md files get copy-pasteable commands for developers and agents.

What stays:

- Melos for `bootstrap`, `analyze`, `format`, `build` (and `melos test` keeps working as the full-fidelity escape hatch; nothing is removed from `melos.yaml`).
- Per-test debugging: Dart-Code code lenses (`dart test` run/debug above a file/group/test) are unchanged. The runner is for suites and scenarios, not a replacement for iterating on one test.
- The public website (`npm test`, vitest) and its CI job.
- E2E scripts (`scripts/e2e-*.ps1/.sh`).

## 2. Scenario catalog

Two axes: **scope** (which projects/files) and **backend mode** (`--pg off|sensitive|full`). Named presets cover the common cases:

| Invocation                                    | Scope                                                     | PG                                  | Use                                                   |
| --------------------------------------------- | --------------------------------------------------------- | ----------------------------------- | ----------------------------------------------------- |
| `test-scenarios` (no args)                    | all 8 Dart projects, every test file                      | off                                 | PR CI default; local iteration                        |
| `test-scenarios contest`                      | `apps/soar_score_contest`                                 | off                                 | contest-app work                                      |
| `test-scenarios self-score`                   | `apps/soar_score_self_score`                              | off                                 | self-score work                                       |
| `test-scenarios server`                       | `apps/soar_score_server`                                  | off                                 | server work (PG groups skip with reasons)             |
| `test-scenarios server --pg sensitive`        | server, sensitive slice files only                        | on (required)                       | after backend-sensitive changes; CI server job step 2 |
| `test-scenarios server --pg full`             | server, every file, both backends                         | on (required)                       | escape hatch / pre-release                            |
| `test-scenarios data`                         | `packages/soar_score_data`                                | on when configured (dual, as today) | data job; PG cadence is a pending decision (§8)       |
| `test-scenarios packages`                     | the six package projects in the current CI "packages" job | off                                 | packages job                                          |
| `test-scenarios full`                         | everything, both backends everywhere                      | on (required)                       | nightly + manual full sweep                           |
| `test-scenarios contest --shards 3 --shard 1` | contest app split across runners                          | off                                 | CI sharding (phase 5, after measurement)              |
| `test-scenarios list`                         | —                                                         | —                                   | show scenarios and the sensitive-file registry        |

The sensitive-file registry (which slice files keep a PG leg under `--pg sensitive`) comes from the backend-sensitivity audit in `PLAN-postgres-slice-gating.md` item 2 — initial list: `score_locks_slice_test`, `promote_submission_slice_test`, `participant_links_slice_test`, `invitations_slice_test`, `director_review_decision_slice_test`, `contest_completion_slice_test`, `statement_count_test`, plus the five files `server/AGENTS.md` documents as dual-backend. The registry lives in the runner (versioned, reviewed in PRs) with a warning for new unclassified slice files.

## 3. Runner design

**Implementation**: one dependency-free Dart file (`import 'dart:io'` only) at `scripts/test_scenarios.dart`, plus thin `scripts/test-scenarios.ps1` / `scripts/test-scenarios.sh` wrappers that forward arguments (matching the `e2e-contest.ps1/.sh` convention). One implementation, two shells — no logic drift between Windows developers and ubuntu CI. The runner requires `melos bootstrap` to have run (it fails with a clear message if `.dart_tool/package_config.json` is missing).

**Responsibilities**:

1. **Project registry** — path + membership per project; framework detection per `pubspec.yaml` (`flutter_test` dependency → `flutter test --no-pub`, else `dart test`). `--no-pub` mirrors today's `melos.yaml` `command.test.noPub: true`; bootstrap stays a separate melos step.
2. **Per-package cwd** — every invocation runs from the package directory. This is load-bearing: core tests walk up to `plan/`, architecture tests read `File('pubspec.yaml')`, server mail tests read `Directory('email')`, self-score reads `../../packages/soar_score_api/fixtures/...`. Repo-root invocation would break them; the runner never does it.
3. **Parallelism** — packages in parallel (default 2-3, `--jobs`), files within a package left to the test runner's own concurrency. Mirrors melos `-c 2/3` behavior.
4. **Backend mode** — `--pg off`: no `POSTGRES_*` env (PG groups skip via existing logic). `--pg sensitive`: PG env set, only registry files run. `--pg full`: PG env set, everything runs.
5. **Timing report** — per-package durations plus slowest-N-files (from `--reporter json`), printed at the end of every run. This delivers the R1 measurement permanently, as a byproduct.
6. **Skip guard** — in `--pg` modes, fail the run if a PostgreSQL group reported "no PostgreSQL instance configured" while PG was configured ("a skip is not a pass" enforcement).
7. **Reaper** — in `--pg` modes, drop stale `soar_slice_*` / `soar_sync_slice_*` / `soar_test_*` databases left by crashed runs (older than run start; CI jobs serialize via `concurrency`, local risk is low).
8. **Sharding** — `--shards N --shard i` splits a package's file list (the test runner accepts file arguments); enabled for the contest app first.
9. **Exit codes + summary** — non-zero on any failure; final table of scenario, packages, legs, failures, skipped-PG-groups, duration.

**Not in scope for v1**: `--changed` (git-diff-driven scope) convenience, test retries, coverage collection (can be added later as a pass-through flag — `dart test --coverage` works per package).

## 4. CI changes (`.github/workflows/ci.yml`)

- `test` job matrix entries become runner invocations: `contest` → `test-scenarios contest`, `data` → `test-scenarios data`, `server` → `test-scenarios server` then `test-scenarios server --pg sensitive` (two steps, or one `server-ci` preset doing both), `packages` → `test-scenarios packages`. Default (no-args) scenario for any job that wants everything fast.
- "Start runner PostgreSQL" step becomes conditional on the matrix entry (`data`, `server`) — verified safe: zero `PostgresConfig`/`POSTGRES_` references in contest-app tests and all six packages-job scopes.
- New scheduled (`cron`, weekly) or `workflow_dispatch` job: `test-scenarios full` — the nightly sweep that catches hidden PostgreSQL dependencies in "wiring-only" files.
- Fail-fast cancel steps unchanged; `quick-checks` (format/analyze/gen-l10n) and `build` jobs unchanged (still melos).
- Cutover measurement: capture wall time of the old `melos test` matrix vs the new scenarios in the same PR's first runs (the runner's timing report provides per-package numbers).

## 5. Developer workflow and IDE setup

**Prerequisites** (unchanged): Flutter 3.50.x, `melos bootstrap` once after clone/dependency changes.

**Commands** (Windows shown; `.sh` equivalents on mac/linux/CI):

```powershell
scripts\test-scenarios.ps1                      # everything, fast (PR-equivalent)
scripts\test-scenarios.ps1 server               # one project
scripts\test-scenarios.ps1 server --pg sensitive # backend-sensitive check (needs local PG)
scripts\test-postgres.ps1                       # start local PostgreSQL first, then:
scripts\test-scenarios.ps1 full                 # full fidelity, both backends everywhere
```

**Single-test iteration** (unchanged): open any package's test file and use Dart-Code's code lenses (Run/Debug above a file, group, or test). The workspace resolves through `melos bootstrap`, so lenses work from the repo root. The runner does not replace this.

**IDE setup** — `.vscode/tasks.json`: replace the `melos: test` task with scenario tasks (keep a relabeled escape-hatch task):

- `Tests: all (fast)` → `./scripts/test-scenarios.ps1`
- `Tests: server` → `./scripts/test-scenarios.ps1 server`
- `Tests: server + PG (sensitive)` → `./scripts/test-scenarios.ps1 server --pg sensitive`
- `Tests: data` → `./scripts/test-scenarios.ps1 data`
- `Tests: full (both backends)` → `./scripts/test-scenarios.ps1 full`
- `Tests: melos (escape hatch)` → `melos test` (relabeled, non-default)
- `Verify` task stays the default test-group task (it now calls the runner in step 4).

`launch.json` is unchanged (run/debug configurations and compounds stay as they are).

**Agent instructions** — proposed replacement for root AGENTS.md §"Testing and Quality" first bullet (currently "Run `melos test` for the monorepo or the targeted `dart test` / `flutter test` command for the affected project."):

> Run tests with the scenario runner: `scripts/test-scenarios.ps1` (or `.sh`) for everything fast, or `scripts/test-scenarios.ps1 <project>` for one project (`contest`, `self-score`, `server`, `data`, `packages`, `core`, `api`, `handlers`, `sync`, `ui`, `ui-storage`). Use the narrowest scenario that covers the change. After changing backend-sensitive behavior, also run `scripts/test-scenarios.ps1 server --pg sensitive` (requires `scripts/test-postgres.ps1` locally). `melos test` remains available as a full-fidelity escape hatch. Per-test debugging uses the Dart-Code code lenses unchanged.

Per-app AGENTS.md "Run:" lines (e.g. `apps/soar_score_server/AGENTS.md`: "Run: `dart test`") get the equivalent one-project command.

## 6. Documentation updates (same PR as cutover)

- Root `AGENTS.md`: Testing and Quality bullet (above); the E2E note's "`melos test` covers `test/` only" wording.
- `apps/soar_score_server/AGENTS.md`: Run line + slice backend policy (sensitive registry, `--pg` modes, nightly full sweep).
- `packages/soar_score_data/AGENTS.md`: keep the dual-backend + `scripts/test-postgres.ps1` notes; add the scenario command.
- `scripts/README.md`: document the new script and scenarios.
- `.vscode/tasks.json`: scenario tasks (section 5).
- `scripts/verify.ps1`: step 4 → runner; header comment update.
- `research/unit-test-audit/SUMMARY.md`: mark R2 implemented-by-scenarios when the cutover lands.

## 7. Work items and sequencing

1. **Phase 1 — runner core**: `scripts/test_scenarios.dart` + wrappers; project registry; fast mode; timing report; skip/reason pass-through. Ship with CI unchanged (melos still runs CI) — this immediately delivers per-suite measurement (R1) at zero CI risk.
2. **Phase 2 — PG modes**: `--pg off|sensitive|full`; sensitive-file registry (audit output from `PLAN-postgres-slice-gating.md` item 2); skip guard; reaper; `handler_test.dart:70` shared-default-database fix (independent, can land first).
3. **Phase 3 — CI cutover**: matrix → scenarios; PG service scoped to data+server; nightly `full` job; measure vs baseline; remove `melos test` from the CI test job.
4. **Phase 4 — developer/agent surface**: tasks.json, verify.ps1, AGENTS.md updates, scripts/README (section 6 list).
5. **Phase 5 — optional extensions**: contest-app sharding (after measurement), `--changed` convenience, coverage pass-through flag, data-package PG-cadence decision.

Phase 1 and 2 are independent of the CI cutover and can proceed in parallel with the sensitivity audit.

## 8. Open decisions

- **Data-package PG cadence**: keep dual-backend on PRs initially (recommended — schema/migration PG coverage is AGENTS.md-mandated and this PR should not regress it), revisit after 2-4 weeks of measurement; candidate end state is `data` fast on PRs + `data-full` nightly, mirroring the server design.
- **Final sensitive-file list**: the audit (gating plan item 2) confirms or narrows the initial list; the five AGENTS.md-documented dual-backend slice files need an explicit keep-or-re-document decision.
- **Shard count** for the contest app: measure first (phase 5).
- **Nightly vs weekly** for the `full` sweep: weekly recommended to start.

## 9. Risks and mitigations

| Risk                                                                   | Mitigation                                                                                                                                                     |
| ---------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Runner and CI diverge (Windows `.ps1` vs ubuntu `.sh`)                 | Single Dart implementation; wrappers are argument-forwarding only; CI exercises the `.sh` path, developers the `.ps1` path — both covered by the same registry |
| Bootstrap not run → confusing failures                                 | Runner pre-checks `.dart_tool/package_config.json` per package and fails with "run `melos bootstrap`"; verify.ps1 bootstraps first; CI bootstraps              |
| CWD-sensitive tests break under the runner                             | Runner always sets cwd to the package directory (section 3.2); phase 1 runs every project locally before cutover                                               |
| Hidden PostgreSQL dependency in a "wiring-only" file loses PR coverage | Sensitivity audit + nightly `full` sweep + data package keeps dual-backend until the cadence decision                                                          |
| Skips go unnoticed ("green but unverified")                            | Skip guard in `--pg` modes; explicit skip-reason strings retained; timing report shows legs per package                                                        |
| Per-test debugging regresses                                           | No change — Dart-Code code lenses and launch.json untouched                                                                                                    |
| `melos test` habit persists in docs                                    | AGENTS.md updates in the cutover PR; `melos test` task relabeled as escape hatch, not default                                                                  |
