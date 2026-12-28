# Import competitions from GliderScore

The Windows contest app can turn competitions in a GliderScore database into
contests, complete with their draw and scores. It reads the file on your
computer and never sends the file anywhere. The contests and pilots you import
sync to your account when you are signed in, like everything else you make. The
file is not changed, and GliderScore does not need to be running.

An import is a **restore**: the contest is what GliderScore held when the file
was made. Each competition you choose becomes one contest with its settings,
participants, draw, scores, re-flights, retirements and, if you want, its
final state. A competition is imported whole or not at all; there is no
half-imported contest.

## How to use it

On the **Contests** page, choose **Import from GliderScore**. The import opens as
a page with five steps. You can go back to an earlier step until you choose
**Import**, and nothing is written before that.

1. **Choose file.** Choose the GliderScore database (`.mdb`). The app says what
   it is doing while it reads the file, and you can cancel it.
2. **Competitions.** Tick the competitions to import. None are ticked to begin
   with. A competition that cannot be imported has no checkbox and says why.
   Each row says how many pilots and scored flights the competition has, and
   has notes about anything adjusted (see _What the notes mean_). For each
   ticked competition with scores, decide **Mark the contest Completed**. It
   starts ticked when the file shows a finished competition (every flown round
   fully scored) and unticked otherwise.
3. **Pilots.** Review the pilots of the competitions you chose. This is the same
   review as [importing pilots](import-pilots-from-gliderscore.md): new pilots
   are added, pilots you already have are updated, and a pilot who might be
   someone you already have is skipped until you choose. A competition needs
   every pilot who flew or was drawn in it, so **skipping one leaves that
   competition out**. The step says which competitions that affects.
4. **Review and import.** Check what will be created, replaced and left out, then
   choose **Import**. The page shows each competition while it is written. This
   cannot be cancelled.
5. **Import summary.** Read what happened to each competition, then choose
   **Finish** to go back to Contests, where the new contests are listed.

## What is imported

- The name, the venue and the date. GliderScore stores no time zone, so the
  contest uses the time zone of this computer; the end date is the start date.
- The scoring settings that Soar Score has a place for, such as the target
  time, drops and team scoring. A setting that is out of range is replaced by a
  safe value, and the list of competitions says so.
- Every participant, with their role (pilot, helper, team manager or
  competition director), start number and team. GliderScore has no team
  names, so teams are named Team 1, Team 2 and so on. Rename them afterwards.
- The draw: rounds, groups and every pilot's place as GliderScore drew it. The
  draw is a copy; it cannot be reproduced from a seed.
- Every scored flight: time, launch height, landing, penalty and motor restart
  (only F5J has a launch height, and only F5J and ALES have a motor restart). Each becomes an official score, with a record that says it was restored from
  GliderScore.
- Re-flights of whole groups. Soar Score shows each as an extra group after the
  regular groups of its round, so the group number differs from GliderScore's.
- Retirements. A pilot marked retired in GliderScore retires from the round
  after their last scored flight (round 1 when they have none); the list says
  which were worked out this way.
- The landing table the competition used. A table Soar Score ships is used
  as it is; a table of your own is brought in as a landing table of the same
  name. If you use a table of your own and want to fly more rounds, add those
  rounds to the draw in GliderScore before you import. The landing table cannot
  be changed once scoring has started, so check it before you go on scoring.
- The pilots themselves, as participants in your list.

## The final state

- **Completed ticked:** the contest is Completed and locked. Rounds after the
  last scored round (rounds nobody flew) are cancelled, all other rounds are
  locked, and scoring is closed.
- **Completed not ticked:** the contest is Running, so you can carry on
  scoring in Soar Score. A competition with no scored flights becomes Ready,
  with the draw and nothing scored.

## The check against GliderScore

Before the import is kept, Soar Score recalculates every flight and compares
it with the score GliderScore recorded. If any score differs, **nothing of that
competition is kept** and the summary lists every flight that differs (round,
group, pilot and both scores) so you can look at them. Other competitions in the same run are
not affected.

## F3L and F5L

These two classes were added from the FAI rules and a competition built by hand.
They have not been checked yet against a competition that was flown and scored
in GliderScore, so compare the results with your own before you rely on them.

- GliderScore records no working time for them. The contest uses the FAI working
  time of 9:00. A competition with a target time above 9:00 is not imported,
  because its settings do not fit together, and neither is one with a flight of
  9:00 or longer.
- GliderScore does not record why a flight scored zero. A late landing, a landing
  out of bounds or a failed launch limiter check is imported as the time and
  landing GliderScore holds, without the reason.
