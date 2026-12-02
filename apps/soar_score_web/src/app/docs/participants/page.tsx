import Link from 'next/link';
import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import {
  Callout,
  DraftNote,
} from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';

export const metadata: Metadata = pageMetadata(
  'Participants',
  'Reference documentation on the participants page.'
);

export default function ParticipantsPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Participants</h1>
      <p className="lede">
        The participants page is where you choose who takes part in the
        contest and keep each person&apos;s contest data current: their role,
        class, team and models. From here you add and remove people, fix a
        misspelled class, swap a team, and send pilots their self-scoring
        invitations.
      </p>
      <DraftNote />

      <h2>The page</h2>
      <p>
        The page is one list with a toolbar above it and a save bar below it.
        Above the toolbar, a count line tells you how many people are in the
        contest (&quot;12 pilots, 2 non-flying&quot;) and a second line says
        which participant options are on, with a link to change them in the
        configuration page. Banners appear just below that when something
        needs your attention.
      </p>
      <p>
        The toolbar holds the search field on the left and the{' '}
        <strong>Add participant</strong> button on the right. The search field
        does two jobs: it filters the list as you type, and it offers people
        you can add to the contest.
      </p>
      <p>
        On a wide window the list is a table with a pinned header; on a narrow
        window it becomes a stack of cards, one per person. Every row ends
        with a three-dot <strong>Participant actions</strong> menu offering{' '}
        <strong>Send invitation</strong>, <strong>Copy invitation URL</strong>{' '}
        and <strong>Remove</strong>.
      </p>
      <p>
        The save bar is docked at the bottom of the page, like the one on the
        configuration page. While the contest is editable it is always
        visible: it shows the state of your edits and holds the{' '}
        <strong>Discard changes</strong> and <strong>Save changes</strong>{' '}
        buttons.
      </p>
      <Figure
        caption="The participants page with the count line, the toolbar and the list"
        alt="The participants page of a contest with pilots and helpers."
        src="docs/participants/participants-list.webp"
      />

      <h2>The list</h2>
      <p>
        The columns depend on the participant options you turned on in the
        wizard or on the configuration page. The <strong>Name</strong> column
        is always there; the others appear only when their option is on:
      </p>
      <ul>
        <li>
          <strong>Pilot no.</strong> &mdash; the first column. Before the draw
          it shows a provisional number (&quot;3 &middot; provisional&quot;);
          after the draw, the number the draw assigned. A pilot added after
          the draw shows &quot;Not placed yet&quot; until they are placed in
          a group.
        </li>
        <li>
          <strong>Name</strong> &mdash; with a team avatar when teams are on.
          A pilot who has scores carries a small &quot;Has flights&quot;
          marker under their name.
        </li>
        <li>
          <strong>Email</strong> &mdash; a status only: &quot;Has
          email&quot;, &quot;None&quot; or &quot;Private&quot;. The address
          itself is never shown on this page.
        </li>
        <li>
          <strong>Role</strong> &mdash; when roles are on.{' '}
          <strong>Pilot</strong> is the default; a non-flying role (timer,
          helper, official) gets no score rows and no places in the draw, but
          may still sit on a team.
        </li>
        <li>
          <strong>Class</strong> &mdash; when classes are on. Free text with
          suggestions, required for scoring pilots. A pilot without a class is
          marked until one is entered.
        </li>
        <li>
          <strong>Team</strong> &mdash; when teams are on. Pick an existing
          team or type a new name, which creates the team. A blank team means
          the pilot flies without one.
        </li>
        <li>
          <strong>Models</strong> &mdash; when pilot models are on. The cell
          shows the model or a count (&quot;2 models&quot;); a window opens
          from it to add, edit and remove the pilot&apos;s models.
        </li>
      </ul>
      <p>
        The <strong>Status</strong> column finishes every row with an icon
        and description: <strong>Ready</strong>,{' '}
        <strong>Non-flying</strong>, <strong>No class</strong>,{' '}
        <strong>Unsaved</strong> while an edit waits, <strong>Saving&hellip;</strong>{' '}
        while a row saves, <strong>Not saved</strong> when a save failed,{' '}
        <strong>Changed elsewhere</strong> when someone else edited the same
        person, and <strong>Added</strong> for a row that just joined the
        contest.
      </p>
      <p>
        Rows are selected with the checkbox at the start of each row; the
        header checkbox selects everyone. While rows are selected, a bulk
        edit bar appears above the list.
      </p>
      <Figure
        caption="The list as stacked cards in a narrow window"
        alt="The participants list as stacked cards in a narrow window."
        src="docs/participants/participants-narrow.webp"
      />

      <h2>Adding participants</h2>
      <p>
        <strong>Add participant</strong> opens the participant editor over
        the page. It records a reusable profile in three sections:
      </p>
      <ul>
        <li>
          <strong>Name and contact</strong> &mdash; first name, last name and
          email, all required
        </li>
        <li>
          <strong>Identification</strong> &mdash; club, FAI number and
          national organization ID
        </li>
        <li>
          <strong>Location</strong> &mdash; city, state or province, country
        </li>
      </ul>
      <p>
        The editor checks for duplicates by email before it creates anything:
        if someone with that email already exists, you choose to use the
        existing participant or change the email, and no second record is
        made. Pressing <strong>Save and add another</strong> keeps the editor
        open for the next person and can carry the club and location forward,
        so a group of pilots from one club is entered quickly.
      </p>
      <Figure
        caption="The add participant editor with the name and contact, identification and location sections"
        alt="The add participant editor."
        src="docs/participants/add-participant-editor.webp"
      />
      <p>
        Saving adds the person to the contest at once and highlights their
        new row. If roles are on, or the draw has already been made, a
        confirmation first asks which role the person takes.
      </p>
      <h3>Adding after the draw</h3>
      <p>
        A pilot added after the draw is a late entry. The confirmation says
        so: they join the contest but are not in the matrix yet. When no
        scores have been entered, the app then offers to redraw the matrix
        with them in it so the draw stays fair. If you keep the matrix as it
        is, the pilot is placed in the last group of every round that can
        take them.
      </p>
      <p>
        After the placement, a banner reports the result: that the pilot is
        in every round, or which rounds they are not in and why, with a link
        to the matrix page. If an already-scored round had no room, that
        flight is entered as a zero and can be corrected in the scoring page
        if needed.
      </p>
      <Figure
        caption="The late add confirmation shown when adding a pilot after the draw"
        alt="The add after the draw confirmation."
        src="docs/participants/late-add-confirmation.webp"
      />
      <p>
        If an add fails, a banner names the person and the reason. When the
        groups have no room for them it offers to open the matrix page;
        otherwise it offers to try again, and a retry cannot add the person
        twice.
      </p>

      <h2>Finding people to add</h2>
      <p>
        The search field in the toolbar is also an add control. As you type a
        name or email it filters the list and, in the same field, offers
        people you can add. A line under the field says what it is searching:
        your saved profiles, and &mdash; while you are online &mdash; the
        pilot directory, which matches by exact email, FAI number or
        national organization ID.
      </p>
      <p>
        Each result is marked by its source: <strong>Directory</strong> for a
        listed pilot&apos;s record, <strong>Your profiles</strong> for one
        you already keep, or <strong>Already in this contest</strong>, which
        cannot be selected again &mdash; a person takes part at most once.
        Picking a directory result copies the pilot&apos;s details into your
        own profiles and adds that copy to the contest.
      </p>
      <p>
        The magnifying-glass button looks the typed text up in the directory
        by exact email, FAI number or national organization ID; it is
        available only while online.
      </p>
      <Figure
        caption="The search field with matching results from your saved profiles"
        alt="The participant search with matching saved profiles."
        src="docs/participants/search-results.webp"
      />

      <h2>Editing and saving</h2>
      <p>
        The role, class and team cells are edited in place in the row: role
        as a select, class as free text with suggestions, and team as a list
        where you can also create a new team. The name and email are not
        edited here &mdash; they come from the person&apos;s reusable profile,
        and changing them in one contest would change them everywhere.
      </p>
      <p>
        Edits wait behind the save bar. While any row is changed, the bar
        shows <strong>Unsaved changes to N participants</strong> with the
        note that each participant saves on its own, and the{' '}
        <strong>Save changes</strong> button becomes active. With nothing
        changed it reads <strong>No changes to save.</strong>; if a row has
        a problem it reads <strong>Fix N rows before saving.</strong> with a{' '}
        <strong>Show row</strong> link.
      </p>
      <p>
        Saving sends each changed row on its own. A row that fails keeps
        every value you typed, shows the server&apos;s message under it, and
        is named in a summary above the save bar with a link back to the row;
        the other rows still save. If someone else changed the same
        participant in the meantime, the row shows <strong>Changed
        elsewhere</strong> and the bar offers <strong>Refresh</strong>, which
        reloads that row and discards its unsaved cells.
      </p>
      <Figure
        caption="The save bar with unsaved changes and a row that failed to save"
        alt="A row that failed to save, with the save bar."
        src="docs/participants/save-bar-failed-row.webp"
      />
      <p>
        Leaving the page with unsaved changes asks first: <strong>Stay</strong>{' '}
        or <strong>Discard and leave</strong>. After a save that changes roles
        or classes in a running contest, a banner reminds you that all
        results will be recalculated.
      </p>

      <h2>Team, class and role</h2>
      <p>
        The three editable fields feed the draw, so the app is careful with
        them:
      </p>
      <ul>
        <li>
          <strong>Role</strong> &mdash; changing a pilot to a non-flying role
          clears their class and, if they were in the draw, takes them out of
          it. The app asks first, and you can undo before you save. A pilot
          with scores cannot be made non-flying.
        </li>
        <li>
          <strong>Class</strong> &mdash; shown in title case and matched
          ignoring case. A missing class never blocks the draw or scoring;
          the app lists the affected pilots in a banner with a link to each
          cell.
        </li>
        <li>
          <strong>Team</strong> &mdash; existing teams and free text, matched
          ignoring case. A new name creates the team; a blank one means the
          pilot flies without a team.
        </li>
      </ul>
      <h3>Bulk editing</h3>
      <p>
        Select rows with their checkboxes and the bulk edit bar takes over the
        space above the list. From it you set the team, class or role of
        every selected row at once, remove the selected rows, or clear the
        selection. The bulk bar also carries the invitation actions for the
        selection.
      </p>
      <Figure
        caption="The bulk edit bar over several selected rows"
        alt="Three selected rows with the bulk edit bar."
        src="docs/participants/bulk-edit-bar.webp"
      />
      <h3>Models</h3>
      <p>
        A pilot&apos;s models are a list, not a pair of fields. The cell
        shows the model or a count such as &quot;2 models&quot;, and a window
        opens from it to add, edit and remove models. Each model carries a
        name and, optionally, a manufacturer, a model ID and a contest ID
        you can apply (for example a serial number). Models belong to the
        person&apos;s profile, so they are reused across your contests; the
        contest row snapshots the ones the pilot enters in this contest. A
        pilot with no model is perfectly fine.
      </p>

      <h2>Removing participants</h2>
      <p>
        <strong>Remove</strong> sits in each row&apos;s{' '}
        <strong>Participant actions</strong> menu and in the bulk edit bar.
        It asks first and names the people: they are removed from this
        contest only, their saved profiles stay, and you can add them again
        later. If any of them were in the draw, their places leave the draw
        with them and a banner afterwards says the draw needs redoing, with
        a link to redraw.
      </p>
      <p>
        A pilot with flights cannot be removed. The refusal is explained per
        person, and the banner points you to the right path instead: to take
        a pilot with scores out of the results you retire them in the
        scoring page.
      </p>
      <Figure
        caption="The remove confirmation naming the people who will be removed"
        alt="The remove confirmation naming the pilot to be removed."
        src="docs/participants/remove-confirmation.webp"
      />

      <h2>The banners</h2>
      <p>
        Banners appear between the header and the list, each with an icon and
        words, when the page has something to say:
      </p>
      <ul>
        <li>
          <strong>This contest is completed. Participants can&rsquo;t be
          changed.</strong> &mdash; the contest is finished and the page is
          read-only.
        </li>
        <li>
          <strong>Administration is locked. Unlock to change.</strong>{' '}
          &mdash; role, class and team feed the matrix, so they are off while
          locked, along with adding and removing people. The{' '}
          <strong>Unlock</strong> action opens the contest workspace.
        </li>
        <li>
          <strong>Add at least 2 scoring pilots before the draw.</strong>{' '}
          &mdash; before the draw, when fewer than two scoring pilots are in.
        </li>
        <li>
          <strong>With fewer than 3 pilots, use 1 group per round.</strong>{' '}
          &mdash; the reminder when exactly two scoring pilots are in.
        </li>
        <li>
          <strong>Couldn&rsquo;t add &#123;name&#125;</strong> &mdash; an add
          that did not go through, with the reason and a retry or a link to
          the matrix page.
        </li>
        <li>
          <strong>The draw needs redoing</strong> &mdash; people left the
          draw, removed or made non-flying, without having scored.
        </li>
        <li>
          <strong>Results are recalculated</strong> &mdash; a saved change in
          a running contest that affects scores.
        </li>
        <li>
          <strong>&#123;name&#125; is in every round</strong> (or is not)
          &mdash; the result of placing a pilot added after the draw.
        </li>
        <li>
          Missing class &mdash; a notice listing the pilots with no class,
          each with a link that jumps to the cell.
        </li>
      </ul>

      <h2>As the contest progresses</h2>
      <p>The page serves every stage of the contest:</p>
      <ul>
        <li>
          <strong>Before the draw</strong> &mdash; everything is editable,
          pilot numbers are provisional, and the minimum-pilot banners matter
          here.
        </li>
        <li>
          <strong>After the draw, running</strong> &mdash; adding is still
          possible as a late entry; pilots with scores carry a &quot;Has
          flights&quot; marker and cannot be removed or made non-flying; and
          removals or role changes that leave the draw say it needs redoing.
        </li>
        <li>
          <strong>Administration locked</strong> &mdash; the list is fully
          viewable, but role, class, team, adding and removing are off while
          the lock is on.
        </li>
        <li>
          <strong>Completed</strong> &mdash; the page is read-only: the
          inputs become plain text and the add, remove, edit and save
          controls are gone, but the list, the search and the counts still
          work.
        </li>
      </ul>
      <Figure
        caption="The administration locked banner with the Unlock action"
        alt="The participants page with administration locked."
        src="docs/participants/admin-locked-banner.webp"
      />
      <Figure
        caption="The read-only banner on a completed contest"
        alt="The participants page of a completed contest."
        src="docs/participants/completed-read-only-banner.webp"
      />

      <h2>Invitations</h2>
      <p>
        Pilots enter their own scores in the self-scoring app, and the
        participants page is where you send them in. Each row&apos;s menu
        offers <strong>Send invitation</strong> and{' '}
        <strong>Copy invitation URL</strong>; the bulk edit bar offers{' '}
        <strong>Send invitations</strong> for every selected pilot. Only
        pilots get invitations; non-flying roles are not offered.
      </p>
      <p>
        Invitations are created on the server, so the actions are off while
        you are offline. Sending creates the link and the QR code for every
        pilot who does not have one yet and emails the link to the pilots who
        have an address on file. The result tells you how many invitations
        were sent and how many pilots were emailed, and lists anyone who was
        not emailed so you can hand them the link or print their card
        instead.
      </p>
      <Callout label="Printing pilot cards">
        Printable cards with each pilot&apos;s invitation QR code are
        generated from the reports page, where you can print a set for the
        whole field.
      </Callout>

      <h2>Keep reading</h2>
      <p>
        The options that turn the list&apos;s columns on and off are set in{' '}
        <Link href="/docs/advanced-configuration">Advanced contest
        configuration</Link>. Role, class and team feed the draw, so see{' '}
        <Link href="/docs/matrix">Contest matrix</Link> for what happens to them
        there, and <Link href="/docs/scoring">Scoring</Link> for retiring a
        pilot who already has scores. The invitations you send take pilots to{' '}
        <Link href="/docs/participant-scoring">Help me enter my score</Link>, and
        the printable pilot cards come from the <Link
          href="/docs/reports">Reports</Link> page.
      </p>
    </>
  );
}
