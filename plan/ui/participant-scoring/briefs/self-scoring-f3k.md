# Design brief: F3K self-scoring (score entry by pilots and helpers) — Soar Score self-scoring app

Date: 2026-12-29. For the design tool. It extends the existing self-scoring design; it does not replace it.

## What you're designing

Soar Score is a scoring and management suite for RC sailplane (glider) soaring contests. In the **self-scoring app**, pilots and their helpers enter their own scores on a phone at the flying field. It was designed for disciplines where a pilot makes one flight and one landing in a round.

**F3K breaks that.** It is hand-launched gliders. Each round flies a different **task**, and one score holds **one to five attempt times**. There is no landing score, no launch height and no Flight Penalty. I need the F3K version of six things. The last one is new:

1. **Score entry**, and the read-only view after submitting.
2. **The review request** for a submitted score.
3. **The round cards** on the pilot overview, which now name each round's task.
4. **The group results**, with up to five attempts per pilot.
5. **The team overview**, where a helper sees each pilot's next flight, which now names its task.
6. **A task description:** a short explanation of any task, for people who see "Task H" and do not remember what it asks for.

The contest director's F3K screen is already designed and approved. This is the same scoring on a much smaller screen, for one pilot instead of a group. A person who knows one should recognise the other.

**Users:** pilots, and helpers entering for a pilot on their team. They hold a phone in one hand, outdoors in bright sun, on a weak signal, often hurried.

**When they use it:** after the group has flown. They copy the times that count from a slip or a timer. The form is not a stopwatch or a notepad for use during the working time, and it does not choose which attempts count.

**What makes it hard:** typing up to five times to a tenth of a second on a phone keypad, with the keyboard covering about half the screen, when **Submit is final**. After that, only a review request can fix a mistake.

## What to start from

- **The self-scoring design:** the canvas "Soar Score self-scoring app", in particular `Entry.dc.html`, `PilotRounds.dc.html`, `GroupResults.dc.html`, `Team.dc.html` and the sheet in `LandingPicker.dc.html`. Keep its app bar, cards, chips, field style, spacing and voice.
- **The director's F3K design:** `F3K Scoring Screen.dc.html` and `F3K Scoring Screen Canvas.dc.html` in the RC Soar Score Design project. Take its attempt states, wording and decisions from here, not its layout or colours. If you cannot open that project, this brief has what you need.

**Where the released app differs from the self-scoring design, follow the app:**

| In the design files                                         | In the app: follow this                                                                                                                                                  |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Placeholder colours, marked as such in each file            | The brand values below                                                                                                                                                   |
| "Next to score" is an orange chip beside an orange button   | The chip is outlined. Only the **Enter** button is orange                                                                                                                |
| A later round says "Locked"                                 | It says "Not open yet" with a clock icon. "Locked" means the director locked it                                                                                          |
| Group results show time and score, with details in the text | They show **raw score** and **score**. F3K does not copy the app's sideways-scrolling table (see "Group results")                                                        |
| Review is only mentioned                                    | The submitted score has a review card. The request has its own page: the entry form, prefilled, with a "Changed" marker, an optional message and **Send review request** |
| Nothing for re-flights                                      | The round card and the entry form have a re-flight state                                                                                                                 |

| Brand value              | Light     | Dark                 |
| ------------------------ | --------- | -------------------- |
| Page ground              | `#F3F2F2` | `#1C1B1A`            |
| Card                     | `#FFFFFF` | `#0C0B0B`            |
| Text                     | `#201E1D` | `#F3F2F2`            |
| Secondary text           | `#605D5D` | `#B8B3AD`            |
| Borders and dividers     | `#D6D2CC` | `#4A4643`            |
| Table header rows        | `#E8E4DC` | From the brand guide |
| Buttons, orange text     | `#B83300` | `#FF6A33`            |
| Text on orange buttons   | `#FFFFFF` | `#0C0B0B`            |
| Graphics, large headings | `#E8420C` | `#E8420C`            |

These are the values in the app's theme. Use one orange fill for each region of a screen.

**New files only.** Do not change existing screens. Add yours to the same canvas on a new page named "F3K", with names that start with `F3K` and have no spaces, for example `F3KEntry.dc.html`. Adding your entries to `canvas.json` is the only edit to an existing file.

## What stays the same

Show these where they appear, but do not redesign them:

