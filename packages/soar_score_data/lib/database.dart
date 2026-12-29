import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:soar_score_core/soar_score_core.dart' show SyncScopeKey;
import 'package:soar_score_data/postgres_config.dart';

import 'contests_table.dart';
import 'migrate.dart';
import 'sync/current_attempt_pointer.dart';
import 'sync/table_mapper.dart' show sortableTimestamp;
import 'schema/custom_indexes.dart';
import 'schema/database_profile.dart';
import 'schema/enum_values.dart';
import 'schema/schema_v8_upgrade.dart';
import 'schema/tables/audit_events_table.dart';
import 'schema/tables/conflict_records_table.dart';
import 'schema/tables/contest_configuration_presets_table.dart';
import 'schema/tables/contest_configuration_revisions_table.dart';
import 'schema/tables/contest_model_links_table.dart';
import 'schema/tables/contest_participations_table.dart';
import 'schema/tables/discipline_config_fields_table.dart';
import 'schema/tables/discipline_formulas_table.dart';
import 'schema/tables/discipline_profiles_table.dart';
import 'schema/tables/discipline_rules_table.dart';
import 'schema/tables/discipline_score_fields_table.dart';
import 'schema/tables/discipline_validations_table.dart';
import 'schema/tables/import_provenance_table.dart';
import 'schema/tables/pilot_import_links_table.dart';
import 'schema/tables/landing_results_table.dart';
import 'schema/tables/landing_tables_table.dart';
import 'schema/tables/local_account_table.dart';
import 'schema/tables/local_sync_positions_table.dart';
import 'schema/tables/model_catalogs_table.dart';
import 'schema/tables/accounts_table.dart';
import 'schema/tables/account_aliases_table.dart';
import 'schema/tables/account_identities_table.dart';
import 'schema/tables/account_public_profiles_table.dart';
import 'schema/tables/participant_account_links_table.dart';
import 'schema/tables/participant_directory_entries_table.dart';
import 'schema/tables/installations_table.dart';
import 'schema/tables/installation_activations_table.dart';
import 'schema/tables/sync_cursors_table.dart';
import 'schema/tables/publication_identities_table.dart';
import 'schema/tables/publication_projections_table.dart';
import 'schema/tables/publication_participants_table.dart';
import 'schema/tables/delist_requests_table.dart';
import 'schema/tables/invitations_table.dart';
import 'schema/tables/publication_pending_updates_table.dart';
import 'schema/tables/request_throttles_table.dart';
import 'schema/tables/matrix_revisions_table.dart';
import 'schema/tables/rounds_table.dart';
import 'schema/tables/round_groups_table.dart';
import 'schema/tables/re_flights_table.dart';
import 'schema/tables/matrix_assignments_table.dart';
import 'schema/tables/re_flight_participants_table.dart';
import 'schema/tables/score_placeholders_table.dart';
import 'schema/tables/score_attempts_table.dart';
import 'schema/tables/official_scores_table.dart';
import 'schema/tables/review_requests_table.dart';
import 'schema/tables/flight_results_table.dart';
import 'schema/tables/participation_standings_table.dart';
import 'schema/tables/team_standings_table.dart';
import 'schema/tables/mutation_records_table.dart';
import 'schema/tables/participant_profiles_table.dart';
import 'schema/tables/roles_table.dart';
import 'schema/tables/team_memberships_table.dart';
import 'schema/tables/teams_table.dart';
import 'schema/tables/tombstones_table.dart';
import 'schema/table_groups.dart';
import 'timing/statement_timing_interceptor.dart';

part 'database.g.dart';

