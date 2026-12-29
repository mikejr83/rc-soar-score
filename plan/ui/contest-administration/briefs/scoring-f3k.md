# Design brief: F3K scoring screen (official score entry for one group) — Soar Score (Contest Administration app)

Date: 2026-12-28. For the design tool. It extends the existing Scoring screen design; it does not replace it.

## What you're designing

Soar Score is a scoring and management suite for RC sailplane (glider) soaring contests. The contest director's app already has a **Scoring screen**, where the director enters, checks, marks official and locks the scores of **one group in one round**. It was designed for disciplines where a pilot makes one flight and one landing: a row holds one time, one landing and sometimes a launch height.

**F3K breaks that.** It is hand-launched gliders. Each round flies a different **task**, and one score holds **one to five attempt times**. There is no landing score and no launch height. I need the F3K version of the Scoring screen: the entry row, the entry panel, a way to show the round's task, and the F3K states and messages.

Two more disciplines will follow later, **F3B** and **F3F**, and they score differently again. **Do not design them.** Do design F3K so that the page's frame stays fixed and only a defined entry area changes. See "Choosing what the page shows".

**Start from the existing design.** In the RC Soar Score Design project, use `Scoring Screen.dc.html` (the live component) and `Scoring Screen Canvas.dc.html` (every state, with the rationale in sections 10 and 11). Keep its shell, toolbar, tokens, status chips, dialogs and sample contest. Add the F3K work as new files, for example `F3K Scoring Screen.dc.html` and `F3K Scoring Screen Canvas.dc.html`. Do not change the existing ones.

**Users:** contest directors at the flying field, on a **tablet**, outdoors in bright sun, often **offline**. There is one role, the contest official. After each group they get a slip per pilot and key in the whole group before the next one lands. An F5J slip has three values. **An F3K slip can have five times, each to a tenth of a second**, so a group of eight can mean forty times. Speed and error-spotting matter more here than on any screen so far.

## What stays the same

Reuse these as they are. Show them in the layouts, but do not redesign them:

- The shell, navigation rail, header, status panel and bottom status bar.
- Round and group navigation, the completeness states, and the unsaved-edits prompt.
- Saving **per row**, with "Save N rows" as a shortcut. Each save is an official revision.
- Row statuses (Not entered, Unsaved, Entered, Official, Locked), indicators and the row menu.
- Score check, Mark official, Lock and Unlock, the correction workflow, and the not-permitted reasons.
- Loading, saving, save failed, stale revision, offline, empty group and no matrix.
- Re-flight groups, review requests, score history and retiring a pilot, which the app now has.

Only show one of these again where F3K changes its content. The two that change most are the **stale revision** comparison, which must list attempts, and **Score check**.

**Visual language:** Flutter, Material 3, the existing theme tokens, light and dark. Never use colour alone for state: every state has text plus an icon or shape plus an accessible label. Full keyboard access and visible focus. Inputs are at least 48dp high. The page must hold up at 130% text.

## What is different in F3K

| Today's screen                                     | F3K                                                                                      |
| -------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| The same fields in every round                     | The fields follow the **round's task**. Round 3 may need five times and round 4 only one |
| One time                                           | One to five **attempts**, each a time, a zero, or not flown                              |
| Landing choice, launch height                      | Neither exists. Never show them                                                          |
| Late landing, motor restart, out of bounds toggles | None. An attempt that scores zero is typed as `0`. No reasons are recorded               |
| A zero clears the whole flight                     | Usually only **one attempt** scores zero. The others still count                         |
| Flight Penalty and Cumulative Penalty              | **Cumulative Penalty only**                                                              |
| Raw score in points, usually whole                 | Raw score in points, to a tenth                                                          |
| Group score                                        | Still out of 1000, shown to one decimal                                                  |

**Words to use:** always say **Attempt** ("Attempt 1", "Attempt 2") for one launch and landing. "Flight" already means a pilot's whole score in a round. For poker (Task E) the label is **Credited time**.

## The round's task

The director chooses a task for each round, in the New Contest wizard or on the Matrix page. Every group in the round flies it. There are 14 tasks, some with variants, giving 20 codes. The working time is the period in which the group may fly.

