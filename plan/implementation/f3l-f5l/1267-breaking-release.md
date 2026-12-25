# Plan: #1267 Release F3L and F5L as a breaking synchronization release

Ticket: [#1267](https://github.com/mikejr83/rc-soar-score/issues/1267), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Background: [Releasing](../../../docs/releasing.md), "Sync compatibility", and [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md).

This is a runbook for Mike. **An agent never publishes the release, starts a workflow, deploys, or changes anything in Partner Center.** It may prepare texts and read results.

It depends on #1259 to #1266 and the first part of #1268, all merged into `feature/f3l-f5l`.

## The decision

**Mike chose option A on 23 December 2026: accept the gap and announce it.** The workflows do not change.

The server of this release refuses apps with a schema below 8. Every Windows app released so far, up to and including 0.3.0, has schema 6 or 7. Publishing a full release does two things:

- `deploy.yml` deploys the API, the public site and both web apps **at once**.
- `release-windows.yml` builds the app, submits it to the Store and commits it to certification. That takes up to 3 days, and longer if certification fails.

So from the moment you publish until the Store has the update, Windows users of the Store app cannot sync, publish or sign in. They keep working offline. The web apps are not affected.

The other options were to teach the workflows to hold a breaking release (B), or to switch the Deploy workflow off by hand (C). Their plan is in the Git history of this file.

---

"Mike" does what changes a public service, needs an account, or needs judgement. Record the result of every numbered item in #1267.

## 1. Before the release

| #   | Who   | What                                                                                                                                                                                                                                    | Proof                                                     |
| --- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| 1.1 | Agent | Check that #1259 to #1266 and the first part of #1268 are merged into `feature/f3l-f5l`                                                                                                                                                 | A list of the merged pull requests                        |
| 1.2 | Agent | Read #1253. It tests how shipped apps behave with a newer server. Its text names 0.2.0 and 0.2.1; 0.3.0 has shipped since and belongs in the test. If there is no result, Mike decides whether to wait. Floor 8 refuses **all** of them | Its result, or Mike's decision, in #1267                  |
| 1.3 | Agent | Compare the FAI volumes: [section 2](#2-fai-2027-volumes)                                                                                                                                                                               | A comment with the edition, the date and every difference |
| 1.4 | Mike  | Ask an F3L or F5L pilot or director to do [the review](#3-review-by-a-pilot-or-director)                                                                                                                                                | The filled-in checklist, without names unless they agree  |
| 1.5 | Mike  | Compare with a real scored contest, if there is one: the 1268 plan, ["When a real file arrives"](1268-gliderscore-import.md#when-a-real-file-arrives)                                                                                   | Result, or "no file available", in #1267 and #1268        |
| 1.6 | Mike  | Choose a time: no contest that uses Soar Score within the next 4 days. This matters more than anything else here, because Windows users cannot sync during the gap. Leave more days around holidays, when certification can be slower   | The date in #1267                                         |
| 1.7 | Mike  | Announce the gap at least a week before the date of 1.6, with the text of [section 4](#4-release-day-texts)                                                                                                                             | The announcement                                          |

Differences in the rules (1.3) or a wrong score (1.4, 1.5) stop the release. Changing a shipped profile later needs a new profile version, so it is cheap now and not after.

## 2. FAI 2027 volumes

The rules documents use the edition of 1 June 2026. New volumes usually take effect on 1 January. An agent downloads nothing without asking; it reads the FAI page of the Sporting Code, Section 4, and compares Volume F3 (section F3L) and Volume F5 (section F5L) with these values:

| Value                                            | F3L                                       | F5L                             |
| ------------------------------------------------ | ----------------------------------------- | ------------------------------- |
| Maximum flight time                              | 6:00                                      | 6:30                            |
| Working time                                     | 9:00                                      | 9:00                            |
| Points for each second                           | 2                                         | 2                               |
| Time over the maximum                            | subtracted from it                        | the same                        |
| Landing                                          | 100 points at 0.2 m to 30 at 15 m, then 0 | the same                        |
| Landing after the working time, up to 30 seconds | no landing points, flight points stay     | the same                        |
| More than 30 seconds after the working time      | flight is 0                               | the same                        |
| Landing out of bounds                            | flight is 0                               | the same                        |
| Launch limiter check failed                      | does not exist                            | flight is 0                     |
| Dropped round                                    | the lowest, once 5 rounds are complete    | the lowest, once 6 are complete |

If the 2027 volumes are not published yet, write that with the date, and check once more on the day of the release.

## 3. Review by a pilot or director

Give the reviewer a build of `feature/f3l-f5l` that runs without the hosted service (a zip from a local build), the two rules documents and this list. Ask for "right", "wrong" or "not sure" for each line.

- [ ] New Contest: the class is called what you call it, and its description is right.
- [ ] The defaults are what you fly: maximum flight time, working time, landing table, dropped round.
- [ ] Enter this F3L group. The group scores must be 993, 1000, 991, 739, 776 and 0.

  | Pilot | Time | Landing | Raw score |
  | ----- | ---- | ------- | --------- |
  | 1     | 5:55 | 1.0 m   | 806       |
  | 2     | 6:04 | 0.2 m   | 812       |
  | 3     | 6:00 | 4.0 m   | 805       |
  | 4     | 5:00 | none    | 600       |
  | 5     | 7:30 | 3.0 m   | 630       |
  | 6     | zero | none    | 0         |

- [ ] A flight over the maximum time still scores, and loses 2 points for each second over.
- [ ] A landing after the end of the working time keeps the flight points and gets no landing points.
- [ ] More than 30 seconds late, and out of bounds, give a zero.
- [ ] F5L: a failed limiter check gives a zero, and nobody asks for a launch height.
- [ ] The words on the score cards, the self-scoring page and the public results are the ones you use at the field.
- [ ] After five rounds in F3L, or six in F5L, the lowest round is dropped.
- [ ] Is anything missing that you need to run a contest in this class?

"Wrong" gets an issue and is fixed before the release. "Not sure" goes to Mike.

## 4. Release-day texts

The texts are in the [1265 plan](1265-public-results.md#release-day-section-public-texts), section "Release-day section: public texts": `README.md`, `PRODUCT.md`, the site's discipline lists and the help pages. They say that F3L and F5L can be scored.

The site is built from the release tag, so the texts must be **in** the tag. Publishing deploys the site and the server together, so they become true at the same moment.

1. **Agent:** merge `origin/master` into `feature/f3l-f5l`, if `master` has moved. Resolve conflicts, run the full test suite.
2. **Agent:** do the release-day section on the branch `docs/f3l-f5l-1267-release-day`, from `feature/f3l-f5l`. This is the **last** pull request into it.
3. **Agent**, in the same pull request: change the status line of `plan/business-requirements/disciplines/f3l.md` and `f5l.md` to say that the class can be scored; and in `docs/releasing.md`, "Floor history", add the version number to the sentence about schema 8.
4. **Mike:** read the texts. The translations have not been read by a native speaker.

`README.md` and `PRODUCT.md` are visible on GitHub as soon as `feature/f3l-f5l` is on `master`. Merge it on the day you publish.

Announcement, a week before and again on the day. Fill in the date:

```text
On DATE we release F3L and F5L. The service and the Windows app change together, and the Microsoft Store needs up to 3 days to approve the new app. During that time the Windows app from the Store shows "Update required": it cannot sync, publish or sign in. It keeps working offline, and nothing is lost. The web apps work as usual.
```

Text for the release intro. Put it in the release body before you publish:

```text
**This version adds F3L and F5L.** It changes how the Windows app and the service talk to each other: the oldest database version that can sync is now schema 8.

- **Windows app from the Microsoft Store:** version 0.3.0 and older show "Update required" until the Store has approved this version and Windows has installed it, up to 3 days. They keep working offline, and nothing is lost.
- **Windows zip:** this version can sync from now on.
- **Web apps:** nothing to do.
```

## 5. The release

The version is `v0.4.0` below: new features, so a new MINOR after `v0.3.0`. Do the steps in order.

| #    | Who   | What                                                                                                                                                                                                                  | Proof                                                                                     |
| ---- | ----- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| 5.1  | Mike  | Partner Center: no submission is open for the app, and the last one was set to publish **as soon as it is certified**. The new submission copies that setting. If it waits for a click, the gap lasts until you click | Only the published submission is listed, with that setting                                |
| 5.2  | Mike  | Set up the test computer of [section 6](#6-check-the-old-app), before the server changes                                                                                                                              | 0.3.0 has synced once                                                                     |
| 5.3  | Mike  | Merge `feature/f3l-f5l` into `master`                                                                                                                                                                                 | CI on `master` is green                                                                   |
| 5.4  | Mike  | Optional: Actions > Release Windows Package > Run workflow on `master`, version `0.0.0-dryrun`, **upload_to_store not ticked**. It uploads nothing and shows that the package builds                                  | The run is green                                                                          |
| 5.5  | Mike  | Create the release `v0.4.0` on `master` with the intro of section 4. **Do not tick Pre-release.** Publish. **The gap starts here**                                                                                    | The release is public                                                                     |
| 5.6  | Mike  | Check both workflows. `/api/v1/sync/info` must have `"schema_version":8` and `"min_schema_version":8`                                                                                                                 | Deploy: all jobs green. Upload Store draft: green, and the submission is in certification |
| 5.7  | Mike  | Send the announcement of the day                                                                                                                                                                                      | The announcement                                                                          |
| 5.8  | Mike  | Do "Check after the deploy" in [Releasing](../../../docs/releasing.md), and the rows of section 6 for this moment                                                                                                     | Notes and screenshots                                                                     |
| 5.9  | Mike  | Wait for certification. Microsoft sends an email. If Partner Center then shows **Publish now**, choose it at once. **The gap ends when the Store offers 0.4.0**                                                       | The Store page shows the new version                                                      |
| 5.10 | Mike  | Do the last rows of section 6, and tell users that the update is there                                                                                                                                                | Notes                                                                                     |
| 5.11 | Mike  | Read the generated release notes. Check that they name schema 8                                                                                                                                                       | The published notes                                                                       |
| 5.12 | Agent | Write a summary into #1267: the times of 5.5 and 5.9, and the proofs. Mike closes #1267, #1265 and #1258. #1268 stays open while no real file was compared                                                            | The comment                                                                               |

Anyone may read the public address `https://api.rcsoarscore.com/api/v1/sync/info` in a browser. It needs no sign-in and changes nothing.

## 6. Check the old app

This is the second half of the acceptance criterion. Use a computer, a virtual machine or a Windows account where no other Soar Score data matters.

| When       | Do                                                                                        | Expected                                                                                   |
| ---------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| Before 5.5 | Install 0.3.0 (the zip of that release). Sign in, create a small F5J contest, let it sync | The contest is synced                                                                      |
| After 5.6  | Start it again                                                                            | The page "Update required" with a Store link. Screenshot                                   |
| After 5.6  | Continue offline, open the contest and enter a score                                      | It works, and the score is still there after a restart. No sync, no publishing. Screenshot |
| After 5.6  | Start 0.4.0 (the zip of the new release) with the same data                               | The contest and the offline score are there, and they sync                                 |
| After 5.6  | Create an F3L contest and an F5L contest, enter one flight each, let them sync            | Both sync, and are there in the web app                                                    |
| After 5.9  | Install or update the app from the Store and start it                                     | It is 0.4.0, and it syncs                                                                  |

## 7. If something goes wrong

| Problem                                   | What to do                                                                                                                                                                                                                           |
| ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Deploy failed                             | Read the log and re-run the failed job. If the API was not deployed, installed apps are not affected yet                                                                                                                             |
| Upload Store draft failed before "commit" | Nothing was submitted, and the gap is already running. Read the log, then re-run the failed job. If it fails again, upload the package of the run by hand                                                                            |
| The job failed **after** the commit       | Look at the submission in Partner Center first. It may be in certification already. Do not re-run before you know                                                                                                                    |
| Certification failed                      | The gap gets longer. Fix it, publish `v0.4.1`, and tell users the new date                                                                                                                                                           |
| The server is broken after 5.5            | Prefer a fix (`v0.4.1`). "Rollback" in [Releasing](../../../docs/releasing.md) also needs the Neon restore, because the schema changed, and it loses what was synced since the deploy, and 0.4.0 apps cannot sync with an old server |

## Acceptance criteria

| Criterion                                                        | Where                                                 |
| ---------------------------------------------------------------- | ----------------------------------------------------- |
| The release follows the chosen order                             | Times of 5.5 and 5.9 in #1267                         |
| A schema 7 app shows "Update required" and keeps working offline | Section 6, with two screenshots                       |
| The review and comparison results are recorded in the issue      | 1.3, 1.4 and 1.5                                      |
| The new floor is named in the release notes                      | The intro of section 4, and 5.11                      |
| The release steps match the decision                             | This file, and "Floor history" in `docs/releasing.md` |

## Who does what

- **1.3 (FAI volumes): Opus, high reasoning.** It compares legal text.
- **Section 4 (texts and the merge of `master`): Sonnet, low reasoning.** A conflict in code is for Opus.
- **Everything in section 5 except 5.12: Mike.**
