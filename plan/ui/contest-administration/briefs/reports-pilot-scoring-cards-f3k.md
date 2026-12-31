# Design brief: F3K pilot scoring cards — Soar Score (Contest Administration app)

Date: 2026-12-29. For the design tool. It extends the existing Pilot Scoring Cards report; it does not replace it.

## What you're designing

Soar Score is a scoring and management suite for RC sailplane (glider) soaring contests. The contest director prints a **pilot scoring card** for each pilot. Today that card covers the whole contest: one table row per round, with one time, one landing and a few boxes. The pilot keeps it.

**F3K needs a different card.** It is hand-launched gliders, and each round flies a different **task**, such as "five longest flights". A pilot may launch many times in one round, and only some of those attempts count. So the F3K card is:

- **One card for one pilot in one round.** It is handed in after the group has flown.
- **A place to write quickly,** many times, during the flying.
- **A place to settle the result** afterwards: which attempts count, signed by the pilot.

I need the printed card for every task, the pages it prints on, and the few changes to the report's options.

## How the card is used

This decides the design. There are two moments, and they need different things from the same small piece of paper.

**1. During the working time: the timer is busy.** In many tasks the pilot catches the model and throws it again at once, a "turnaround". The timer has to stop the watch, remember the time, start the watch for the next launch, and only then write. They have a few seconds, a stopwatch in one hand, and their eyes on the model. They write one time and look up again.

- They must find the next empty box without reading anything.
- They must not have to decide whether the attempt counts, or where it belongs.
- Handwriting will be large and untidy, and some times will be crossed out.

**2. After the group lands: the timer and pilot reconcile.** Now there is time to think. They go through the times, pick the ones that count for the task, and mark them. The pilot checks and signs. If the contest uses self-scoring, someone types those times into a phone. The card then goes to the director, who keys in the same times, with a stack of cards from the whole group to get through.

| Who          | When                     | Needs from the card                                                      |
| ------------ | ------------------------ | ------------------------------------------------------------------------ |
| **Timer**    | During the working time  | Big boxes, an obvious next one, nothing to work out                      |
| **Pilot**    | Before launching         | The task: what counts, and the most each attempt can score               |
| **Both**     | After landing            | The rule for picking attempts, a quick way to mark them, a signature     |
| **Director** | Entering the whole group | Pilot, round, group and the counting times, in the same place every time |

They are outdoors, in sun and wind, often with the card on a small clipboard. A clip can cover the top edge, so put nothing to write on there.

## Reference: the card directors use today

Directors print F3K cards from GliderScore now. A screenshot of its print preview is attached. **I want something similar:** a director or timer who knows that card should feel at home with ours. Where it differs from this brief, the brief wins.

What it shows, on a landscape page with **six upright cards, three across and two down**:

- The pilot's name as the title.
- A **task box** with four short lines: "G - Best 5", "5 longest flights count", "2 minute maximum", "Unlimited flights in 10 mins".
- A strip with the pilot's name again, team, pilot number, frequency and country, beside **Round** and **Group** in their own boxes.
- **Ten numbered boxes** in two columns, 1 to 5 down the left and 6 to 10 down the right. Each is about 42 × 7.6 mm. Task F has only six numbers. A ladder task prints its targets (0:30, 0:45, 1:00) in place of the numbers.
- A Penalty box, then a **Pilot** and a **Timer** line to sign.
- One pilot's rounds together on a page: rounds 1 and 2 in the first column, 3 and 4 in the second, 5 and 6 in the third.

**Keep:** six to a page, the short task box, the numbered boxes in two columns, targets printed in the boxes, Penalty, and the two signature lines.

**Improve or change:**

- Add the **QR code**. That is the hardest part, because the card has no free space for it.
- Nothing shows **which attempts count**. Add a quick way to mark them.
- The name is printed twice. Print it once and use the space.
- Drop frequency, country and the web address, as on our other cards. Add club, IDs, class and lane, when they exist.
- Use our task titles, such as "G: Five longest flights", not GliderScore's "G - Best 5". They are in the tables under [The tasks](#the-tasks) and are the same as on the scoring screen.
- Say "attempts", not "flights", for launches. The task titles keep their own wording.
- A round without a task prints "XSelect a task for this round". Print a line to write the task on.
- The Ladder on the sample is only an example. Our tasks with printed targets are K and M.

