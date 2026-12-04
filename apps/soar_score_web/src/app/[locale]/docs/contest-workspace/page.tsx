import { Link } from '@/i18n/navigation';
import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';

export const metadata: Metadata = pageMetadata(
  'Contest Workspace',
  'Reference documentation on the contest workspace page.',
);

export default function ContestWorkspacePage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Contest Workspace</h1>
      <p className="lede">
        The contest workspace is the page you land on whenever you open a
        contest. It shows where the contest stands at a glance, points you at
        what to do next, and holds the controls that move the contest along, so
        you can run it from one screen.
      </p>

      <h2>The page</h2>
      <p>
        There is a lot going on at a soaring contest, and as the contest
        director you need to be in several places at once. The workspace gathers
        the information and tools that matter into cards on one screen: what
        needs your attention before the contest starts, which rounds have been
        scored, and the actions that change the contest&apos;s state.
      </p>
      <p>
        The cards sit in two columns. The main column describes the contest
        right now; the side column carries the contest controls and the contest
        facts. The page rearranges itself as the contest moves through its
        lifecycle. Before the first round, a setup checklist is on the page;
        once the contest is running, it is replaced by a needs-attention list;
        and a round-progress card appears as soon as the flight matrix exists.
      </p>
      <p>
        Unlike the left rail, the workspace does not list the app&apos;s pages.
        Every link sits next to the fact it acts on &mdash; a checklist row, a
        round tile, a needs-attention item &mdash; so you go from seeing
        something to fixing it without hunting for where it lives.
      </p>

      <Figure
        wide
        caption="The contest workspace page for a running contest: the next step, pilot invitations, needs attention and round progress cards in the main column, with the status card and the contest controls in the side column."
        alt="The workspace of a running contest."
        src="docs/contest-workspace/workspace-running.webp"
      />

      <p>
        The &quot;New Contest Wizard&quot; guides you through the initial setup
        and leaves you on the configuration page. After that, the workspace is
        where you land every time you open the contest &mdash; before the first
        round, while it is running, and after it is complete.
      </p>

      <h2>Sections</h2>
      <p>
        Each card has one job. Here they are, starting from the top of the page.
      </p>

      <h3>Next step</h3>
      <p>
        The first card on the page works out the one thing the contest needs
        right now and offers its button, so you do not have to figure it out
        yourself.
      </p>
      <p>
        Before the contest starts, it leads you through the setup in order:
        finish the configuration, add at least two scoring pilots, draw the
        flight matrix, then open scoring. If you change the configuration after
        the matrix has been drawn, the card switches to redraw the matrix and
        tells you what has changed since the draw.
      </p>
      <p>
        While the contest is running, it points at the group to score next and
        opens the Scoring page on it. When every score is in, it suggests
        completing the contest, and if scoring goes quiet for 48 hours it
        reminds you. A suggestion you dismiss with &quot;Not yet&quot; stays
        dismissed until the next score arrives.
      </p>
      <p>
        After the contest is complete, the card points at what remains:
        publishing the results, or opening the reports.
      </p>

      <Figure
        caption="The next step card on a contest where several things are open at once; it highlights the single action that should happen next."
        alt="The next step card pointing at the group to score next."
        src="docs/contest-workspace/next-step-running.webp"
      />

      <h3>Setup checklist</h3>
      <p>
        While the contest is still being set up, the setup checklist tracks the
        four things that must be in place before the first round: a saved and
        valid configuration, the discipline and landing table chosen, at least
        two scoring pilots, and the flight matrix drawn.
      </p>
      <p>
        Each row links to the page that finishes it, and the card keeps a
        running count until every required row is done. Optional rows &mdash;
        participant numbers, publication, and scoring access &mdash; appear when
        they apply and are marked as not needed to run the contest.
      </p>

      <Figure
        caption="The setup checklist mid-setup, with some required rows done and the rest still open."
        alt="The workspace of a contest in setup, with the setup checklist three of four items done."
        src="docs/contest-workspace/setup-checklist-mid-setup.webp"
      />

      <h3>Pilot invitations</h3>
      <p>
        This card lets you invite pilots to enter their own scores.{' '}
        <strong>Send invitations</strong> creates a personal link for every
        pilot who does not have one yet and emails it to the pilots with an
        address on file. The card shows how many pilots are covered, and once
        everyone has a link the same button re-sends to everyone.
      </p>
      <p>
        <strong>Open pilot cards</strong> jumps straight to the pilot score
        cards report. You can print score cards for each pilot with a QR code
        that takes them to the contest&apos;s self-scoring site.
      </p>
      <Callout label="Online access required">
        Sending invitations and the QR-code links to the self-scoring site need
        an Internet connection. Without one, the send button is unavailable and
        says why. Links already issued still print.
      </Callout>

      <Figure
        caption="The pilot invitations card showing how many pilots have a link, with the send and open pilot cards buttons."
        alt="The pilot invitations card with its send and open pilot cards buttons."
        src="docs/contest-workspace/pilot-invitations.webp"
      />

      <h3>Needs attention</h3>
      <p>
        While the contest is running, this card lists what needs a look &mdash;
        for now, the groups with missing scores. Each row links to the Scoring
        page at the round with the gap, so you can fix it in one step. When the
        list is empty, the card says so: every finished round has all its
        scores.
      </p>
      <p>
        A round counts as finished once a later round has a score. Until then,
        the gaps in the round being flown are normal &mdash; pilots who have
        just landed may not have entered yet &mdash; so the round progress card
        notes them instead of this list.
      </p>
      <p>
        If items are still open after the contest is complete, the same card
        returns to the page so nothing is lost.
      </p>

      <Figure
        caption="The needs attention card listing the rounds that have missing scores."
        alt="The needs attention card listing missing scores in a finished round."
        src="docs/contest-workspace/needs-attention-missing-scores.webp"
      />

      <h3>Round progress</h3>
      <p>
        Once the flight matrix exists, the round progress card shows every round
        of the contest and how far its scoring has gone. Tapping a round opens
        the Scoring page at that round.
      </p>

      <Figure
        caption="The round progress card for a running contest, one tile per round."
        alt="The round progress card with one tile per round."
        src="docs/contest-workspace/round-progress.webp"
      />

      <h3>Contest controls</h3>
      <p>
        The side column starts with the status card and the control cards. The
        status card lists the contest&apos;s state values &mdash; lifecycle,
        participant scoring, administration, publication, results hiding, and
        the local archive &mdash; each with its own label, so none has to be
        guessed from another. The status values in the app header work the same
        way: on this page they scroll to the matching control and highlight it;
        from any other contest page they open the workspace on that control.
      </p>
      <p>
        The control cards are the contest&apos;s state actions, in the order the
        page shows them while it is running:
      </p>
      <ul>
        <li>
          <strong>Lifecycle.</strong> The stage the contest is in, from Created
          to Completed, and the button that moves it. A contest starts running
          with its first official score, and while it is running the card offers{' '}
          <strong>Complete contest</strong>. Before completing, it shows what is
          still open &mdash; missing scores and unflown rounds &mdash; and
          completing closes participant scoring.
        </li>
        <li>
          <strong>Participant scoring.</strong> Opens or closes the access that
          lets pilots and helpers enter their own scores through the
          self-scoring app. It is independent of the lifecycle, so you can close
          it while the contest is still running.
        </li>
        <li>
          <strong>Overall results.</strong> Shows or hides the overall scores
          and placing on the published results. Hiding is time-limited: the card
          shows how long it runs for and flips back to visible on its own when
          it ends.
        </li>
        <li>
          <strong>Administration.</strong> Locks or unlocks administration.
          Locking blocks changes to the configuration, participants, matrix and
          scores &mdash; a guard against accidental edits in a large contest
          &mdash; and the confirmation names what locking will block.
        </li>
        <li>
          <strong>Publication.</strong> Shows how the contest is published and
          when it was last published, along with the public update policy. It
          offers the publish and visibility actions, and a link to the
          configuration page to change the policy.
        </li>
        <li>
          <strong>Archive.</strong> Moves the local copy of the contest data out
          of the way on this installation, without deleting it.
        </li>
      </ul>
      <Callout label="Coming">
        The archive action is not available yet, so the button on the card is
        disabled until it lands.
      </Callout>

      <Figure
        caption="The status card and the contest control cards in the side column."
        alt="The status card and the contest control cards."
        src="docs/contest-workspace/status-and-controls.webp"
      />

      <h3>Contest facts</h3>
      <p>
        Beneath the controls, the contest facts card keeps the contest&apos;s
        identifying details &mdash; dates, time zone, host and location &mdash;
        on screen as a quick reference while you work.
      </p>

      <h3>Recent activity</h3>
      <p>
        The recent activity card shows the latest changes to the contest and
        where they came from, with a link to the full activity page for the
        complete history.
      </p>

      <Callout label="Completed contests">
        When a contest is complete, the workspace becomes read-only. The cards
        stay on the page for reference, and the actions that remain are
        authorized score corrections and publication.
      </Callout>

      <h2>Keep reading</h2>
      <p>
        The workspace links you to most of the work, but these guides go deeper:{' '}
        <Link href="/docs/advanced-configuration">
          Advanced contest configuration
        </Link>{' '}
        for the settings the checklist checks,{' '}
        <Link href="/docs/matrix">Contest matrix</Link> for drawing the flight
        matrix, <Link href="/docs/scoring">Scoring</Link> for entering and
        reviewing scores, and{' '}
        <Link href="/docs/participant-scoring">Help me enter my score</Link> for
        the pilot&apos;s side of entering a flight.
      </p>
    </>
  );
}
