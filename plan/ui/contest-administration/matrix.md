# RC Soar Score User Interface - Matrix

The matrix and draw page is located at the route: `/contest-administration/contests/:id/matrix`.

The matrix view shows one contest matrix revision with round and group navigation. Each assignment displays pilot number when assigned, pilot name, team, lane when enabled, and assignment status. Non-flying participants are not assigned score slots.

The director can inspect the fairness summary, add future rounds, redraw permitted unscored rounds, and move or replace pilots only where the matrix and lifecycle rules allow it. Any action that affects a scored assignment is blocked or routed to the explicit correction/re-flight workflow; the UI must not silently reinterpret existing scores (moving a pilot is the one exception, below). **Exception (per ticket 021):** the director may explicitly re-draw rounds that already have scores. This is available on this page as a warned action: the UI defaults to and steers toward future (unscored) rounds, and selecting scored rounds requires acknowledging a high-importance warning that those rounds' recorded scores will be invalidated and removed. On confirmation the affected round's score placeholders/attempts are voided to audit history and the round is reset to not-flown with new groupings. **First release (#264):** the page has two actions, Add rounds and Redraw unscored rounds. There is no round picker: a redraw starts at the first round after the last one with scores, so with nothing scored it replaces the whole matrix. Redrawing rounds that have scores (the exception above) is #616.

For seeded man-on-man, the view shows preliminary rounds, whether scores are complete and validated, and whether the next seeded round can be drawn. A draw operation shows the target rounds, configuration revision, matrix revision, and warning before confirmation. The result displays success, rejected constraints, or a recoverable failure without losing the prior matrix.

When a sync brings changes, the page shows them without being reopened. It waits while an Add rounds or Redraw form is open, while something in the first-draw form has been changed, and while a draw, a pilot move or a task change is under way, and shows them right after. A first-draw form that nobody has changed does not hold them back. If the director starts one of these while the changes are still loading, the page keeps what it shows and loads them again afterwards.

## Round tasks (F3K only)

This page is where the director changes the task of a round after the wizard. The rules are in [f3k.md](../../business-requirements/disciplines/f3k.md#choosing-and-changing-tasks) and the design brief is [matrix-f3k.md](briefs/matrix-f3k.md). Tasks are saved in the contest configuration by round number, apart from the draw.

**In the forms:**

- The first draw, Add rounds and Redraw forms list the rounds they draw with their tasks. Add rounds and Redraw also name the task of the round before, and their warnings and suggestions count the whole contest.
- Drawing needs a task in every round. Until then the draw button is off, with the rounds that need one and a link to the first of them beside it.
- The first draw starts with as many rounds as there are saved tasks, and takes at most 50. **Save tasks** saves them without drawing. It also works while something else blocks the draw, such as too few pilots, but not when the contest is locked or completed.
- Lowering the rounds names the tasks that go. Raising them again before saving or drawing brings the tasks back.
- The confirmation lists the tasks. The tasks are saved before the draw starts. If the draw then fails or is cancelled, the page says that the tasks are saved and nothing was drawn, and the form stays filled in.
- A redraw keeps the tasks. With fewer rounds it removes the tasks of the removed rounds, and names them in the form and the confirmation. They are removed only after the redraw succeeded, so a failed redraw never leaves a drawn round without its task.
- A group of fewer than 5 pilots gets a warning that names the cause, as in the wizard. It never blocks.
- Leaving with unsaved tasks asks first, also when a lower number of rounds hides them.

**On the drawn matrix:**

- Each round heading shows the task and its working time or launches. It is the only place that shows the tasks after the draw; there is no separate task list.
- Pressing it shows what the task asks for, with **Change task**. A change saves at once and leaves the groups alone. The page then says so, and reminds the director that printed score cards and sheets still show the old task. There is no Undo: the director changes the task again.
- If someone else changes the round's task while the director is choosing, nothing is saved. The page shows the new task and asks to choose again.
- The task of a round with a score is fixed. The dialog says why, and that removing every score of the round releases it.
- A drawn round without a task, for example from an import, is marked and named above the matrix.
- A task change is not reported as a configuration change since the draw.

## Moving a pilot (#263)

The highlighted pilot's tile has a "Pilot actions" menu with **Move**. It is off, with the reason beside it, when administration is locked or the contest is not Ready or Running. A late add is not done from the matrix: a pilot added on the participants page is seated in every round by the late placement call.

The Move dialog asks for a round, a group, a lane when the contest uses lanes, and a required reason. A move is sent with a client-generated id, so a retry cannot move twice, and the returned matrix replaces the grid.

- **Any group of any current round can be chosen** except the ones below, including a group that has scores and a round that appears completed. Those are marked **Not ideal** with the reason, as is a group with a teammate (when team protection is off). Every other group is marked **Recommended**.
- **Cannot be chosen:** a group the pilot already flies in (their current group, or the group they hold in the target round); a locked group or a group of a locked round ("unlock the group first"); a group with a teammate when team protection is on. There is no lock override in the UI, and a pilot in a locked group or with a locked score cannot be moved until it is unlocked.
- **A scored assignment can be moved.** The dialog warns that the score is discarded (the server keeps it in the history as a reset), that this is not the standard way to correct a flight, and asks the director to check; the confirm button reads "Discard score and move".
- A moved pilot shows a **Moved** label (icon and text) in the grid; the pilot panel lists the reason.
- A refused move leaves the grid unchanged and the dialog open with what was entered. A refusal that means the matrix or contest changed offers Reload.
- No drag and drop.

Re-flight groups are shown with their source group and re-flight number (for example "Group B, Re-Flight 1") in the order set out in [`reflights.md`](../../business-requirements/flight-group-management/reflights.md#placement-of-re-flight-groups). A cancelled re-flight is not shown; its original flights show as normal. Redraw and late additions skip re-flight groups.