## What to start from

- The existing report: the viewer, panel, page layout, cut guides and card style in the RC Soar Score Design project, described in [reports-pilot-scoring-cards.md](reports-pilot-scoring-cards.md). Add the F3K work as new files. Do not change the existing ones.
- The approved F3K scoring screen, `F3K Scoring Screen.dc.html`. The director types the marked times into its fields, from top to bottom.

**These stay the same.** Show them where they appear, but do not redesign them:

- The report viewer, page setup, print flow, progress and out-of-date banner.
- The invitation banners and the print reminder for cards without a QR code.
- The pilot picker, round range and Include retired pilots.
- Cut lines, crop marks and page margins.
- **The cards of every other discipline.**

**Visual language:** the sheet is a plain paper document. Black on white, a neutral typeface, no theme colours, no large dark or grey fills. Every mark must survive a household inkjet or a black-and-white laser printer. Never use colour alone. The preview exposes each card to screen readers as a labelled group.

**Words to use:** always say **Attempt** for one launch and landing. "Flight" means a pilot's whole score in a round. For poker (Task E) the result is the **Credited time**.

## What is on the card

| Part                   | Holds                                                                                                                                      |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| **Contest line**       | Contest name, venue and date, small                                                                                                        |
| **Round, group, lane** | Large. The director sorts cards by these, and the timer checks them. Lane only when lanes are on                                           |
| **Pilot**              | Name, large. Smaller: pilot number when used, club, FAI and National ID, class and team, when they exist                                   |
| **Task**               | Letter and name, the working time, the most each attempt can score, and the counting rule                                                  |
| **QR code**            | The pilot's own invitation link, as on today's card                                                                                        |
| **Attempts**           | Where the timer writes during the flying                                                                                                   |
| **Counting marks**     | How the timer and pilot show which attempts count. These are the times the director types                                                  |
| **Sign-off**           | A **Pilot** line and a **Timer** line to sign, as on the GliderScore card, and a small Validated box for the official                      |
| **Penalty and notes**  | Penalty points, and a line for why an attempt scored zero. The app does not record the reason, so the card is the only place it is written |
| **Footer**             | The matrix revision, tiny, as today                                                                                                        |

**The signature is new.** Other disciplines have none by decision. In F3K, a result the pilot did not sign scores zero, so it must be easy to see from across a table whether a card is signed.

**Leave out:** landing, launch height, over 75 m, motor restart and Flight Penalty. Also leave out a total. The app caps the times and adds them up, and arithmetic done in a hurry only creates disagreements.

## The tasks

The director chooses a task for each round, and every group in the round flies it. There are 14 tasks, some with variants. **The card is laid out from its task.** For the writing area, the tasks fall into three patterns.

### Pattern 1: many launches, some count

The timer writes every attempt in the order flown. Afterwards the counting ones are marked.

| Task                     | Launches | Counting rule on the card               | Attempts that count | Most each              | Working time  |
| ------------------------ | -------- | --------------------------------------- | ------------------- | ---------------------- | ------------- |
| A: Last flight           | Any      | The last attempt                        | 1                   | 5:00                   | 10:00 or 7:00 |
| B: Last two flights      | Any      | The last 2 attempts, in the order flown | 2                   | 4:00 (3:00 if 7:00)    | 10:00 or 7:00 |
| F: Three longest of six  | Up to 6  | The 3 longest attempts, in any order    | 3                   | 3:00                   | 10:00         |
| G: Five longest flights  | Any      | The 5 longest attempts, in any order    | 5                   | 2:00                   | 10:00         |
| H: One, two, three, four | Any      | The 4 longest attempts, in any order    | 4                   | 4:00, 3:00, 2:00, 1:00 | 10:00         |
| I: Three longest flights | Any      | The 3 longest attempts, in any order    | 3                   | 3:20                   | 10:00         |
| J: Last three flights    | Any      | The last 3 attempts, in the order flown | 3                   | 3:00                   | 10:00         |
| N: Best flight           | Any      | The longest attempt                     | 1                   | 9:59                   | 10:00         |

