import Link from 'next/link';
import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import {
  Callout,
  DraftNote,
} from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';

export const metadata: Metadata = pageMetadata(
  'Reports',
  'How to use the reports page in the contest app: the reports available, and how to open, print, and save them.'
);

export default function ReportsPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Reports</h1>
      <p className="lede">
        The reports page is where you produce the documents of the contest:
        the overall standings, the flight matrix for the field board, blank
        scoring sheets for the officials, and printable scoring cards for the
        pilots. It works for a contest in progress and for one that has
        finished. This page walks you through how to use it.
      </p>
      <DraftNote />
      <Callout label="An overview, not the reference">
        This page shows how the reports page works and what each report
        offers. It is not the official reference for the reports; a full
        reference for each report will be provided separately.
      </Callout>

      <h2>The page</h2>
      <p>
        Choose <strong>Reports</strong> from the navigation rail in the contest
        workspace. The page opens with a strip, titled &ldquo;Reports are built
        from&rdquo;, that summarizes what your reports are built from: the
        lifecycle of the contest, the revision of the matrix, the revision of
        the saved configuration, and the progress of the scoring &mdash; for
        example &ldquo;6 of 8 rounds fully scored &middot; 2 partly scored &middot;
        2 not flown&rdquo;. It also tells you the status the standings would
        carry if you produced them now: <strong>Official</strong> or{' '}
        <strong>Preliminary</strong>.
      </p>
      <p>
        Below the strip, the reports are listed as cards in two groups, in
        this order: <strong>Scoring</strong> &mdash; the flight matrix, scoring
        sheets for pilots and officials, and other scoring documents &mdash; and{' '}
        <strong>Results</strong> &mdash; the reports produced from preliminary or
        official scores.
      </p>
      <p>
        Each card gives a one-line summary of the report and what it needs.
        The reports built from scores say &ldquo;Needs scores&rdquo;; the
        documents say &ldquo;No scores needed&rdquo;; and every report needs a
        matrix. When a report cannot be produced yet, its{' '}
        <strong>Open</strong> button is disabled and the card says why, with a
        link to the place to fix it: &ldquo;No scores have been entered
        yet&rdquo; points to the scoring page, and &ldquo;The matrix has not
        been drawn&rdquo; points to the matrix. When a report can be opened but
        the data is not final, a warning appears on the card instead: the
        standings name the scores that are still missing, and the documents
        warn if the configuration has changed since the matrix was drawn.
      </p>
      <p>
        When the Windows app is offline, the reports are built from the data on
        the device, and the page says so.
      </p>
      <Figure
        caption="The reports page for a contest mid-scoring: the built-from strip, the two groups, and the report cards"
        alt="The reports page of a running contest."
        src="docs/reports/reports-mid-scoring.webp"
      />

      <h2>Opening a report</h2>
      <p>
        Choose <strong>Open</strong> on a card. On the web the report opens in
        a new browser tab, so the contest app stays available while you read;
        on the Windows app it opens in place, with an arrow to return to the
        reports. If your browser blocks the new tab, the card offers to open
        the report in the current window instead.
      </p>
      <p>
        The report opens as paper pages, exactly as they will print. Every page
        carries a running header and footer with the title, the venue and
        dates, the status of the results, and the page number; a toolbar above
        the pages shows the page position and the zoom.
      </p>
      <p>
        The <strong>Filters and options</strong> panel holds the options
        specific to the report, described below, and the <strong>page
        setup</strong>: the paper (Letter or A4), the orientation, a print
        preview, and the pages to print &mdash; for example <strong>2&ndash;4</strong>{' '}
        to print a middle section of the report. The panel is a side panel on a
        wide window, a summary bar on a medium one, and a bottom sheet on a
        narrow one.
      </p>
      <p>
        <strong>Print</strong> is the primary action, and the usual print
        shortcut (Ctrl+P, or Cmd+P on a Mac) works from anywhere in the report.{' '}
        <strong>Save as PDF</strong> writes a file named after the report and
        the contest. What you see is what prints, except for marks that exist
        only on the screen; a legend in the toolbar says the report prints as
        shown and that screen-only marks are hidden from the print.
      </p>
      <p>
        The options you choose are remembered for your account, so each report
        opens the way you left it. The filters can be reset from the
        report&apos;s menu, and all of the options from the{' '}
        <strong>Report options</strong> card on the Settings page. If the
        contest data changes while the report is open, an <strong>out of
        date</strong> banner appears with a refresh.
      </p>
      <Figure
        caption="A report open in the viewer: the paper pages, the toolbar, and the options panel with the page setup"
        alt="The draw matrix report open in the viewer with the filter and options panel."
        src="docs/reports/report-viewer-options.webp"
      />

      <h2>The scoring documents</h2>
      <p>
        The first group on the reports page. These documents come from the
        drawn matrix, so they are available as soon as the matrix has been
        drawn &mdash; no scores are needed.
      </p>

      <h3>Draw matrix</h3>
      <p>
        The draw matrix is the flight schedule printed for the field board:
        which pilots fly in each round and group. It is the document that gets
        pinned to the field board.
      </p>
      <p>
        It prints the rounds one after another, with the groups of each round
        beneath it, and shows the pilot, and the team, number, and class when
        those options are on. The options let you limit the report to a range
        of rounds, switch to a <strong>compact</strong> layout that sets the
        rounds in two columns to fit more on each page, and add extra pilot
        information &mdash; club,
        FAI ID, or national ID; the extra information is not available in
        compact mode.
      </p>
      <Figure
        caption="The draw matrix report in compact mode, with the rounds in two columns and the groups of each round beneath it"
        alt="The draw matrix report in compact mode."
        src="docs/reports/draw-matrix-report.webp"
      />

      <h3>Scoring sheet</h3>
      <p>
        The scoring sheet is the &ldquo;Official Scoring&rdquo; document: the
        draw for each round and group, with blank cells for the officials to
        write the scores by hand.
      </p>
      <p>
        Each pilot row carries the fields for the discipline &mdash; time,
        landing, height where the discipline records it, the flags for over 75
        metres and motor restart, the penalty, the re-flight, and a validated
        tick &mdash; and the pilots are listed in lane order. The sheet chooses
        portrait or landscape so the columns fit.
      </p>
      <p>
        The options let you limit the rounds, choose which columns to print
        (club, team, number, class, and the validated tick), include retired
        pilots, and &mdash; once scores exist &mdash; pre-fill the components
        that have already been entered, so the sheet is completed rather than
        started from blank.
      </p>
      <Figure
        caption="A scoring sheet with the blank cells for the officials to fill in"
        alt="A scoring sheet for one round with blank cells."
        src="docs/reports/scoring-sheet.webp"
      />

      <h3>Pilot scoring cards</h3>
      <p>
        The pilot scoring cards are cut-out cards, one per pilot, to hand to
        each pilot to record their own scores. Each card carries the contest
        details, the pilot&apos;s identity, and a QR code to the pilot&apos;s
        online scoring page when an invitation has been sent; the report can
        offer to send the invitations that are still missing.
      </p>
      <p>
        The cards print two or four to a page &mdash; or as many as fit &mdash;
        with cut guides, and each card carries a table of the pilot&apos;s
        rounds with the score fields for the discipline, a timer field, and a
        validated tick. The orientation is fixed to landscape.
      </p>
      <p>
        The options let you limit the rounds, include or exclude retired
        pilots, select specific pilots, pre-fill the scores that have already
        been entered, choose how many cards to place on a page, and set the
        print margins.
      </p>
      <Figure
        caption="The pilot scoring cards, several per page with cut guides"
        alt="A page of pilot scoring cards with cut guides."
        src="docs/reports/pilot-scoring-cards.webp"
      />

      <h2>The results</h2>
      <p>
        The reports in the second group are produced from the scores, and they
        are marked <strong>Official</strong> or <strong>Preliminary</strong>{' '}
        depending on the state of the scoring.
      </p>

      <h3>Overall standings</h3>
      <p>
        The overall standings are the results of the contest: every pilot&apos;s
        placing, total, and score for each round. It prints under the title
        &ldquo;Overall Results&rdquo; with the name of the contest.
      </p>
      <p>
        Each row shows the rank, the pilot, and the total, and &mdash; when the
        options or the contest call for it &mdash; the percentage of the
        winner, the raw total that includes the dropped rounds, and the team,
        number, or class. One column per round follows, and a penalty column
        appears when any pilot has a deduction. Dropped rounds are marked, a
        missing score shows as a dash, and a partially scored round is noted in
        its heading, for example &ldquo;27 of 30 scored&rdquo;.
      </p>
      <p>
        The report is marked <strong>Official</strong> when all scores are in
        and approved, and <strong>Preliminary</strong> while any score is
        missing or awaiting approval; the card on the reports page names what
        is still missing.
      </p>
      <p>
        The options let you limit the rounds, show the percentage of the
        winner, show the raw total, show the team, number, and class columns
        (when the contest enables them), show the flight details under each
        round score &mdash; time, landing, and launch height &mdash; and include
        the partially scored rounds.
      </p>
      <Figure
        caption="The overall standings report for a completed contest, with a column for every round"
        alt="The official overall standings of a completed contest."
        src="docs/reports/overall-standings.webp"
      />

      <h2>Keep reading</h2>
      <p>
        The reports are built from two things you manage on other pages: the{' '}
        <Link href="/docs/matrix">Contest matrix</Link> for the scoring
        documents, and the <Link href="/docs/scoring">Scoring</Link> page for
        the results. How a score becomes official &mdash; and which columns,
        like team, number and class, appear in them &mdash; is set in <Link
          href="/docs/advanced-configuration">Advanced contest
        configuration</Link>, and the QR code on the pilot scoring cards leads
        to <Link href="/docs/participant-scoring">Help me enter my score</Link>{' '}
        for the pilot&apos;s side of entering a flight.
      </p>
    </>
  );
}