- The app bar, connection indicator, navigation between rounds, and the "All rounds for" link.
- One **Submit** for the whole score, final, then read-only. A double submit is prevented.
- Drafts kept on the phone, "Not sent yet" while offline, and refused submissions. What was typed is never lost.
- Someone else submitted first, scoring closed, locked rounds, retiring, and re-flights. A re-flight flies the round's task with the same fields.
- Preliminary and official wording, "Entered by", and the read-only cumulative penalty that only the director applies.
- Overall results, contests, landing and invitation pages, and the team standings.

**Visual language:** Flutter web, Material 3, light and dark. Design at 390px wide. Never use colour alone for state: every state has text, plus an icon or shape, plus an accessible label. Touch targets are at least 44px, and entry fields 56px. The page must hold up at 130% text without sideways scrolling.

## What is different in F3K

| Today's form                                  | F3K                                                                                      |
| --------------------------------------------- | ---------------------------------------------------------------------------------------- |
| The same fields in every round                | The fields follow the **round's task**. Round 4 may need five times and round 5 only one |
| One time                                      | One to five **attempts**, each a time, a zero, or not flown                              |
| Launch height, landing                        | Neither exists. Never show them, not even disabled                                       |
| Toggles for late landing, out of bounds, etc. | None. An attempt that scores zero is typed as `0`. No reason is asked for                |
| Flight penalty                                | None. Leave it out                                                                       |
| No score until it is submitted                | The raw score, **in points**, builds up as times are typed                               |

**Words to use:** always say **Attempt** ("Attempt 1") for one launch and landing. "Flight" already means a pilot's whole score in a round. For poker (Task E) the label is **Credited time**.

**Build the form from the task's fields, never from "is this F3K?".** Two other multi-task disciplines, F3B and F3F, come later. Do not design them. Do keep the frame of the page (app bar, summary, Submit, states) apart from the entry area (task header and fields).

## The round's task

The director chooses one task for each round, and every group in the round flies it. There are 14 tasks, some with variants, giving 20 codes. The working time is the period in which the group may fly.

| Code         | Shown as                 | Attempts | Which to enter                 | Most each can score          | Working time   |
| ------------ | ------------------------ | -------- | ------------------------------ | ---------------------------- | -------------- |
| `A10`, `A7`  | A: Last flight           | 1        | The last                       | 5:00                         | 10:00 or 7:00  |
| `B10`, `B7`  | B: Last two flights      | 2        | The last 2, in the order flown | 4:00, or 3:00 for `B7`       | 10:00 or 7:00  |
| `C3` to `C5` | C: All up, last down     | 3, 4, 5  | All, in the order flown        | 3:00                         | None           |
| `D`          | D: Two flights           | 2        | Both, in the order flown       | 5:00                         | 10:00          |
| `E10`, `E15` | E: Poker                 | up to 3  | One for each target met        | The target                   | 10:00 or 15:00 |
| `F`          | F: Three longest of six  | 3        | The longest 3, in any order    | 3:00                         | 10:00          |
| `G`          | G: Five longest flights  | 5        | The longest 5, in any order    | 2:00                         | 10:00          |
| `H`          | H: One, two, three, four | 4        | The longest 4, in any order    | 4:00, 3:00, 2:00, 1:00       | 10:00          |
| `I`          | I: Three longest flights | 3        | The longest 3, in any order    | 3:20                         | 10:00          |
| `J`          | J: Last three flights    | 3        | The last 3, in the order flown | 3:00                         | 10:00          |
| `K`          | K: Big Ladder            | 5        | All, in the order flown        | 1:00, 1:30, 2:00, 2:30, 3:00 | 10:00          |
| `L10`, `L7`  | L: One flight            | 1        | The only one                   | 9:59 or 6:59                 | 10:00 or 7:00  |
| `M`          | M: Huge Ladder (fly-off) | 3        | All, in the order flown        | 3:00, 5:00, 7:00             | 15:00          |
| `N`          | N: Best flight           | 1        | The longest                    | 9:59                         | 10:00          |

In Task C the whole group launches together, three to five times. Each launch has its own window, so there is no single working time. Say so instead of showing a blank.

### Task header

Design a compact **task header** above the fields. In order of importance:

1. **Which attempts to enter, and in what order:** "Enter the 5 longest attempts, in any order". The app never sees the other attempts, so it cannot tell whether the right ones were chosen. This line is the main protection against a wrong score. Use the director's wording, which also reads correctly for a helper.
2. The task's letter and name.
3. The most each attempt can score, and the working time.

