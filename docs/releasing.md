# Releasing

How a release is cut, so someone other than the author can do it. What a
release deploys, the secrets and the hosts are in [Deploying](deploying.md);
this page is the checklist around it.

## Versions and tags

- One version for everything (API, web apps, public site, Windows app). The
  Git **tag is the only source of truth**: `vMAJOR.MINOR.PATCH`, with an
  optional pre-release suffix `-alpha.N`, `-beta.N` or `-rc.N` (for example
  `v0.1.0-alpha.6`, `v0.2.0`). The Deploy workflow refuses any other tag before
  it changes anything. The `version:` fields in the pubspecs and
  `package.json` stay at `0.1.0` and are not bumped; the Windows build takes its
  version from the tag.
- Before 1.0: alpha releases count up (`-alpha.N`); a new `MINOR` marks a
  milestone such as the first public beta. From 1.0: `MAJOR` for a breaking
  change of the API or of a stored/exported file format, `MINOR` for new
  features, `PATCH` for fixes only.
- Every published release deploys, pre-releases included, because the server
  and the clients ship together. Tick **Pre-release** for alpha, beta and rc.
- **Database schema.** A schema version is frozen when a release ships it
  (version 2 shipped in 0.1.0-alpha.7). Any later schema change gets the next
  version number, a transactional upgrade step that keeps existing data, frozen
  snapshots and migration tests on SQLite and PostgreSQL; a shipped version's
  upgrade step and snapshots are never edited. Nobody resets a database to
  take an upgrade. The server migrates on start, and sync's supported schema
  range (`min_schema_version` / `max_schema_version`) decides whether an older
  app can still sync: the server accepts every schema from
  `SyncProtocol.minSchemaVersion` up to its own (see "Sync compatibility"
  below), so deploy the server first and clients follow. The release notes
  name the new schema version. A
  release that changes the schema is at least a `MINOR` from 1.0 on. The
  checklist for the change itself is in `packages/soar_score_data/AGENTS.md`.

- **Native app lag.** The web apps update the moment a release deploys; the
  Windows app reaches users only after Store certification (up to 3 days).
  The app checks `GET /api/v1/sync/info` at startup (no sign-in needed) and
  shows an "Update required" page with a Store link when the service no longer
  supports it: its sync protocol or schema is outside the accepted range, or
  its version is below `MIN_CLIENT_VERSION`. It then still works offline but
  cannot sync, publish or sign in. Every request from the app carries
  `X-Client-Version`, and any `/api/v1` route answers `426 client_too_old`
  below the minimum. Rules of thumb:
  - Keep API changes additive where you can; an old app then keeps working
    during the lag and nothing needs setting.
  - For a breaking change, follow the order in "Sync compatibility" below:
    certified Store build held back, then the server with the raised minimum,
    then release the Store build at once. Setting `MIN_CLIENT_VERSION` (for
    example `0.3.0`) has the same effect as raising the floor: do it only as
    that second step, or every Windows user sees "Update required" until the
    Store version is live. A schema bump is breaking in this sense only when
    it raises `SyncProtocol.minSchemaVersion`; any other bump leaves older
    apps syncing.
  - `LATEST_CLIENT_VERSION` (optional) makes a compatible app offer the update
    ("Update available", dismissible). Set it when the Store version is live.
  - Neither setting is needed by the web apps, which never send the header.
  - The Store link comes from the `STORE_PRODUCT_ID` repository variable,
    baked in by the Windows build (`--dart-define`).

## Sync compatibility

The service accepts a client whose schema version is between
`SyncProtocol.minSchemaVersion` (the floor, `packages/soar_score_core/lib/sync/sync_protocol.dart`)
and the server's own. Below the floor the app is told to update (426
`schema_too_old`); above the server's schema it is told to wait (409). Bumping
the schema alone therefore locks nobody out. Only a change to what is synced
does.