- A penalty is taken off the pilot's total, as in GliderScore, not off the
  flight.

## F3J, Thermal Duration and ALES

GliderScore's `DurGeneral` class is imported as Thermal Duration and `DurALES` as ALES.

- GliderScore's target time is the working time in F3J and the target time in the other two.
- A deduction of 30 points in F3J is a late landing. Any other deduction, or a deduction on a flight with a landing, is not imported.
- A Thermal Duration or ALES time more than a minute past the target is imported as an over-flight, which scores zero in Soar Score. No competition with such a flight has been checked: if GliderScore scored it, the check below stops the import.
- A penalty is taken off the pilot's total, as in GliderScore.
- GliderScore stores the score rounded to the decimals of the group score. The check compares Soar Score's score rounded the same way, and the contest keeps the unrounded score. Group scores can differ by a little when times have more decimals than group scores.
- One working or target time applies to the whole contest. A competition in which it changed between rounds is not imported.

## What the notes mean

- _GliderScore records no working time for this class_: see _F3L and F5L_ above.
- _The dropped rounds of this competition differ from the FAI rule_: the rules
  drop the lowest round once five rounds are complete in F3L, or six in F5L. The
  contest keeps what GliderScore was set to.
- _Teams are named Team 1, Team 2…_: GliderScore has no team names.
- _N pilots are marked retired_: the retirement round was worked out from the
  last score.
- _N re-flights are imported as extra groups_: see above.
- _N flights have a motor restart GliderScore did not count_: the competition
  does not allow restarts (or the file predates the setting), so the score is
  kept as GliderScore recorded it. A competition that does allow restarts
  scores such a flight as zero, as GliderScore did.
- _N rounds have flights without a score_: a round was only partly flown.
- _N flights have no time, landing or penalty_: they are imported as zeros.
- _N landing values are not in the landing table_: they are left out, and the
  check against GliderScore decides whether the scores still agree.

## What is not imported

- The history of how a score came about (who entered it, when, and any review).
  Every restored score has one record, made at the time of the import.
- Subset re-flights, flights credited to another round, and competitions whose
  tasks overlap. Such a competition cannot be imported, and the list says so.
- Publication settings, audio profiles, score locks, and a preliminary
  competition linked to another one.
- Street, post code, phone numbers, usual class and usual model of a pilot.
- GliderScore's own test pilots (last name starting with `ZZ`).
- The lane count setting. Soar Score has none; the draw uses it once.

## Which competitions can be imported

- **F5J**, **F3J**, **F3L**, **F5L**, **DurGeneral** (Thermal Duration) and **DurALES** (ALES) competitions can be imported.
- **F3B**, **F3K**, **F5B**, speed and electric classes are not supported by Soar
  Score.
- A competition is also blocked when its settings or date are missing from the
  file, its settings are not valid, nobody in it can be imported, or its scores
  are missing from the file.

The mapping was checked against GliderScore database version **6.78**. A file of
another version still imports, but the list warns that it was not tested.

## Importing the same competition again

Importing a competition again **replaces** the contest it made earlier, which
keeps its place in your list.

- A competition is recognised by its `CompID` (files from 2019 on). An older
  file has none, so the app uses the competition number with its name and date
  and, if the number matches an earlier import with another name or date, asks
  whether it is the same competition.
- If the file holds the same content as the last import, nothing is written and
  the summary says the contest is **already up to date**.
- If you changed the contest in Soar Score after the import (entered scores,
  moved pilots, changed settings), the **Review and import** step says so and you
  must tick that you understand those changes are lost before the import can run.
- A contest whose results are published cannot be replaced. Unpublish them on its
  **Publication** page first.
- A contest that has synced to the server cannot be replaced. This is a limit of
  the current version: a future release will let you delete the contest, so it can
  be imported again.

If one competition fails, the others are still imported, and the failed one
leaves nothing behind. The pilots it saved stay in your participants list.

## If something goes wrong

- _GliderScore files can't be read on this computer_: the reader
  that ships with the app could not be started. Reinstall the alpha zip and try
  again.
- _Scores didn't match GliderScore for N flights_: nothing
  of that competition was kept. Send the file and the message so it can be
  looked at, after checking the file holds nothing you cannot share. Mention
  the GliderScore version. A developer can run
  `dart run packages/soar_score_core/tool/gs_compare.dart <snapshot.json>` on a
  snapshot of the file to look into the flights that differ.
- _The import didn't go through_ or a competition says why it was not imported: send the
  file and the message, as above.
- _A participant you chose is no longer in your list_: you changed your list
  while the import ran. Import again.
