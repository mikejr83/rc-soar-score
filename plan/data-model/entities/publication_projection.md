# PublicationProjection

**Relationship to architecture-requirements:** plan/architecture-requirements/data/publication.md, plan/architecture-requirements/contest-publishing.md  
**Purpose:** An atomic, immutable snapshot of a contest's public data at a specific publish time, providing complete revision semantics for readers. One row exists per successful publish. Failed and rejected attempts are recorded as AuditEvents, not as projections.  
**Identifier:** `id` (UUIDv7)  
**Parent entity:** PublicationIdentity  
**Child entities:** None

## Relationships

- Belongs to a [PublicationIdentity](publication_identity.md) (`publication_id`). One identity has many projection revisions
- Pilots in the content are referenced only by `pilot_key`, which resolves to a [PublicationParticipant](publication_participant.md). The key is a value in the content, not a foreign key
- Records the source contest, configuration, and matrix revisions as plain numbers, not foreign keys, because the contest may be deleted while the projection remains
- The publication's `current_projection_id` points at the latest projection

## Fields/Properties

| Field                      | Type        | Required | Default | Description                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| -------------------------- | ----------- | -------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`                       | UUIDv7      | Yes      | -       | Unique identifier for this projection revision                                                                                                                                                                                                                                                                                                                                                                                              |
| `publication_id`           | UUIDv7      | Yes      | -       | FK PublicationIdentity                                                                                                                                                                                                                                                                                                                                                                                                                      |
| `projection_revision`      | Integer     | Yes      | -       | Sequential number of this projection within the publication, starting at 1                                                                                                                                                                                                                                                                                                                                                                  |
| `contest_revision`         | Integer     | Yes      | -       | Source contest revision number at publish time                                                                                                                                                                                                                                                                                                                                                                                              |
| `config_revision`          | Integer     | Yes      | -       | Source configuration revision number                                                                                                                                                                                                                                                                                                                                                                                                        |
| `matrix_revision`          | Integer     | Yes      | -       | Source matrix revision number                                                                                                                                                                                                                                                                                                                                                                                                               |
| `discipline_type`          | Enum        | Yes      | -       | Discipline of the contest (ALES, ThermalDuration, F3J, F5J, F3L, F3K, F5L)                                                                                                                                                                                                                                                                                                                                                                  |
| `discipline_rules_version` | Integer     | Yes      | -       | Version of the discipline profile used                                                                                                                                                                                                                                                                                                                                                                                                      |
| `calculation_version`      | String      | Yes      | -       | Version of the calculation engine used                                                                                                                                                                                                                                                                                                                                                                                                      |
| `contest_identity`         | JSON        | Yes      | -       | Name, start and end dates, time zone, host and location, and the publicly shown discipline name                                                                                                                                                                                                                                                                                                                                             |
| `participants`             | JSON        | No       | null    | One entry per pilot: `pilot_key` and non-identifying display data (class, number, team key). Names and other identifying details are never embedded; they live in PublicationParticipant                                                                                                                                                                                                                                                    |
| `teams`                    | JSON        | No       | null    | Team display data when teams are used: team key, name, member `pilot_key` list                                                                                                                                                                                                                                                                                                                                                              |
| `matrix_info`              | JSON        | No       | null    | Rounds, groups, lanes, and each pilot's assignments. F3K rounds also carry `task`; see [F3K tasks and attempts](#f3k-tasks-and-attempts)                                                                                                                                                                                                                                                                                                    |
| `scores`                   | JSON        | No       | null    | Round scores per pilot. Each entry carries `raw_components`: the official score's values for the discipline's published score fields (see `calculation_metadata.score_fields`), keyed by field key. A pilot who flew a round more than once has an entry for every flight; F3K entries also carry `attempts`; see [F3K tasks and attempts](#f3k-tasks-and-attempts). See also [Re-flights in the projection](#re-flights-in-the-projection) |
| `standings`                | JSON        | No       | null    | Overall scores and placing for pilots and teams after each completed round, so the site can show them as of any round                                                                                                                                                                                                                                                                                                                       |
| `calculation_metadata`     | JSON        | No       | null    | Calculation metadata and provenance needed to explain the displayed results, including `score_fields` (key, name, type, unit and precision of each published raw component)                                                                                                                                                                                                                                                                 |
| `published_at`             | timestamptz | Yes      | -       | When the projection was published                                                                                                                                                                                                                                                                                                                                                                                                           |
| `published_by`             | UUIDv7      | No       | -       | FK Account that published. Null for an anonymous publish, which is identified by the publication's `verification_email`                                                                                                                                                                                                                                                                                                                     |
| `client_mutation_id`       | String      | Yes      | -       | Idempotency key for the publish request. Unique within the publication                                                                                                                                                                                                                                                                                                                                                                      |

## Invariants and Constraints

- (`publication_id`, `projection_revision`) is unique, and the revision of a new projection is one higher than the publication's latest
- (`publication_id`, `client_mutation_id`) is unique. A retried publish returns the existing projection and creates no second one
- Each projection is an atomic, immutable snapshot created at publish time. Once created it is never modified
- Failed or stale publish attempts create no projection. They are retained as `PublicationAttempt` AuditEvents and change neither private data nor the current projection
- Readers always see either the previous complete revision or the new complete revision, never a partial update
- Content identifies pilots by `pilot_key` only. Participant email, invitation credentials, pending mutations, review details, raw private inputs, and director-only audit data are never included unless a separate requirement permits them
- `standings` holds the overall results after each completed round. While the publication's results are hidden, the service returns standings only up to `results_hidden_through_round`. The filtering is done by the service, so withheld data never reaches the client
- An automatic publish in `RoundCompletion` mode leaves out the scores of a round that is not complete and was not public before, and the standings from that round on, because each cumulative standing includes it. The draw stays. See [contest options](../contest-options.md#public-update-mode-and-synced-changes)
- Redaction of a pilot's details never changes any projection
- Projections are retained for as long as the publication is. Deleting the source contest does not delete them

## Lifecycle

- Successful publish: creates a new immutable projection and sets the publication's `current_projection_id` to it
- Failed or stale publish: no projection. An AuditEvent records the attempt with the source revision and actor
- There are no in-place updates. A change requires a new projection revision

## Privacy and Scope

- Projections are entirely public-facing data derived from the private contest
- Once the publication's visibility is `Public`, or `Unlisted` for someone with the link, its current projection is readable without an account. A `Delisted` publication's projections are not readable by the public
- `participants` and `teams` contain public display data only and exclude private fields
- Backend and publication only. Not synchronized to installations

## Audit and Synchronization

- Each publication attempt, successful or not, is recorded as a `PublicationAttempt` AuditEvent tied to `publication_id`
- A successful publish updates the parent PublicationIdentity's `published_at` (first publish only) and `current_projection_id`
- Atomicity guarantees: the projection is never partially visible to readers
- Idempotent under identical source revisions and request: republishing with no changes yields an equivalent projection and the same acknowledgement

## Re-flights in the projection

The re-flight keys are additive and optional: a projection published before they existed has none, and a reader that does not know them still reads the earlier shape. The rules are in [`reflights.md`](../../business-requirements/flight-group-management/reflights.md).

Every entry of `scores` also carries:

| Key               | Meaning                                                                                                                                                                                                                                                            |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `flight_kind`     | `original`, `re_flight` (a re-flown or drawn group), or `move_to_group` (the claimant of a move flies in a later group of the round)                                                                                                                               |
| `flight_sequence` | The flight's order within the round: the original is 1, a re-flight takes the next number                                                                                                                                                                          |
| `claimed`         | The pilot was awarded the re-flight this flight belongs to (the claimant)                                                                                                                                                                                          |
| `granted`         | This is the flight a claimed re-flight re-flies. Published as "re-flight granted": `outcome`, `raw_points`, `landing_points`, `penalty_points` and `group_score` are null and `raw_components` is empty. A granted flight that was never scored still has an entry |
| `selected`        | This flight is the pilot's round score (exactly one flight per pilot and round, none while a claimed re-flight has no score)                                                                                                                                       |
| `selection`       | Why it is or is not selected: `only`, `claimed_re_flight`, `higher_score`, `replaced_by_claim`, `awaiting_claim`, `lower_score`                                                                                                                                    |

Each flight's `group_score` is normalized in its own group. Both flights of a non-claimant are published, the original staying in its original group. `re_flight` keeps its #457 meaning (the sequence of a re-flown or drawn group whose group is final) and is null for a move.

Each `matrix_info.rounds[]` assignment carries `flight_kind`, `flight_sequence`, `claimed` and `granted` with the same meanings, and each round carries `group_order`, the group numbers of the round in the order they are listed (a re-flight group where it is flown: after the group it re-flies, after the re-flight it follows, a random draw last), and `re_flights`, one row per re-flight of the round in any state:

| Key                        | Meaning                                                                                                      |
| -------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `sequence`, `source_group` | The re-flight number for the source group, and the group it re-flies                                         |
| `type`                     | `refly_entire_group`, `random_draw` or `move_to_group`                                                       |
| `group`                    | The group it is flown in once the group is final (`ready`, `finalized`); null while `pending` or `cancelled` |
| `status`                   | `pending` (being formed or drawn), `ready` (group final, flights to fly or score), `finalized`, `cancelled`  |
| `claimants`                | Pilot keys of the pilots awarded the re-flight                                                               |

A pilot's overall round indicator is derived from the selected flight: `†` when it is `claimed`; `‡` when it is not the pilot's original flight, not `claimed`, and `selection` is `higher_score`.

## Implementation & Tests

- [`packages/soar_score_core/lib/models/publication/publication_projection.dart`](../../../packages/soar_score_core/lib/models/publication/publication_projection.dart)
- [`packages/soar_score_core/lib/repositories/publication_projection_repository.dart`](../../../packages/soar_score_core/lib/repositories/publication_projection_repository.dart)
- [`packages/soar_score_core/test/models/publication/publication_projection_test.dart`](../../../packages/soar_score_core/test/models/publication/publication_projection_test.dart)
- [`packages/soar_score_data/lib/repositories/publication_projection_repository.dart`](../../../packages/soar_score_data/lib/repositories/publication_projection_repository.dart)
- [`packages/soar_score_data/lib/schema/tables/publication_projections_table.dart`](../../../packages/soar_score_data/lib/schema/tables/publication_projections_table.dart)

## F3K tasks and attempts

The shapes are fixed (#1329); the server fills them in #1283. Both keys are additive and optional. Other disciplines do not publish them, and a reader must accept a projection without them.

Each `matrix_info.rounds[]` entry of a round with a task carries `task`. A re-flight uses the task of its round.

| Key                    | Meaning                                                                                         |
| ---------------------- | ----------------------------------------------------------------------------------------------- |
| `code`                 | The task code, such as `B7`                                                                     |
| `name`                 | The English name, such as `B: Last two flights`                                                 |
| `letter`, `variant`    | The task letter, and the number in the code or null. They pick the description                  |
| `working_time_seconds` | Null for Task C, where every launch has its own window                                          |
| `attempt_count`        | How many attempts a score may hold                                                              |
| `attempt_max_seconds`  | The most each attempt can score, by position; null for poker. Task H applies them longest first |
| `launches`             | Group launches in Task C; null for every other task                                             |

Every entry of `scores` in such a round carries `attempts`, a list of `attempt_count` entries in entry order. A `granted` flight has an empty list.

| Key       | Meaning                                                                               |
| --------- | ------------------------------------------------------------------------------------- |
| `number`  | The attempt's position, from 1                                                        |
| `entered` | The time entered, in seconds. 0 is an attempt that scored zero; null was not flown    |
| `counted` | What counts: `entered` up to the maximum for the attempt; null when `entered` is null |

In poker each entry is a credited time, so `counted` equals `entered`, and null is a target not met. `raw_points` is the score's authority: the limit of the working time less one second for each scoring attempt can make it lower than the sum of `counted`. No zero reason is stored or published.

`raw_components` keeps the entered values under `attempt_1_time` to `attempt_5_time`, as for every published score field. A reader that has `attempts` shows those instead.

A sample F3K publication is in [`fake-f3k-publication.ts`](../../../apps/soar_score_web/src/lib/results/__fixtures__/fake-f3k-publication.ts).
