# RC Soar Score - Flight Group Management - Re-Flights

RC soaring disciplines have rules for the granting of re-flights. Extenuating circumstances may occur which entitle a pilot to another chance to record a score. The re-flight process is generally dictated by the discipline rules but contest directors may use their discretion to dictate how the process is achieved.

Contest disciplines can define a priority for how a pilot is assigned a new group for a re-flight. The application should present to the contest director the options per the contest discipline in order for the director to make the best decision. The application should not be the definitive method for determining a re-flight group as it is not aware of all possible situations which may result in one method being used.

A re-flight can occur the following ways:

- The pilot(s) awarded a re-flight is(are) placed within another group within the same round.
- A new group for the round is created with the pilot(s) requesting a re-flight. This group is flown after all other groups have flown for the round. The group's membership is determined by a random draw of pilots. The number of pilots drawn is determined by the discipline or by the contest director.
- The original flight group is re-flown, ie re-fly the entire group.

Each re-flight is a separate flight attempt linked to its source group and credited round. It must have a type, incrementing sequence number, status, reason, creating director, and audit history. A re-flight does not overwrite the original attempt.

The re-flight lifecycle is `Proposed`, `DrawPending`, `AwaitingResponses`, `ReadyToFly`, `Finalized`, or `Cancelled`. Whether the flights have been flown and scored follows from the flights themselves and is not a status. The contest director may cancel a re-flight before it is finalized, but cancellation must not remove historical scores or responses. Once any of its flights has a score, cancelling requires an authorized score-correction. Because a re-flight is finalized automatically when all its flights are scored, a finalized re-flight is immutable; reversing it also goes through the authorized correction workflow. Cancelling an unscored re-flight needs no correction.