- **Ten numbered boxes,** and exactly six for Task F, as on the GliderScore card. A pilot can still launch more often than that, so show where the eleventh time goes.
- **In A, B and J only the last attempts count,** so a zero or a short last attempt replaces a good earlier one. The rule must be hard to misread as "the best".
- **In H, do not label the boxes with targets.** The attempts are flown in any order, and the apps match the longest to 4:00, the next to 3:00, and so on. Say this on the card in a few words, so that nobody spends time working it out.

### Pattern 2: a fixed number of launches, all count

Every attempt counts, so there is nothing to mark. Print only as many boxes as there are attempts, and make them larger.

| Task                     | Attempts  | Most each                    | Working time    |
| ------------------------ | --------- | ---------------------------- | --------------- |
| C: All up, last down     | 3, 4 or 5 | 3:00                         | None: see below |
| D: Two flights           | 2         | 5:00                         | 10:00           |
| K: Big Ladder            | 5         | 1:00, 1:30, 2:00, 2:30, 3:00 | 10:00           |
| L: One flight            | 1         | 9:59 or 6:59                 | 10:00 or 7:00   |
| M: Huge Ladder (fly-off) | 3         | 3:00, 5:00, 7:00             | 15:00           |

- All are written in the order flown. Tasks K and M print each attempt's target in its box, as the GliderScore ladder card does.
- A zero keeps its place. In K, a zero on the third attempt means the next time still belongs to the fourth box.
- In Task C the whole group launches together and each launch has its own window. Print the number of launches where other tasks print the working time.
- Leave room to cross out a time and write it again in the same box.

### Pattern 3: poker (Task E)

Before launching, the pilot calls a target time. If the attempt reaches it, the **target** is credited, not the time flown. If not, the pilot must try the same target again. Up to three targets count, in 10:00 or 15:00. The last call may be "end of working time", written **W**: one launch only, and it scores the time flown if the model is still flying at the end.

So the timer writes the **called target** before the launch and the result after it. Three targets, each with:

- the target called, or W,
- room for several tries at it,
- the credited time, left empty if the target was not met. Poker never uses 0.

This is the only card on which the timer writes before the launch. The flow has to be obvious to someone who has never timed poker.

### A round without a task

This is rare, but it can happen. Print a general card: a blank line to write the task on, and the ten numbered boxes with their counting marks.

## The main problem: marking what counts

There is one list of attempts, and nothing is copied to a second place. After the group lands, the timer and pilot **mark the attempts that count**, and the director types the marked times from top to bottom. In tasks where order matters, that is already the order flown.

**Explore two ways to mark and recommend one,** using Task G:

1. **A printed tick box** in each attempt box, on the side nearest the next column.
2. **Circle the box number.** It takes no space, but it is easier to miss.

A mark has to survive bad handwriting. The director must be able to pick five marked times out of ten at a glance, and tell a crossed-out time from one that does not count. The number of marks should be easy to check against the task, for example with "Mark 5" beside the boxes. Fewer marks are valid when the pilot flew fewer attempts.

The three patterns should look like one family. Identity, task, QR code, boxes and signatures stay in the same place on every card, so that the director's eyes never search. Poker's three targets use the same area as the ten boxes.

### Writing times

- Times are minutes, seconds and tenths: `1:58.2`. Some contests use whole seconds, and their cards show no tenths.
- In the apps, digits are always read as minutes and seconds, so a "118" meant as seconds would become 1:18. The boxes should make 1:58 the natural thing to write. Say whether a faint printed colon helps or gets in the way at speed.
- Print one short hint: "Write 0 if it was flown but does not score. Leave empty if it was not flown." Leave out the 0 part for poker.
- Keep the numbers small, at the left edge of the box, and the order down the left column, then down the right.

