# RC Soar Score User Interface - Official Scoring

Official scoring is optimized for a tablet or larger screen and displays one complete group for one round at a time. Phone support is a stretch goal: the page uses the standard Material 3 window size classes, and compact widths show a stacked card per pilot instead of the grid. See [ADR 0002](../../../docs/adr/0002-score-entry-layout.md). The route identifies the contest, matrix revision, round, and group.

The scoring is performed at `/contest-administration/contests/:id/scoring`, with the round and group in the query: `?round=3&group=2` (group 1 is group A). Without them the page opens at the first group that is not completely scored.

## Navigation and grid

The page provides round navigation to first, previous, current, next, and last available rounds. Group navigation provides first, previous, next, and last groups within the selected round. The current round and group remain in the URL or route state so refresh and browser navigation restore them.

The grid includes configured pilot or lane number, team, pilot name, discipline-specific raw inputs, raw points, group points, penalty, participant-submission indicator, review-request indicator, and official status. Non-flying participants are not score rows.

Time inputs accept compact locale-aware values: `630` means 6:30 and `630.4` means 6:30.4. The field displays the parsed time and rejects impossible values without losing the original input until corrected. Time and whole-number fields request a numeric keypad.

### Fields by discipline

The form offers the fields of the discipline's scoring profile and no others:

| Field                   | F5J | F3J | ALES | Thermal | F3L | F5L |
| ----------------------- | --- | --- | ---- | ------- | --- | --- |
| Time flown, landing     | Yes | Yes | Yes  | Yes     | Yes | Yes |
| Launch height           | Yes | No  | No   | No      | No  | No  |
| Late landing            | Yes | Yes | No   | No      | Yes | Yes |
| Motor restart           | Yes | No  | Yes  | No      | No  | No  |
| Over-flight > 1 min     | No  | No  | Yes  | Yes     | No  | No  |
| Out of bounds           | Yes | Yes | Yes  | Yes     | Yes | Yes |
| Over 30 seconds late    | No  | No  | No   | No      | Yes | Yes |
| Launch limiter invalid  | No  | No  | No   | No      | No  | Yes |
| No altitude recorded    | Yes | No  | No   | No      | No  | No  |
| Time is below the limit | Yes | Yes | No   | No      | Yes | Yes |

The limit is the working time. In F3L and F5L a time over the maximum flight time is an ordinary time: it loses points and gets no warning.

In F3L and F5L, out of bounds, over 30 seconds late and launch limiter invalid exclude each other. Turning one on clears time, landing and late landing, and the zero must be confirmed before the row can be saved. Out of bounds is described as "outside the landing zone set by the contest director", not as 75 m.

### Rounds with a task (F3K)

The fields come from the round's task, not from the contest. A re-flight group uses the task of the round its score is credited to. Rules: [f3k.md](../../business-requirements/disciplines/f3k.md).

**Task header.** It stays visible while the rows scroll: the task's letter and name, which attempts to enter and in what order, the most each attempt can score, the working time and the limit on the total. Task C shows the longest accepted time instead, and poker explains credited times. While the round has no score the header links to the Matrix page, the only place a task is changed. After that it says "Fixed: this round has scores".

**No task.** The header says why the round can't take scores and links to the Matrix page. The pilots stay listed, closed for entry. The round picker and the breadcrumb name each round's task, or say that it has none.

**Row.** Pilot, scores and status are on the first line, and one field for each attempt the task allows on the second. On a narrow screen the attempts form a grid under the pilot. There is no landing, launch height, zero reason or `Flight Penalty`.

**Attempts.** An empty field is not flown, and `0` is a scored zero. A time over the most an attempt can score is kept as typed, and the field says what it counts for. Task H says which target each time was matched to, without moving it. These can't be saved:

- An invalid time, or one longer than the task makes possible. A time equal to the working time is accepted.
- An empty attempt before a filled one.
- A total over the working time. This is shown on the row, because no single attempt is wrong. Task C has no such limit.
- A `0` in poker.

Fewer attempts than the task allows is valid.

**Entry panel.** It shows how the score adds up, including the limit on the total, and has Clear attempts, the `Cumulative Penalty` and a reference list of penalties. The app never applies a penalty itself.