The instruction must still be in reach while a person types the last attempt with the keyboard open. Say how: a pinned line, a short repeat near the fields, or something better. Do not spend a third of the screen on it.

### Task description

Pilots often forget what a task requires. They see "H: One, two, three, four" and do not know the details, often just before they fly. **Wherever a screen names a task, the person can open a short description of it:** the round cards, the team overview, score entry, the review request and the group results.

It holds the task's letter and name and two to four sentences: how many launches are allowed, in what working time, which attempts count, and the most each can score. No example, penalties or zero rules. The wording is settled; use it as it is:

| Task      | Description                                                                                                                                                                                                                                                                                                                                  |
| --------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A (`A10`) | Any number of launches in 10:00. Only the last attempt counts, up to 5:00. Each new launch cancels the time before it.                                                                                                                                                                                                                       |
| E (`E10`) | Call a target time before launching. Reaching it scores the target time, and the next target can be called; a missed target must be tried again and cannot be changed. Up to three targets count in 10:00. The last call may be "end of working time": one launch only, which scores the time flown if the model is still flying at the end. |
| G         | Any number of launches in 10:00. The five longest attempts count, up to 2:00 each.                                                                                                                                                                                                                                                           |
| H         | Any number of launches in 10:00, in any order. The four longest attempts count: the longest up to 4:00, the next up to 3:00, then 2:00 and 1:00.                                                                                                                                                                                             |
| K         | Five launches in 10:00, with targets of 1:00, 1:30, 2:00, 2:30 and 3:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.                                                                                                                                                         |