| Code         | Shown as                 | Attempts | Which to enter                 | Most each can score          | Working time     |
| ------------ | ------------------------ | -------- | ------------------------------ | ---------------------------- | ---------------- |
| `A10`, `A7`  | A: Last flight           | 1        | The last                       | 5:00                         | 10:00 or 7:00    |
| `B10`, `B7`  | B: Last two flights      | 2        | The last 2, in the order flown | 4:00, or 3:00 for `B7`       | 10:00 or 7:00    |
| `C3` to `C5` | C: All up, last down     | 3, 4, 5  | All, in the order flown        | 3:00                         | None (see below) |
| `D`          | D: Two flights           | 2        | Both, in the order flown       | 5:00                         | 10:00            |
| `E10`, `E15` | E: Poker                 | up to 3  | One for each target met        | The target                   | 10:00 or 15:00   |
| `F`          | F: Three longest of six  | 3        | The longest 3, in any order    | 3:00                         | 10:00            |
| `G`          | G: Five longest flights  | 5        | The longest 5, in any order    | 2:00                         | 10:00            |
| `H`          | H: One, two, three, four | 4        | The longest 4, in any order    | 4:00, 3:00, 2:00, 1:00       | 10:00            |
| `I`          | I: Three longest flights | 3        | The longest 3, in any order    | 3:20                         | 10:00            |
| `J`          | J: Last three flights    | 3        | The last 3, in the order flown | 3:00                         | 10:00            |
| `K`          | K: Big Ladder            | 5        | All, in the order flown        | 1:00, 1:30, 2:00, 2:30, 3:00 | 10:00            |
| `L10`, `L7`  | L: One flight            | 1        | The only one                   | 9:59 or 6:59                 | 10:00 or 7:00    |
| `M`          | M: Huge Ladder (fly-off) | 3        | All, in the order flown        | 3:00, 5:00, 7:00             | 15:00            |
| `N`          | N: Best flight           | 1        | The longest                    | 9:59                         | 10:00            |

In Task C the whole group launches together, three to five times. Each launch has its own window, so there is no single working time.

Design a **task header** for the round, always visible while entering scores. It must answer, at a glance:

- Which task is this? The letter and the name.
- **Which attempts do I enter, and in what order?** For example "Enter the last 2 attempts, in the order flown". Only the attempts that count are recorded, never every launch. The app cannot tell whether the right ones were written down, so this line is the main protection against a wrong score.
- What is the most each attempt can score, and what is the working time?

Also show:

- **The task in the round picker**, beside each round's completeness ("Round 4 · H: One, two, three, four"), and in the breadcrumb if there is room.
- **A round with no task.** It cannot take scores. Say why and link to where the task is set. The rows stay visible but closed for entry.
- **When the task can change.** It can change until the round has its first score, and is then fixed. Changing it happens on the Matrix page, not here. Show a quiet link while it can change, and "Fixed: this round has scores" afterwards.
- **The task changed under you.** Another device changed the round's task while rows here had unsaved times. Those times must not be saved against the new task without a warning, and must not be lost silently.

## Entering a pilot's score

### The attempt field

One field for each attempt the task uses, and no more. Each is in exactly one of these states:

| State                   | Meaning                                              | What the screen needs                                                      |
| ----------------------- | ---------------------------------------------------- | -------------------------------------------------------------------------- |
| **Empty**               | Not flown. This is allowed and needs no confirmation | Must not look like an error or a missing value once the row is saved       |
| **Time**                | A flown time                                         | The parsed time, for example 1:58.2                                        |
| **Time, over the most** | Accepted, and scored at the most                     | Both values: "2:01.4, counts 2:00". It is normal and common, not a warning |
| **Zero**                | Flown, but scores nothing. Typed as `0`              | A clear 0 that cannot be mistaken for an empty field                       |
| **Invalid**             | Cannot be saved                                      | Error border, icon and text. Keep what was typed                           |

Not flown and zero both score 0, but they are different facts. A zero keeps its place in an ordered task: in K, a zero on the third rung means the next time is still measured against the fourth.

- **Typing times.** Use the existing time field rules, which are the same in every discipline: digits are always minutes and seconds. `120` is 1:20, `200` is 2:00 and `158.2` is 1:58.2. The decimal separator follows the locale. The field shows the parsed time as the director types. Do not add a way to type plain seconds.
- **Zeros:** the director types `0`. The app never asks why; the paper card has the reason. **Poker does not accept 0**: a target that was not met is left empty, and the message should say so.
- **Keyboard only.** A whole group must be enterable without the mouse, including zeros and empty attempts.
- **No gaps.** An empty attempt cannot come before a filled one.

### The row layout: the main problem to solve

Up to five times must stay fast to enter, easy to compare with a paper slip, and readable in sunlight. Today the time, launch height and landing columns take 116, 96 and 120dp. Removing them leaves about **350dp** in the narrowest one-line grid (1140dp). Narrowing the Penalties column, now that there is only one penalty, could free roughly 36dp more.

