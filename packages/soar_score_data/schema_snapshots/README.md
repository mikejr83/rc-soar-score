# Database schema snapshots

The SQL files capture Drift-generated table definitions and the project's custom indexes for SQLite and PostgreSQL. They cover both native and server profiles; migration tests select the tables belonging to the profile under test. Treat a published version's snapshots as immutable.

Version 1 was reconstructed from the version 2 Drift export by removing the new `pilot_import_links` table; no other table definitions or custom indexes changed in this migration. Version 2 is the first frozen baseline (shipped in 0.1.0-alpha.7; its snapshots are unchanged since). Version 3 adds `accounts.profile_refreshed_at` and the participant-link indexes (`participant_account_links_account`, `participant_profiles_lower_email`) for participant accounts (#545); it shipped in 0.1.0-alpha.8 and its snapshots are frozen. Before a later schema change ships, increment `schemaVersion`, add a transactional upgrade step and run `dart run tool/export_schema_snapshot.dart` from `packages/soar_score_data` to freeze that version. Add tests that open the previous snapshot with representative data, upgrade, verify preservation and exercise rollback on both backends. Also review sync and contest-file compatibility.

The version 1 to 2 upgrade creates the pilot-link table, adds `score_placeholders.current_attempt_id` (filled from each slot's current official score, else its latest attempt) and adds `installation_activations.upload_open` (false for every existing activation; it marks a first upload still being sent in several exchanges) and does not otherwise rewrite existing records. On the server profile it also creates `request_throttles`, the request counters (service-only, never synced or exported). If a version 1 alpha database already has a compatible pilot-link table, the upgrade preserves it and its rows. If its structure is incompatible, the upgrade stops without modifying it; inspect and back up that database before resolving the conflict. Never delete a user's database as a migration step.

Before deploying an upgrade, create and verify backups of the service database and users' local databases using the applicable backup procedure. The migration itself does not create backups. Rehearse upgrades and restoration on copies before rollout.

The service accepts clients with the same schema version only. Deploy the upgraded service before upgrading clients; version 1 clients cannot sync with the version 2 service until upgraded, and version 2 clients cannot sync with a version 1 service. Version 2 imports version 1 contest exports, whose format does not include pilot links.

## Version 4 upgrade and release compatibility

Version 4 rebuilds two `matrix_assignments` indexes in one transactional step. The live participation index covers flight sequence 1 only, so a reset re-flight can sit beside its original flight. The live lane index leaves out `Reflight` rows, so a cancelled re-flight keeps its rows but gives its lanes back; the re-flight service checks re-flight lanes itself inside the contest gate. The migration preserves assignments, attempts and score history. Version 4 snapshots are frozen baselines for subsequent changes. Contest imports accept versions 1 through 4 (before version 5).

Release notes must call out that clients and server must upgrade together. The service accepts only clients on the same schema version, so a version 3 installation cannot sync with a version 4 server until upgraded. Upgrade existing databases through the migration.

## Version 5 upgrade and release compatibility

Version 5 adds `conflict_records.acknowledged_at` and `acknowledged_by` (both nullable text, null for every existing record) in one transactional step, so the director can mark a silent record of a kept participant submission reviewed (#792, #1128). Nothing else changes; existing rows are preserved. Version 5 snapshots are frozen baselines for subsequent changes. Contest imports accept versions 1 through 5; files of older versions read the new columns as null.

Release notes must call out that clients and server must upgrade together: a version 4 installation cannot sync with a version 5 server until upgraded.

## Version 6 upgrade and release compatibility

Version 6 adds `review_requests.requester_kind` (`Account` for every existing row), `invitation_id` and `client_mutation_id` (both null for existing rows) and a unique index on `(contest_id, client_mutation_id)` where the key is set, in one transactional step. Guest pilots and helpers can then be recorded as requesters, and a retried request is idempotent (#145, #1170). On the server profile it also creates `publication_pending_updates` (#1187): one service-only row per contest and round whose official scores changed since the public projection last showed them, set in the transaction that writes the score (a version counter that only grows) and marked published by the publish that shows it (never synced or exported). Existing rows are preserved. Version 6 lives on `feature/score-reviews` and is not part of the release that ships without score reviews; re-check the number when it merges to master. Contest imports accept versions 1 through 6; older files read the new columns as `Account` and null.

Release notes must call out that clients and server must upgrade together: a version 5 installation cannot sync with a version 6 server until upgraded (426).

## Version 7 upgrade and release compatibility

Version 7 adds `mutation_records.acknowledged_at` (nullable text, null for every existing record) and the partial index `mutation_records_entity_accepted` (entity type, entity ID, client time, ID, accepted records only) in one transactional step. The index answers "was this entity accepted again after a refused change" with one probe per refusal instead of a scan of the history; it exists on the server too, where it adds one small entry per accepted mutation. A director's dismissal of a refused change on the sync page sets it, so a refusal that can never succeed stops counting as needing attention (#499). It is local only: the service never reads it, it never changes a mutation's outcome and nothing is deleted. Existing rows are preserved. Version 7 snapshots are frozen baselines for subsequent changes. Contest imports accept versions 1 through 7; older files read the new column as null.

Release notes must call out that clients and server must upgrade together: a version 6 installation cannot sync with a version 7 server until upgraded (426). Because the Windows app reaches users only after Store certification, submit the Store version before deploying the server (see `docs/releasing.md`).

## Version 8 upgrade and release compatibility

Version 8 adds `F5L` to the discipline types that `discipline_profiles.type` and `publication_projections.discipline_type` accept (#1259). On SQLite both tables are built again with the new check in one transaction, because SQLite cannot change a check in place; on PostgreSQL the old check is dropped and the new one added. Every row is kept and no other column, key or table changes. The native profile has no `publication_projections`, so only `discipline_profiles` changes there. The step skips a table that already accepts `F5L`. Version 8 snapshots are frozen baselines for subsequent changes. Contest imports accept versions 1 through 8.

Version 8 raises `SyncProtocol.minSchemaVersion` to 8, because older apps cannot read an `F5L` profile or contest. An installation on version 7 or earlier is told to update (426) and keeps working offline. Follow the order for a breaking change in `docs/releasing.md`.
