# Design brief: F3K tasks and matrix — Soar Score (Contest Administration app)

Date: 2026-12-29. For the design tool. It extends the existing New Contest wizard, Matrix, Workspace and Configuration designs; it does not replace them.

## What you're designing

Soar Score is a scoring and management suite for RC sailplane (glider) soaring contests. In its contest director's app, the director creates a contest in a **wizard**, then draws the **matrix**: the schedule that splits the pilots into groups for every round.

**F3K needs one more thing.** It is hand-launched gliders, and each round flies a different **task**, such as "last flight" or "five longest flights". Every group in a round flies the same task. So an F3K contest needs two things before it can be flown:

| Part          | Answers                            | Who decides                                           |
| ------------- | ---------------------------------- | ----------------------------------------------------- |
| **Groups**    | Who flies with whom in each round? | The app draws them, as in every discipline            |
| **Task list** | What does each round fly?          | The director, by hand or with help from Suggest tasks |

The task never affects who flies with whom. The director can redraw groups and keep the tasks, or change a task and keep the groups. **On screen, though, the two belong together: every round has a task before it can be drawn.** The director should never find a drawn round with no task.

I need one **task list editor** and the places it appears:

1. A new **Tasks step** in the New Contest wizard.
2. The **Matrix page**: the draw form, the drawn matrix, adding rounds and redrawing.
3. A **Choose tasks card** on the Workspace, for the rare contest that has rounds without tasks.
4. A **read-only summary** on the Configuration page.

**Start from the existing designs** in the RC Soar Score Design project. Add the F3K work as new files. Do not change the existing ones.

**Users:** contest directors. They plan at home, often days ahead because some publish the task list before the contest. They change tasks at the field, on a **tablet**, in bright sun, often **offline**, when the weather turns. They know F3K, but not every director remembers what each task letter means.

## What stays the same

- The app shell, the wizard frame (step list, footer, saved draft, validation summary) and the other wizard steps.
- The draw itself, its progress and cancel, the fairness summary, moving a pilot, the pilot highlight, find and filter.
- Loading, unavailable, conflict, locked and not-permitted patterns.
- **Every other discipline.** F5J, F3J and the rest never see a task, a Tasks step or an empty space where one would be.

**Visual language:** Flutter, Material 3, the existing theme tokens, light and dark. Never use colour alone for state: every state has text plus an icon or shape plus an accessible label. Full keyboard access and visible focus. Touch targets are at least 48dp. Screens must hold up at 130% text.

## The tasks

There are 14 tasks. Five have variants, chosen after the task. The **working time** is the period in which the group may fly.

| Task                     | Working time | Variants                                 |
| ------------------------ | ------------ | ---------------------------------------- |
| A: Last flight           | 10:00        | 10:00 or 7:00                            |
| B: Last two flights      | 10:00        | 10:00 (4:00 each) or 7:00 (3:00 each)    |
| C: All up, last down     | None         | 3, 4 or 5 launches                       |
| D: Two flights           | 10:00        | —                                        |
| E: Poker                 | 10:00        | 10:00 or 15:00                           |
| F: Three longest of six  | 10:00        | —                                        |
| G: Five longest flights  | 10:00        | —                                        |
| H: One, two, three, four | 10:00        | —                                        |
| I: Three longest flights | 10:00        | —                                        |
| J: Last three flights    | 10:00        | —                                        |
| K: Big Ladder            | 10:00        | —                                        |
| L: One flight            | 10:00        | 10:00 (up to 9:59) or 7:00 (up to 6:59)  |
| M: Huge Ladder           | 15:00        | —. Defined for fly-offs. Never suggested |
| N: Best flight           | 10:00        | —                                        |

In Task C the whole group launches together several times, and each launch has its own window. Show the number of launches where other tasks show the working time.

### Descriptions

Use this text as it is. Values in braces follow the variant. It is the same wording as in the self-scoring app.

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

## The task list editor

This is the main thing to design. The wizard and the Matrix page use the same editor.