## Size and space

**Six cards to a landscape Letter or A4 page,** three across and two down. After the margins and cut lines, about **85 × 96 mm** is left for the contents of a card that has to work on both papers. The number of rounds does not matter, so nothing needs to be worked out: the Cards per page setting is **Six** (default) or **Four**, for people who want a larger card.

Minimums, to be confirmed or improved by the design:

| Item                       | At least                                                                          |
| -------------------------- | --------------------------------------------------------------------------------- |
| Attempt box                | 40 × 8 mm. Our other cards use 8 mm rows as the minimum for handwriting           |
| Signature line             | 38 mm long, with 8 mm of height                                                   |
| QR code                    | 22 mm square, plus four modules of white space on every side: about 27 mm in all  |
| Printed text needed in use | 9 pt for the task and counting rule. Only the contest line and footer are smaller |

A rough budget: 3 mm for the contest line, 27 mm for the QR code with the name, round, group and task beside it, 40 mm for five rows of boxes, 8 mm for Penalty and notes, 10 mm for the signatures and 3 mm for the footer. That is 91 of the 96 mm. The tight spot is the 58 mm beside the QR code, which has to hold the name, round, group, lane and four task lines. **Prove it with a real layout at actual size.**

### The QR code

**I want it on every card.** The timer or pilot can then scan it, enter the counting times and hand the card in. It opens the pilot's scoring page, not a particular round. The caption stays "Scan to enter scores". No link is printed as text.

**If it does not fit six to a page without going below the minimums,** do not shrink the writing boxes, drop the code or go to fewer cards on your own. Show what is in the way, on which task, and what you would give up, and list it as a question.

When a pilot has no invitation, the card has no code, as today. The writing areas must not move, so that a mixed stack stays easy to read.

## Printing and handing out

One card per round means more cards: 22 pilots and 6 rounds make **132 cards**, on 22 to 24 pages. Cutting and sorting them is real work, so the order matters.

**Arrangement** is a new option with three choices. The names are suggestions.

| Arrangement             | What prints                                                                                                          | For                                                          |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| **Book mode** (default) | One pilot in the same place on every page, one round to a page, so that stacked pages become a stapled pad per pilot | Handing each pilot one pad that cannot blow away or get lost |
| **By pilot**            | One pilot's rounds together, down each column and then across, as on the sample. A page never holds two pilots       | Handing each pilot their loose cards at the start            |
| **By round and group**  | The cards of one group together, then the next group                                                                 | Handing out each group's cards when it is called             |

- **By pilot:** every pilot starts on a new page, and places left over are blank. With 7 rounds, a pilot's second page has one card and five blank places.
- **By round and group:** if all pages are cut as one stack, the six piles should go on top of each other and already be sorted. Show how the cards are placed for this, and what happens when the last page is not full.
- **Reprinting one round** uses the existing round range and pilot picker.
- **A re-flight** gets its own card, marked "Re-flight", with the new group and lane and the same task.

**When a task changes after printing.** The director can change a task until the round has its first score, and the printed cards then have the wrong boxes. The existing out-of-date banner should name the round and offer to print only that round: "Round 4 is now Task B. Cards printed before show Task C." The task on the card must be large enough that an old card is noticed at the flight line.

### Book mode

The director prints the pages, stacks them, staples each card position, and then cuts. The result is **one pad per pilot, bound at the top, with one card for each round in order.** The pilot tears off the top card and hands it in after each round.

**How the page is arranged**

- **The tops of the cards face the outside of the page.** The upper row is upright, with its tops at the upper edge. The lower row is turned upside down, with its tops at the lower edge. The bottoms of both rows meet in the middle.
- **Each position belongs to one pilot** on every page of the set. The first page is the pilots' first round, the next page their second, and so on, so round 1 is on top of the pad.
- **A set is six pilots and as many pages as there are rounds.** With 22 pilots and 6 rounds there are 4 sets of 6 pages, 24 pages in all. The last set has 4 pilots, and its other places stay empty.
- If a pilot has no card for a round, their place on that page stays empty. The cards must never shift, because that would put another pilot's card in the pad.

