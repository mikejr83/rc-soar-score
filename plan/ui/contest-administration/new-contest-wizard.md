# RC Soar Score User Interface - New Contest Wizard

The wizard is a guided way to create a contest. It is not the only configuration surface. A step may be revisited before creation, and the contest configuration page remains the authority for later changes.

The wizard saves a local draft between steps. A draft is not a contest, does not appear in contest lists, and does not affect scoring or publication. Required fields are validated before advancing. Validation errors are shown next to the field and summarized at the top of the step. The user can navigate back without losing valid values.

This wizard page is located at the route `/contest-administration/contests/new`.

## Step 1: Contest details and copy source

Required fields:

- Contest name.
- Start date and end date.
- Venue or host.

Optional fields:

- City, state/province, and country.
- Time zone, defaulting to the device or browser time zone with an explicit selection available.

The user may choose not to copy an existing contest, copy configuration only, copy configuration and all pilots, or copy configuration and select a subset of pilots for a fly-off. Local contests are available without connectivity; public contests are searchable only when the service is available and are copied as input data, not as a new public projection. The source contest, selected copy mode, and any selected pilots are shown in the summary.

Copying never copies scores, matrix assignments, publication history, invitations, deletion state, or audit history. Copied values remain editable in later steps. If the source cannot be loaded, the user can remove the source and continue with a new contest.

## Step 2: Discipline

The user selects one supported discipline. The selection card shows the discipline name, task type, default target or working time, landing-bonus summary, and discipline-specific rules. The supported choices are F5J, F3J, ALES, Thermal Duration, F3L, F5L, and F3K. F3L and F5L show both of their times: the maximum flight time and the working time. F3K has no single task and no landing bonus: its card says that every round flies its own task and that it adds a Tasks step. Unsupported or placeholder disciplines are not selectable.

Changing discipline clears incompatible discipline-specific values and requires confirmation. The confirmation lists what is lost, including the tasks of an F3K contest. The selected discipline supplies defaults, including the default dropped round (after round 5 for F3L, after round 6 for F3J, F5J and F5L); contest-specific overrides are configured after creation.

## Step 3: Participant options

The user selects the options that define contest-specific participant data:

- Teams.
- Contest pilot numbers.
- Classes.
- Contest roles.
- Pilot models.

All options default to disabled unless copied from a source contest. If teams are enabled, the number of pilots counted for the team score is required and must be a positive integer. Team protection is available only when teams are enabled. If models are enabled, the later participant step lets the director add one or more models for each pilot. Models are optional.

The step also displays whether the option changes participant selection requirements. Disabling an option removes only its new-contest draft values; it does not modify a source contest.

## Step 4: Participants

The participant list shows selected pilots and non-flying participants. Each row may show name, email status, role, class, team, pilot number, and model according to the options selected earlier. A participant must be selected only once.

An autocomplete field searches by name or email. Search order is:

- Offline without connectivity: local participant data.
- Offline with connectivity: remote participant data first, then local participant data.
- Online: remote participant data.

The UI identifies whether a result is local, remote, or already selected. It must not expose participant email to users who are not permitted to see it.

`Add participant` opens the participant editor in creation mode and returns to this step after a successful save. The new participant is selected automatically. Cancel returns without changing the list.

### Participant row rules

When teams are enabled, each pilot can be assigned to a team by name. Typing a new name creates the team. A pilot with no team name is unassigned, which is not an error. Team names are case-insensitive for matching and are normalized for comparison. A team control offers existing teams and a free-text value. The display may use a short avatar, but the full name must remain available as text or an accessible label.

When classes are enabled, each pilot can have a class. A pilot without one gets a notice and does not block continuation. Class names are compared case-insensitively and displayed in title case. Previously entered classes are offered as suggestions.

When roles are enabled, new participants default to the immutable `Pilot` role. The role selector lists the configured roles. Non-flying roles do not receive score rows, but may be associated with a team and may enter team scores later when authorized.

When models are enabled, the director can add one or more models for each scoring pilot, from the models already on that person's profile or by typing a new one. A model has a name, an optional manufacturer, an optional model ID the contestant applied, and an optional contest ID the director applied (for example a serial number). Non-flying participants get no models. A pilot with no model shows a notice on the row and in the step summary; it never blocks continuation, creating the contest, the draw, or adding participants later.

Pilot numbers are assigned at the first draw, not in this wizard. The wizard may preview the expected numbering but must label it as provisional.

The contest requires at least two scoring pilots. Fewer than three pilots shows a warning that groups per round should normally be set to one; it does not by itself block continuation. The step does not block continuation for a missing class or model. Missing team, role or other configured participant data is handled as before.

## Step 5: Scoring and publication defaults

The wizard displays discipline defaults for review and permits values that are explicitly allowed during initial configuration:

- Group-score mode: raw, normalized, or time where supported.
- Rounding or truncation and decimal precision from 0 through 3.
- Dropped-round policy.
- Participant score-review requests enabled or disabled.
- Scores become official: at end of round (the default of a new contest), at end of flight group, or manually. It says when the contest accepts pilots' submitted scores on its own, and is independent of the public update policy below.
- Public update policy: automatic, round completion, or manual.

