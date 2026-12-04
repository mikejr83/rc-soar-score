import { Link } from '@/i18n/navigation';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'Scoring',
  'How the contest director enters, checks, and makes official the scores for a group.',
);

export default function ScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Guide
      </p>
      <h1>Scoring</h1>
      <p className="lede">
        The Scoring page is where you enter scores for the contest. It shows one
        complete group of one round at a time: you key in the group, check it,
        save it and mark it official, then move on to the next group.
      </p>

      <h2>The page</h2>
      <p>
        The page is built for working through a group quickly, so it keeps
        everything you need for one group on screen: a toolbar for choosing the
        round and group, a status strip beneath it, and the score grid below.
      </p>

      <Figure
        wide
        caption="The Scoring page for one group of one round: the round and group controls and the group actions on top, the status strip beneath them, and one row per pilot in the grid."
        alt="The Scoring page for one group of one round."
        src="docs/scoring/scoring-group.webp"
      />

      <p>
        The toolbar carries the round and group navigation on the left and the
        group actions and the page&apos;s main button on the right. The status
        strip under it shows the round state, whether entry is open, how many
        rows are unsaved, and a running count of how many pilots have a score
        and how many are official.
      </p>

      <h2>Moving between rounds and groups</h2>
      <p>
        You move with the controls, not by scrolling. The round row has first,
        previous, a round picker, next and last; the group row works the same
        way within the selected round. The pickers let you jump straight to a
        round or group, and each one shows its completeness &mdash; not flown,
        in progress, all scores entered, all official, or locked &mdash; so you
        can see at a glance where work remains.
      </p>

      <Figure
        caption="The round and group pickers open, each showing its completeness, with the group picker also showing how many pilots it holds."
        alt="The round and group pickers open on the Scoring page."
        src="docs/scoring/round-group-pickers.webp"
      />

      <Callout label="On the Web">
        The round and group stay in the page address, so refreshing or using the
        browser back button returns you to the same group. If you have unsaved
        rows when you try to leave, the page asks you to save, discard or stay
        before it changes the group.
      </Callout>

      <h2>Entering a score</h2>
      <p>
        The grid has one row per pilot in the group; pilots in non-flying roles
        never appear. The contest discipline will determine which fields need to
        be filled. Selecting a row opens an entry band beneath it with the
        landing choice, the zero-score toggles, the two penalties, and the{' '}
        <strong>Save row</strong> and <strong>Revert</strong> buttons.
      </p>

      <Figure
        wide
        caption="A pilot row selected, with its entry band open: the landing choice, the four toggles, the flight and cumulative penalties, and Save row."
        alt="A selected pilot row with its entry band open."
        src="docs/scoring/entry-band.webp"
      />

      <Callout label="Contest Disciplines">
        The initial release of RC Soar Score only supports the F5J soaring
        discipline. As development progresses more disciplines will be added.
        The following documentation focuses on the F5J discipline but should be
        applicable to most disciplines.
      </Callout>

      <h3>Time flown</h3>
      <p>
        Enter the time as compact minutes and seconds: <strong>630</strong>{' '}
        means 6:30 and <strong>630.4</strong> means 6:30.4. The field shows the
        parsed time as you type and rejects an impossible value, such as a time
        at or over the working time.
      </p>

      <h3>Launch height</h3>
      <p>
        Enter the whole metres from the altimeter. A value over 300 m asks you
        to double-check before you continue. The page shows the calculated
        penalty points next to the field.
      </p>

      <h3>Landing</h3>
      <p>
        Choose a landing result from the landing table configured for the
        contest. You can tap a band, type the points, or use the up and down
        arrow keys to step through the bands. A late landing has no landing
        bonus and the field is disabled.
      </p>

      <Callout label="Landing Table">
        The landing table is configured per contest and defines a collection of
        pairs of display values and points for the landing results. No matter
        the table selected for the contest, enter the points value in the
        landing field.
      </Callout>

      <h3>Zero-score cases</h3>
      <p>
        The toggles record a flight that scores zero:{' '}
        <strong>Late landing</strong>, <strong>Motor restart</strong>,{' '}
        <strong>Out of bounds</strong> (a landing more than 75 m from your
        spot), and <strong>No altitude recorded</strong>. Turning one of these
        on clears the other fields and marks the flight as a zero. Motor restart
        is only shown when the contest allows restarts.
      </p>
      <p>
        Saving a row that scores zero asks you to confirm it, so a zero is never
        recorded by accident.
      </p>
      <Callout label="Zero-score cases">
        These are special cases where the flight scores zero points. Use the
        specific reason a pilot scored a zero so that spectators using the
        public site will understand why the flight scored zero points.
      </Callout>

      <h3>Penalties</h3>
      <p>
        A <strong>flight penalty</strong> is deducted from this flight&apos;s
        raw score, never below zero, and is dropped if the round is dropped. A{' '}
        <strong>cumulative penalty</strong> is deducted from the contest total,
        is never dropped, and still counts if the flight is re-flown. Removing a
        cumulative penalty that was already applied is treated as an official
        correction and asks for a reason.
      </p>
      <Callout label="CD's Call">
        A contest director may specify safety rules and disciplines define
        specific penalties. It is the CD&apos;s call to apply these penalties
        appropriately.
      </Callout>

      <h3>Quick entry with keyboard</h3>
      <p>
        You can enter a whole group fast with a keyboard: <strong>Enter</strong>{' '}
        moves from the time to the height, the landing, and the penalties.
        Pressing <strong>Enter</strong> again moves on to the next pilot&apos;s
        time. Use <strong>Show keyboard order</strong> in the group menu to draw
        the path over the controls.
      </p>

      <h2>Saving and correcting a score</h2>
      <p>
        Saving is enabled per row or for the whole group. The{' '}
        <strong>Save row</strong> button appears when a pilot&apos;s entry is
        selected and saves the row; the main button in the toolbar becomes{' '}
        <strong>Save N rows</strong> and saves every row with unsaved changes at
        once. Saving creates an official revision of the score; it never
        overwrites a pilot&apos;s original submission, which stays in the
        history.
      </p>
      <p>
        If a save fails the page keeps everything you typed and tells you
        whether to retry, refresh, or resolve a conflict. If the score changed
        while you were working &mdash; a pilot resubmitted &mdash; the row shows
        both sets of values and lets you keep yours, take the newer one, or
        refresh.
      </p>
      <p>
        <strong>Revert</strong> puts a row back to the value it had when you
        opened it.
      </p>

      <h2>Making scores official</h2>
      <p>
        When a pilot enters their own flight through self-scoring, it appears on
        the row as a waiting submission with a <strong>Pilot entry</strong>{' '}
        marker. Accept it with <strong>Mark official</strong> on the row. When
        pilot entries are waiting in the group, a{' '}
        <strong>Mark all valid rows official</strong> button appears in the
        toolbar; it accepts every waiting row at once and tells you which ones
        it left out and why.
      </p>
      <p>
        Rows can be marked official automatically when a round completes. This
        can be configured in the contest settings.
      </p>

      <Figure
        caption="A row holding a pilot's waiting submission, with the Pilot entry indicator and the Mark official action."
        alt="Rows holding pilots' submitted entries with the Mark official action."
        src="docs/scoring/pilot-entry-pending.webp"
      />

      <p>
        When the contest accepts a score automatically, the row shows{' '}
        <strong>Official · auto</strong>. <strong>Confirm</strong> on the row
        records your decision and closes the review for it.
      </p>

      <h2>Score check</h2>
      <p>
        <strong>Score check</strong> in the toolbar looks over the group without
        changing anything. It lists missing entries and any values outside the
        expected range, grouped by pilot. Selecting a finding jumps straight to
        that row and field. A clean result reads &quot;All N pilots entered,
        nothing out of range&quot;.
      </p>

      <Figure
        caption="Score check open, listing the entries to look at, grouped by pilot."
        alt="The score check panel listing entries to look at."
        src="docs/scoring/score-check.webp"
      />

      <h2>Reading the status</h2>
      <p>
        Each row carries a status &mdash; <strong>Not entered</strong>,{' '}
        <strong>Submitted</strong>, <strong>Official</strong>,{' '}
        <strong>Official · auto</strong>, <strong>Locked</strong> or{' '}
        <strong>Retired</strong> &mdash; and an <strong>Unsaved</strong> marker
        while its values are not saved. The <strong>Indicators</strong> column
        shows where a score came from (<strong>Pilot entry</strong>) and whether
        a review is pending. Together with the status strip, these let you see
        at a glance which rows still need work and which are done.
      </p>

      <h2>Row actions</h2>
      <p>
        The three-dot menu at the end of each row opens the{' '}
        <strong>score history</strong> for the pilot, and lets you{' '}
        <strong>retire</strong> a pilot from a round onward or{' '}
        <strong>reinstate</strong> them if plans change. A retired pilot&apos;s
        remaining flights are no longer counted as missing.
      </p>

      <h2>Locking scores</h2>
      <p>
        Scores can be locked at the group, round or contest level so they cannot
        be changed by accident. The status strip and each row show the lock
        state, and a locked row cannot be edited.
      </p>
      <Callout label="Coming">
        <p>
          The lock action itself is not available in this build yet. The toolbar
          shows a <strong>Lock…</strong> button and the page already understands
          lock state, but locking from this page arrives in a later release.
        </p>
      </Callout>

      <h2>Working offline</h2>
      <p>
        In the Windows app you can score with no connection: every change is
        saved on your laptop immediately and queued to sync when you reconnect.
        Pilot self-scoring still needs the internet, so a fully offline contest
        is scored here by you or an official.
      </p>

      <Callout label="Coming">
        <p>
          Re-flights of a group or round, and the panel that lets you approve or
          reject a pilot&apos;s review request, are on the way. A pending review
          already shows as a marker on the row in the meantime.
        </p>
      </Callout>

      <h2>Keep reading</h2>
      <p>
        For what each F5J field means and how the score is worked out, see the{' '}
        <Link href="/docs/participant-scoring/disciplines/f5j">
          F5J quick reference
        </Link>
        . For the pilot&apos;s side of entering a flight, see{' '}
        <Link href="/docs/participant-scoring">Help me enter my score</Link>,
        and for how scoring and publication are configured, see{' '}
        <Link href="/docs/advanced-configuration">
          Advanced contest configuration
        </Link>
        .
      </p>
    </>
  );
}
