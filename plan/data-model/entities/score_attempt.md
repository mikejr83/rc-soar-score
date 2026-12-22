# ScoreAttempt

**Relationship to architecture-requirements:** plan/architecture-requirements/data/scores-and-results.md  
**Purpose:** Immutable canonical raw submission of score data for a pilot's score placeholder.  
**Identifier:** `id` (UUIDv7)  
**Parent entity:** ScorePlaceholder  
**Child entities:** None

## Relationships

- Belongs to ScorePlaceholder
- Belongs to Contest (denormalized `contest_id` for sync scoping and authorization)
- References the ContestConfigurationRevision and MatrixRevision the client held when the entry was accepted
- Optionally references the Invitation under which the entry was submitted
- Captures original submission, every review proposal, superseded attempts, and current official set distinctly
- A director correction creates a new authorized official revision that never overwrites source history

## Fields/Properties

| Field                  | Type      | Required     | Default | Description                                                                                                                                                              |
| ---------------------- | --------- | ------------ | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `id`                   | UUIDv7    | Yes          | -       | Stable identity                                                                                                                                                          |
| `contest_id`           | UUIDv7    | Yes          | -       | FK Contest (denormalized; must match the placeholder's contest)                                                                                                          |
| `score_placeholder_id` | UUIDv7    | Yes          | -       | FK ScorePlaceholder                                                                                                                                                      |
| `config_revision_id`   | UUIDv7    | Yes          | -       | FK ContestConfigurationRevision the client held when the entry was accepted ("entered under"). Informational: calculation always uses the current configuration revision |
| `matrix_revision_id`   | UUIDv7    | Yes          | -       | FK MatrixRevision the client held when the entry was accepted                                                                                                            |
| `raw_components`       | JSON      | Yes          | -       | Raw submitted components preserving original units                                                                                                                       |
| `actor_id`             | UUIDv7    | Yes          | -       | FK; identifies person/authority who submitted                                                                                                                            |
| `authority`            | enum      | Yes          | -       | `Director`, `Participant`, `Helper`, `System`, or `Administrator`. A local operator acts as `Director`                                                                   |
| `invitation_id`        | UUIDv7    | No           | -       | FK Invitation under which the entry was submitted                                                                                                                        |
| `source_device`        | string    | No           | -       | Device/browser used                                                                                                                                                      |
| `client_mutation_id`   | string    | Yes (unique) | -       | Client-side dedup key                                                                                                                                                    |
| `base_score_revision`  | int       | Yes          | -       | Score revision this attempt was based on                                                                                                                                 |
| `accepted_at`          | timestamp | Yes          | -       | Server time at which the attempt was accepted and stored, from the service clock and never from the client. The time shown as when a score was entered                   |

## Invariants and Constraints

- Immutable once created
- Never modify ScoreAttempt after first write (append-only)
- Score revision history kept at placeholder level, not per attempt
- Drafts/queued submissions are not accepted data: don't affect lifecycle/rankings/publication
- client_mutation_id must be unique for deduplication
- `raw_components` may include `flight_penalty`, a nullable non-negative integer, on an attempt from any authority. It is deducted from the discipline raw score before the group score
- `raw_components` may include `cumulative_penalty` only on an attempt made under director authority (the director or a local operator). The service rejects a participant-authority attempt that includes it
- A ScoreAttempt is one submission of a score. It is not a **flight attempt**, which is one launch and landing inside an F3K score (planned). Flight attempts have no entity: they are the `attempt_N_time` and `attempt_N_zero_reason` keys of `raw_components`. Users see them as "Attempt 1", "Attempt 2" and so on
- `flight_penalty` is refused for a profile that has no such field, as F3K has not
- A landing selection in `raw_components` is stored as the selected LandingResult id. Landing tables never change, so the id fixes the key, the points, and the table the calculation used
- `contest_id` must equal the contest of the referenced placeholder, configuration revision, and matrix revision
- Contest configuration changes are retroactive: `config_revision_id` records what the client saw at entry time and does not pin how the score is later calculated

## Lifecycle

Created once, never modified (append-only)

## Privacy and Scope

- Internal to contest administration
- Part of audit trail for score determination

## Audit and Synchronization

- Captures original submission, every review proposal, and superseded attempts distinctly
- Director corrections create new attempts that never overwrite source history
- Mutations: creation only (append-only history)
- Idempotent creation guarded by client_mutation_id

## Implementation & Tests

- [`packages/soar_score_core/lib/models/scores/score_attempt.dart`](../../../packages/soar_score_core/lib/models/scores/score_attempt.dart)
- [`packages/soar_score_core/lib/repositories/score_attempt_repository.dart`](../../../packages/soar_score_core/lib/repositories/score_attempt_repository.dart)
- [`packages/soar_score_core/test/models/scores/score_attempt_test.dart`](../../../packages/soar_score_core/test/models/scores/score_attempt_test.dart)
- [`packages/soar_score_data/lib/repositories/score_attempt_repository.dart`](../../../packages/soar_score_data/lib/repositories/score_attempt_repository.dart)
- [`packages/soar_score_data/lib/schema/tables/score_attempts_table.dart`](../../../packages/soar_score_data/lib/schema/tables/score_attempts_table.dart)