It lists one row for each round, in round order. A row shows the round number, the task's letter and name, its variant, its working time and its description. The number of rounds is not set here: it comes from the wizard's Draw options step, or from the field above the editor on the Matrix page.

The director must be able to:

- **Pick a task for a round.** The picker shows all 14 tasks with their descriptions, says which are already used ("Used in round 2"), and asks for a variant where there is one.
- **Change any task,** whether it was picked or suggested. There is no difference between the two afterwards.
- **Fill the list with Suggest tasks.**
- **See the whole contest at a glance:** what is flown, in what order, and what still needs a task.

### Suggest tasks

A button that fills the rounds with random tasks.

- With empty rounds, it fills only those. Tasks already chosen stay.
- With no empty rounds, it becomes **Suggest again** and replaces every task that can still change, except Task M. It asks first, because it discards the director's choices, and says which rounds keep Task M.
- It never gives two rounds in a row the same task. A task may come back later in the contest.
- It uses at least five different tasks when the contest has five or more rounds, because the F3K rules need five. It never picks Task M.
- For a task with variants it picks 10:00, or 3 launches for Task C. The director can change the variant.
- There are no filters or settings. A director who doesn't like a suggestion changes that round.

Announce the result to screen readers, for example "6 tasks suggested".

### Row states

| State                        | When                                          | What the row needs                                                                      |
| ---------------------------- | --------------------------------------------- | --------------------------------------------------------------------------------------- |
| **Needs a task**             | Nothing chosen yet                            | Clear, but not an error until the director tries to continue or draw                    |
| **Chosen**                   | The normal state                              | Task, variant, working time, description, a way to change it                            |
| **Same task twice in a row** | The round before or after has the same letter | A warning that names the other round. Two variants of one letter count as the same task |
| **Task M chosen**            | The director picked it                        | A warning: the rules define it for fly-offs                                             |
| **Fixed**                    | The round has at least one score              | Not editable. Says "Fixed: this round has scores"                                       |

A task that comes back later is normal and gets no warning; the picker's "Used in round 2" is enough. The list as a whole shows one more warning when a contest of five or more rounds has **fewer than five different tasks**, and another when the contest has **fewer than five rounds**. All of these are **warnings and never block**. A **missing task always blocks** continuing and drawing.

### The layout question

A description can be one short sentence (Task L) or five lines (Task E), and a contest can have 3 to 15 rounds. **Explore two layouts and recommend one:**

1. **Descriptions always visible** in each row. Nothing is hidden, but the list is long.
2. **Compact rows** that open to show the description. The whole contest fits on one screen, but the explanation takes a tap.

Show both with 6 rounds, including Task E, and say how the recommended one holds up with 15.

## 1. Wizard: the Tasks step

The step exists only when the discipline is F3K. It follows Draw options, where the director enters the number of rounds, so an F3K contest has **8 steps** and the others keep 7:

1 Details & copy source → 2 Discipline → 3 Participant options → 4 Participants → 5 Scoring & publication → 6 Draw options → **7 Tasks** → 8 Summary & create

- Show how the step list changes when F3K is selected in step 2, and when the director changes to another discipline. The existing "change discipline" confirmation must also say that the tasks will be cleared.
- The step opens with an empty list for a new contest. Suggest tasks and picking by hand are equally valid ways to start, so neither should look like the only one.
- **Every round needs a task to continue.** Use the wizard's existing validation: inline on the row, plus the summary at the top.
- **When the number of rounds changes** in step 6: more rounds add empty rows, and the step shows Needs attention. Fewer rounds drop the last rows. If the director raises the number again before creating, bring their tasks back.
- **A copied contest** brings its tasks. Say where they came from. For a fly-off the director will usually want different ones.

**Draw options (step 6) changes for F3K:**

- **F3K is always Man on Man.** Do not offer Seeded Man on Man, and do not show it disabled. One quiet line can state the mode.
- **Warn when a group would have fewer than 5 pilots,** the smallest group in the F3K rules. It never blocks. The existing limit of 2 pilots still blocks.
- **Team protection can force small groups.** With 12 pilots and a team of 3, it needs at least 3 groups, which leaves 4 pilots in each. The warning should say why, and that turning team protection off allows larger groups.