| Attempts | Width of each in 350dp | With the narrower Penalties column |
| -------- | ---------------------- | ---------------------------------- |
| 3        | about 113dp            | about 125dp                        |
| 4        | about 83dp             | about 92dp                         |
| 5        | about 65dp             | about 72dp                         |

So one to three attempts fit where the inputs are today. Four is tight. Five does not leave room for "1:58.2" at 18px with padding and a capped value.

**Explore two layouts for five attempts and recommend one:**

1. **Attempts on their own line.** Line 1 has the pilot, scores and status. Line 2 has the attempts, full width. More height per pilot, but room for the counted value.
2. **Attempts in the row, detail in the panel.** Compact fields on one line, with counted values in the panel under the active row.

My leaning is that every row shows all its attempts even when it is not active, so that the director can check the group against the slips without opening each row. The same screen must look sensible for one attempt (Task A) and for five (Task G). Say whether the layout switches at some number of attempts or stays the same for all tasks, and why. Column headings follow the task: "Attempt 1" to "Attempt 5", with the target under each heading in Tasks K and M.

### The entry panel

The active row opens a panel, as today. For F3K it holds:

- **How the score adds up.** Each attempt as flown and as counted, the total, and any limit on it. This is where the director sees why a raw score is not the simple sum.
- **Clear attempts,** one action that empties the row. The director uses it to zero a score by hand (see "Zeroing a score").
- **Cumulative Penalty,** with its existing three states (none, applied, removed with a reason). It comes off the final score and stays when the round is dropped.
- **Penalty guidance** beside it. This is a reference only. The app never applies a penalty by itself.

| Points | Offence                                                                      |
| ------ | ---------------------------------------------------------------------------- |
| 300    | Airborne model touches a person inside a safety area                         |
| 100    | Model touches an object or the ground inside a safety area                   |
| 100    | Airborne model touches a person, other than its pilot, outside a safety area |
| 100    | Launching outside the field while retrieving a model                         |
| 100    | Flying outside the testing time, working time or landing window              |
| 100    | Landing after the window of the last launch of Task C                        |

Touching the ground in a safety area is a penalty, not a zero. The attempt keeps its time.

**There is no Flight Penalty in F3K.** Every F3K penalty comes off the final score. Do not show it disabled; leave it out.

### Keyboard path

Enter moves Attempt 1 → 2 → … → last → saves → the next pilot's Attempt 1. Show the path for one attempt and for five. Decide what Enter does on an **empty** attempt when the pilot flew fewer than the task allows. It should take one or two keys to finish the row, without making it easy to skip an attempt by accident. Clear attempts and the penalty stay on the Tab path only, because they are rare.

## How scores are calculated

The design shows these results; it does not need to compute them. Previews update as values are typed and are marked "not saved", as today.

1. Each attempt counts up to the most it can score.
2. **Task H** sorts the times from longest to shortest, then matches them to 4:00, 3:00, 2:00 and 1:00. The director types them in any order. Show which target each time was matched to, without moving the fields while they are being typed in.
3. **Tasks K and M** match times to targets in the order flown.
4. The total is limited to the working time minus one second for each attempt that scored. In Task G with five scoring attempts that is 595.0. Task C has no such limit. When the limit applies, say so.
5. The raw score is always shown in **points**. One counted second is always one point, so 579.9 counted seconds is 579.9 points. Never show it as minutes and seconds.
6. Group score = raw score ÷ best raw score in the group × 1000.

**Poker (Task E):** before launching, the pilot calls a target time. If it is met, the **target** is credited, not the time flown. For the last flight the pilot may call "end of working time", and the time flown to the end is credited. The director only types the credited times. Say this in a short hint, because the slip may show both the target and the flown time.

### Refused values

| Problem                                                                    | Applies to                                                         |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| Longer than the working time                                               | Every task except C                                                |
| Longer than 3:33 (from the launch signal to the end of the landing window) | Task C                                                             |
| The times add up to more than the working time                             | Every task except C. It belongs to the **row**, not to one attempt |
| More than one decimal, or any decimal if the contest uses whole seconds    | All. Refused, never rounded                                        |
| 0                                                                          | Poker only. Leave the attempt empty                                |
| An empty attempt before a filled one                                       | All                                                                |

Fewer attempts than the task allows is valid and saves without a question.

### Zeroing a score

There is one way for a pilot to score zero in the round, and it needs no reason. **Any row with a raw score of zero, with no attempts or only zeros, asks for the existing inline zero confirmation before it saves.** A director who has to zero a score, for example for a disqualification or an unsigned card, clears the attempts, saves and confirms. There are no toggles or reason lists for this.