**Stapling and cutting**

- One staple goes in the **centre of the top edge of each card**, six for each set. Because the tops are at the outside of the page, an ordinary stapler reaches all of them.
- **Staple before cutting,** then cut between the cards. The outside edges of the page are not cut.
- Print a small **staple mark** where each staple goes. The blank page margin above each card, about 6 mm, may be enough for it, which would cost the card no space. Show whether it is. The staple must never go through the QR code, its white space or anything a person reads.
- Show how a card tears off cleanly and leaves the staple behind, still with everything printed on it. A printed line to tear along may help. Perforated paper is not available.
- Print the set and page in the margin, tiny: "Set 2 of 4 · Page 3 of 6". Each set is stapled on its own, and the director has to find where one ends.

**In the report viewer**

- The preview shows the pages as they will print, with the lower row upside down. Opening one card always shows it upright. Screen readers get the cards in pilot and round order.
- The count says what comes out: "132 cards · 24 pages · 22 pads".
- Give three short steps where the director chooses it: print on one side only, staple each set at the marks, then cut. Double-sided printing would ruin the pads, so make that hard to miss.
- Printing only some rounds or pilots makes smaller pads. Book mode is the default, so a director who prints a single round gets it too. With one round there is nothing to bind: say what the panel does and shows then.
- It also works with four cards to a page: two pads in each row and four pilots to a set.
- A card reprinted after a task change or for a re-flight is loose. The pilot removes the old one from the pad.

### Pre-fill

Keep the existing **Pre-fill** option as it is: off by default, available when scores exist, printed values distinct from handwriting, and an asterisk with "\* not official" for values that are not official.

One thing is different in F3K. **Only the counting attempts are saved,** so the app does not know in which numbered box each was written. Print them from the first box on, in the order they were entered, already marked as counting. The other boxes stay empty. A 0 is printed as 0, an attempt not flown stays empty, and a time over the most is printed as flown. For poker, fill in only the credited times. Say how the card makes clear that these are the saved counting times and not every launch.

## Sample data

Use these values as they are. Fill in the "used" cards by hand or in a handwriting face, at a realistic size, with a crossed-out time somewhere.

**The contest:** the sample contest and pilots from the F3K scoring screen, 22 pilots, 3 groups, 6 rounds: G, A, H, C (3 launches), E, K.

| Card                               | Written during the flying, in order                                                | Marked as counting                     |
| ---------------------------------- | ---------------------------------------------------------------------------------- | -------------------------------------- |
| **G**, Tom Henning, group B        | 1:49.3, 0:08.4, 1:55.6, 1:58.2, 1:57.0, 1:59.8                                     | 1:49.3, 1:55.6, 1:58.2, 1:57.0, 1:59.8 |
| **G**, Lena Fischer, two attempts  | 1:44.5, 1:12.0                                                                     | 1:44.5, 1:12.0, the rest empty         |
| **A** (10:00)                      | 3:05.0, 0:40.2, 4:12.3                                                             | 4:12.3                                 |
| **B** (10:00), last landed outside | 1:05.0, 0:45.0, 3:20.0, 0                                                          | 3:20.0, 0                              |
| **H**                              | 1:03.0, 0:12.5, 3:59.0, 3:02.0, 1:30.0                                             | 1:03.0, 3:59.0, 3:02.0, 1:30.0         |
| **C** (3 launches)                 | 0:45.0, 0:50.0, 0:35.0                                                             | The same boxes                         |
| **K**, third landed outside        | 1:01.0, 1:28.5, 0, 2:20.0, 3:05.0                                                  | The same boxes                         |
| **E** (10:00)                      | Called 0:45, flew 0:46. Called 0:50, flew 0:48, then 0:52. Called 0:47, flew 0:49  | 0:45, 0:50, 0:47                       |
| **E** (10:00), with W              | Called 3:20, met. Called 3:00, met. Called W, still flying at the end after 2:30.3 | 3:20, 3:00, 2:30.3                     |