The contest is created unpublished with private visibility. Publication and visibility changes are performed on the contest configuration page. This step does not send data to the public site.

## Step 6: Draw options

The step collects:

- Draw mode: `Man on Man` or `Seeded Man on Man`.
- Groups per round.
- Rounds. The field is not called preliminary rounds, because the contest may be a fly-off.
- Lane mode: none or random. F3K is flown without launch lanes, so it is none and cannot be changed.
- Team protection when teams are enabled. It is not available together with `Seeded Man on Man`; selecting one disables the other and explains why.
- Allow back-to-back flights (a pilot may fly the last group of one round and the first of the next). It is on by default. Turning it off applies the constraint, shows a notice that the fairness of the draw will decrease, and the wizard warns when the contest is too small for the constraint.
- Preliminary seeded rounds when seeded mode is selected.

Groups per round is a positive integer. The control displays the calculated minimum and maximum pilots per group and updates them as the value changes. It must prevent a configuration with fewer than two scoring pilots in a group. Team protection may increase the minimum groups per round and the UI must show that constraint. Turning team protection off brings back the number of groups it raised, unless the director typed another one since. When the largest team needs more groups than the pilots can fill, no number of groups works: the step says so, and asks the director to turn team protection off, change the teams or add pilots.

The number of rounds is a planning value. In seeded mode, the preliminary seeded-round count defaults to one and cannot be less than one. The wizard labels values that may be changed or extended after the contest starts.

Draw mode, team protection, lane mode and the preliminary seeded rounds are stored in the contest configuration. Groups per round, the back-to-back constraint and the number of rounds (outside seeded mode) are set when the matrix is drawn (see `plan/data-model/contest-options.md`), so the wizard keeps them as suggestions that prefill the draw.

The wizard itself does not draw a matrix. Matrix creation is an explicit director action after the contest exists and all configuration is valid: either `Create contest and draw matrix` on the last step, or `Draw matrix` afterwards.

For F3K the draw is always `Man on Man`: the step shows it as a fact instead of a choice, and a seeded mode left over from a copied contest or another discipline is not used. The step warns, without blocking, when:

- a group would have fewer than 5 pilots. It says why: too many groups, too few pilots, or team protection forcing the number of groups;
- there are fewer than 5 rounds. A preliminary contest should have 5 or more, but a fly-off or a club contest can have fewer.

An F3K contest can have at most 50 rounds in the wizard, because each round is a row to fill in the Tasks step.

## Step 7 (F3K only): Tasks

For F3K the wizard has a Tasks step after Draw options, so Summary and creation is step 8. Other disciplines do not have it and keep 7 steps. The step lists the rounds entered in Draw options. The director picks a task for each one, or uses `Suggest tasks` to fill the empty ones at random, and can change any of them. Each round shows its task, variant, working time (the number of launches for Task C) and a short description.

- **Every round needs a task.** A round without one blocks Continue and both create buttons, with an error on the row and a summary at the top.
- **Warnings never block:** the same task in neighbouring rounds, Task M, fewer than five different tasks in five or more rounds, and fewer than 5 rounds.
- **`Suggest again`** replaces the button when no round is empty. It asks first, and keeps every round that has Task M.
- **Changing the number of rounds:** more rounds add empty rows and the step needs attention. Fewer rounds hide the last rows. Their tasks come back if the number is raised again before the contest is created. Only the rounds of the contest are saved with it.
- **A copied contest** brings its tasks, and the step says which contest they came from. `Clear all tasks` empties the list and can be undone.
- **Changing the discipline** clears the tasks.

The tasks are part of the local draft and are stored in the contest configuration. The rules are in [f3k.md](../../business-requirements/disciplines/f3k.md#choosing-and-changing-tasks) and the design brief is [matrix-f3k.md](briefs/matrix-f3k.md).

## Last step: Summary and creation

This is step 7, or step 8 for F3K. The summary shows contest details, copy source, discipline, participant count, enabled participant options, teams and classes when enabled, scoring defaults, draw options, the preliminary round/group calculations, and for F3K the task of every round. Each section has an edit action that returns to its step.

The primary action is `Create contest and draw matrix`, with `Create contest` as the secondary action. Both are disabled while required validation fails. Creation produces a contest in `Configuring` with unpublished/private visibility, closed participant scoring, and an unlocked administration state. No matrix or score is created.

After `Create contest and draw matrix`, create the contest, then draw on the matrix page with the wizard's rounds (the preliminary seeded rounds for a seeded draw) and groups, without a confirmation dialog and with the usual progress and cancel; a successful draw opens the contest workspace. If the draw fails or is cancelled, stay on the matrix page with the values filled in and say that the contest is saved. The draw never restarts by itself after a reload.

After `Create contest`, navigate to contest configuration and show a confirmation that the contest exists, the matrix has not been drawn, and discipline overrides and remaining configuration can now be reviewed. If creation fails, retain the wizard values and show a retry action. A duplicate submission must not create duplicate contests.