/// Contests database.
///
/// Opens a file-backed or in-memory SQLite database via `package:drift`'s
/// native `dart:ffi` executor and runs the versioned schema migrations. The
/// [profile] decides which table groups are created.
@DriftDatabase(
  tables: [
    Contests,
    LandingTables,
    LandingResults,
    DisciplineProfiles,
    DisciplineConfigFields,
    DisciplineScoreFields,
    DisciplineValidations,
    DisciplineFormulas,
    DisciplineRules,
    ContestConfigurationPresets,
    ContestConfigurationRevisions,
    ParticipantProfiles,
    Roles,
    ContestParticipations,
    Teams,
    TeamMemberships,
    ModelCatalogs,
    ContestModelLinks,
    ImportProvenances,
    PilotImportLinks,
    Accounts,
    AccountAliases,
    AccountIdentities,
    AccountPublicProfiles,
    ParticipantAccountLinks,
    ParticipantDirectoryEntries,
    Installations,
    InstallationActivations,
    SyncCursors,
    PublicationIdentities,
    PublicationProjections,
    PublicationParticipants,
    DelistRequests,
    RequestThrottles,
    PublicationPendingUpdates,
    Invitations,
    MatrixRevisions,
    Rounds,
    RoundGroups,
    ReFlights,
    MatrixAssignments,
    ReFlightParticipants,
    ScorePlaceholders,
    ScoreAttempts,
    OfficialScores,
    ReviewRequests,
    FlightResults,
    ParticipationStandings,
    TeamStandings,
    MutationRecords,
    ConflictRecords,
    Tombstones,
    AuditEvents,
    LocalSyncPositions,
    LocalAccount,
  ],
)
class SoarScoreDatabase extends _$SoarScoreDatabase {
  /// Opens the database against [executor], creating the groups of [profile].
  SoarScoreDatabase(QueryExecutor executor, {required this.profile})
    : super(executor);

  final DatabaseProfile profile;

  final _localChanges = StreamController<SyncScopeKey>.broadcast();

  /// The scope of every local write once it has committed.
  ///
  /// The sync scheduler listens here to push soon after a change. A write made
  /// by applying a replicated change is not announced.
  Stream<SyncScopeKey> get localChanges => _localChanges.stream;

  /// Called by the unit of work after a commit.
  void announceLocalChange(SyncScopeKey scope) {
    if (!_localChanges.isClosed) _localChanges.add(scope);
  }

  @override
  Future<void> close() async {
    await _localChanges.close();
    await super.close();
  }

  /// The tables this database creates.
  List<TableInfo<Table, Object?>> get profileTables =>
      tablesFor(profile, allTables);