A confirmed zero must read differently from a pilot who was never entered.

### Score check

Score check keeps its existing findings and adds one for F3K: **a pilot with fewer attempts than the task allows**, for example "Lena Fischer: 2 of 5 attempts entered". It may be correct, or a time may have been missed.

- It is **information**, not an error or a warning. It never blocks saving, marking official or locking. Make it look different from a missing score or an out-of-range value.
- An attempt entered as 0 counts as entered.
- A confirmed zero with no attempts is listed too, in every task: "Sarah Albright: scored zero, no attempts entered".
- **Poker is different.** Fewer than three credited times is normal, so Score check mentions a poker score only when it has **no credited time at all**.

Two ordinary poker results show why:

| What happened                                                           | What is entered | Raw score | Score check                   |
| ----------------------------------------------------------------------- | --------------- | --------- | ----------------------------- |
| Called "end of working time" on the first launch and missed it          | Nothing         | 0         | Mentions it: no credited time |
| Called 1:00 and met it, then called "end of working time" and missed it | 1:00            | 60.0      | Says nothing                  |

The first pilot flew and scored zero. The row is saved with the inline zero confirmation, like any other zero.

## Sample data

Use the existing sample contest and pilots, with the discipline set to F3K. These values are worked out; use them as they are.

**Round 3 · Task G: Five longest flights · Group B · working time 10:00**

| Pilot           | 1             | 2             | 3      | 4      | 5      | Raw score          | Group score |
| --------------- | ------------- | ------------- | ------ | ------ | ------ | ------------------ | ----------- |
| Tom Henning     | 1:59.8        | 1:58.2        | 1:57.0 | 1:55.6 | 1:49.3 | 579.9              | 974.6       |
| Lena Fischer    | 1:44.5        | 1:12.0        | —      | —      | —      | 176.5              | 296.6       |
| Anna Gaspar     | 2:01.4 → 2:00 | 2:00.6 → 2:00 | 1:59.2 | 1:58.0 | 1:57.5 | 594.7              | 999.5       |
| Elena Castillo  | 2:00.0        | 1:59.9        | 1:59.8 | 1:59.6 | 1:59.2 | 595.0 (from 598.5) | 1000.0      |
| Sarah Albright  | —             | —             | —      | —      | —      | 0, confirmed       | 0.0         |
| Marta Kowalczyk | Not entered   |               |        |        |        |                    |             |
| Gary Novak      | 1:56.2        | 1:41.7        | 1:35.4 | 1:28.0 | 0      | 401.3              | 674.5       |

**Single rows for other tasks**

| Task      | Typed                             | Counted                                                | Raw score |
| --------- | --------------------------------- | ------------------------------------------------------ | --------- |
| A (`A10`) | 4:12.3                            | 4:12.3                                                 | 252.3     |
| C (`C3`)  | 0:45.0, 0:50.0, 0:35.0            | The same                                               | 130.0     |
| E (`E10`) | Credited 0:45, 0:50, 0:47         | The same                                               | 142.0     |
| H         | 1:03.0, 3:59.0, 3:02.0, 1:30.0    | 1:00 of 1:00, 3:59 of 4:00, 3:00 of 3:00, 1:30 of 2:00 | 569.0     |
| K         | 1:01.0, 1:28.5, 0, 2:20.0, 3:05.0 | 1:00, 1:28.5, 0, 2:20, 3:00                            | 468.5     |

## Choosing what the page shows

This section is what makes F3K more than a one-off. Earlier disciplines only added or removed a column, and the page could ask which discipline it was. That stops working here, because **two rounds of the same contest need different fields**.

**The rule:** the page asks "which fields does this task have?", never "is this F3K?". The path is contest → discipline → **the round's task** → fields. A discipline without tasks, such as F5J, behaves as if it had one task in every round.

Please define the page as two parts:

- **The frame,** the same for every discipline: shell, navigation, context strip, pilot, results, status, row actions, save and lock behaviour.
- **The entry area,** chosen by the task: the task header, the input columns, the entry panel, and the words and units of what is typed.

### What the other disciplines will need

For background only. **Do not design these screens.** Use the table to check that the frame would survive them.

| Entry shape            | Used by                                                   | What is typed                         | Best result     |
| ---------------------- | --------------------------------------------------------- | ------------------------------------- | --------------- |
| One time and a landing | F5J, F3J, ALES, Thermal, F3L, F5L today; **F3B Duration** | A time, a landing, sometimes a height | Highest points  |
| **A list of attempts** | **F3K**                                                   | One to five times                     | Highest points  |
| One count              | **F3B Distance**                                          | Whole legs of 150 m                   | Most legs       |
| One precise time       | **F3B Speed**, **F3F**                                    | A time to 1/100 s                     | **Lowest** time |