The other nine are in the [F3K rules](../../../business-requirements/disciplines/f3k.md#task-descriptions). E is the longest, so test the layout with it.

- **One pattern everywhere.** My leaning is a bottom sheet like the landing picker, opened from the task's name with an info icon. Propose something better if there is one.
- It opens over the page. Opening it during entry must not lose or change anything that was typed. It works offline.
- It must be easy to notice, at least 44px to tap, labelled for a screen reader ("About Task H"), and never depend on hover.
- **A row on the team overview is already one big button** that opens the pilot. Show how the description opens from there without the two getting in each other's way.
- It does not replace the instruction in the task header. The description says how the task is flown; the header says what to type.

### No task, or a changed task

- **No task yet.** The round cannot take scores. On the round card, show no **Enter** and say why: "The contest director has not set the task for this round yet." The entry page says the same if it is opened directly. Rounds open in order, so later rounds stay closed too.
- **The task changed while times were unsent.** The director can change a task until the round has its first score. Clear the fields, show a banner with the old times, and ask for them again: "Round 4 is now Task I (it was Task H). Your times for Task H were 1:03.0, 3:59.0, 3:02.0 and 1:30.0. Enter the times for Task I." The old times stay readable until the new score is submitted.
- **The same applies to a score waiting to send offline.** It must not be sent for the new task. When the phone is back online it leaves "Not sent yet" and shows the same banner. Make clear that no score was sent.

## Entering a score

### The attempt field

One field for each attempt the task uses, and no more. Each is in exactly one of these states:

| State                   | Meaning                                 | What the screen needs                                                      |
| ----------------------- | --------------------------------------- | -------------------------------------------------------------------------- |
| **Empty**               | Not flown. This is allowed              | Quiet. Must not look like an error or like a required field                |
| **Time**                | A flown time                            | The parsed time, for example 1:58.2                                        |
| **Time, over the most** | Accepted, and scored at the most        | Both values: "2:01.4, counts 2:00". It is normal and common, not a warning |
| **Zero**                | Flown, but scores nothing. Typed as `0` | A clear 0 with "Scored zero". Cannot be mistaken for empty                 |
| **Invalid**             | Cannot be submitted                     | Error border, icon and text. Keep what was typed                           |

- **Typing times.** Digits are always minutes and seconds, as in the rest of the app: `120` is 1:20, `200` is 2:00 and `158.2` is 1:58.2. The decimal separator follows the locale, so a comma must work too. Never accept plain seconds.
- **Show the parsed time** while the person types. When they leave the field, they should be able to compare it with their slip as a time (1:58.2), not as digits (158.2). Always show the tenth on a flown time, so that the column lines up.
- **Zeros:** the person types `0`. The app never asks why. **Poker does not accept 0**: a target that was not met is left empty, and the message says so.
- **Explain empty and zero once,** in a short hint: "Leave an attempt empty if it was not flown. Type 0 if it was flown but does not count."
- **Matched targets.** Tasks K and M show each attempt's target beside its label, in the order flown. Task H sorts the times itself, so each field says which target its time was matched to. That caption may change as later times are typed, but **the fields never move**.
- **Moving on.** Phone number pads often have no Enter or Next key. The next field must be visible and easy to tap while the keyboard is open. If there is a Next key or button, it goes from attempt to attempt and never submits.
- **No gaps.** An empty attempt cannot come before a filled one. Do not show this as an error while the person is still working through the fields.

### The layout: the main problem to solve

Today's form stacks a label, a 56px field and a hint, at about 115px for each. Five of those run to almost 600px, before the task header, the summary and Submit. With the keyboard open, a person would see one or two at a time and lose their place against the slip.

**Explore two layouts for five attempts and recommend one:**

1. **Rows:** one attempt per line, with the label and target on the left, the field on the right, and the caption under it. It reads downwards like a slip.
2. **Grid:** two fields to a line, with the label above and the caption below. It is shorter, but each field is only about 170px wide, and the reading order is less obvious.

My leaning is rows. The same form must look sensible for one attempt (Task A) and for five (Task G). Say whether the layout changes with the number of attempts. Show both options with the keyboard open as well as closed.

### Before submitting

Keep the "Check before you submit" card. For F3K it holds:

- **How the score adds up:** the attempts as they count, and the **raw score in points**, for example "Raw score 579.9 points". Label it as worked out on the phone and not sent yet. Do not show a group score, because it depends on the other pilots.
- **The limit on the total,** when it applies: "598.5 counted, limited to 595.0".
- **Fewer attempts than the task allows:** "2 of 5 attempts entered. The other 3 count as not flown." It is plain information. It never blocks Submit and needs no extra tap. A typed 0 counts as entered. Poker says nothing here, because fewer than three credited times is normal.
- "Submit is final", as today.

**Zero for the round.** If the raw score is zero, with no attempts or only zeros, Submit needs an inline confirmation above the button: "No attempts are entered. Jane Smith scores zero for this round." It is not a modal and asks for no reason. A form that was just opened must not look as if it is about to submit a zero, so say when the confirmation appears.

### After submitting

The read-only view shows the task, every attempt as flown and as counted, the raw score, and the round score as the server sends it. Empty attempts read "Not flown". The rest of the page stays as it is in the app: status, who entered it and when, any cumulative penalty, the review card and the link to the group results.

A confirmed zero must read differently from a round with no score.

## How scores are calculated

The design shows these results. It needs enough of the arithmetic for the live component to work.

1. Each attempt counts up to the most it can score.
2. **Task H** sorts the times from longest to shortest, then matches them to 4:00, 3:00, 2:00 and 1:00.
3. **Tasks K and M** match times to targets in the order flown. A zero keeps its place.
4. The total is limited to the working time minus one second for each attempt that scored. In Task G with five scoring attempts that is 595.0. Task C has no such limit.
5. One counted second is one point. The raw score is always in points, never minutes and seconds.
6. Group score = raw score ÷ best raw score in the group × 1000, shown to one decimal. The server works this out.

**Poker (Task E):** before launching, the pilot calls a target time. If it is met, the **target** is credited, not the time flown. For the last flight the pilot may call "end of working time", and the time flown to the end is credited. Give a short hint, because the slip may show both the called and the flown time.

### Refused values

| Problem                                                                    | Applies to                                                              |
| -------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Seconds above 59, or not a time                                            | All                                                                     |
| Longer than the working time                                               | Every task except C                                                     |
| Longer than 3:33 (from the launch signal to the end of the landing window) | Task C                                                                  |
| The times add up to more than the working time                             | Every task except C. It belongs to the **whole form**, not to one field |
| More decimals than the contest allows                                      | All. Refused, never rounded                                             |
| 0                                                                          | Poker only                                                              |
| An empty attempt before a filled one                                       | All                                                                     |

Say what is wrong and what to do: "The attempts add up to 10:25.0, more than the 10:00 working time. Check your times."

## Review request

The page and its flow stay as they are in the app. The fields are the same attempt fields, prefilled.

- A changed attempt carries the existing "Changed" marker and shows the submitted value too. That includes a time changed to 0, to empty, or from empty to a time.
- Show the raw score as submitted and as requested.
- **Order does not matter in "any order" tasks** (F, G, H, I). The same times in a different order are not a change, so **Send review request** stays off. The director's screen compares scores the same way. In the other tasks, order counts.
- A pending request is read-only, with the same markers.

## Round cards on the pilot overview

- Each round names its task ("G: Five longest flights") along with its group and lane. Pilots look here to see what they fly next, so the task matters on later rounds too, not only on the next one.
- A round without a task says so (see "No task, or a changed task").
- The longest name is "H: One, two, three, four". It must fit beside the status chip or have its own line, also at 130% text.
- Do not list the attempts here.

## Team overview

- Each pilot's next flight names its task beside the round, group and lane.
- A next round without a task says "Task not set yet".
- The Up now, Up next and Just flown marks stay the clearest thing on the row.

## Group results

- One entry for each pilot: a line with the **name, raw score and score**, and the attempts on a **second line below**. No sideways scrolling.
- Name the task at the top of the page. Replace the current explanation of time, height and landing.
- A capped time, a zero and an attempt that was not flown must each be recognisable without colour, in much less room than on the form. Propose how.
- Keep the marks for the reader's own row, a pending review, no score yet, retired, and a re-flight.
- A confirmed zero with no attempts says "Zero recorded" and "No attempts entered".

## Sample data

Use the pilots and contest from the existing design. The values are worked out; use them as they are.

**Spring Open · Round 4 · Task G: Five longest flights · Group B · working time 10:00.** The reader is Jane Smith, pilot 12, lane 1.

| Pilot       | 1             | 2             | 3      | 4      | 5      | Raw score          | Score  |
| ----------- | ------------- | ------------- | ------ | ------ | ------ | ------------------ | ------ |
| Tom Reid    | 2:00.0        | 1:59.9        | 1:59.8 | 1:59.6 | 1:59.2 | 595.0 (from 598.5) | 1000.0 |
| Li Wei      | 2:01.4 → 2:00 | 2:00.6 → 2:00 | 1:59.2 | 1:58.0 | 1:57.5 | 594.7              | 999.5  |
| Jane Smith  | 1:59.8        | 1:58.2        | 1:57.0 | 1:55.6 | 1:49.3 | 579.9              | 974.6  |
| Sam Park    | 1:56.2        | 1:41.7        | 1:35.4 | 1:28.0 | 0      | 401.3              | 674.5  |
| Ana Lopez   | —             | —             | —      | —      | —      | 0, confirmed       | 0.0    |
| Kate Brooks | No score yet  |               |        |        |        |                    |        |

Sam Park has a pending review.

**Other forms for Jane Smith**

| Case                     | Typed                                  | Counted                                                | Raw score          |
| ------------------------ | -------------------------------------- | ------------------------------------------------------ | ------------------ |
| G, fewer attempts        | 1:44.5, 1:12.0                         | The same                                               | 176.5              |
| G, total limited         | 2:00.0, 1:59.9, 1:59.8, 1:59.6, 1:59.2 | The same                                               | 595.0 (from 598.5) |
| G, over the working time | 2:05.0 five times                      | Refused: they add up to 10:25.0                        | None               |
| A (`A10`)                | 4:12.3                                 | The same                                               | 252.3              |
| C (`C3`)                 | 0:45.0, 0:50.0, 0:35.0                 | The same                                               | 130.0              |
| E (`E10`)                | Credited 0:45, 0:50, 0:47              | The same                                               | 142.0              |
| H                        | 1:03.0, 3:59.0, 3:02.0, 1:30.0         | 1:00 of 1:00, 3:59 of 4:00, 3:00 of 3:00, 1:30 of 2:00 | 569.0              |
| K                        | 1:01.0, 1:28.5, 0, 2:20.0, 3:05.0      | 1:00, 1:28.5, 0, 2:20, 3:00                            | 468.5              |

**Review request, round 3, Task H:** the submitted score is row H above, 569.0. Jane asks to change 1:30.0 to 1:50.0, which gives 589.0.

**Jane's rounds**

| Round | Task                     | Group and lane   | State          |
| ----- | ------------------------ | ---------------- | -------------- |
| 1     | A: Last flight           | Group A · Lane 3 | Submitted      |
| 2     | D: Two flights           | Group C · Lane 1 | Submitted      |
| 3     | H: One, two, three, four | Group A · Lane 2 | Pending review |
| 4     | G: Five longest flights  | Group B · Lane 1 | Next to score  |
| 5     | K: Big Ladder            | Group D · Lane 4 | Not open yet   |
| 6     | Not set                  | Group A · Lane 1 | Not open yet   |
| 7     | C: All up, last down     | Group C · Lane 2 | Not open yet   |
| 8     | E: Poker                 | Group B · Lane 3 | Not open yet   |

**Team overview:** keep the pilots, marks and flights already in `Team.dc.html`, and take each next flight's task from the round list above (round 3 is H, round 4 is G, round 5 is K). Move Kate Brooks's next flight to round 6 · Group A · Lane 2, so that one row has no task yet.

## Out of scope

- F3B and F3F forms, and changes to the forms of other disciplines.
- Recording every launch, or choosing which attempts count.
- A stopwatch, a countdown or signal timing.
- The director's screens, setting tasks, printed cards, standings and the public site. The public site should later show the same description at the top of a round's flight groups page. It has its own translations and design, so it is only noted here.
- Tablet and desktop layouts, beyond staying usable.

## Deliverables

All at 390px, light theme unless noted. The entry form is one live component: typing, parsing, captions, the raw score and the messages work.

1. **The two layout options** for Task G, part way through entry (Jane's first three times typed), each with the keyboard closed and open. Recommend one, then use it for everything below.
2. **The form for other tasks:** A (one attempt), C (three, no working time), E (poker), H (matched targets) and K (ordered targets with a zero in the middle).
3. **Attempt states** side by side: empty, time, over the most, zero, invalid, and a time being parsed as it is typed.
4. **The summary and Submit:** all five entered, fewer attempts, total limited, total over the working time, the zero confirmation, and 0 refused in poker.
5. **After submitting:** Task G with five attempts, a score with capped times, one with attempts not flown, and a confirmed zero.
6. **No task and a changed task:** the entry page without a task, the banner after a change, and a score that was waiting to send when the task changed.
7. **Review request:** nothing changed, one attempt changed, and pending.
8. **Pilot overview:** the eight rounds, and the state where the next round has no task.
9. **Group results** with the six pilots.
10. **Team overview** with a task on each next flight, including one with no task.
11. **Task description:** opened from a round card, the team overview, the group results, and score entry part way through typing. Show Tasks H and E.
12. **Dark theme:** the Task G form, the pilot overview, the group results and the task description.
13. **130% text:** the Task G form, the group results and the Task E description.
14. **A short rationale:** the layout choice from one to five attempts, how the form works with the keyboard open, how each state reads without colour, what belongs to the frame and what to the entry area, and any new components.
15. **Questions and ambiguities you hit.** List them; do not silently resolve them.

## Open questions

Propose an answer in the design. The product owner decides.

1. An F3K pilot or helper has not reviewed these screens yet. Which choices would you most want them to test?

## Sources

When this brief and a requirement document disagree, the requirement document wins.

- [F3K scoring rules](../../../business-requirements/disciplines/f3k.md) and [research findings](../../../research/f3k/findings.md).
- [Self-scoring requirements](../../../business-requirements/contest-self-scoring.md) and [participant scoring pages](../participant-scoring.md).
- [ADR 0009: F3K round tasks and attempts](../../../../docs/adr/0009-f3k-tasks-and-attempts.md).
- [The original self-scoring brief](self-scoring.md) and [the director's F3K brief](../../contest-administration/briefs/scoring-f3k.md).
- Designs: [Soar Score self-scoring app](https://claude.ai/artifact/UfEu2Y3PpMtb3Bw24fP6Je) and [RC Soar Score Design](https://claude.ai/code/artifact/ebf5e298-a2a1-4114-b4ef-10fd416b2a03).
- Decided by the product owner on 2026-12-29: the form is filled in after the group flies; fewer attempts are stated in the summary without a confirmation; a changed task clears the unsent times and lists them; group results put the attempts under the name; the released app wins over the older design files; the team overview names the task; a short task description opens wherever a task is named.
- Implementation: [#1282](https://github.com/mikejr83/rc-soar-score/issues/1282). The API is [#1281](https://github.com/mikejr83/rc-soar-score/issues/1281).
