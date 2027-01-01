# Data Package Agent Guide

Drift database schema and the repository implementations for both SQLite (native app) and PostgreSQL (server). Pure Dart.

## Structure

- `lib/database.dart` — `SoarScoreDatabase` (Drift); `database.g.dart` is generated and checked in
- `lib/schema/` — table definitions (`tables/`), table groups, `DatabaseProfile` (native or server), enum values, custom indexes
- `lib/repositories/` — one Drift implementation per contract in `soar_score_core`; `repository.dart` assembles them
- `lib/sync/` — `SyncStore`, change applier, unit of work and entity stores (hand-written SQL goes through the placeholder rewrite helper)
- `lib/seeding/` — system data seeder and the demo database seeder (`seeding/demo/`)
- `lib/import/` — GliderScore import process runner
- `lib/exchange/` — contest export and import (`.rcsoar` files, see `plan/architecture-requirements/offline-synchronization.md`). A new table must be classified in `exchange_tables.dart` (exported, derived, system, installation state or service only); a test fails otherwise. An account column in an exported table must be listed in `localAccountReferences`.
- `test/` — mirrors `lib/`; `test/support/` holds the shared database setup

## Boundaries

- **Pure Dart, no Flutter.** Depends on `soar_score_core`, `drift`, `drift_postgres`, `postgres`, `sqlite3` and `logging`. Must not depend on `soar_score_api`, `soar_score_api_handlers`, `soar_score_sync` or any app.
- Repositories are contracts in `soar_score_core`; this package only implements them. Add or change the contract in core first.
- **No business logic.** Persistence, mapping and constraints only. Scoring, ranking and rules belong in `soar_score_core`.
- One table per entity, with UTC ISO timestamps. Fields trace to `plan/data-model/entities/`.
- Preserve existing databases. Increment the schema version for every persistent schema change and add a tested, transactional upgrade for SQLite and PostgreSQL. Never require deleting a user's database to apply a schema change. Keep versioned schema snapshots and migration tests, including representative data preservation, rollback, fresh installs, and upgrades from supported versions. Review sync version compatibility and contest-export compatibility for each version change.
- Schema change checklist: (1) a shipped version is frozen (check the release tags); never edit its upgrade step, its snapshots, or the table definitions it describes in place. (2) Raise `currentSchemaVersion`, add an idempotent `_upgradeVersionNTo(N+1)` step in one transaction, and let `onUpgrade` chain the steps from any supported version. (3) Regenerate (`build_runner`), and run `dart run tool/export_schema_snapshot.dart` once the version is final (delete the unreleased version's snapshots to re-export; never a released one). (4) Add a migration test from the previous snapshot with data on SQLite and PostgreSQL, and re-open to prove idempotence. (5) Adjust the contest-import rule in `contest_importer.dart` and the sync version range, and name the new version in the release notes.
- Keep migrations working on both backends. `build.yaml` generates SQL for both dialects; use portable SQL where possible and isolate necessary dialect-specific introspection, with tests on both databases.

## Generated Code

- After any table change, regenerate: `dart run build_runner build --delete-conflicting-outputs` (from this directory) and commit `database.g.dart`.

## Demo Data

- A new model, repository or service the demo can use updates the demo seeder, or the repository is exempted in `test/seeding/demo_coverage_test.dart` (see the root file).

## Testing

- Run: `dart test` for a targeted run, or `scripts/test-scenarios.ps1 data` — the scenario runner passes the PostgreSQL environment through, so the suite is dual when a server is configured and SQLite-only otherwise.
- Repository and schema tests run on SQLite and PostgreSQL. PostgreSQL runs through `scripts/test-postgres.ps1` (or `scripts/test-postgres.sh`), which starts a local server.