**Summary (step 8):** a Tasks section with the full list in short form and an Edit action.

Both create buttons work as they do today:

- **Create contest and draw matrix** creates the contest, draws on the Matrix page without asking again, and then opens the Workspace. Every round already has its task.
- **Create contest** opens the Configuration page. The tasks are saved with the contest.

## 2. The Matrix page

After the wizard, this is where the director changes tasks.

### Before the first draw

The draw form gains the task list editor, below the number of rounds and groups per round.

- The rounds and tasks chosen in the wizard are filled in. On a later visit, the number of saved tasks sets the number of rounds.
- **The list follows the number of rounds.** Raising it adds empty rows. Lowering it removes the last rows; say which tasks will go.
- **Draw matrix** needs a task in every round. If one is missing, explain it beside the button and lead to the row, using the form's existing pattern.
- The director can also **save the tasks without drawing**, for example to settle the list a week before the contest. This is a secondary action. Drawing also saves the tasks.
- Leaving with unsaved tasks uses the existing unsaved-changes prompt.
- The confirmation dialog adds the tasks to the pilots, rounds and groups it lists.

**One action, two results.** The director presses Draw matrix once, but the tasks are saved before the groups are drawn. If the draw fails or is cancelled, say so plainly: "Your tasks are saved. The matrix was not drawn." Everything stays filled in.

### The drawn matrix

