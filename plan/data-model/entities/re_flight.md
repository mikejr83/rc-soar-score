# ReFlight

**Relationship to architecture-requirements:** plan/architecture-requirements/data/matrix-and-assignments.md  
**Purpose:** Records one re-flight: an extra chance to fly, given to one or more pilots for a round. It holds the method used, the group it flies in, the reason, the status from proposal to finalization, and the draw inputs needed to reproduce a random draw. The pilots involved are in ReFlightParticipant, and the flights themselves are MatrixAssignment rows of type `Reflight`. A re-flight never overwrites the original flight.  
**Identifier:** `id` (UUIDv7)  
**Parent entity:** Contest  
**Child entities:** [ReFlightParticipant](re_flight_participant.md)

## Relationships

- Belongs to a Contest (`contest_id`)
- Credited to a Round (`credited_round_id`), the round whose result it affects
- Arises from a source group (`source_round_id`, `source_group`), the group in which the awarding flight was flown
- Flies in a Round and group (`scheduled_round_id`, `flown_group`)
- May follow an earlier ReFlight (`previous_reflight_id`) when a re-flight is itself awarded a re-flight
- Decided under a ContestConfigurationRevision (`config_revision_id`)
- Referenced by the MatrixAssignment rows it creates (`re_flight_id`)
- Has ReFlightParticipant rows

## Fields/Properties

