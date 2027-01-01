# RC Soar Score Contest Scoring Rules - F3K

This document describes the FAI class F3K: hand-launched gliders flying a different task in each round. It is the official profile when F3K is selected as a contest discipline. Local deviations are allowed by the contest director but are treated as overrides.

**Status: scoring, the New Contest wizard, the tasks on the Matrix, Workspace and Configuration pages, and the contest director's score entry are implemented. Standings, printed cards, self-scoring and the public site are not yet.** Source: FAI Sporting Code Section 4, Volume F3, June 2026 edition (effective 1 June 2026), section F3K. F3K is an official class; the next rule changes can apply from January 2028. See the [research findings](../../research/f3k/findings.md) for the gaps and open questions, and [ADR 0009](../../../docs/adr/0009-f3k-tasks-and-attempts.md) for the design. Paragraph numbers below refer to that volume.

## Terms

- **Task**: what a round is flown for, such as "last flight" or "five longest flights". Every group of a round flies the same task.
- **Attempt**: one launch and landing within the working time. Screens and printed documents always say "Attempt", as in "Attempt 1". The data model calls it a flight attempt, because a score submission is already a [ScoreAttempt](../../data-model/entities/score_attempt.md).
- **Counting attempt**: an attempt the task uses for the score. Only these are recorded.
- **Flight**: everywhere else in RC Soar Score, one pilot's whole score in a round. In F3K a flight holds up to five attempts.

## The task of a round

The contest director chooses a task for each round. Some tasks have variants, which change the working time or the number of launches (F3K.11).

| Code  | Shown as                 | Attempts that count | Most per attempt        | Working time | Highest score |
| ----- | ------------------------ | ------------------- | ----------------------- | ------------ | ------------- |
| `A10` | A: Last flight           | Last 1              | 300 s                   | 10:00        | 300           |
| `A7`  | A: Last flight           | Last 1              | 300 s                   | 7:00         | 300           |
| `B10` | B: Last two flights      | Last 2              | 240 s                   | 10:00        | 480           |
| `B7`  | B: Last two flights      | Last 2              | 180 s                   | 7:00         | 360           |
| `C3`  | C: All up, last down     | All 3               | 180 s                   | None         | 540           |
| `C4`  | C: All up, last down     | All 4               | 180 s                   | None         | 720           |
| `C5`  | C: All up, last down     | All 5               | 180 s                   | None         | 900           |
| `D`   | D: Two flights           | Both 2              | 300 s                   | 10:00        | 598           |
| `E10` | E: Poker                 | Up to 3 targets met | The target              | 10:00        | 599           |
| `E15` | E: Poker                 | Up to 3 targets met | The target              | 15:00        | 899           |
| `F`   | F: Three longest of six  | Longest 3           | 180 s                   | 10:00        | 540           |
| `G`   | G: Five longest flights  | Longest 5           | 120 s                   | 10:00        | 595           |
| `H`   | H: One, two, three, four | Longest 4           | 240, 180, 120 and 60 s  | 10:00        | 596           |
| `I`   | I: Three longest flights | Longest 3           | 200 s                   | 10:00        | 597           |
| `J`   | J: Last three flights    | Last 3              | 180 s                   | 10:00        | 540           |
| `K`   | K: Big Ladder            | All 5, in order     | 60, 90, 120, 150, 180 s | 10:00        | 595           |
| `L10` | L: One flight            | The only 1          | 599 s                   | 10:00        | 599           |
| `L7`  | L: One flight            | The only 1          | 419 s                   | 7:00         | 419           |
| `M`   | M: Huge Ladder (fly-off) | All 3, in order     | 180, 300, 420 s         | 15:00        | 897           |
| `N`   | N: Best flight           | Longest 1           | 599 s                   | 10:00        | 599           |

The highest score takes the limit on the total into account (see Computational rules). It is not simply attempts × seconds.

In Task C every launch has its own window, so there is no single working time.

### Task descriptions