**Keyboard.** Enter goes through the attempts, then saves and opens the next pilot who is not entered. On an empty attempt after a filled one, the first Enter asks and the second saves. On an empty row, the first Enter asks to confirm the zero and the second saves it. The penalty and Clear attempts are reached with Tab.

**Zero.** A raw score of 0 must be confirmed in the row, without a reason. Its status then says so, unlike a pilot who is not entered.

**Score check.** Fewer attempts than allowed and a zero without attempts are listed as information. They are not counted as something to resolve. For poker only a score with no credited time is listed.

**Saved on another device.** The row compares the attempts. In a task whose attempts are entered in any order (F, G, H, I and N), the same times in another order are the same score, and nothing is shown. A different penalty always is.

**Task changed during entry.** A save names the task its times were typed for, and the service refuses it with `task_changed` if the round now has another. Then, or when the change arrives by sync or refresh, the page clears the unsaved times, lists them in a banner and asks for them again. An unsaved penalty is kept.

## Score actions

The director or local operator can enter or correct raw components only when lifecycle, administration lock, score lock, and assignment rules permit it. Save creates an auditable official revision; it does not overwrite the original participant submission. Derived scores recalculate from the stored raw values.

`Score check` reports missing entries and configurable out-of-range values without changing data. The user can mark individual rows official and lock a group, round, or contest. Lock scope and current lock reason are visible in the grid. A locked score requires the authorized correction workflow.

Participant submissions that lose to an official decision remain visible in history or the director's review details. A review request shows the proposed values, message, base revision, and approve/reject actions. Approval creates a new official revision.

The page includes loading, unsaved-edit, validation, save-failed, stale-revision, and conflict states. A failed save preserves field values and identifies whether refresh, retry, or explicit conflict resolution is required.

## Re-flights

Design rule for every re-flight dialog: a director who just wants a re-flight can click through with the defaults and no extra questions. Rules and scoring are in [`reflights.md`](../../business-requirements/flight-group-management/reflights.md).

**Entry points.** The group "more options" menu has "Re-fly group". The pilot row's "More <pilot name>" menu has "Select for Re-flight". The earlier "Re-fly round" placeholder is removed.

**Locking.** Awarding is allowed on an official score that is not locked. A lock at the score, group, round or contest level disables the action, with a message to unlock first. An open review does not block awarding.

**Re-fly group.** The dialog "Re-fly whole group?" offers Yes, No and Cancel. Yes opens the Re-Flight Group Selection page with the original group's pilots fixed (no adding, no size change, no Add Random). Each pilot has one choice, "Re-Flight granted", and at least one pilot must have it before "Create group" is enabled. No opens the draw page. Cancel returns to scoring. The copy flies right after its source group and any earlier re-flights of it.

**Select for Re-flight.** When later groups exist the dialog "Re-fly in existing group?" asks Yes (a "Select the group" dialog listing the round's groups that have not flown, a move to group) or No (the draw page with this pilot listed as granted). In the last group of the round the draw page opens directly. A move target follows the move-pilot rules: groups the pilot is already in are blocked; groups with no room or a teammate are shown as "not ideal" with the reason but are allowed. Choosing a draw when a move was available shows a deviation notice with an acknowledge checkbox.

**Re-Flight Group Selection page (draw).** The group size selector, minimum of 2 pilots, pilot search, Add Random, the per-pilot choice (Granted Re-Flight, Accepts, Declines) and decline handling follow the draw page rules in `reflights.md`. The footer has Cancel (back to scoring) and Create group. The new group goes last in the round and is named for its source group and re-flight number; for a drawn group the source group is the first claimant's group. The reason is a prefilled text area the director can accept with Enter.

**Re-flight of a re-flight.** The same menus work inside a re-flight group. The new group takes the next re-flight number and is placed after the previous one.

**Scoring page states.** A re-flight group is headed "Group B, Re-Flight 1" with its scoring state (not yet flown, in progress, scored; derived from its flights, not a stored status, because a re-flight is created ready to fly) and a cancel action. Cancel looks like an undo. A claimant's original row reads "Re-Flight granted to pilot". A non-claimant's flight that does not count is struck through in a greyed row. A claimant's unscored original does not keep the group or round open; a pending re-flight group does.
