import Link from 'next/link';
import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata(
  'Contest Matrix',
  'Reference documentation on the contest matrix page.',
);

export default function ContestMatrixPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Contest Matrix</h1>
      <p className="lede">
        The matrix is your contest&apos;s flight schedule. For every round it
        splits your scoring pilots into groups that fly together. The matrix
        page is where you draw that schedule for the first time, review how fair
        the draw is, add rounds as the contest grows, redraw the rounds that
        have not been scored yet, and move a pilot where the rules allow it.
      </p>

      <h2>The page</h2>
      <p>
        The page has two states, decided by whether a matrix has been drawn.
        Until you draw, it shows an empty state and the first-draw form. Once a
        matrix exists, the form is gone and the page is mostly for reading: the
        grid, the fairness summary, and the actions to add or redraw rounds.
      </p>
      <Figure
        caption="A completed flight matrix that shows an average draw."
        alt="A completed flight matrix."
        src="docs/matrix/matrix-drawn.webp"
      />

      <h2>Drawing the first matrix</h2>
      <p>
        Until a matrix has been drawn, the page says so plainly and shows the
        draw form directly below. You provide two numbers: the number of rounds
        and the groups per round. Both are prefilled with the values you set in
        the draw options of the &quot;New Contest Wizard&quot; or on the
        configuration page, and a note under each field says where the value
        came from, for example &quot;From contest configuration: 6 rounds&quot;.
      </p>
      <p>
        The prefilled values are planning values, not fixed ones. You can edit
        either field; once a field differs from the suggested value the note
        changes and offers a reset back to it. Changing a value here does not
        change the contest configuration &mdash; for that use the configuration
        page.
      </p>
      <p>
        Under the groups field the form shows the resulting group sizes live,
        for example &quot;3 groups: 7, 7, 6 pilots&quot;. It warns you when any
        group would end up with fewer than two pilots. When team protection is
        on it also shows the minimum number of groups.
      </p>
      <Figures
        caption="The matrix page before any draw has been made."
        figures={[
          {
            src: 'docs/matrix/matrix-not-drawn.webp',
            alt: 'The first-draw form.',
            caption: 'The form before any draw has been made.',
          },
          {
            src: 'docs/matrix/matrix-not-drawn-prefilled.webp',
            alt: 'The first-draw form with prefilled values.',
            caption: 'The form with prefilled values.',
          },
        ]}
      />
      <p>
        The settings that come from the contest configuration are shown
        read-only, each with a link to change it in Configuration:
      </p>
      <ul>
        <li>Team protection (on or off)</li>
        <li>Draw mode (Man on Man or Seeded Man on Man)</li>
        <li>Back-to-back flights (allowed or avoided)</li>
        <li>Lane mode (none or random)</li>
        <li>Pilots in the draw (scoring pilots only, non-flying excluded)</li>
        <li>The configuration revision</li>
      </ul>
      <p>
        In a seeded contest only the preliminary rounds are drawn now. The
        seeded rounds come later, one at a time, from the preliminary standings;
        the page shows a status line telling you how many preliminary flights
        still need a score before the next seeded round can be drawn.
      </p>
      <p>
        The <strong>Advanced</strong> section is collapsed by default. It holds
        the random seed (leave it blank and the server picks one; the same seed
        with the same settings always gives the same matrix), the attempts per
        round (groupings the server tries; more attempts can improve fairness),
        and the seed count (independent starts the server runs, keeping the
        fairest result).
      </p>
      <p>
        Pressing <strong>Draw matrix</strong> opens a confirmation that names
        the pilots, rounds and groups, the configuration revision, and two
        things worth knowing: the contest pilot numbers are assigned by this
        draw, and the matrix can&apos;t be undone &mdash; unscored rounds can be
        redrawn afterwards. While the draw runs the button shows progress and
        can be cancelled.
      </p>
      <Figure
        caption="The confirmation dialog before drawing the first matrix."
        alt="The draw matrix confirmation dialog."
        src="docs/matrix/draw-matrix-dialog.webp"
      />
      <p>
        A draw that fails never changes the page and never loses your values. If
        the server rejects the settings the message is shown in the form; if the
        server can&apos;t be reached, or the contest changed in the meantime, a
        banner offers to try again or to reload.
      </p>
      <p>
        When a draw is not allowed, the form stays visible but disabled, with
        the reason beside the button: the contest is locked, the contest is
        complete, there are fewer than two scoring pilots, or the configuration
        has a problem (named, with a link to fix it).
      </p>

      <h2>The matrix grid</h2>
      <p>
        Once drawn, the page shows the matrix as a grid: one column per round,
        with the groups of that round stacked in the column and each
        group&rsquo;s size in its heading. Every scoring pilot appears exactly
        once per round; non-flying participants never appear.
      </p>
      <p>
        Each pilot row shows the pilot number, the team badge, the name, and the
        lane when the lane mode is random. Teams are marked with a colour and a
        letter badge; from the thirteenth team on the markers are outlined so
        the letters stay readable.
      </p>
      <p>
        Each round heading shows the round&rsquo;s status with an icon and text
        &mdash; not flown, in progress, scored, or cancelled &mdash; plus a
        check that every scoring pilot flies exactly once in that round. A
        locked round shows a lock icon, and a round after which a round score is
        dropped is marked with a drop indicator.
      </p>
      <p>
        The grid scrolls in both directions: the round headings stay pinned at
        the top while you scroll down, and the group labels stay pinned at the
        left while you scroll across. On a tablet at least three rounds are
        visible without scrolling.
      </p>
      <Figure
        caption="A completed flight matrix that shows an average draw."
        alt="A completed flight matrix."
        src="docs/matrix/matrix-drawn.webp"
      />

      <h2>Inspecting the draw</h2>
      <h3>Pilot highlight</h3>
      <p>
        Selecting a pilot &mdash; tapping or clicking their row, or using the
        keyboard &mdash; highlights every appearance of that pilot across the
        rounds. The highlight uses an outline, a bold name and a marker, not
        colour alone. A panel opens beside the grid (below it on a narrow
        screen) showing where the pilot flies in every round, the opponents
        listed by how often each meets them (repeats are marked), and the pilots
        the selected pilot never meets. That last list is how you spot gaps in
        the draw. Select the pilot again or press Esc to clear the highlight.
      </p>
      <Figure
        caption="A selected pilot shows how many times they fly against other pilots during the contest."
        alt="The selected pilot viewed in the matrix."
        src="docs/matrix/selected-pilot.webp"
      />
      <h3>Find and filter</h3>
      <p>
        The search bar finds a pilot by name or number. It tells you how many
        pilots match, and the <strong>Jump to first</strong> button scrolls the
        grid to the first match. When nothing matches, it says so.
      </p>
      <p>
        The <strong>All teams</strong> button filters the grid to one team, so
        you can see where every member of it flies. The button shows the team it
        is filtering to, and a clear button returns to all teams.
      </p>
      <h3>Fairness summary</h3>
      <p>
        The fairness summary sits above the grid and answers the question
        &ldquo;is this draw any good?&rdquo; at a glance. It is collapsed to a
        single line until you open it, and the choice is remembered for your
        account.
      </p>
      <p>
        The fairness score is a percentage with a scale beside it: 0% is the
        average of random draws, 100% is the best possible. A tag marks the draw
        as good, average, or poor. Next to it are the key figures:
      </p>
      <ul>
        <li>
          <strong>Unmet opponents</strong> &mdash; pairs of pilots who never
          meet
        </li>
        <li>
          <strong>Max repeats</strong> &mdash; the most meetings of any single
          pair
        </li>
        <li>
          <strong>Lane uniformity</strong> &mdash; how evenly lanes are spread
          when lanes are used; lower is more even
        </li>
      </ul>
      <p>
        A small histogram shows how many pilot pairs meet 0, 1, 2 or 3+ times,
        and the mean absolute deviation is given as a secondary figure. Opening{' '}
        <strong>Draw details</strong> shows the reference data for the draw: the
        matrix revision, the configuration revision, the algorithm, the random
        seed (copyable, so the same draw can be reproduced) and when the matrix
        was drawn.
      </p>
      <Figure
        caption="The fairness summary expanded with the score, key figures and the matchup histogram"
        alt="The view of the expanded header section on the matrix page."
        src="docs/matrix/header-expanded.webp"
      />

      <h2>Adding rounds and redrawing</h2>
      <p>
        Two actions sit above the grid: <strong>Add rounds</strong> and{' '}
        <strong>Redraw unscored rounds</strong>. When either is not available,
        the button is shown disabled with the reason beside it.
      </p>
      <h3>Add rounds</h3>
      <p>
        Adding rounds continues the matrix after its last round. Pilots who have
        already met are kept apart, as in the first draw, and the fairness
        summary counts every round. Retired pilots are not drawn.
      </p>
      <h3>Redraw unscored rounds</h3>
      <p>
        A redraw starts at the first round after the last one with scores and
        replaces everything unscored &mdash; so with nothing scored yet it
        replaces the whole matrix. Rounds that have scores are never touched,
        and earlier rounds stay as they are and still count toward who has met
        whom. The replaced rounds can&apos;t be restored.
      </p>
      <p>
        Each redraw uses a new random seed unless you set one under Advanced, so
        a second redraw gives a different draw. If you enter fewer rounds than
        there are unscored ones, the spare rounds are removed. Both forms take
        an optional reason, kept in the matrix history, and confirm what will be
        drawn and the current matrix revision before they commit.
      </p>
      <p>
        The actions are available from the first draw until the contest is
        complete. They are also off while the contest is locked, and a redraw is
        off when every round has scores or when a round or group is locked
        &mdash; unlock it first.
      </p>

      <h2>Moving a pilot</h2>
      <p>
        Sometimes the draw needs a fix by hand: a pilot lands in a group where
        they shouldn&apos;t be, or a late change needs seating. Select the pilot
        to highlight them, then use the <strong>Pilot actions</strong> menu on
        their row and choose <strong>Move</strong>.
      </p>
      <p>
        The dialog shows where the pilot flies now and asks for a round, a
        group, a lane when the contest uses lanes, and a reason. The reason is
        required and is kept with the move in the history. Every group is
        marked:
      </p>
      <ul>
        <li>
          <strong>Recommended</strong> &mdash; a normal choice
        </li>
        <li>
          <strong>Not ideal</strong> &mdash; with the reason: the group already
          has scores, the round appears completed, or a teammate flies in it
        </li>
        <li>
          Groups that cannot be chosen &mdash; the group the pilot already flies
          in, a locked group or round, or a teammate&rsquo;s group while team
          protection is on
        </li>
      </ul>
      <p>
        A moved pilot shows a <strong>Moved</strong> label in the grid, and
        their pilot panel lists each move with its reason. A refused move leaves
        the grid unchanged and the dialog open with what you entered; if the
        matrix or the contest changed in the meantime the dialog offers to
        reload.
      </p>
      <Figures
        caption="The move pilot dialog with groups marked recommended, not ideal, or unavailable"
        figures={[
          {
            src: 'docs/matrix/move-pilot-without-score.webp',
            alt: 'The move pilot dialog without a score.',
            caption:
              'This pilot can be moved as they no score entered for this round.',
          },
          {
            src: 'docs/matrix/move-pilot-with-score.webp',
            alt: 'The move pilot dialog with a score entered for the pilot.',
            caption:
              'This pilot has a score for this round so moving is discouraged.',
          },
        ]}
      />
      <Callout label="Not the correction path">
        Moving a pilot whose flight already has a score discards that score: it
        stays in the history as a reset and no longer counts. The dialog warns
        you and asks for an explicit confirm. The standard way to fix a scored
        flight is to correct it via the scoring page &mdash; use a move for
        seating, not for correcting a flight.
      </Callout>

      <h2>When the configuration changes</h2>
      <p>
        If you change one of the settings a draw depends on &mdash; team
        protection, draw mode, lane mode, or the preliminary rounds &mdash; a
        banner above the grid lists what differs and says the existing matrix is
        unchanged. Nothing is recalculated and nothing is lost. Redraw the
        unscored rounds to apply the change; rounds with scores keep their draw.
        The banner also links straight to the configuration page.
      </p>

      <h2>Keep reading</h2>
      <p>
        The settings the draw is built on &mdash; team protection, draw mode,
        back-to-back flights and lanes &mdash; are set in <Link
          href="/docs/advanced-configuration">Advanced contest
        configuration</Link>. For who flies in the matrix, and for adding
        pilots after the draw, see <Link href="/docs/participants">Participants</Link>;
        for what a scored round means for a redraw, and for correcting a scored
        flight instead of moving its pilot, see <Link
          href="/docs/scoring">Scoring</Link>; and for the printed copy you pin
        to the field board, see the <Link href="/docs/reports">Reports</Link>{' '}
        page.
      </p>
    </>
  );
}