A re-flight is finalized automatically once all of its flights are official (an official score, whether made official by the director, by promotion or automatically under the contest's officialization option); the director does not finalize it by hand. Until then a pending re-flight group acts like any other group of the round: its scores are needed before the round and the contest can be completed.

### Cancelling a re-flight

Cancelling looks like an undo. The re-flight group disappears from the scoring page and the matrix, and the original flights return to normal. The re-flight row is kept with the status `Cancelled` and is ignored everywhere: in results, standings, completeness checks and publication of groups. The row stays available to the audit history and to the detail view (see Display of Re-Flight).

In the contest app a re-flight group is cancelled from its group menu. A move has no group of its own, so it is cancelled from the moved pilot's row, either the original or the one in the destination group. The app has no score-correction flow yet, so it does not offer to cancel a re-flight once a flight of it has a score.

### Placement of re-flight groups

A re-flight group is named for its source group and its re-flight number, for example "Group B, Re-Flight 1".

- **Re-fly entire group:** the copy flies right after its source group, and after any earlier re-flights of that group.
- **Random draw:** the new group is the last group of the round.
- **Re-flight of a re-flight:** the new group takes the next re-flight number for the source group and flies right after the previous re-flight.
- **Move to group:** no new group exists. The pilot flies in the chosen group of the round, which appears there as an ordinary flight with no re-flight heading.

## Re-Flight Scoring

This rule applies to all disciplines. Decision: [#80](https://github.com/mikejr83/rc-soar-score/issues/80). No discipline overrides the selection rule: the claimant gets the re-flight result and every other pilot gets the higher normalized score. Disciplines differ only in how a raw score is built and in the recommended re-flight group size. Any results calculation that picks the latest flight instead (the F5J stopgap tracked in [#752](https://github.com/mikejr83/rc-soar-score/issues/752)) is superseded by this rule.

When a pilot who did not claim the re-flight has to fly again to complete or fill a re-flight group, or an entire group flies again:

1. **First flight normalized.** The original group completes its flight. Each pilot's raw performance (flight time plus landing points minus penalties) is normalized to 1000 points against the highest raw score in that original group.
2. **Second flight normalized.** The re-flight group (newly composed, or the original group flying again) completes its flight and is scored and normalized entirely on its own, against the highest raw score of the re-flight group. This gives a separate normalized score out of 1000.
3. **Comparison.** For pilots who did not claim the re-flight and flew in both flights, the official score is the higher of the two normalized scores.

Pilots who claimed the re-flight receive the result of the re-flight. They do not get to pick the better of the two.

A round with a re-flight counts as one round. Its official score is the round's single score, and drop rules see only that score. Raw scores and both normalized scores are retained for audit.

## Data Tracking

The original scores should be tracked as they are entered for pilots not awarded a re-flight. The contest director will indicate that a pilot is awarded a re-flight by selecting this option for the pilot in their flight group scoring page (see the [official scoring page](../../ui/contest-administration/official-scoring.md#re-flights) for details).

Awarding a re-flight creates a new attempt and does not mutate the prior score. A re-flight may be created only while the affected score is not locked and the contest is not `Completed`, unless an authorized score-correction workflow explicitly permits it. "Locked" means the lock hierarchy (score, group, round, contest), not an official score: awarding is allowed on an official score that is not locked, and any lock disables awarding until it is released. Score reviews and re-flights are independent of each other; awarding is allowed while a review is open, and a review decision on the original flight still updates the original score. The prior attempt, re-flight attempt, selected official result, and superseded result must remain distinguishable.

## Re-Flight Types

### Move Pilot to Group

This is the preferred option for a pilot awarded a re-flight.

The contest director can use the same mechanism as described in [`move-pilot.md`](./move-pilot.md) to move a pilot to another flight group. In this situation, the pilot must be moved to another group within the same round. If this is not achievable due to the contest configuration the application should look to the contest discipline for what to do next. Even if this is achievable the contest director may select another method. When this is the case they should be alerted to a deviation from any official contest rules.

### Random Draw Re-flight

The application should randomly choose the pilots to fly with the pilot(s) awarded a re-flight. The contest director will be required to enter the group size. The initial value is the median group size of the round (4 for F3K), as set out in the draw page rules below. The application can determine if the group size is not achievable due to the contest configuration and indicate that the maximum group size will be based off of the contest configuration.

The eligible draw pool, exclusions and team constraints follow the discipline and the contest configuration; the minimum group size is 2 and the default size is the round's median group size, or 4 for F3K (the discipline's recommended size is a guideline, see the draw page rules). The draw must record the candidate pool, exclusions, selected pilots, randomization seed or equivalent reproducible input, and each participant's response. A draw is not final until the contest director finalizes it. If the requested size cannot be achieved, the application must show the achievable maximum and require the director to confirm the exception.

The draw page follows these rules:

- The group size defaults to the median group size of the round, or to 4 for F3K, and is capped at what the contest configuration allows. The discipline's recommended re-flight group size (for example 6 in F5J, see the discipline documents) is a guideline, not the default: when the chosen size is below it, the page says so and requires the director to confirm the exception. In the first release the recommended size is read from the discipline requirements and is not a field of the discipline profile.
- A re-flight group needs at least 2 pilots. The exception path covers every size from the minimum of 2 up to the recommended size. If fewer than 2 pilots can be had (for example everyone else declines or is excluded), the draw cannot produce a group: the director cancels the re-flight and uses another method.
- A group created with places of the chosen size still empty needs the director's confirmation.
- Pilots can be added by searching, up to the group size. Pilots added this way, and the pilot the director selected for the re-flight, are marked as granted the re-flight.
- Add Random adds one pilot per use, drawn from the pilots not already in the group. It never picks a retired pilot, and when teams are on it never picks a teammate of a pilot already in the group. Each use records its seed. A drawn pilot starts with no choice recorded.
- Each pilot has exactly one choice: granted the re-flight, accepts, or declines. Every pilot needs a choice before the group can be created.
- A declined pilot stays listed and in the audit history, does not count toward the group size or the minimum, and is never drawn again. The director can change a choice made by mistake, after which the pilot can be removed, but Add Random still leaves that pilot out.
- The pilots granted a re-flight may come from different groups of the round. The new group is named after the group of the first of them listed.
- The re-flight is created ready to fly. The earlier statuses matter only once participant notices exist.
- The reason is prefilled with a default the director can edit, so a director who wants a re-flight can click through with the defaults.

The application will present the draw showing the pilots which will compete in the group. The contest director will announce the draw. This can be sent via notification to the participant's self-scoring interface. The participant should be able to decline participation. The contest director should see this indicated in the application. The contest director should be able to manually indicate that a pilot declines. The draw should continue. The director should then be able to finalize the group.

Only pilots who are eligible under the discipline and contest configuration may be drawn. A declined pilot is excluded from the finalized group and remains in the audit history. The director may finalize while offline or without an acknowledgement; notifications are advisory and do not determine eligibility.

### Re-Fly Entire Group

The contest director will have the ability to request a re-flight of the entire group. The group is effectively "copied". It should be denoted by an incrementing "re-flight number". It is possible for the same group to have a situation where a re-flight is awarded during the re-flight.

The notification that a participant receives for a re-flight in this scenario is an indication that the re-flight will be occurring. This type of re-flight does not allow the opt-out by the pilot. The notification is a courtesy that the re-flight will occur.

The copied group retains its original membership and scores as historical data. The copied group receives the next re-flight number for that source group. A re-flight of a re-flight is linked to the immediately preceding attempt and receives the next number; it does not replace the prior attempt.

## Notification of a Re-Flight

Notifications should be sent to those pilots of a re-flight if the application is functioning where it has online connectivity and is able to interact with the remote system.

Notification should be performed in the following scenarios:

- Random Draw Re-Flight
- Re-Fly Entire Group

Notification delivery, acknowledgement, decline, and manual director overrides must be recorded. A move-to-group re-flight does not require a participant response, but the participant-facing result must identify the resulting attempt when online. Offline operation must not block creation, scoring, or finalization; pending notifications should be delivered when connectivity returns.

## Display of Re-Flight

The self-scoring screens for participants will display if a re-flight has occurred for their round. The screen should show their overall scoring details as the contest discipline details for re-flights. This will typically be the best group score of both flights. The score details will be from their highest scoring flight. The participant should be able to review their original flight score if it was worse or the re-flight scores if it was worse.

Results, in every application and on the public site, show the official score for the round with a re-flight label. The other flight's normalized score is visible only in the detail view, which must show which attempt supplied the official result and identify any pending or cancelled re-flight. The official result follows the rule in Re-Flight Scoring above rather than display order.

### Round score indicators

In the overall and team results, in reports, and on the public and self-scoring screens, a round score that involved a re-flight carries a footer indicator. Each indicator has a legend wherever it appears.

- `†` the score the pilot received as the claimant of a re-flight (the re-flight result).
- `‡` a pilot who did not claim the re-flight and whose round score improved because the re-flight score was higher and counted. No indicator when the original was higher or equal.
- `*` a dropped round. A dropped round that is also a claimant's score reads `*†`, with `*` first.

Team results use the same indicators as overall results.

### Flight group view

- **Move to group:** the claimant's row in the original group reads "Re-Flight granted to pilot" instead of the score pieces. The flight in the destination group is shown as an ordinary flight.
- **Random draw and re-fly entire group, claimant:** the original row also reads "Re-Flight granted to pilot".
- **Random draw and re-fly entire group, non-claimant:** the original result stays in the original group's table. The flight that is not the pilot's round score is struck through and its row is greyed; both treatments are used together so that state never relies on colour alone.
- Each flight is normalized in its own group, so a re-flight never changes the other pilots' normalized scores in the original group. A claimant's original score stays as entered (usually zero) and is not excluded from the group maximum.
- Pending and cancelled re-flights appear in the detail view only, not in the list of groups.
- Whether a pilot claimed the re-flight is public information: the published results carry a claimed flag on the pilot's re-flight entry, which drives the `†`/`‡` distinction. The candidate pool, draw internals and participant responses stay private.

### Participant self-scoring

The pilot enters re-flight scores exactly as for any round; the entry screen only says that it is a re-flight. The pilot's page shows a card once the re-flight is granted (not only when scored):

- Claimant of a move to group: "Re-Flight granted; flying Group X".
- Claimant of a random draw or whole-group re-flight: "Re-Flight granted for Group X".
- Pilot selected for the re-flight group: "Selected for re-flight of Group X."

The page shows the original group and the re-flight group, each with its own results button. A claimant and a selected pilot can open the results of either group. A provisional round score following the rule above appears as soon as both flights are entered, labelled preliminary. Participant notices and declining a draw in the self-scoring app follow the first release; until then directors announce draws and record declines on the pilot's behalf.

### Reports

The overall results report uses the round score indicators with a legend. The CSV export outputs a re-flight group like any other group.