  /// The schema version this build creates and upgrades to.
  static const int currentSchemaVersion = 9;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // One transaction: each DDL statement would otherwise commit and sync to
    // disk by itself (about 120 times on a first run). Upgrades already run
    // in one.
    onCreate: (m) => transaction(() => createCurrentSchema(m, profileTables)),
    beforeOpen: (details) async {
      // SQLite ignores foreign keys unless asked; PostgreSQL always checks.
      if (executor.dialect == SqlDialect.sqlite) {
        await customStatement('PRAGMA foreign_keys = ON');
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 1 || to != 9 || from >= to) {
        throw UnsupportedError(
          'Schema upgrade from $from to $to is not supported.',
        );
      }
      if (from == 1) await _upgradeVersion1To2(m);
      if (from <= 2) await _upgradeVersion2To3();
      if (from <= 3) await _upgradeVersion3To4();
      if (from <= 4) await _upgradeVersion4To5();
      if (from <= 5) await _upgradeVersion5To6(m);
      if (from <= 6) await _upgradeVersion6To7();
      if (from <= 7) await upgradeVersion7To8(this);
      // Version 8 to 9 (F3K, #1275) changes no table: `F3K` was always an
      // accepted discipline type. The version alone keeps an app that cannot
      // score F3K from receiving or importing it, through the sync floor and
      // the contest file check.
    },
  );

  /// Version 1 to 2, as released in 0.1.0-alpha.7. Frozen: a shipped
  /// version's step is never edited; later changes go in the next step.
  Future<void> _upgradeVersion1To2(Migrator m) async {
    // Rebuilding official_scores on SQLite drops a table other tables point
    // at. Foreign keys cannot be switched off inside a transaction, so do
    // it before one (they are already off while Drift upgrades, but do not
    // rely on that) and restore them afterwards.
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final keysWereOn =
        sqlite &&
        (await customSelect(
          'PRAGMA foreign_keys',
        ).getSingle()).read<bool>('foreign_keys');
    if (keysWereOn) await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _upgradeFromVersion1(m);
      if (sqlite) {
        final broken = await customSelect('PRAGMA foreign_key_check').get();
        if (broken.isNotEmpty) {
          throw StateError(
            'The upgrade left ${broken.length} broken foreign keys.',
          );
        }
      }
    } finally {
      if (keysWereOn) await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  /// Version 3 to 4 rebuilds two `matrix_assignments` indexes from
  /// [customIndexes]; safe to repeat:
  /// - the live-participation index covers flight sequence 1 only, so a
  ///   discarded flight's re-flight can sit beside the original;
  /// - the live-lane index leaves out `Reflight` rows, so a cancelled
  ///   re-flight gives its lanes back while its rows stay.
  Future<void> _upgradeVersion3To4() => transaction(() async {
    final lookup = executor.dialect == SqlDialect.sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'matrix_assignments'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'matrix_assignments'";
    if ((await customSelect(lookup).get()).isEmpty) return;
    const rebuilt = [
      'matrix_assignments_live_lane',
      'matrix_assignments_live_participation',
    ];
    for (final name in rebuilt) {
      await customStatement('DROP INDEX IF EXISTS $name');
    }
    for (final sql in customIndexes['matrix_assignments']!) {
      if (rebuilt.any((name) => sql.contains('INDEX $name '))) {
        await customStatement(sql);
      }
    }
  });

  /// Version 4 to 5 (director view of submissions, #1128): adds
  /// `conflict_records.acknowledged_at` and `acknowledged_by`, null for every
  /// existing record (nothing was reviewed yet). One transaction; idempotent.
  Future<void> _upgradeVersion4To5() => transaction(() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final table = sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'conflict_records'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'conflict_records'";
    if ((await customSelect(table).get()).isEmpty) return;
    for (final column in ['acknowledged_at', 'acknowledged_by']) {
      final has = sqlite
          ? await customSelect(
              "SELECT 1 AS x FROM pragma_table_info('conflict_records') WHERE name = '$column'",
            ).get()
          : await customSelect(
              "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'conflict_records' AND column_name = '$column'",
            ).get();
      if (has.isNotEmpty) continue;
      await customStatement(
        'ALTER TABLE conflict_records ADD COLUMN $column TEXT NULL',
      );
    }
  });

  /// Version 5 to 6 (score review requests, #1170): adds
  /// `review_requests.requester_kind` (`Account` for every existing row),
  /// `invitation_id` and `client_mutation_id` (null for existing rows), and
  /// the unique retry-key index. On the server profile it also creates
  /// `publication_pending_updates` (#1187), the service-only markers of
  /// public updates that failed. One transaction; idempotent.
  Future<void> _upgradeVersion5To6(Migrator m) => transaction(() async {
    if (profileTables.contains(publicationPendingUpdates)) {
      await m.createTable(publicationPendingUpdates);
    }
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final table = sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'review_requests'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'review_requests'";
    if ((await customSelect(table).get()).isEmpty) return;
    final columns = {
      'requester_kind':
          "TEXT NOT NULL DEFAULT 'Account' CHECK (requester_kind IN "
          "(${reviewRequesterKindValues.map((v) => "'$v'").join(', ')}))",
      'invitation_id': "TEXT NULL CHECK ((requester_kind = 'Account') = (invitation_id IS NULL))",
      'client_mutation_id': 'TEXT NULL',
    };
    for (final MapEntry(key: column, value: definition) in columns.entries) {
      final has = sqlite
          ? await customSelect(
              "SELECT 1 AS x FROM pragma_table_info('review_requests') WHERE name = '$column'",
            ).get()
          : await customSelect(
              "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'review_requests' AND column_name = '$column'",
            ).get();
      if (has.isNotEmpty) continue;
      await customStatement(
        'ALTER TABLE review_requests ADD COLUMN $column $definition',
      );
    }
    for (final sql in customIndexes['review_requests']!) {
      if (sql.contains('review_requests_client_mutation')) {
        await customStatement(sql);
      }
    }
  });

  /// Version 6 to 7 (dismissed sync refusals, #499): adds
  /// `mutation_records.acknowledged_at`, null for every existing record, and
  /// the partial index `mutation_records_entity_accepted` that the refusal
  /// status query probes. One transaction; idempotent.
  Future<void> _upgradeVersion6To7() => transaction(() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final table = sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'mutation_records'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'mutation_records'";
    if ((await customSelect(table).get()).isEmpty) return;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('mutation_records') WHERE name = 'acknowledged_at'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'mutation_records' AND column_name = 'acknowledged_at'",
          ).get();
    if (has.isEmpty) {
      await customStatement(
        'ALTER TABLE mutation_records ADD COLUMN acknowledged_at TEXT NULL',
      );
    }
    for (final sql in customIndexes['mutation_records']!) {
      if (sql.contains('mutation_records_entity_accepted')) {
        await customStatement(sql);
      }
    }
  });

  /// Version 2 to 3 (participant accounts, #545): `accounts.profile_refreshed_at`
  /// and the participant-link indexes. One transaction; both steps are
  /// idempotent.
  Future<void> _upgradeVersion2To3() async {
    await transaction(() async {
      await _addProfileRefreshedAt();
      await _addParticipantLinkIndexes();
    });
  }

  Future<void> _upgradeFromVersion1(Migrator m) async {
    {
      await transaction(() async {
        final tableLookup = executor.dialect == SqlDialect.sqlite
            ? "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'pilot_import_links'"
            : "SELECT table_name AS name FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'pilot_import_links'";
        if ((await customSelect(tableLookup).get()).isNotEmpty) {
          if (!await _compatiblePilotImportLinks()) {
            throw StateError(
              'Version 1 database contains an incompatible pilot_import_links '
              'table. No data was changed.',
            );
          }
        } else {
          await m.createTable(pilotImportLinks);
        }
        await _addCurrentAttemptId();
        await _addReviewClosure();
        await _addSelectionOrigin(m);
        await _addUploadOpen();
        await _addAggregateId();
        await _normalizeClientTimes();
        // Service-only counters (version 2); IF NOT EXISTS.
        if (profileTables.contains(requestThrottles)) {
          await m.createTable(requestThrottles);
        }
      });
    }
  }

  /// Adds `score_placeholders.current_attempt_id` (version 2) and
  /// fills it: the attempt behind the current official score, else the
  /// latest accepted attempt of the slot.
  Future<void> _addCurrentAttemptId() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('score_placeholders') WHERE name = 'current_attempt_id'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'score_placeholders' AND column_name = 'current_attempt_id'",
          ).get();
    if (has.isNotEmpty) return;
    await customStatement(
      'ALTER TABLE score_placeholders ADD COLUMN current_attempt_id TEXT',
    );
    await fillCurrentAttemptIds(this);
  }

  /// Adds `score_placeholders.review_closed_score_revision` (unreleased
  /// version 2): null for every existing slot, so no review was closed by a
  /// separate decision.
  Future<void> _addReviewClosure() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('score_placeholders') WHERE name = 'review_closed_score_revision'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'score_placeholders' AND column_name = 'review_closed_score_revision'",
          ).get();
    if (has.isNotEmpty) return;
    await customStatement(
      'ALTER TABLE score_placeholders ADD COLUMN review_closed_score_revision '
      '${sqlite ? 'INTEGER' : 'bigint'} NULL',
    );
  }

  /// Gives `official_scores` its selection origin and lets `set_by` be null
  /// (version 2). Every existing version was selected by a
  /// director, so each reads `Manual`.
  Future<void> _addSelectionOrigin(Migrator m) async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('official_scores') WHERE name = 'selection_origin'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'official_scores' AND column_name = 'selection_origin'",
          ).get();
    if (has.isNotEmpty) return;
    if (sqlite) {
      // SQLite cannot drop NOT NULL or add a CHECK in place: rebuild the
      // table from its current definition, keeping every row.
      await m.alterTable(
        TableMigration(
          officialScores,
          newColumns: [officialScores.selectionOrigin],
          columnTransformer: {
            officialScores.selectionOrigin: const Constant('Manual'),
          },
        ),
      );
      return;
    }
    await customStatement(
      'ALTER TABLE official_scores ALTER COLUMN set_by DROP NOT NULL',
    );
    await customStatement(
      "ALTER TABLE official_scores ADD COLUMN selection_origin text NOT NULL DEFAULT 'Manual' "
      "CHECK (selection_origin IN ('Manual', 'Automatic', 'ReviewDecision'))",
    );
    await customStatement(
      'ALTER TABLE official_scores ADD CONSTRAINT official_scores_origin_actor '
      "CHECK ((selection_origin = 'Automatic') = (set_by IS NULL))",
    );
  }

  /// Adds `mutation_records.aggregate_id` (version 2): null for
  /// every existing record, which is a plain change.
  Future<void> _addAggregateId() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('mutation_records') WHERE name = 'aggregate_id'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'mutation_records' AND column_name = 'aggregate_id'",
          ).get();
    if (has.isNotEmpty) return;
    await customStatement(
      'ALTER TABLE mutation_records ADD COLUMN aggregate_id TEXT',
    );
  }

  /// Adds `accounts.profile_refreshed_at` (version 3): null for
  /// every existing account, so the first request refreshes it. Only the
  /// server profile has the table.
  Future<void> _addProfileRefreshedAt() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final table = sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'accounts'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'accounts'";
    if ((await customSelect(table).get()).isEmpty) return;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('accounts') WHERE name = 'profile_refreshed_at'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'accounts' AND column_name = 'profile_refreshed_at'",
          ).get();
    if (has.isNotEmpty) return;
    await customStatement(
      'ALTER TABLE accounts ADD COLUMN profile_refreshed_at TEXT',
    );
  }

  /// Creates the indexes of the participant account links and of profile
  /// emails (version 3, #545); IF NOT EXISTS. A table the profile
  /// does not have is skipped.
  Future<void> _addParticipantLinkIndexes() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    for (final table in [
      'participant_account_links',
      'participant_profiles',
      'contest_participations',
      'participant_directory_entries',
      'invitations',
      'score_attempts',
      'review_requests',
      'audit_events',
      'mutation_records',
    ]) {
      final lookup = sqlite
          ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = '$table'"
          : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = '$table'";
      if ((await customSelect(lookup).get()).isEmpty) continue;
      for (final sql in customIndexes[table] ?? const <String>[]) {
        if (sql.startsWith('CREATE INDEX IF NOT EXISTS')) {
          await customStatement(sql);
        }
      }
    }
  }

  /// Rewrites `mutation_records.client_time` with a six-digit fraction, the
  /// form new rows are written in, so that text order is time order. Rows
  /// written before kept Dart's three or six digits, and within one
  /// millisecond `...16.584Z` sorts after `...16.584005Z`. Safe to repeat.
  Future<void> _normalizeClientTimes() async {
    final rows = await customSelect(
      'SELECT id, client_time FROM mutation_records',
    ).get();
    for (final row in rows) {
      final id = row.read<String>('id');
      final time = row.read<String>('client_time');
      final fixed = sortableTimestamp(time);
      if (fixed == time) continue;
      await customStatement(
        "UPDATE mutation_records SET client_time = '$fixed' WHERE id = '$id'",
      );
    }
  }

  /// Adds `installation_activations.upload_open` (version 2): false
  /// for every existing activation, so no first upload is open after the
  /// upgrade.
  Future<void> _addUploadOpen() async {
    final sqlite = executor.dialect == SqlDialect.sqlite;
    // Only the server profile has the table.
    final table = sqlite
        ? "SELECT 1 AS x FROM sqlite_master WHERE type = 'table' AND name = 'installation_activations'"
        : "SELECT 1 AS x FROM information_schema.tables WHERE table_schema = current_schema() AND table_name = 'installation_activations'";
    if ((await customSelect(table).get()).isEmpty) return;
    final has = sqlite
        ? await customSelect(
            "SELECT 1 AS x FROM pragma_table_info('installation_activations') WHERE name = 'upload_open'",
          ).get()
        : await customSelect(
            "SELECT 1 AS x FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'installation_activations' AND column_name = 'upload_open'",
          ).get();
    if (has.isNotEmpty) return;
    await customStatement(
      sqlite
          ? 'ALTER TABLE installation_activations ADD COLUMN upload_open INTEGER NOT NULL DEFAULT 0 CHECK ("upload_open" IN (0, 1))'
          : 'ALTER TABLE installation_activations ADD COLUMN upload_open boolean NOT NULL DEFAULT false',
    );
  }

  /// Recognizes the alpha version of the table without changing its rows.
  Future<bool> _compatiblePilotImportLinks() async {
    const expected = <String, String>{
      'id': 'text',
      'owner_account_id': 'text',
      'source_system': 'text',
      'source_pilot_no': 'integer',
      'participant_profile_id': 'text',
      'source_values': 'text',
      'created_at': 'text',
      'updated_at': 'text',
      'revision': 'integer',
    };
    final sqlite = executor.dialect == SqlDialect.sqlite;
    final columns = await customSelect(
      sqlite ? 'PRAGMA table_info("pilot_import_links")' : "SELECT column_name AS name, data_type AS type, is_nullable, column_default AS dflt_value FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'pilot_import_links'",
    ).get();
    if (columns.length != expected.length) return false;
    for (final row in columns) {
      final name = row.read<String>('name');
      final expectedType = expected[name];
      final actualType = row.read<String>('type').toLowerCase();
      final requiredType = expectedType == 'integer' && !sqlite
          ? 'bigint'
          : expectedType;
      if (requiredType == null || requiredType != actualType) {
        return false;
      }
      if (sqlite
          ? row.read<int>('notnull') != 1
          : row.read<String>('is_nullable') != 'NO') {
        return false;
      }
      if (name == 'revision' &&
          !RegExp(r'\b0\b').hasMatch('${row.data['dflt_value']}')) {
        return false;
      }
    }
    final uniqueSets = <String>[];
    if (sqlite) {
      final primary = columns.where((row) => row.read<int>('pk') > 0).toList();
      if (primary.length != 1 || primary.single.read<String>('name') != 'id') {
        return false;
      }
      final indexes = await customSelect(
        'PRAGMA index_list("pilot_import_links")',
      ).get();
      for (final index in indexes.where(
        (row) => row.read<int>('unique') == 1 && row.read<int>('partial') == 0,
      )) {
        final name = index.read<String>('name');
        final safe = name.replaceAll('"', '""');
        final parts = await customSelect('PRAGMA index_info("$safe")').get();
        uniqueSets.add(parts.map((row) => row.read<String>('name')).join(','));
      }
    } else {
      final constraints = await customSelect(
        "SELECT tc.constraint_name, tc.constraint_type, kcu.column_name FROM information_schema.table_constraints tc JOIN information_schema.key_column_usage kcu ON tc.constraint_name = kcu.constraint_name AND tc.constraint_schema = kcu.constraint_schema AND tc.table_name = kcu.table_name WHERE tc.table_schema = current_schema() AND tc.table_name = 'pilot_import_links' AND tc.constraint_type IN ('PRIMARY KEY', 'UNIQUE') ORDER BY tc.constraint_name, kcu.ordinal_position",
      ).get();
      final groups = <String, List<String>>{};
      final types = <String, String>{};
      for (final row in constraints) {
        final name = row.read<String>('constraint_name');
        (groups[name] ??= []).add(row.read<String>('column_name'));
        types[name] = row.read<String>('constraint_type');
      }
      if (!groups.entries.any(
        (e) => types[e.key] == 'PRIMARY KEY' && e.value.join(',') == 'id',
      )) {
        return false;
      }
      uniqueSets.addAll(
        groups.entries
            .where((e) => types[e.key] == 'UNIQUE')
            .map((e) => e.value.join(',')),
      );
    }
    return uniqueSets.contains(
      'owner_account_id,source_system,source_pilot_no',
    );
  }
}

