# ADR 0009: F3K round tasks and attempts

- Status: proposed; decisions 1, 2, 3 and 5 were chosen by the product owner on 2026-12-22
- Date: 2026-12-22
- Decision issue: none yet

## Context

F3K flies a different task in each round, and one score can hold up to five attempts ([rules](../../plan/business-requirements/disciplines/f3k.md), [findings](../../plan/research/f3k/findings.md)). Today:

- A round has no task, and nothing in a contest's configuration differs by round.
- A score holds one flight time. The score fields are the same for every round.
- The results, score entry and participant services accept only a `DurationScoringProfile`, whose results have a landing, a height penalty and a late landing.
- The discipline's settings are fixed once the contest is running, but a director must be able to change the task of a round that has not been flown.

`F3K` is already an allowed discipline type in both databases.

## Decision

1. **Tasks are stored in the contest configuration,** as the core option `round_tasks`: a list of `{ "round": 1, "task": "A10" }`. It is valid only for a profile that defines tasks. Each change is a new configuration revision, as for every option.
2. **A round's task locks at its first score,** not when the contest starts running. `round_tasks` forms its own option group, compared round by round: a change is refused only for rounds that have an accepted score. The service enforces this.
3. **All 14 tasks, A to N, are one profile.** The profile owns a fixed catalogue of 20 task codes, because five tasks have variants. A code sets the number of attempts, the most each can score, their order, and the working time. Codes and their meaning are immutable within a rules version, like field keys.
4. **Attempts are numbered fields,** `attempt_1_time` to `attempt_5_time` with `attempt_1_zero_reason` to `attempt_5_zero_reason`, in the existing `raw_components` JSON. The round's task decides which of them a score may contain.
5. **Only counting attempts are stored.** User-facing text says "Attempt". Code and the data model say `FlightAttempt`, because `ScoreAttempt` and "flight" already mean something else.
6. **The engine stops depending on duration profiles.** What the recalculation needs (calculate one flight, turn it into a `PilotRound`, group options, calculation version) moves to a contract that `DurationScoringProfile` and `F3kProfile` both implement. The engine passes each round's task to the calculation. Group scores, re-flight selection, drops, totals and rankings are reused unchanged.
7. **The profile says which generic features apply.** F3K has no `flight_penalty` field, and uses only the dropped score as a tie-breaker.
8. **F3K ships with a new schema version (planned: 9) that raises `SyncProtocol.minSchemaVersion`,** even if no table changes. Older apps can read an F3K contest but not score it, and contest files are accepted by schema version. It does not join version 8, so F3L and F5L are not delayed.

## Alternatives considered

- **A task column on the round.** Rejected: tasks could not be planned before the draw, a redraw would have to carry them over, and changes would have no history.
- **Tasks in the discipline's own settings.** Rejected: those are scalar fields defined by rows in the profile, and fixed as a whole once the contest is running.
- **One profile per task.** Rejected: a contest has one profile, and the tasks differ only in numbers.
- **A list of attempt objects in one field.** Rejected for now: it needs a new field type, which changes the checks in both databases, the field validation, the publication and the exports. With at most five attempts, numbered fields work with what exists.
- **A row per attempt in a new table.** Rejected: an attempt is never submitted, reviewed or made official on its own.
- **Recording every attempt and letting the engine choose.** Rejected by the product owner: more entry at the field. It would also need an open-ended list.
- **Raising `MIN_CLIENT_VERSION` instead of the schema version.** Rejected: it does not stop an older app from importing an F3K contest file.

## Consequences

- The application cannot check that the right attempts were recorded. The paper record stays the reference.
- The largest work is in the interfaces. Director entry, self-scoring, score cards, scoring sheets and public results all assume one time and the same columns in every round.
- Changing a task makes stored results stale for the whole contest, as any configuration change does, though no score is affected. Two installations that both edit the task list conflict, because it is one option.
- This is a second breaking synchronization release after version 8. The [Store certification gap](../releasing.md#sync-compatibility) applies again.
- F3B can reuse the round task and the wider engine contract, but not the attempt fields.
- A change by FAI to a task needs a new profile version.
