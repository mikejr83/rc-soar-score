# Long-term goals (12–24 months)

**Run a contest on RC Soar Score from announcement to final results with less work for the contest director and no friction for the pilots.** By the end of 24 months the product owner no longer uses GliderScore for his own contests, other directors run their events on the platform, and about one contest a week is scored on it. [Product context](../../PRODUCT.md) · [Public site launch](public-site-launch.md) · [Online F5J roadmap](online-f5j-hosted-app-and-self-scoring.md)

This is a direction document, not a schedule. The existing roadmaps and GitHub milestones own near-term delivery. This document sets the order in which later work is chosen, and each goal here becomes GitHub issues only after review (see [Work Tracking](../INDEX.md#work-tracking)). Status: draft, agreed in discussion with the product owner on 2026-11-25. Items marked **Open** need a decision.

## Why this project exists

The product owner started it to make the contest director's job easier and the pilot's experience seamless. Contest directors and pilots are the primary audiences. Spectators, clubs, sponsors and sanctioning bodies come later. Every goal below is judged by one question: does it remove work from a director, or friction from a pilot?

## Success at 24 months

| Measure                                         | Target                                                              |
| ----------------------------------------------- | ------------------------------------------------------------------- |
| Product owner's own contests                    | None scored with GliderScore                                        |
| Adoption beyond the product owner               | Directors other than the product owner run contests on the platform |
| Volume                                          | About one contest a week on the platform                            |
| Regional adoption                               | The USA F5J tour managed on the platform (see goal 3)               |
| Hosting cost                                    | Covered by donations, or low enough to carry                        |
| Contributors beyond the product owner and Mason | Welcome, but not a measured target (see goal 7)                     |

## Goals

### 1. Take work off the contest director

The director's tasks before, during and after a contest should be done by the software where the data already exists.

- **Forms.** A contest has a Forms section. The director attaches a form, and the system fills it in from data it already has. The first form is the AMA Flight Safety Declaration (USA contests). The AMA's contest sanction paperwork is a later form on the same machinery. Today the director prints the declaration, has every pilot write their name and AMA number and sign it, then scans and emails it. The goal is to remove that cycle.
  - **Templates are versioned.** The software holds a copy of each official form as a versioned template that defines its fields. A form attached to a contest records the template version, so a later change by the AMA never alters what an earlier form used.
  - **One form can cover several contests.** The AMA grants one sanction for a weekend, but the director may run a separate contest for Saturday and for Sunday. The director attaches the form to the first contest ("Attach New Form"), then attaches the same form to the second ("Add Existing Form", picking the contest). The form lists the union of both contests' pilots. A sanction is not a separate thing in RC Soar Score, only a form attached to contests.
  - **Pilots join automatically.** Attaching the form adds the contest's pilots. A pilot added to either contest later, including a late arrival at the field, joins the form.
  - **Director fields.** Fields the system cannot know, such as the sanction number, are entered by the director. The event name and dates come from the contests and can be overridden.
  - **Pilots sign on their phone.** On signing in to the mobile site, a pilot who has not signed a form for their contest is asked to confirm their name and AMA number and sign with a finger. The system stores the signature and places it on the exported form. A pilot signs once per form, even if the form covers two contests.
  - **Pilots without a phone sign on the director's computer.** The director's app offers a signature pad for a mouse, touch screen or stylus.
  - **Export.** The director sees who has signed, exports the filled-in form as a PDF, and emails or prints it.
  - **Working premise.** A finger signature captured on a phone and placed on the PDF is acceptable to the AMA, since the form is today scanned and emailed. **Open:** confirm this with the AMA.
  - **Open:** whether the AMA allows a copy of its form to be bundled with an open-source app, or the template must be loaded separately. How a pilot signs when the field has no signal. Whether helpers sign too. Whether a signed pilot removed from a contest stays on the form. Where the AMA number is stored on a pilot's profile, possibly the existing national organization ID.
- **Pilot RSVP.** Pilots confirm attendance and class before the contest, and the director's pilot list and draw start from the replies. Builds on invitations and accounts in the Online F5J milestone.
- **Link to the discussion.** A contest can carry a link to its discussion thread, and the thread can link back to the contest's public page. RCGroups is where the product owner posts, so it is the first target. The link should work for the forums other countries use. RC Soar Score does not become a social platform and does not host discussion. **Open:** whether the link is a free-form URL or a list of known forums.
- **Shared flying fields.** Today a director types the venue as free text, so two directors can name the same place differently. The venue box becomes an autocomplete. The director types a name, sees matching fields (including known aliases) and selects one. If nothing matches, the box offers to add the field, which asks for a name, city, state or region, country and map coordinates. A field the director declines to describe keeps the typed name as free text, as it does today. When a new field's coordinates are close to an existing one, the director is asked whether it is the same place. Coordinates also serve weather snapshots (goal 6), series and the AMA forms, so this is a foundation for other goals. **Open:** who may edit a field after it is created (the starting idea is that anyone can add one and only its creator and the product owner can edit it), how existing free-text venues and GliderScore imports are linked, caching the field list for offline use, and whether a field can hide its exact location.
- **Fewer repeated entries.** Directors who run a series or yearly event start from last time's setup and pilot list.

### 2. Make the pilot experience seamless

Build on self-scoring and public results so a pilot finds a contest, signs up, signs the safety declaration, flies, enters scores and checks standings without an account hurdle or a second tool. The "works at the field first" and "any device" principles in [`PRODUCT.md`](../../PRODUCT.md) apply.

- **Find a timer.** At smaller and some regional contests, pilots time for each other. Today they walk around with printed scorecards and write down who will time for them in each flight group. The self-scoring app gets a "Find a timer" action so a pilot can pick another pilot for a group and see who is timing for them and whom they are timing for. This is a scheduling helper between pilots.
  - **Per-contest switch.** The director turns the feature on or off for a contest. Large contests with official timers leave it off.
  - **Swaps.** The usual conversation is "time for me in 2B and I'll time for you in 2C", so a pilot can ask for a swap in one step. A pilot can look at a round and see that John times for them in their group and that they time for John in his.
  - **Conflicts.** A pilot cannot time in a group they are flying in, and the app refuses a timer who is already booked for the same group or flying at that time.
  - **Not a record.** The app does not track who actually took the time. A director who needs the timer's signature still uses the scorecard.
  - **Stays with the pilots.** The assignments are not synced to the director's app. They only need the connectivity a pilot already has to reach the self-scoring app.
  - **Open:** whether helpers and other people at the field can be timers, whether a pilot can cancel after the other pilot accepts, and whether requests need a notification or just a visible status. The feature depends on invitations and helper assignment from the Online F5J milestone.

### 3. Support series, with a planning phase and an execution phase

Rules come from AMA, FAI/CIAM and LSF. The platform follows them and does not replace them. A series runs through a planning phase (choosing dates and events) and an execution phase (running the contests and tracking overall results). The platform should support series of different complexity. Two examples set the range:

| Series                               | Shape                                                                                                                                                                                         |
| ------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| USA F5J tour                         | Strict F5J format, with events held all over the country. Directors request weekends for their contests during planning. A formula combines each pilot's results into overall tour standings. |
| Florida Soaring Society (FSS) series | Several disciplines, with looser tracking of what happens.                                                                                                                                    |

The USA F5J tour is the first target and the harder one. The FSS series then shows how much of the design can be made configurable instead of tour-specific. **Open:**

- The tour's weekend-request process and who approves requests.
- The overall-results formula, and whether it needs to be configurable.
- How a pilot's identity is matched across events run by different directors.

### 4. Add disciplines in order of effort

The ordering follows how much of the existing engine each one reuses. F5J, F3J, ALES and Thermal Duration (TD, the "Thermal" discipline in the repository) can be scored today.

| Wave | Disciplines                           | Why this order                                                                                                                                                                                       |
| ---- | ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1    | ALES, F3J, F3L, F5L, Thermal duration | Strictly thermal duration. Expected to be relatively easy additions to what exists. F3L and F5L share one scoring model and ship together ([ADR 0008](../../docs/adr/0008-res-scoring-profiles.md)). |
| 2    | F3K                                   | Adds task types for duration, so score entry and display change.                                                                                                                                     |
| 3    | F3F, F3B, F3Q                         | Lower priority because the product owner does not fly them regularly. F3F is a different type of task. F3B combines distance, speed and duration in one round.                                       |

Waves 2 and 3 depend on people who fly the discipline. For each one, the product owner needs dedicated pilots or directors to help design what it needs. Until they exist, the only reference is what GliderScore does today. Wave 3 work is not started without such a partner.

Each discipline needs its rules document under `plan/business-requirements/disciplines/`, scoring engine support, demo data, and end-to-end coverage, as [`AGENTS.md`](../../AGENTS.md) requires. Public copy claims a discipline only after it ships.

### 5. Reach more devices

The contest app runs on the web and on Windows today. The plan is to start native mobile work within 24 months, with Android first because it looks like a smaller lift. The product owner has no iOS device, so iOS testing is a risk. **Open:** how iOS gets tested, for example a volunteer tester or a cloud device service. Pilot self-scoring is already mobile-first on the web.

### 6. Grow the contest atmosphere

Beyond scoring, make the event itself better for everyone present. This stays secondary to goals 1 and 2 and is chosen after them.

- **Pilot history across contests.** The first choice, once the platform gains traction.
- **Contest archive pages.** Announcements and results that last after the event.
- **Awards.** The director can record a placing award for places 1 to 5 (smaller contests use 1 to 3, regional contests 1 to 5) and special awards with a free-text title and a one-line note, for example a "Lowest Launch" award or a "Rubber Duckie" award for landing in the pond. Awards are public when the contest is published, and the director decides what to write. The feature is optional and is kept simple at first. Do not invest in limits or rules until directors use it.
- **Photos.** One photo per contest and up to six award photos, each attached to an award so that it carries a caption. The fixed limit keeps storage cost predictable. Photos are resized on upload. Only the director adds them. **Open:** the consent and removal process for people shown in photos, which should follow the existing data-request process.
- **Weather.** Directors never enter weather. When a contest completes, the system takes a snapshot of the conditions for the field's location and date, likely from the nearest airport station, and stores it with the contest. The public page shows the snapshot beside the results so pilots can see the conditions behind the standings. It shows the conditions and does not judge them as good or bad. Once upcoming contests appear on the public site, the page can show an anticipated forecast. **Open:** the weather provider, after checking its terms and limits, and how the field's location is recorded.
- **Spectator live view.** Not yet defined. Decide what it would be before planning it.

### 7. Keep the project sustainable

Hosting budget is the largest constraint. The plan is to prove the software first, then accept donations, which go to the product owner to pay the hosting bills. The project stays open source. Goals that add recurring cost, such as email volume, storage for photos or Redis caching, are weighed against that cost before they are started. Contributor growth is wanted, but it is not a measured target, and the project has no plan for it yet. **Open:** a monthly hosting figure above which scope changes.

## Order of work

1. Finish the milestones already under way: Online F5J, public results, public site launch and the v1 release hardening.
2. Run real contests with directors other than the product owner, then use what they hit to order the goal 1 items.
3. Build the pilot RSVP, the forms feature with the safety declaration, and the discussion link.
4. Add wave 1 disciplines.
5. Take on the USA F5J tour once multi-contest data and RSVP exist, then the FSS series.
6. Start Android work. Add wave 2 disciplines, and wave 3 only with a design partner for each.

## Open decisions

- Whether the AMA accepts a finger signature on its safety declaration, and whether its form may be bundled with the app.
- Whether the discussion link is free-form or a list of known forums.
- The USA F5J tour's weekend-request process, results formula and cross-event pilot identity.
- How iOS gets tested.
- What a spectator live view would be.
- The weather provider and how a field's location is recorded.
- Consent and removal for people shown in contest photos.
- The monthly hosting figure that triggers a change in scope.