**F3B:** every round has all three tasks, Duration, Distance and Speed. They are not attempts. Each has its own groups, its own score out of 1000 and its own re-flight, and the three are added for the round.

**F3F:** slope racing over ten legs, normally of 100 m. Pilots fly one at a time in a drawn order. The whole round is one group unless weather interrupts it, so scores are likely to arrive one by one instead of as a stack of slips.

What this asks of the F3K design:

- **Leave a place for choosing a task inside a round.** F3K has one task per round, so it only displays it. F3B would need to pick one of three between the round and the group. The task header should be able to become that control without moving the page around.
- **Do not build "higher is better" into the frame.** No bars, arrows or "best" markers that assume it.
- **The Raw score column always shows points.** What is typed may be times or legs, but the column does not change its unit from task to task. How F3B Speed and F3F, where the lowest time wins, get their raw points is left to those designs.
- **Take decimals from the field:** whole seconds, tenths or hundredths.
- **Make each penalty optional.** F3K has no Flight Penalty, and other tasks may not have one either.
- **Leave room for zero conditions.** F3K has none, but F5J and others do, and F3B and F3F may. The task decides whether there are any.
- **Do not assume a small group.** An F3F group could be the entire contest.

In the rationale, include a short table: each part of your F3K screen, whether it belongs to the frame or the entry area, and what decides it (contest, discipline, task or field).

## Out of scope

- F3B and F3F screens.
- Choosing tasks, which has [its own brief](matrix-f3k.md). This page only shows the task and links to the Matrix page.
- The participant self-scoring form for F3K. It is a separate, phone-first design, but should be able to reuse the wording and the attempt states from here.
- Printed score cards and scoring sheets, standings, public results, and countdown or signal timing.
- Phone layouts. In the rationale, say in a sentence or two how five attempts would stack in the app's card layout for narrow widths.

## Deliverables

1. **The two layout options** for Task G, tablet landscape at 1280px, with the group part way through entry. Recommend one, then use it for everything below.
2. **The same page for other tasks:** A (one attempt), C (three), E (poker), H (sorted targets) and K (ordered targets with a zero in the middle).
3. **Medium width,** 1180 × 820, for Tasks A and G. Also Task G at 130% text.
4. **The task header:** normal, no working time (Task C), no task set, task fixed, and the task changed while rows were unsaved. The round picker with tasks.
5. **Attempt states:** empty, time, over the most, zero, invalid. Show an empty attempt and a zero side by side.
6. **Row states:** not entered, partly typed, valid preview, total limited, total over the working time, fewer attempts than allowed (saved), clearing the attempts, the inline zero confirmation, a confirmed zero, official and locked.
7. **Entry details:** the keyboard path for one and for five attempts, and a time being parsed as it is typed (`158.2` reads 1:58.2).
8. **Penalties:** the cumulative penalty with its guidance list.
9. **Shared states where F3K changes the content:** a stale revision comparing attempts, and Score check with fewer attempts than allowed (Task G) and a poker score with no credited time.
10. **One dark frame,** Task G part way through entry.
11. **A short rationale:** the layout choice, how it behaves from one to five attempts, how colour independence is achieved for the attempt states, the frame and entry area table, and any new components or tokens.
12. **Questions and ambiguities you hit.** List them; don't silently resolve them.

## Open questions

Propose an answer to each in the design. The product owner decides.

1. An F3K pilot or director has not reviewed these screens yet. Which choices would you most want them to test?

## Sources

When this brief and a requirement document disagree, the requirement document wins.

- [F3K scoring rules](../../../business-requirements/disciplines/f3k.md) and [research findings](../../../research/f3k/findings.md).
- [ADR 0009: F3K round tasks and attempts](../../../../docs/adr/0009-f3k-tasks-and-attempts.md), including what F3B can reuse.
- [Official scoring requirements](../official-scoring.md) and [ADR 0002: score entry layout](../../../../docs/adr/0002-score-entry-layout.md).
- [The original scoring screen brief](scoring.md).
- FAI Sporting Code Section 4, Volume F3, June 2026: F3B.2 for F3B, F3F.1 for F3F. F3F has no requirements document in this project yet.
- Implementation: [#1278](https://github.com/mikejr83/rc-soar-score/issues/1278). Task planning is [#1277](https://github.com/mikejr83/rc-soar-score/issues/1277), and self-scoring is [#1282](https://github.com/mikejr83/rc-soar-score/issues/1282).