- **Each round heading shows its task:** letter, name, and working time or launches. It joins the round number, status, lock, drop marker and pilot count already there. On a tablet three rounds must still be visible side by side, so long names need a plan ("H: One, two, three, four"). The letter must never be cut off.
- **Opening the task** from the heading shows its description and, while it can change, **Change task**. It uses the same picker.
- **Changing a task takes effect at once and leaves the groups alone.** Say both. If cards or sheets may already be printed, remind the director that they show the old task.
- **A round with scores is fixed.** Show why, and that removing every score of the round would release it.
- Changing a task must **not** trigger the "configuration has changed since the draw" banner.
- ~~Show how the director reviews the whole task list after the draw without scrolling across every round.~~ Dropped: the round headings are enough (see [Open questions](#open-questions)).

### Adding rounds

The Add rounds form shows the editor for the **new rounds only**, but Suggest tasks and the warnings take the earlier rounds into account. For example, the first new round should not repeat the last existing one. Every new round needs a task before Add rounds is available.

### Redrawing unscored rounds

The groups are drawn again and **the tasks stay**. Say so in the form and in the confirmation. The director can still change the tasks of those rounds here. If the redraw has fewer rounds, the confirmation names the rounds and tasks that will be removed.

## 3. Workspace: the Choose tasks card

The Workspace has one "Next step" card that tells the director what to do next. Two situations matter here:

| Situation                               | Card                                                                                         |
| --------------------------------------- | -------------------------------------------------------------------------------------------- |
| Every round has a task, no matrix drawn | The existing **Draw the matrix** card. It may mention the tasks: "6 rounds, all with a task" |
| No tasks, or a round without one        | **Choose tasks**, before Draw the matrix. It says what is missing and opens the Matrix page  |

The first is the common one: the director chose Create contest, looked at the configuration and came here. The second should be rare, because the wizard and the Matrix page both require tasks. It can still happen with a contest that was imported or changed on another device.

If a **drawn** round has no task for the same reason, the card names the round ("Round 5 needs a task"), and the round heading in the matrix shows Needs a task. That round cannot take scores until it has one.

Add tasks to the setup checklist as one item: done, or how many rounds are missing one.

## 4. Configuration: the summary

A short read-only list of rounds and tasks with a **Change on the Matrix page** link. No editing here, as with the number of groups. For F3K, the draw options do not offer Seeded Man on Man or its settings.

## Sample data

Use these values as they are.

**A new contest, 22 pilots, 3 groups (8, 7 and 7), 6 rounds**

| Round | Task                     | Shown with |
| ----- | ------------------------ | ---------- |
| 1     | G: Five longest flights  | 10:00      |
| 2     | A: Last flight           | 10:00      |
| 3     | H: One, two, three, four | 10:00      |
| 4     | C: All up, last down     | 3 launches |
| 5     | E: Poker                 | 10:00      |
| 6     | K: Big Ladder            | 10:00      |

**The same contest, running.** Rounds 1 and 2 are scored and round 3 is in progress with some scores, so all three are fixed. Rounds 4 to 6 can change. The wind picks up, and the director changes round 4 from Task C to **B: Last two flights, 7:00**. Then the director adds rounds 7 and 8: **D: Two flights** for round 7, and D again for round 8, which warns because it follows round 7. The director changes round 8 to **A: Last flight, 7:00**. Task A is also in round 2, and that needs no warning.

**A small contest,** 12 pilots with a team of 3 and team protection on: 3 groups of 4, with the group size warning.

**A long contest,** 15 rounds filled by Suggest tasks: G, C, A, N, F, K, A, H, E, J, D, G, L, B, I. Tasks A and G come back, never twice in a row, so nothing warns.

## Out of scope

- Any other discipline, including F3B, where a round has three tasks.
- The F3K scoring screen, which has its own brief ([scoring-f3k.md](scoring-f3k.md)). It shows the task and links to the Matrix page.
- The printed matrix, score cards and scoring sheets, and the public site.
- Filters or favourites for Suggest tasks, sharing or printing the task list on its own, and estimating how long the contest will take.
- Countdown and signal timing.

## Deliverables

1. **The task list editor:** the two layout options with 6 rounds, then the recommended one with 15 rounds, and at 130% text.
2. **The task picker,** with used tasks marked and a variant choice (Tasks B and C).
3. **Suggest tasks:** an empty list, partly filled, all filled, and the Suggest again confirmation.
4. **Every row state** in the table above.
5. **Wizard:** the Tasks step empty, filled and blocked by a missing task, at about 1280px and 800px. The 8-step list. Draw options for F3K with the group size warning, and with team protection as the cause. The summary section.
6. **Matrix page before the draw:** filled from the wizard, rounds raised, a missing task, unsaved tasks, the confirmation, and "tasks saved, matrix not drawn".
7. **Drawn matrix:** round headings in a small and a large contest, the task opened, changing a task, a fixed round, the whole task list, and a round that needs a task.
8. **Add rounds and Redraw** with their confirmations, including a redraw with fewer rounds.
9. **Workspace:** both next-step cards and the checklist item. **Configuration:** the summary.
10. **One dark frame:** the drawn matrix with tasks.
11. **A short rationale:** the layout choice, how groups and tasks are kept visibly separate but handled together, how colour independence is achieved, and any new components or tokens.
12. **Questions and ambiguities you hit.** List them; don't silently resolve them.

## Open questions

Both are decided (product owner, 2026-12-30):

1. Before the draw, is a separate "save tasks" action clear beside Draw matrix, or should each change save by itself, as it does after the draw? **A separate Save tasks button.** Drawing also saves the tasks first.
2. On a drawn matrix, where does the whole task list belong: above the grid, in a side panel, or in a dialog? **Nowhere.** The round headings already show every task, so there is no separate list.

Also decided: a task change after the draw has no Undo, and the warning about small groups shows in the draw forms, not on the drawn matrix.

## Sources

When this brief and a requirement document disagree, the requirement document wins.

- [F3K rules: choosing and changing tasks](../../../business-requirements/disciplines/f3k.md#choosing-and-changing-tasks), and [ADR 0009](../../../../docs/adr/0009-f3k-tasks-and-attempts.md).
- [Matrix](../matrix.md), [New contest wizard](../new-contest-wizard.md) and [Workspace](../contest-workspace.md) requirements.
- The original briefs: [matrix](matrix.md), [new contest wizard](new-contest-wizard.md), [workspace](workspace.md) and [configuration](configuration.md).
- Implementation: [#1277](https://github.com/mikejr83/rc-soar-score/issues/1277). Storage is [#1274](https://github.com/mikejr83/rc-soar-score/issues/1274).
