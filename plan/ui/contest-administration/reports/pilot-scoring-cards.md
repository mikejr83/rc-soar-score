# Reports & Documents - Pilot Scoring Cards

Pilot scoring cards are generated for pilots to have a physical "card" to track their scores. The cards contain all the information when a pilot flies. It gives them a spot to enter each of the components that make up their score for their discipline. Additionally, the score card contains a QR code invite link to their online scoring interface.

## Heading

There are two parts to the heading, a small header that appears at the top of the card and one that appears for the pilot's identity.

### Card Header

The title containing the contest name, venue, and date should appear as text across the top of each card. This text can be smaller, it doesn't have to be title text.

### Pilot Identity

The main header or title for the card should be the pilot's identity. This consists of their name along with the following information (shown smaller).

- Club
- FAI and National ID
- Class\*
- Team\*

\* Only shows if the contest is configured for them.

## QR Code

If online scoring has been enabled a QR code should be displayed on the card. It needs to be big enough that an inkjet printer set to "document quality" can print it without issue (it shouldn't be so small that high resolution is needed).

## Scoring Table

The main part of the card is the display of a table for the pilot to keep track of when they fly and spots to record their score components.

The table starts with the following columns:

- Round Number
- Group
- Lane Number\*

\* Only if this is enabled for the contest.

Additional columns are displayed based on the score components for the contest's discipline.

F5J Example:

- Time
- Landing
- Height
- Over 75m
- Motor Restart\*

F3L and F5L have Time, Landing and Out of bounds. The heading is not "Over 75m", because the contest director sets their landing zone.

\* If enabled by the contest.

Finally three additional columns:

- Penalty
- Timer
- Validated

## Printing

These cards should be designed such that they can fit into quadrants of a standard letter or A4 sheet of paper. Two cards can be displayed per page when contests have a large number of rounds. A guideline border should be drawn for the cards so that they may easily be cut to size.

## Options

**Pre-fill** - If scores have been entered then this becomes a enabled. It is not set by default. When it is set the score components will be prefilled into the cards where they're available.

**Re-flights** - A pilot has one row per round. When a re-flight stands for the round the row shows the re-flight's group and lane; with Pre-fill set and the re-flight finalized it shows the group and scores of the flight the pilot's round score comes from (the claimant's re-flight, otherwise the higher normalized flight). A cancelled re-flight is ignored.

## Filtering

The user should be able to select a range of rounds to print. The default is to show/print all rounds. The user should also be able to select which pilots they want to show/print. By default all pilots are shown.

## F3K

F3K does not use the card above (decided 2026-12-29). In a round the timer writes many attempts with little time between them, and settles which ones count after the group has flown.

- **One card covers one pilot in one round.** The pilot signs it and it is handed in to the contest director after the group has flown.
- The card shows the round, group, lane and the round's task, with its working time, the most each attempt can score, and which attempts count.
- It has one numbered list of boxes to write every attempt during the flying: ten, or as many as the task allows when that is fewer. The attempts that count are marked in the list, not copied.
- It has a Pilot and a Timer line to sign. The **pilot's signature** is needed because an unsigned result scores zero.
- Six cards fit on a landscape Letter or A4 page, as on the GliderScore card that directors use today.
- The QR code is on every card.
- The cards can be arranged in **book mode** (the default), by pilot, or by round and group. By pilot never puts two pilots on one page; places left over stay blank. In book mode each position on the page belongs to one pilot and each page to one round, and the tops of the cards face the outside edges of the page. The director stacks the pages, staples each card at the centre of its top edge, and cuts, which gives every pilot a pad with one card per round.
- Pre-fill works as on the other cards. Only the counting attempts are saved, so only those are printed.
- Landing, launch height, over 75m, motor restart and Flight Penalty never appear.

The rules are in [f3k.md](../../../business-requirements/disciplines/f3k.md) and the design brief is [reports-pilot-scoring-cards-f3k.md](../briefs/reports-pilot-scoring-cards-f3k.md).