| Field                      | Type        | Required    | Default  | Description                                                                                                                                                            |
| -------------------------- | ----------- | ----------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`                       | UUIDv7      | Yes         | -        | Primary key                                                                                                                                                            |
| `contest_id`               | UUIDv7      | Yes         | -        | FK Contest                                                                                                                                                             |
| `credited_round_id`        | UUIDv7      | Yes         | -        | FK Round whose score is affected                                                                                                                                       |
| `source_round_id`          | UUIDv7      | Yes         | -        | FK Round in which the awarding flight was flown                                                                                                                        |
| `source_group`             | int         | Yes         | -        | Group number of the awarding flight within the source round                                                                                                            |
| `type`                     | enum        | Yes         | -        | `MoveToGroup`, `RandomDraw`, or `ReflyEntireGroup`                                                                                                                     |
| `sequence`                 | int         | Yes         | 1        | The re-flight number for the source group: 1 for the first re-flight of that group, then incrementing                                                                  |
| `previous_reflight_id`     | UUIDv7      | No          | -        | FK ReFlight this one follows, when a re-flight is awarded a re-flight                                                                                                  |
| `status`                   | enum        | Yes         | Proposed | `Proposed`, `DrawPending`, `AwaitingResponses`, `ReadyToFly`, `Finalized`, or `Cancelled`                                                                              |
| `reason`                   | string      | Yes         | -        | The director's explanation for awarding the re-flight                                                                                                                  |
| `scheduled_round_id`       | UUIDv7      | Yes         | -        | FK Round the re-flight is flown in                                                                                                                                     |
| `flown_group`              | int         | Yes         | -        | Group number the re-flight is flown in. An existing group for `MoveToGroup`; a group numbered after the round's regular groups for `RandomDraw` and `ReflyEntireGroup` |
| `deviation_acknowledged`   | bool        | Yes         | false    | True when the director chose a method other than the discipline's preferred one while the preferred one was achievable, and acknowledged the deviation                 |
| `requested_group_size`     | int         | No          | -        | `RandomDraw` only. The group size the director asked for                                                                                                               |
| `achievable_max_size`      | int         | No          | -        | `RandomDraw` only. The largest group the contest configuration allows                                                                                                  |
| `size_exception_confirmed` | bool        | Yes         | false    | True when the requested size could not be met and the director confirmed the exception                                                                                 |
| `random_seed`              | bigint      | No          | -        | `RandomDraw` only. Seed that makes the draw reproducible                                                                                                               |
| `algorithm_version`        | string      | No          | -        | `RandomDraw` only. Version of the draw routine                                                                                                                         |
| `config_revision_id`       | UUIDv7      | Yes         | -        | FK ContestConfigurationRevision the re-flight was decided under                                                                                                        |
| `created_by`               | UUIDv7      | Yes         | -        | FK Account of the director who created it                                                                                                                              |
| `created_at`               | timestamptz | Yes         | -        | When it was created                                                                                                                                                    |
| `group_finalized_by`       | UUIDv7      | Conditional | -        | FK Account that finalized the group. Set when status becomes `ReadyToFly`                                                                                              |
| `group_finalized_at`       | timestamptz | Conditional | -        | When the group was finalized                                                                                                                                           |
| `finalized_by`             | UUIDv7      | Conditional | -        | FK Account that finalized the outcome. Set when status becomes `Finalized`                                                                                             |
| `finalized_at`             | timestamptz | Conditional | -        | When the outcome was finalized                                                                                                                                         |
| `cancelled_by`             | UUIDv7      | Conditional | -        | FK Account that cancelled it. Set when status becomes `Cancelled`                                                                                                      |
| `cancelled_at`             | timestamptz | Conditional | -        | When it was cancelled                                                                                                                                                  |
| `cancel_reason`            | string      | Conditional | -        | Why it was cancelled                                                                                                                                                   |
| `revision`                 | int         | Yes         | 0        | Row-level counter for optimistic locking                                                                                                                               |

## Invariants and Constraints

- (`source_round_id`, `source_group`, `sequence`) is unique. A re-flight of a re-flight links to the preceding one and receives the next number; it never replaces it
- A re-flight never overwrites the original attempt. The original flight, the re-flight, the selected official result, and any superseded result stay distinguishable
- A re-flight can be created only while the awarded pilots' scores are not locked and the contest is not `Completed`, unless an authorized score-correction workflow permits it. Locked means the lock hierarchy (score, group, round, contest), not official. Open reviews do not block it
- A re-flight can be created only once the awarded pilots' source group has flown, which a score entered for any of its pilots shows. Without a flight there is nothing to fly again
- **Awarded pilots:** at least one participant has the role `Awarded`
- **`MoveToGroup`:** the target is an existing group of the scheduled round that has an open spot, and the move must preserve team protection. It involves only the awarded pilots and has no draw fields
- **`RandomDraw`:**
  - The group is made up of the awarded pilots plus pilots drawn at random from the eligible pool.
  - The pool, the exclusions and the team constraints come from the discipline and contest configuration; the recommended group size comes from the discipline requirements. These are not yet fields of the discipline profile (follow-up when the discipline rules are built); until then the service applies the rules in `reflights.md`: default size is the median group size of the round, minimum 2, with the discipline's size as a guideline that needs an exception confirmation when not met. Same-team pilots, retired pilots, and the awarded pilots themselves are excluded.
  - The draw is reproducible from `random_seed`, `algorithm_version`, the candidate list, and the order drawn.
  - If the requested size cannot be achieved, the achievable maximum is shown and the director must confirm the exception.
  - A drawn pilot may decline. The draw repeats until the group reaches the requested size. A smaller group, down to the minimum of 2, is allowed after the director confirms the exception; this includes a group with fewer pilots than the requested size, even when it meets the recommended one. If the minimum cannot be reached, this re-flight is cancelled and the director moves on to the next method.
  - A draw is not final until the director creates the group. If fewer than 2 pilots can be had, no group is created and the re-flight is cancelled.
- **A repeated id:** a move, a whole group and a one-step draw are idempotent on the re-flight id. A request that asks for what is stored under the id is answered with it; one that asks for anything else, as after a director changes a request whose answer was lost, is refused (`already_created`) and changes nothing.

- **A draw created in one step:** the director's app may put the whole group together before anything is stored and create it `ReadyToFly` in one transaction. The pilots granted the re-flight may then come from different groups of the round: `source_group` is the group of the first of them listed, and each flight's `source_assignment_id` records its own origin. Their flights must still share one predecessor (all from regular groups, or all from one re-flight). A pilot the director added and marked as accepting is `Drawn` with no `draw_position`. The app sends the history of the list (pilots added, drawn, their choices, and removals), and the service derives each pick's pool by playing it through, never taking a pool from the request. A pilot whose choice is a decline cannot be removed, and a pilot who declined at any point is in no later pool. The history and every random pick, those removed again included, are audited with seed and pool, and the service refuses the group when a pick does not reproduce. The app keeps one re-flight id while the page is open, so a retry cannot make a second group. The history and the seed are what the director's app reports: the audit shows a consistent sequence, not proof that it happened
- **`ReflyEntireGroup`:** the whole source group flies again as a copy that retains its original membership and scores as history. There is no opt-out and no draw
- `flown_group` for a regular group is at most the scheduled round's `group_count`. A re-flight group is numbered after the regular groups, and a re-flight group is never available to a late addition. Its RoundGroup row is created when the group is finalized, so it can be locked like any other group
- The selection rule is the same for every discipline (`reflights.md`) and reads each pilot's role in the re-flight. The recommended group size and the normalization population come from the discipline requirements, not from the discipline profile yet, and are not generic contest fields
- **Statuses:** `Flown` and `Scored` are not stored. They follow from the score state of the re-flight's flights
  - `MoveToGroup` and `ReflyEntireGroup` go from `Proposed` straight to `ReadyToFly`
  - `RandomDraw` goes `Proposed`, `DrawPending`, `AwaitingResponses`, `ReadyToFly`
  - `ReadyToFly` is the group being finalized and its assignments created
  - `Finalized` closes the outcome. A finalized re-flight is immutable: its flights cannot be moved or have their scores discarded
  - A re-flight can be cancelled at any point before `Finalized`. Cancellation never removes historical scores or responses. Once any of its flights has a score it requires an authorized correction, and a finalized re-flight is immutable. The row is kept as `Cancelled` and ignored everywhere (results, completeness, publication of groups), so cancelling looks like an undo
  - A re-flight is finalized automatically once all of its flights are official (scored and accepted under the contest's officialization option)
- Offers, responses, and notifications are optional in the first release. They are modelled here so they can be added without changing the structure

## Lifecycle

```plaintext
Proposed -> ReadyToFly -> Finalized                                  (MoveToGroup, ReflyEntireGroup)
Proposed -> DrawPending -> AwaitingResponses -> ReadyToFly -> Finalized     (RandomDraw)
any status before Finalized -> Cancelled
```

The public projection publishes a re-flight number (`re_flight`) only for `ReadyToFly` and `Finalized`, the statuses in which the director has finalized the group (`group_finalized_at` is set). A `Reflight` assignment attached to an earlier status is legal in the data layer and stays unpublished; so does one for a `Cancelled` or `MoveToGroup` re-flight.

The re-flight service (`MoveToGroup` and `ReflyEntireGroup`) creates a re-flight already `ReadyToFly`, in one transaction with its participants, its `Reflight` assignments, their score placeholders and, for a group of its own, the round group. So the service never stores an assignment for an earlier status, and scoring refuses a `Reflight` assignment whose re-flight is `Cancelled` or whose group was not finalized.

- **Random draw steps:** a `RandomDraw` is stored from its first step, as a pending re-flight with its claimants (`Awarded`), the seed, the algorithm version, the requested size and the achievable maximum. Each draw call adds one `Drawn` participant with the next `draw_position` and `response` `Pending`. The status follows the draw: `Proposed` until a pilot is drawn, `DrawPending` while the group is smaller than the requested size, `AwaitingResponses` once it has that size. A decline makes the participant `Excluded` with `Declined` (kept in the history, not counted, never drawn again). Creating the group needs at least 2 pilots and every answer recorded, adds the round group, the `Reflight` assignments and placeholders, sets `assignment_id` on the pilots who fly, and makes the re-flight `ReadyToFly`. The size the discipline recommends is the median size of the round's groups until the discipline profile carries it; fewer pilots than that, or more than the achievable maximum, needs the director's exception confirmation (`size_exception_confirmed`).
- **Reproducing a draw:** the re-flight stores one `random_seed`; draw call `n` uses a seed derived from it and `n`, and picks from the candidate pool in participation id order. Each call's audit event records its seed, the algorithm version, the candidate pool and the exclusions, so the draw can be reproduced and checked. A group of its own is numbered when the draw is proposed, so a pending draw holds its number like a cancelled one.
- **Finalization:** a `ReadyToFly` re-flight becomes `Finalized` by itself, with an audit event, when every one of its flights has an official score. A pending re-flight acts like any group and needs its scores before the contest can complete.
- **Cancellation** looks like an undo. The re-flight becomes `Cancelled` and its group, assignments, placeholders and scores are ignored everywhere (results, publication, the scoring page); the original flights count as before. Nothing is deleted. A re-flight cannot be cancelled once finalized, while a later re-flight follows it, or while its group or a score is locked. After a flight has a score it needs an authorized correction.
- **Locks:** awarding is refused when the claimant's score, the group or the round is locked, or the contest is locked or `Completed`. An official score that is not locked can be re-flown, and an open score review does not matter.
- **Group numbers:** a re-flight group takes the next number after the round's regular groups and after every earlier re-flight group of the round, cancelled ones included. It is _listed_ right after its source group and after the earlier re-flights of that group; a re-flight of a re-flight keeps the source group of the re-flight it follows.

## Privacy and Scope

- Participants' responses, the candidate pool, and the draw internals are private to contest administration
- Whether a pilot was awarded the re-flight (role `Awarded`) is published as a claimed flag on the pilot's re-flight entry, so results can show `†` and `‡`. Nothing else about the participants is published
- The resulting re-flight groups and their scores are part of the schedule and results once the re-flight is `ReadyToFly`

## Audit and Synchronization

- Creating, finalizing the group, finalizing the outcome, and cancelling are each audited with actor, authority, and reason
- Every response, decline, and director override is recorded on ReFlightParticipant and audited
- Offline operation never blocks creating, scoring, or finalizing a re-flight. Pending notifications are delivered when connectivity returns
- All changes that create the re-flight's assignments and placeholders happen in one transaction

- **Moves and discards keep the link:** moving a flight of a re-flight, or discarding its score (a same-slot reset), replaces the row with a new `Reflight` row of the same re-flight and source, and repoints the pilot's `ReFlightParticipant.assignment_id`. The claim, the group's flights and results are unchanged by the replacement; only the replaced score no longer counts.

## Implementation & Tests

- [`packages/soar_score_core/lib/models/matrix/re_flight.dart`](../../../packages/soar_score_core/lib/models/matrix/re_flight.dart)
- [`packages/soar_score_core/lib/repositories/re_flight_repository.dart`](../../../packages/soar_score_core/lib/repositories/re_flight_repository.dart)
- [`packages/soar_score_core/test/models/matrix/re_flight_test.dart`](../../../packages/soar_score_core/test/models/matrix/re_flight_test.dart)
- [`packages/soar_score_data/lib/repositories/re_flight_repository.dart`](../../../packages/soar_score_data/lib/repositories/re_flight_repository.dart)
- [`packages/soar_score_data/lib/schema/tables/re_flights_table.dart`](../../../packages/soar_score_data/lib/schema/tables/re_flights_table.dart)