Pilots often know a task's name but not what it asks for. Wherever the self-scoring app names a task, a pilot or helper can open a short description of it (decided 2026-12-29). The contest app shows it where the director chooses tasks. The public site should show the same description at the top of a round's Flight Group Scores page; that is planned, not scheduled.

The wording below is the English source for all of them. They have separate translation files, so each keeps its own copy. It is written for pilots, helpers and spectators alike, so it says neither "you" nor "the pilot". Values in braces follow the variant. Sources: F3K.11.1 to F3K.11.14, and [Poker](#poker) for the "end of working time" call.

| Task | Description                                                                                                                                                                                                                                                                                                                                    |
| ---- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A    | Any number of launches in {10:00}. Only the last attempt counts, up to 5:00. Each new launch cancels the time before it.                                                                                                                                                                                                                       |
| B    | Any number of launches in {10:00}. Only the last two attempts count, up to {4:00} each.                                                                                                                                                                                                                                                        |
| C    | The whole group launches together, {3} times. Each launch must be within 3 seconds after the signal starts; an early or late launch scores zero. Every attempt counts, up to 3:00.                                                                                                                                                             |
| D    | Two launches in 10:00. Both attempts count, up to 5:00 each.                                                                                                                                                                                                                                                                                   |
| E    | Call a target time before launching. Reaching it scores the target time, and the next target can be called; a missed target must be tried again and cannot be changed. Up to three targets count in {10:00}. The last call may be "end of working time": one launch only, which scores the time flown if the model is still flying at the end. |
| F    | Up to six launches in 10:00. The three longest attempts count, up to 3:00 each.                                                                                                                                                                                                                                                                |
| G    | Any number of launches in 10:00. The five longest attempts count, up to 2:00 each.                                                                                                                                                                                                                                                             |
| H    | Any number of launches in 10:00, in any order. The four longest attempts count: the longest up to 4:00, the next up to 3:00, then 2:00 and 1:00.                                                                                                                                                                                               |
| I    | Any number of launches in 10:00. The three longest attempts count, up to 3:20 each.                                                                                                                                                                                                                                                            |
| J    | Any number of launches in 10:00. Only the last three attempts count, up to 3:00 each.                                                                                                                                                                                                                                                          |
| K    | Five launches in 10:00, with targets of 1:00, 1:30, 2:00, 2:30 and 3:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.                                                                                                                                                           |
| L    | One launch in {10:00}. It counts up to {9:59}.                                                                                                                                                                                                                                                                                                 |
| M    | Three launches in 15:00, with targets of 3:00, 5:00 and 7:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.                                                                                                                                                                      |
| N    | Any number of launches in 10:00. Only the longest attempt counts, up to 9:59.                                                                                                                                                                                                                                                                  |

### Choosing and changing tasks

- The director chooses the tasks in the New Contest wizard, which has a Tasks step for F3K, and changes them on the Matrix page: before the draw, after it, or between rounds (decided 2026-12-29).
- **The apps require a task for every round** before the wizard continues, before the matrix is drawn, and before rounds are added (decided 2026-12-29). This is a rule of the user interface. The data model keeps tasks and the draw separate, so a round without a task can still arrive from an import or another installation.
- **Suggest tasks** fills the rounds at random. It keeps tasks already chosen, never gives two rounds in a row the same task, and never picks Task M. A task may come back later in the contest (decided 2026-12-29). With five or more rounds it uses at least five different tasks, so that the contest is valid (F3K.10). It has no filters: the director changes a suggestion they do not want.
- When every round has a task, **Suggest again** replaces them after asking. It **keeps Task M** where the director chose it, and any task that is fixed by scores (decided 2026-12-30). Adding Task M would assume the contest is a fly-off, and removing it would assume that it is not.
- A round without a task cannot take scores. Score entry says which round needs one, and the workspace asks the director to choose it.
- A task can change until the round has its **first score**, including while the contest is running. The rules let the organiser shorten a task for weather or numbers (F3K.11). From the first score on, that round's task is fixed. Clearing every score of the round releases it.
- A redraw keeps the planned tasks. They belong to the round number, not to the draw. A redraw with fewer rounds removes the tasks of the rounds it removes.
- A task list can be reused by copying a contest or saving a preset.
- The task is shown wherever the round is: score entry, matrix, printed documents, self-scoring and public results.

The application warns, and never blocks, when:

- two rounds in a row have the same task, counting variants of one letter as the same task. A task that comes back later gives no warning;
- a contest of five or more rounds has fewer than five different tasks. A valid contest needs at least five rounds, each with a different task (F3K.10);
- the contest is set up with fewer than five rounds. A preliminary contest should have five or more, but the fly-off is a separate contest and normally has fewer (decided 2026-12-30);
- the contest is completed with fewer than five rounds;
- a drawn group has fewer than 5 pilots (F3K.9.1);
- Task M is chosen. The rules define it for fly-offs.

The warnings guide a director who wants a contest close to the FAI rules. They do not get in the way of a club contest, which may fly five rounds of the same task for fun.

A change of task never re-reads a score that was entered for another task:

- A task changed on an offline installation while the server received a score for that round is kept back as a conflict. The director keeps the stored tasks, or discards the round's scores and changes the task again.
- A score synced from an installation that was entered under a different task than the round has on the server, or for a round without a task, is refused with the rest of its entry. The director enters it again under the round's task.

## Scoring options

Defaults when F3K is selected:

| Option         | Default                       | Source                                |
| -------------- | ----------------------------- | ------------------------------------- |
| Group score    | Normalized                    | F3K.9.1                               |
| Total score    | Rounded to 1 decimal place    | F3K.9.1: rounded to tenths of a point |
| Dropped rounds | One, once round 6 is complete | F3K.10.1                              |
| Tie-breaker    | On, best dropped score only   | F3K.10.2. See Ties                    |
| Team pilots    | 3, when teams are enabled     | F3K.10.4                              |

## Scoring rules

| Setting            | Default | Notes                                                                                      |
| ------------------ | ------- | ------------------------------------------------------------------------------------------ |
| Fractional seconds | 1       | Times are recorded to 0.1 s and never rounded up (F3K.7). 0 is a local deviation for clubs |

One second is always one point. F3K has no points per second setting (decided 2026-12-28): in the other disciplines it weights flight time against the landing bonus, and F3K has no landing bonus. Target and maximum times are fixed by the task and cannot be edited. F3K has no landing bonus, landing table, launch height, motor restart or late landing. None of them may be shown.

## Scoring components

For each counting attempt, up to the number the task uses:

- **Time**, from leaving the hand to landing, or to the end of the working time if that comes first. It is `0` when the attempt counts but scores zero (see below).

For the round:

- **Cumulative penalty**, applied by the director.

The generic **Flight Penalty does not exist in F3K**. It would be deducted from the raw score before normalization, but every F3K penalty is a deduction from the final score. This is an exception to the rule that every discipline has one.

### Which attempts to record

Only the counting attempts are recorded, by the pilot, helper or scorer:

- **Last flights (A, B, J):** the last attempts, in the order flown.
- **Longest flights (F, G, H, I, N):** the longest attempts, in any order.
- **All flights (C, D, K, L, M):** every attempt, in the order flown.
- **Poker (E):** one entry for each target met.

The application cannot tell whether the right attempts were chosen, because it does not know the others. The paper record or the timekeeper is the reference.

### Not flown and zero

An empty attempt was **not flown**. An attempt that was flown but does not count for time is a **zero**, entered as `0`. Both score 0, but the difference matters:

- In a last-flight task, a zero is still the last flight. The earlier, better flight does not replace it.
- In tasks C, K and M, a zero keeps its place, so the next attempt still gets its own target.

A pilot who flew fewer attempts than the task allows leaves the later ones empty. An empty attempt cannot come before a filled one.

## Computational rules

1. **Counted time of an attempt** = its time, up to the most that attempt can score. Time beyond it is not deducted.
2. **Task H** first sorts the attempts from longest to shortest, then applies 240, 180, 120 and 60 seconds in that order. A pilot with fewer than four attempts still starts at 240.
3. **Tasks K and M** apply the targets in the order flown. A target does not have to be reached.
4. **Poker (E)** has no fixed maximum. See below.
5. **Raw score**, always in points = the sum of the counted times, at one point per second, but never more than the working time minus one second for each attempt that scored (F3K.7). Task C has no such limit.
6. **Group score** = raw score ÷ best raw score in the group × 1000, rounded to 0.1.
7. **Final score** = the sum of the group scores, without the dropped round, minus all cumulative penalties.

All sums are exact to the tenth of a second.

### Poker

The pilot calls a target before launching. A target that is reached or exceeded is credited at the **target time**, not the time flown. A target that is not reached scores nothing and is not recorded, and the pilot keeps trying for it. At most three targets count.

- Each entry is the credited time of one target met, so the field is labelled "Credited time".
- For the last flight the pilot may call **"end of working time"** (written "W"). Exactly one attempt is allowed. If the model is still flying when the working time ends, the credited time is the **time flown, from launch to the end of the working time**. If it lands earlier, nothing is credited. The rules do not state what is credited, so this is a decision of RC Soar Score.

### An attempt scores zero

The scorer enters `0`. The application does not ask for or store a reason (decided 2026-12-28): every reason scores the same, and the paper card has the detail. GliderScore works this way too. Under the rules an attempt scores zero when:

- the landing was not valid: outside the start and landing field (F3K.6.2);
- it was launched outside the field or outside the working time, or in Task C early, over 3 seconds late, or not at all;
- the model was still flying when the 30 second landing window ended (F3K.9.3);
- the model lost a part in flight, other than in a mid-air collision or on landing (F3K.2.2);
- the pilot did not leave forbidden airspace at once (F3K.4.4).

Landing within the 30 second window costs nothing. The time simply stops at the end of the working time.

### The whole round scores zero

Under the rules a round scores zero for contact with a person at launch, during the preparation or working time (F3K.4.1), for a result the pilot did not sign (F3K.1.2), and for a disqualification in the round, for example because someone other than the pilot or helper retrieved the model (F3K.2.4).

The application has no field or reason for these (decided 2026-12-28). The director clears the attempts and confirms the zero, like any other score with nothing entered. For contact with a person, the director also applies the penalty. The round can still be the dropped one, because the rules do not say otherwise.

### Penalties

The director enters these as a cumulative penalty on the round in which they happened. They come off the final score and stay when the round is dropped (F3K.10.1).

| Points | Offence                                                                      |
| ------ | ---------------------------------------------------------------------------- |
| 300    | Airborne model touches a person inside a safety area                         |
| 100    | Model touches an object or the ground inside a safety area                   |
| 100    | Airborne model touches a person, other than its pilot, outside a safety area |
| 100    | Launching outside the field while retrieving a model (F3K.2.4)               |
| 100    | Flying outside the testing time, working time or landing window (F3K.9.5)    |
| 100    | Landing after the window of the last launch of Task C (F3K.9.3)              |

Only the highest safety penalty counts for one attempt, and none applies when a mid-air collision caused it. Penalties for several attempts in a round are added together. The application lists these amounts as guidance and never applies one by itself.

**Touching the ground in a safety area is not a zero.** The attempt keeps its time if the landing was otherwise valid.

## Ties

Equal final scores are ranked by the higher dropped score. Pilots who are still level share the place and are marked tied; the rules settle it with a fly-off (F3K.10.2). The platform's second tie-breaker, the total of raw scores, must not be used for F3K: raw scores from different tasks cannot be compared.

Team ties use the platform's existing rule, which matches F3K.10.4.

## Validation

- A time has no more decimals than the contest allows. A time with too many decimals is refused, not rounded.
- A time must not be longer than the working time, or longer than 3:33 in Task C (from the signal to the end of the landing window). In tasks other than C, the times entered must not add up to more than the working time. Such times are physically impossible, so the entry is refused.
- A time over the most an attempt can score is accepted and capped. The scorer sees both values.
- A time of 0 is a zero attempt. It is not the same as an empty one, which was not flown.
- An attempt beyond the number the task uses is refused.
- Task E does not accept 0. A target that was not met is left empty.
- A score whose raw score is zero, with no attempts or only zeros, needs the usual confirmation that the pilot scores zero.
- If every pilot in a group has a zero raw score, every group score is zero.

## Examples

### Task G (`G`), one group

| Pilot | Attempts (s)                      | Counted (s)                   | Sum   | Raw   | Group score |
| ----- | --------------------------------- | ----------------------------- | ----- | ----- | ----------- |
| A     | 121.4, 120.6, 119.2, 118.0, 117.5 | 120, 120, 119.2, 118.0, 117.5 | 594.7 | 594.7 | 1000.0      |
| B     | 120.0, 98.3, 95.1, 88.8           | 120.0, 98.3, 95.1, 88.8       | 402.2 | 402.2 | 676.3       |
| C     | None, zero confirmed              | —                             | —     | 0     | 0.0         |

### Task H (`H`)

| Attempts (s)              | Matched to                             | Raw   |
| ------------------------- | -------------------------------------- | ----- |
| 63, 239, 182, 90          | 239→240, 182→180, 90→120, 63→60        | 569.0 |
| 65.4 only                 | 65.4→240                               | 65.4  |
| 240.2, 180.1, 120.1, 59.4 | Counted 240 + 180 + 120 + 59.4 = 599.4 | 596.0 |

The first row is the example in the rules. In the last row the limit applies: 600 − 4 = 596.

### Task B (`B10`)

| Flown (s)                        | Recorded                | Raw |
| -------------------------------- | ----------------------- | --- |
| 65, 45, 55, 85                   | 55, 85                  | 140 |
| 65, 45, 200, then landed outside | 200, 0 (landed outside) | 200 |

### Task K (`K`)

Attempts 61.0, 88.5, 0 (landed outside), 140.0, 185.0 count as 60 + 88.5 + 0 + 140 + 180 = **468.5**.

### Task C (`C3`), the example in the rules

| Pilot | Attempts (s) | Raw | Group score |
| ----- | ------------ | --- | ----------- |
| A     | 45, 50, 35   | 130 | 812.5       |
| B     | 50, 50, 60   | 160 | 1000.0      |
| C     | 30, 80, 40   | 150 | 937.5       |

### Task E (`E10`)

Called 45 s, flew 46. Called 50 s, flew 48, then 52. Called 47 s, flew 49. Recorded: 45, 50, 47. Raw score **142**.

A pilot who then calls "end of working time" cannot score a fourth time. A pilot with two targets met, 200 and 180, who launches with 150.3 s left and is still flying at the end records 150.3, for **530.3**.

## Re-flights

A pilot is entitled to a new working time after a fault of the organiser, when someone else moves or retrieves the model by accident, or after a mid-air collision while one of the models is still climbing from its launch (F3K.2.4, F3K.4.2, F3K.9.6). Other mid-air collisions give no re-flight.

The rules set an order of preference, which matches the platform's three methods:

1. Join a later group of the round (Move Pilot to Group).
2. A new group of at least 4 re-flyers, filled by random draw (Random Draw).
3. The original group again at the end of the round (Re-Fly Entire Group). In a fly-off, only this one.

The recommended size of a drawn re-flight group is 4. It is also the size the draw starts with, unless the round's groups are smaller. A smaller group needs the director's confirmation. The re-flight stands for the pilot who was granted it, and the better result stands for the others. This is the platform's rule already. A re-flight uses the task of its round.

An extra launch within the working time is not a re-flight.

## Contest format

F3K is always drawn Man on Man. Seeded Man on Man is not offered (decided 2026-12-29).

A fly-off is announced before the contest and should have 3 to 6 rounds. If fewer than three are completed, the preliminary rounds decide the ranking. Preliminary points and penalties do not carry over (F3K.10.3).

The first release runs a fly-off as every other discipline does today: a second contest copied with the selected pilots. A combined final ranking is out of scope.

## Not handled by the application

Model specifications, the number of models, transmitter control, wind limits, countdown and horn signals, attempts that do not count, called poker targets that were not met, non-FAI tasks, junior fly-offs and World Cup points.