Times over the most are written as flown. The app caps them.

## Out of scope

- The scoring sheet and draw matrix for F3K, which also need the task of each round.
- Scanning or photographing cards to read the times.
- A stopwatch or a place for every launch in the apps. The apps take only the counting times.
- F3B and F3F cards, and the cards of other disciplines.
- The director's scoring screen and the self-scoring app, which have their own briefs ([scoring-f3k.md](scoring-f3k.md) and [self-scoring-f3k.md](../../participant-scoring/briefs/self-scoring-f3k.md)).

## Deliverables

1. **The two ways to mark** for Task G at actual size, each blank and filled in at speed. Recommend one, then use it for everything below.
2. **Blank cards** for G, A, F, H, C (5 launches), K, L, E and a round without a task. These cover the extremes of every pattern.
3. **Filled-in cards** for the sample data.
4. **More launches than boxes:** a Task A card with 12 attempts.
5. **Identity extremes:** every field and a very long name; only a name; no QR code; a re-flight.
6. **The specification:** every box, the QR code and its white space, marked in millimetres on one card. Whether the QR code fits on every task.
7. **Printed pages:** six to a page on Letter and A4 and four to a page on one of them, with cut lines, for By pilot and By round and group. Include a pilot with 7 rounds and the blank places. Show the order that survives cutting with at least 14 cards.
8. **Book mode:** all six pages of one set, a last set with 4 pilots, the staple marks and tear line in millimetres, and the finished pad with one card torn off.
9. **The report viewer** with the F3K panel (Cards per page, Arrangement, Pre-fill), each count, and book mode with its instructions. The banner for a changed task.
10. **Pre-fill:** a Task G and a poker card, with a value that is not official.
11. **A short rationale:** the marking choice, what you kept and changed from the GliderScore card, how a timer finds the next box without reading, how the director reads a stack quickly, how the pad binds and tears, and what you gave up for the QR code.
12. **Questions and ambiguities you hit.** List them; don't silently resolve them.

**Test it on paper.** Print the Task G and Task E cards, and have someone time a real or pretend round with a stopwatch in one hand. Print, staple, cut and tear one book mode set as well. Two people should do this before the design is approved. An F3K pilot or director has not reviewed any of the F3K designs yet.

## Decided

By the product owner on 2026-12-29:

1. One card covers one pilot in one round, and is handed in after the group.
2. The QR code goes on every card. There is no cover card for now.
3. The self-scoring app takes only the counting times. It does not pick the best from a longer list. It does match times to targets where the task allows any order, so a 0:30.3 in Task H goes to the 1:00 target once four times are entered. Typing the times from paper is also a useful second check by a person.
4. The GliderScore card is the model: six to a page, one numbered list of attempts, a short task box, and Pilot and Timer lines.
5. Book mode is the default arrangement. By pilot and By round and group are the alternatives. Each card is stapled at the centre of its top edge.
6. Task titles are the ones in this brief and on the scoring screen.
7. Handed-in cards may carry the pilot's working QR code.
8. Pre-fill stays, as on the other cards. There are no blank spare cards.
9. By pilot never puts two pilots on one page. Places left over stay blank.

## Open questions

None. List any you find.

## Sources

When this brief and a requirement document disagree, the requirement document wins.

- [F3K scoring rules](../../../business-requirements/disciplines/f3k.md) and [research findings](../../../research/f3k/findings.md).
- [Pilot scoring card requirements](../reports/pilot-scoring-cards.md#f3k), including what is different in F3K.
- [The original card brief](reports-pilot-scoring-cards.md) and the [reports frame](reports.md).
- [ADR 0009: F3K round tasks and attempts](../../../../docs/adr/0009-f3k-tasks-and-attempts.md).
- Implementation: [#1280](https://github.com/mikejr83/rc-soar-score/issues/1280).