/// Opens the local SQLite database at [dbFilePath].
///
/// SQLite runs on a background isolate, so the SQL and row decoding of a
/// large write (an import, a sync pull or push) never stall the UI isolate.
/// Pass `inBackground: false` to run it on the calling isolate.
SoarScoreDatabase createLocalDatabase(
  File dbFilePath, {
  bool inBackground = true,
  QueryInterceptor? interceptor,
}) {
  final native = inBackground
      ? NativeDatabase.createInBackground(dbFilePath, enableMigrations: true)
      : NativeDatabase(dbFilePath, enableMigrations: true);
  final executor = interceptor == null
      ? native
      : native.interceptWith(interceptor);
  return SoarScoreDatabase(executor, profile: DatabaseProfile.native);
}

SoarScoreDatabase createInMemoryDatabase() {
  final executor = NativeDatabase.memory();
  return SoarScoreDatabase(executor, profile: DatabaseProfile.native);
}

/// Opens the PostgreSQL database for [config].
///
/// With [logStatementDurations] every statement's duration is logged by a
/// [StatementTimingInterceptor] (SQL text and argument count only, never
/// values).
SoarScoreDatabase createPostgresDatabase(
  PostgresConfig config, {
  bool logStatementDurations = false,
}) {
  final pg = config.toPgDatabase();
  return SoarScoreDatabase(
    logStatementDurations ? pg.interceptWith(StatementTimingInterceptor()) : pg,
    profile: DatabaseProfile.server,
  );
}
