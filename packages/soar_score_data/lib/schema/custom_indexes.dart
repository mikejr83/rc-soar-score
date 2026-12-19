/// Indexes (mostly unique) that a table definition cannot express: they use an
/// expression (`lower(...)`, `COALESCE(...)`) or a `WHERE` clause. Plain SQL
/// that SQLite and PostgreSQL both accept, kept here so there is one place to
/// read and test them. The migration runs them after the table is created.
const customIndexes = <String, List<String>>{
  'publication_identities': [
    // The public listing filters on visibility and orders by contest start.
    'CREATE INDEX publication_identities_listing ON publication_identities '
        '(visibility, contest_starts_at DESC)',
  ],
  'accounts': [
    // Exactly one account stands in for erased users.
    "CREATE UNIQUE INDEX accounts_one_deleted ON accounts (kind) WHERE kind = 'deleted'",
  ],
  'participant_account_links': [
    // A profile has at most one confirmed link at a time.
    'CREATE UNIQUE INDEX participant_account_links_one_confirmed ON '
        'participant_account_links (participant_profile_id) '
        "WHERE status = 'Confirmed'",
    // "Which profiles is this account linked to", on every list read of the
    // pilot's contests. (profile, account) is unique, which serves the other
    // direction, but not this one.
    'CREATE INDEX IF NOT EXISTS participant_account_links_account ON '
        'participant_account_links (account_id)',
  ],
  'participant_profiles': [
    // "Is this you?" looks a verified account email up across every
    // director's profiles, ignoring case. Profile emails are stored as typed
    // on some paths (an import, an older client), so the index is on the
    // lowercase value, and so is the lookup.
    'CREATE INDEX IF NOT EXISTS participant_profiles_lower_email ON '
        'participant_profiles (lower(email))',
  ],
  'installation_activations': [
    // The first release has one administrator installation per contest.
    'CREATE UNIQUE INDEX installation_activations_one_open ON '
        'installation_activations (contest_id) WHERE ended_at IS NULL',
  ],
  'delist_requests': [
    // At most one pending request per publication.
    'CREATE UNIQUE INDEX delist_requests_one_pending ON delist_requests '
        "(publication_id) WHERE state = 'pending'",
  ],
  'invitations': [
    // At most one active invitation per participation.
    'CREATE UNIQUE INDEX invitations_one_active ON invitations '
        "(contest_participation_id) WHERE state = 'Active'",
    // A claim re-points the invitations a guest opened (UPDATE ... WHERE
    // redeemed_by_account_id = guest), and an unlink releases the ones an
    // account holds, both while the link row is locked.
    'CREATE INDEX IF NOT EXISTS invitations_redeemed_by ON invitations '
        '(redeemed_by_account_id)',
  ],
  'contest_participations': [
    // "Which contests is this profile in": the pilot's contests and history,
    // the invitations of a profile and the unlink all start from a profile.
    'CREATE INDEX IF NOT EXISTS contest_participations_profile ON '
        'contest_participations (participant_profile_id)',
  ],
  'participant_directory_entries': [
    // A director's lookup by an exact FAI number or national ID.
    'CREATE INDEX IF NOT EXISTS participant_directory_entries_fai_number ON '
        'participant_directory_entries (fai_number)',
    'CREATE INDEX IF NOT EXISTS participant_directory_entries_national_org_id '
        'ON participant_directory_entries (national_org_id)',
  ],
  'audit_events': [
    // A claim re-points the guest's audit events (UPDATE ... WHERE actor_id).
    'CREATE INDEX IF NOT EXISTS audit_events_actor ON audit_events (actor_id)',
  ],
  'mutation_records': [
    // A claim re-points the guest's mutation records (UPDATE ... WHERE
    // actor_id).
    'CREATE INDEX IF NOT EXISTS mutation_records_actor ON '
        'mutation_records (actor_id)',
    // "Was this entity changed again, and accepted, after a refused change?"
    // answers a refusal's status on the sync page (#499): one probe per
    // refusal instead of a scan of the whole history. Only accepted records
    // are indexed, which keeps it small beside the refused and pending ones.
    'CREATE INDEX IF NOT EXISTS mutation_records_entity_accepted ON '
        'mutation_records (entity_type, entity_id, client_time, id) '
        "WHERE outcome = 'Accepted'",
  ],
  'matrix_revisions': [
    // At most one finalized revision extends any given revision; the first
    // revision has no predecessor, so a missing one counts as one value.
    'CREATE UNIQUE INDEX matrix_revisions_one_finalized_successor ON '
        "matrix_revisions (contest_id, COALESCE(previous_revision_id, '')) "
        'WHERE finalized_at IS NOT NULL',
  ],
  'rounds': [
    // A round ordinal is taken once among rounds that are still in play.
    'CREATE UNIQUE INDEX rounds_live_ordinal ON rounds (contest_id, ordinal) '
        "WHERE superseded_by_round_id IS NULL AND status <> 'Cancelled'",
    // The live ordinal index above is partial, so it cannot serve a plain
    // "rounds of this contest" read.
    'CREATE INDEX IF NOT EXISTS rounds_contest ON rounds (contest_id)',
  ],
  'matrix_assignments': [
    // A lane holds one pilot per group, among assignments not moved away.
    // A re-flight's flights are left out: a cancelled re-flight keeps its
    // rows but gives its lanes back, which an index cannot see (the status is
    // on another table). The re-flight service checks those lanes itself,
    // inside the contest gate.
    'CREATE UNIQUE INDEX matrix_assignments_live_lane ON matrix_assignments '
        '(scheduled_round_id, "group", lane) '
        'WHERE lane IS NOT NULL AND superseded_by_assignment_id IS NULL '
        "AND assignment_type <> 'Reflight'",
    // A pilot flies a credited round once through the matrix.
    'CREATE UNIQUE INDEX matrix_assignments_live_participation ON '
        'matrix_assignments (contest_participation_id, credited_round_id) '
        "WHERE superseded_by_assignment_id IS NULL AND flight_sequence = 1 AND assignment_type IN "
        "('Original', 'Moved', 'LateAdd')",
    // The lane index above is partial (lane IS NOT NULL); reading a round's
    // assignments needs a plain one.
    'CREATE INDEX IF NOT EXISTS matrix_assignments_scheduled_round ON '
        'matrix_assignments (scheduled_round_id)',
  ],
  'score_placeholders': [
    // Results, scores and report reads filter on these two columns.
    'CREATE INDEX IF NOT EXISTS score_placeholders_contest ON '
        'score_placeholders (contest_id)',
    'CREATE INDEX IF NOT EXISTS score_placeholders_participation ON '
        'score_placeholders (contest_participation_id)',
  ],
  'score_attempts': [
    'CREATE INDEX IF NOT EXISTS score_attempts_placeholder ON '
        'score_attempts (score_placeholder_id)',
    // A claim re-points the guest's attempts (UPDATE ... WHERE actor_id).
    'CREATE INDEX IF NOT EXISTS score_attempts_actor ON '
        'score_attempts (actor_id)',
  ],
  'flight_results': [
    'CREATE INDEX IF NOT EXISTS flight_results_contest_round ON '
        'flight_results (contest_id, credited_round_id)',
  ],
  'participation_standings': [
    'CREATE INDEX IF NOT EXISTS participation_standings_contest_round ON '
        'participation_standings (contest_id, as_of_round)',
  ],
  'review_requests': [
    // One open review request per score.
    'CREATE UNIQUE INDEX review_requests_one_open ON review_requests '
        "(score_placeholder_id) WHERE state IN ('Submitted', 'UnderReview')",
    // A claim re-points the guest's review requests (UPDATE ... WHERE
    // requester_id).
    'CREATE INDEX IF NOT EXISTS review_requests_requester ON '
        'review_requests (requester_id)',
    // A retry carries the same key (v6); legacy rows have none.
    'CREATE UNIQUE INDEX IF NOT EXISTS review_requests_client_mutation ON '
        'review_requests (contest_id, client_mutation_id) '
        'WHERE client_mutation_id IS NOT NULL',
  ],
  'roles': [
    // System roles (no owner) share one namespace, so a missing owner counts
    // as one value.
    'CREATE UNIQUE INDEX roles_owner_display_name ON roles '
        "(COALESCE(owner_account_id, ''), lower(display_name))",
    // Exactly one role is the Pilot role.
    "CREATE UNIQUE INDEX roles_one_pilot ON roles (type) WHERE type = 'Pilot'",
  ],
  'contest_configuration_presets': [
    'CREATE UNIQUE INDEX contest_configuration_presets_owner_name ON '
        'contest_configuration_presets (owner_account_id, lower(name))',
  ],
  'model_catalogs': [
    // Entries without a manufacturer are unique by name within a profile.
    'CREATE UNIQUE INDEX model_catalogs_profile_name_manufacturer ON '
        'model_catalogs (participant_profile_id, lower(name), '
        "lower(COALESCE(manufacturer, '')))",
  ],
  'import_provenance': [
    // A contest or participation is stamped once.
    'CREATE UNIQUE INDEX import_provenance_one_per_entity ON '
        'import_provenance (stamped_entity_type, stamped_entity_id) '
        "WHERE stamped_entity_type <> 'ParticipantProfile'",
    // A profile is stamped once per import operation.
    'CREATE UNIQUE INDEX import_provenance_one_per_operation ON '
        'import_provenance (stamped_entity_id, import_operation_id)',
  ],
  'discipline_formulas': [
    // Only one formula per profile version is the primary one.
    'CREATE UNIQUE INDEX discipline_formulas_one_primary ON '
        'discipline_formulas (discipline_profile_id) WHERE is_primary',
  ],
};