- **Additive change** (a new optional field, a new row of system data, a new
  enum value an older app never receives or ignores): leave the floor alone.
  Keep it additive: an older app may omit the new field in a push and the
  acceptor must default it, and it must ignore what it does not know on pull.
- **Breaking change** (a required field older apps do not send, a changed rule
  or meaning, a new enum value or entity type they would reject): the server
  goes out before the native app, because the Store lags, so order the steps to
  keep the gap short. A server refuses a newer app (409 "try again after the
  service is updated") until the server is updated, and refuses an older one
  below the floor (426), so neither build may reach users first:
  1. Get the Store build certified but **not released** to users.
  2. Deploy the server with `SyncProtocol.minSchemaVersion` raised to the schema
     that introduces the change.
  3. Release the Store build straight away.
     Apps below the floor see "Update required" between steps 2 and 3 and keep
     working offline. Name the new floor in the release notes.

  **What today's tooling does not do:** the Upload Store draft job submits
  for certification, and Partner Center then publishes by the mode inherited
  from the last submission, so a certified build may reach users without a
  manual release (see "Store submission" below; check the mode in Partner
  Center before a breaking release). The Deploy workflow starts on the same
  release event as the Store submission, so the server cannot wait for
  certification either: publishing the release deploys the raised floor at
  once. Until that is changed, a breaking release locks out installed apps for
  the certification time (up to 3 days).

- **Guard.** `packages/soar_score_core/test/sync/sync_payload_contract_test.dart`
  fingerprints the files that define synced payloads. When it fails, decide
  which of the two kinds of change you made, raise the floor if it is
  breaking, and refresh the fingerprint with
  `UPDATE_SYNC_CONTRACT=1 dart test test/sync/sync_payload_contract_test.dart`
  (in `packages/soar_score_core`). A fingerprint refresh is a review decision,
  not a formality.
- `MIN_CLIENT_VERSION` stays the operator's override for forcing an update
  without any payload change.

Floor history: schema 6 (v0.2.0) added review requests, so the floor was 6;
schema 7 (v0.2.1) changed nothing that is synced. Schema 8 added the discipline
type `F5L`, which older apps cannot read, so the floor was 8. The first release
with schema 8 is a breaking release. It does not follow the order above: it
accepts the gap and announces it, as described in
[its runbook](../plan/implementation/f3l-f5l/1267-breaking-release.md). Schema 9
(F3K) changes no table, but older apps cannot score an F3K contest, so the floor
is 9. The first release with schema 9 is also a breaking release.

## Cutting a release

1. **Check master.** CI is green on the latest commit. Look at the merged PRs
   since the last release for schema changes (a higher `currentSchemaVersion`
   in `packages/soar_score_data/lib/database.dart`; deploy the server first),
   new secrets or settings, and anything else that needs a manual step. Do
   the manual steps they need first (for
   example a new secret in the `Production` environment).
2. **Do not rotate `INVITATION_SECRET`.** Changing it invalidates every
   printed QR code and guest session.
3. **Create the release** in GitHub: Releases > Draft a new release, new tag
   (`vX.Y.Z[-alpha.N]`) on `master`, Pre-release ticked if it is one. Write a
   short intro if you want one (leave the body otherwise empty) and **Publish**.
4. **Publishing starts three workflows**, nothing else is manual:
   - **Deploy** checks the tag, deploys the API to Fly (and smoke-tests it),
     then the public site and both web apps ([Deploying](deploying.md)).
   - **Release Windows Package** builds the Windows zip and attaches it to the
     release a few minutes later.
   - **Release notes** writes the release notes (below).
5. **Watch Actions** until all three are green, and wait for the zip to appear
   on the release before announcing it.
6. **Check after the deploy** (from your own machine; the cloud environment
   cannot reach the API):
   - `fly logs -a rc-soar-score-api` shows `Database open and migrated.`
   - `scripts/hosted-smoke.sh` passes (the Deploy workflow already ran it).
   - `https://score.rcsoarscore.com/invitations/x` shows the invalid-link page.
   - Install the zip and confirm sign-in and a sync reach `api.rcsoarscore.com`.
7. Read the release notes, edit anything wrong in the GitHub UI, then announce.

## Release notes

The **Release notes** workflow (`.github/workflows/release-notes.yml`,
`scripts/generate_release_notes.py`) runs when a release is published. It
lists the pull requests merged since the previous release (GitHub's generated
notes, grouped by [`.github/release.yml`](../.github/release.yml)), sends their
titles, labels and descriptions to Claude, and writes a tester-friendly summary
into the release body: what's new, new features, fixes, and a "Before you
update" section.

- The text is placed between `<!-- release-notes:start -->` and
  `<!-- release-notes:end -->`. The notes are inserted above GitHub's "What's Changed" list and below any text you typed ahead of it. A re-run replaces only the marked block.
  Edit the result freely in the GitHub UI afterwards; do not remove the markers
  if you want a re-run to replace only the generated part.
- It needs the `ANTHROPIC_API_KEY` secret in the `Production` environment
  (Settings > Environments > Production). Set `RELEASE_NOTES_MODEL` in the
  workflow to change the model.
- If the model call fails, GitHub's plain generated notes are used, so the
  release is never empty. The workflow is separate from Deploy, so a failure
  here never blocks a deploy.
- Good PR titles and descriptions make good notes. The model is told not to
  invent features, but read the result before announcing.
- **Preview or re-run:** Actions > Release notes > Run workflow with an
  existing tag. A manual run only prints the notes in the job log; to replace
  the notes on the release, edit them by hand or run
  `scripts/generate_release_notes.py <tag>` locally with `GH_TOKEN` and
  `ANTHROPIC_API_KEY` set.

## Rollback

1. Actions > Deploy > Run workflow, enter the **earlier tag**, choose the
   targets. What runs is what that tag held. (The Windows zip of the bad
   release stays attached; mark the release as superseded in its notes.)
2. **Database.** Rolling back does not undo schema changes. If the bad release
   changed the schema, also restore Neon to a point before the deploy
   (point-in-time restore); see [deploy-api-fly.md](deploy-api-fly.md#rollback).
   Check the release's schema changes first.
3. Record what happened in the issue that tracks the problem.

## Hotfix

For a fix that cannot wait for what is on `master`:

1. Branch `hotfix/vX.Y.Z` from the **release tag** that is live.
2. Make only the fix, with a test, and open a PR into the hotfix branch.
   CI runs on pushes to `hotfix/**` and on PRs into it, like on `master`.
3. When the checks pass and the PR is merged, publish a release with the next patch tag
   (`vX.Y.(Z+1)`), **target the hotfix branch**. Deploy runs from that tag.
4. Merge the same fix into `master` (cherry-pick or merge the branch) so the
   next release has it. Delete the hotfix branch afterwards.

For alpha releases there is no hotfix branch: fix on `master` and publish the
next `-alpha.N`.

## Windows distribution

The Windows app ships as a zip attached to the release. Installer and signing choices are in #221.

The same workflow run also builds the Microsoft Store package (#225) and keeps it as the workflow artifact `soar-score-contest-store-<version>`. It is unsigned, so it cannot be installed by double-clicking; the Store signs it.

### Store submission

Publishing a **full release** (Pre-release not ticked) also runs the **Upload Store draft** job, which uploads that package to Partner Center, sets a short AI-written "What's new" (`scripts/store_whats_new.py`, same API key as the release notes) and **submits it for certification**. `msstore publish --noCommit` cannot be used: it uploads the zip but Partner Center attaches the package only on commit, so the draft never showed it (v0.2.0, v0.2.1). Check the submission in Partner Center afterwards. Pre-releases are not uploaded; take their package from the run and upload it by hand if you ever need to.

- **The first publication is by hand.** `msstore` can only update an app that is already published and live in the Store, so the app's first submission is created, submitted and certified in Partner Center. That is done for RC Soar Score; this job handles every release after it.
- **Free apps only.** Microsoft supports updating through the CLI for free products only. If the app ever becomes paid, this job needs revisiting.
- The job runs in the `Production` environment and needs these, set up once:
  - Secret: `AZURE_AD_APPLICATION_SECRET`.
  - Variables: `AZURE_AD_TENANT_ID`, `AZURE_AD_APPLICATION_CLIENT_ID`, `SELLER_ID`, and `STORE_PRODUCT_ID` (the Store ID on the app's product identity page in Partner Center).
  - The tenant ID, client ID and secret come from an app registration in Microsoft Entra ID that has been added under Partner Center > Account settings > User management > Microsoft Entra applications with the **Manager** role. The secret expires; set a reminder to renew it.
- **Running the upload by hand.** Actions > Release Windows Package > Run workflow, enter the real version (for example `0.2.1`) and tick **upload_to_store**. It builds a fresh package and submits it the same way. It builds the code at tag `v<version>` and uses that release's notes, so the release must exist. **It submits for certification, and may publish automatically** depending on the publish mode inherited from the last submission. The job reads the submission back and fails unless the package is listed.
- `msstore publish` deletes any submission that is still open for the app and starts a new one from the last published submission, so finish or submit a draft before publishing the next release. Changes staged in the discarded draft are lost.
- **Pricing stop.** If the Store returns a price of `Base`, an empty price ID or no pricing, `msstore publish` stops rather than risk resetting the app's pricing. For a free app, add `--priceId Free` to the `msstore publish` line in `release-windows.yml`.
- To retry a failed upload, re-run the failed job from the workflow run. For a pre-release, or when the job did not run, upload the package by hand.

#### The Store client secret expires after 365 days

`AZURE_AD_APPLICATION_SECRET` was created in December 2026 with a 365-day life, so it stops working in **December 2027**. The exact date is on the app registration's Certificates & secrets page in Entra. Put a reminder in your calendar a few weeks before it.

When it has expired, the **Upload Store draft** job fails at the sign-in step (the error mentions an expired or invalid client secret; Microsoft's code for it is `AADSTS7000222`). The zip and the package artifact are not affected. Renew it:

1. Sign in at [entra.microsoft.com](https://entra.microsoft.com) with your `rcsoarscore.onmicrosoft.com` account. The Gmail account does not work there.
2. Go to Entra ID > App registrations > All applications, and open the app that was added to Partner Center for Store uploads.
3. Open Certificates & secrets > Client secrets > New client secret. Set 365 days and add a description with the year, for example `GitHub Store upload 2027`.
4. Copy the **Value** immediately; it is shown only once. The ID column is not the secret.
5. In GitHub, go to the repository's Settings > Environments > Production, edit the secret `AZURE_AD_APPLICATION_SECRET` and paste the new value.
6. Delete the old secret from the Entra page, then re-run the failed job or wait for the next full release.

The tenant ID, client ID and seller ID do not change when the secret is renewed. If the app registration itself was deleted, add a new one in Partner Center (Account settings > User management > Microsoft Entra applications) with the **Manager** role and update all three variables.

### Store package version

The Store requires a first part above 0, a fourth part of 0, and a higher version for every submission. The Windows workflow therefore computes `(major + 1).minor.<run number>.0`: tag `v0.1.0-alpha.9` built by run 57 is `1.1.57.0`. The patch number and pre-release suffix are dropped, and the version shown inside the app is unchanged.

- Pass it as `dart run msix:create --version <version>`. Without it a local package is versioned from `pubspec.yaml`, which the Store rejects below 1.0.0.
- A later build of an older minor version gets a lower package version than a newer minor, so the Store will not deliver it over one.
- Renaming the workflow file, or recreating the workflow, restarts its run number; changing its display name does not. Do not restart it after the first Store submission without changing this rule.
