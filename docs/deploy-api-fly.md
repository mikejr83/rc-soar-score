# Deploy the API server to Fly.io

The API runs on Fly.io with PostgreSQL on Neon, as decided in
[ADR 0003](adr/0003-hosting-platform.md). The monthly spend cap is $15. Normal
deploys are made by the Deploy workflow when a GitHub release is published; see
[deploying.md](deploying.md) for the release process, the hosts and the
secrets. This page covers the API specifically, including a manual deploy.

The server migrates the database when it starts, so an empty Neon database is
enough. No secret lives in the repository: `DATABASE_URL` is a Fly secret.

## Environment variables

| Variable                          | Where                 | Value                                                                                                                                                                                                                                                 |
| --------------------------------- | --------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `DATABASE_URL`                    | Fly secret            | Neon **direct** (not pooled) connection string; it ends in `sslmode=require`                                                                                                                                                                          |
| `INVITATION_SECRET`               | Fly secret            | 32+ random characters (`openssl rand -base64 48`); signs invitation links and guest sessions. Set it once: changing it ends every printed QR code and session                                                                                         |
| `TRUSTED_PROXY_SECRET`            | Fly secret            | 32+ random characters; the same value as in Vercel. Lets the site's `/api` proxy tell the server which visitor a request is for (see "Throttling invitation links")                                                                                   |
| `AUTH0_DOMAIN`                    | `fly.toml`            | `login.rcsoarscore.com` (the token issuer; not the `dev-...` tenant name)                                                                                                                                                                             |
| `SELF_SCORING_BASE_URL`           | `fly.toml`            | not set in production, so invitation links point at `https://score.rcsoarscore.com`; only local runs override it                                                                                                                                      |
| `API_AUDIENCE`                    | `fly.toml`            | `https://soar-score.com/server`                                                                                                                                                                                                                       |
| `CORS_ALLOWED_ORIGINS`            | `fly.toml`            | app, score and public site origins                                                                                                                                                                                                                    |
| `PORT`, `LOG_LEVEL`, `LOG_FORMAT` | `fly.toml`            | `8080`, `INFO`, `json`                                                                                                                                                                                                                                |
| `SES_FEEDBACK_TOPIC_ARN`          | Fly secret (optional) | The SNS topic that carries SES bounce and complaint reports (`arn:aws:sns:us-east-2:...`). Without it `POST /webhooks/ses-feedback` answers 503 and bounces are not recorded (see [Bounce and complaint reports](#bounce-and-complaint-reports-790)). |
| `LOG_DB_STATEMENT_DURATIONS`      | Fly secret (optional) | off. `true` logs every database statement's duration while you measure (see [Measuring statement durations](#measuring-statement-durations))                                                                                                          |

The full list is in `apps/soar_score_server/lib/config/server_config.dart`.

## Secrets and configuration catalog

Everything the API process reads, what the value must be, and what happens when
it changes. Only the two Fly secrets are confidential; the `fly.toml` values are
public identifiers and live in the repository.

### Fly secrets

List the names set on the app (values are never shown) and change them with
`fly secrets`. Setting or unsetting a secret restarts the machine.

```sh
fly secrets list --app rc-soar-score-api
fly secrets set NAME='value' --app rc-soar-score-api
```

| Secret              | Required | Value                                                                                                                                                                                                | If it changes                                                                                                                                                                              |
| ------------------- | -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `DATABASE_URL`      | yes      | The Neon **direct** (not pooled) `postgresql://` connection string, with the password and `sslmode=require`. Remove `channel_binding=require` if Neon adds it: the driver rejects unknown parameters | Rotate the Neon role password in Neon, then set the new URL here. The server will not start without a working URL, so check `fly logs` for "Database open and migrated."                   |
| `INVITATION_SECRET` | no       | At least 32 characters, random. The server refuses a shorter one at start                                                                                                                            | Without it, the self-scoring routes answer 409 `invitations_not_available`. Changing it ends every guest session at once, and links already issued can no longer be reproduced (see below) |

Generate `INVITATION_SECRET` once and keep a copy somewhere safe (a password
manager), because the same value must stay in place for as long as printed QR
codes are in use:

```sh
# bash
fly secrets set INVITATION_SECRET="$(openssl rand -base64 48)" --app rc-soar-score-api
```

```powershell
# PowerShell
$bytes = New-Object byte[] 48
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$secret = [Convert]::ToBase64String($bytes)
fly secrets set "INVITATION_SECRET=$secret" --app rc-soar-score-api
```

Invitation links are derived from this secret and the invitation, so the
database holds only a hash of each link. After a change the stored invitations
remain, but the server cannot rebuild their links: the cards and invitation
lists report those pilots as having no usable link instead of serving a wrong
one, and sessions in pilots' browsers stop working. Regenerating links for
them is tracked in #791; until it exists, avoid rotating the secret once
cards are printed. A leaked secret is the one reason to rotate it.

## Contest score gate and 503 `contest_busy`

Director score entry (single and bulk), participant submissions and promotions
of one contest run one after another behind a per-contest gate on PostgreSQL.
A writer waits at most 30 seconds (`lock_timeout`); a bulk entry of up to 100
slots holds the gate while it is checked and stored, so a second writer of the
same contest can wait for all of that. A timeout or deadlock is answered 503
`contest_busy` with `retry-after`, and the request may be repeated as it is.
Clients should allow a request timeout longer than the lock timeout.

## Throttling invitation links

`POST /api/v1/self-scoring/invitations/resolve` (opening a link) is limited
per caller address, with the counts kept in the database (`request_throttles`)
so every machine, burst clone and restart counts together. Two counters, each
a 10 minute window:

| Counter  | Counts                                                                                 | Blocked from                    |
| -------- | -------------------------------------------------------------------------------------- | ------------------------------- |
| Attempts | every request, before its body is read: valid links, wrong ones and malformed bodies   | the 301st attempt in the window |
| Failures | requests that did not open a link: unknown or expired link, malformed or non-JSON body | the 20th failure in the window  |

A blocked address gets 429 `rate_limited` with `Retry-After` until its window
ends; every link that does not open is still the same 404 `invalid_invitation`.
The limits leave room for a venue: 100 pilots on one Wi-Fi network opening
their card two or three times each is about 300 attempts, and an expired card
scanned a few times is a few failures. IPv6 callers are counted by /64, and
the database holds only a keyed hash of the address (never the address),
deleted when its window is over. If the database fails, each machine counts in
memory instead and logs a warning, so pilots at the field are not refused
because of it.

Which address is counted:

- **Direct** (the self-scoring app calling `api.rcsoarscore.com`): the address
  Fly's proxy saw (`Fly-Client-IP`), which a caller cannot set.
- **Through the public site's `/api` proxy** (Vercel): Fly sees Vercel, so the
  proxy (`apps/soar_score_web/src/proxy.ts`) sends the visitor's address
  (from Vercel's `x-vercel-forwarded-for`) in `X-Soar-Client-Ip` with
  `X-Soar-Proxy-Secret`. The server believes that address only when the
  secret equals `TRUSTED_PROXY_SECRET`; otherwise it counts the Fly address.
  Without `TRUSTED_PROXY_SECRET` set on Fly, every request through the proxy
  counts as Vercel's address, so set it on both sides:

  ```sh
  secret="$(openssl rand -base64 48)"
  fly secrets set TRUSTED_PROXY_SECRET="$secret" --app rc-soar-score-api
  # and in Vercel: TRUSTED_PROXY_SECRET (Production), the same value
  ```

To check it after a deploy, send junk links from one network: the answer is
404 `invalid_invitation` until the 20th failure, then 429 `rate_limited` with
`Retry-After`, while another network still gets 404. Do it on both paths. The
site proxy strips one `/api` before forwarding, and the server mounts the route
under `/api/v1`, so the site URL has `/api` twice:

- direct: `POST https://api.rcsoarscore.com/api/v1/self-scoring/invitations/resolve`
- via the site: `POST https://rcsoarscore.com/api/api/v1/self-scoring/invitations/resolve`

with the body `{"credential": "nope"}`.

Changing the limits is a code change (`InvitationThrottle`).

To check that it is in effect, post any junk link; the answer is 404
`invalid_invitation`, not 409 `invitations_not_available`:

```sh
curl -s -X POST https://api.rcsoarscore.com/api/v1/self-scoring/invitations/resolve \
  -H 'content-type: application/json' -d '{"credential":"x"}'
```

Local runs use a fixed development secret from `.vscode/launch.json`, which is
public in this repository: never set it on the deployed app.

### Settings in `fly.toml`

| Variable                | Value                                                                                                                                                                                                                 |
| ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `AUTH0_DOMAIN`          | `login.rcsoarscore.com`, the custom domain that issues the tokens, with no scheme or path. Required                                                                                                                   |
| `API_AUDIENCE`          | `https://soar-score.com/server`, the API identifier tokens must be issued for. Required                                                                                                                               |
| `CORS_ALLOWED_ORIGINS`  | Exact browser origins, comma separated, no trailing slash: the app, score and public site origins. The score origin must be here for the guest session cookie to be sent                                              |
| `SELF_SCORING_BASE_URL` | Optional. The `https://` origin invitation links point at, no path. Defaults to `https://score.rcsoarscore.com`                                                                                                       |
| `MIN_CLIENT_VERSION`    | Optional, `major.minor.patch`. The oldest app release allowed to use the API; an older native app is told to update (`426 client_too_old`). Set it only once the Store version is live ([releasing.md](releasing.md)) |
| `LATEST_CLIENT_VERSION` | Optional, `major.minor.patch`. The newest app release; a compatible native app then offers the update                                                                                                                 |
| `PORT`                  | `8080`, matching `internal_port`                                                                                                                                                                                      |
| `LOG_LEVEL`             | `INFO`; any `package:logging` level name                                                                                                                                                                              |
| `LOG_FORMAT`            | `json` (or `text` for reading logs locally)                                                                                                                                                                           |

The `POSTGRES_*` variables are the alternative to `DATABASE_URL` for local
databases and are not used on Fly.

### Measuring statement durations

To see what each database statement really costs from the Fly machine to Neon,
turn on the opt-in log. It is off unless you set the variable, and logging is
the only thing it changes.

```sh
fly secrets set LOG_DB_STATEMENT_DURATIONS=true -a rc-soar-score-api    # on (restarts the machine)
fly secrets unset LOG_DB_STATEMENT_DURATIONS -a rc-soar-score-api       # off again
```

(A secret is only the easy way to set a variable without a deploy; the value is
not confidential.)

Then read the lines with `fly logs -a rc-soar-score-api`. Each statement is one
line from the `db.statements` logger at INFO (so `LOG_LEVEL` must be `INFO` or
lower):

```
select 11.8ms args=2 SELECT "t"."id" AS "t.id", ... FROM "contests" "t" WHERE "t"."id" = $1 ...
```

Only the SQL text (cut at 200 characters, quoted literals blanked) and the
number of arguments are logged. Argument values, which can hold invitation
links, names and e-mail addresses, are never logged. The time is per statement
and can include waiting behind another statement on the single connection; time a
transaction waits to start is not measured. Remove the variable when done:
every statement adds a log line, which is noisy and costs a little CPU.

### Not read by the API

The deploy credentials (`FLY_API_TOKEN`, the Vercel and Cloudflare tokens) are
GitHub `Production` environment secrets used by the Deploy workflow, not by the
running server; they are listed in [deploying.md](deploying.md). Auth0 needs no
client secret anywhere.

## One-time setup

Check current prices on the Fly.io and Neon pricing pages first.

1. **Neon:** create a project in a region near Fly's `iad` (AWS us-east-1) with a
   database named `rc_soar_score`. Copy the direct connection string.
2. **Fly.io:** install `flyctl`, run `fly auth login`, add a card, and set a
   $15/month spending alert in the billing page.
3. From the repository root: `fly apps create rc-soar-score-api`
4. `fly secrets set DATABASE_URL='<neon url>' --app rc-soar-score-api`
5. Deploy (below).
6. **Domain:** `fly certs add api.rcsoarscore.com --app rc-soar-score-api`, then in
   Cloudflare add a CNAME `api` -> `rc-soar-score-api.fly.dev` with the proxy
   off (grey cloud). `fly certs show api.rcsoarscore.com` reports when the
   certificate is issued.

## Deploy

A published GitHub release deploys the API through
`.github/workflows/deploy.yml`. Fly builds the image from
`apps/soar_score_server/Dockerfile` on its remote builder (there is no image in
GitHub Container Registry) and updates the app's machines (one always-on
machine plus the stopped burst machines, see "Machines and bursts"). To deploy
by hand, from a checkout of the tag:

```sh
fly deploy --remote-only --ha=false \
  --config apps/soar_score_server/fly.toml \
  --dockerfile apps/soar_score_server/Dockerfile
```

Then check it:

```sh
fly logs --app rc-soar-score-api      # look for "Database open and migrated."
scripts/hosted-smoke.sh https://api.rcsoarscore.com          # bash
./scripts/hosted-smoke.ps1 -BaseUrl https://api.rcsoarscore.com  # PowerShell
```

### Hosted writes made before the sequence fix

A write the service makes itself (a pilot's submitted score, or any other
hosted API write) joins the contest's sync log as `Accepted` with the next
sequence. Rows written by an earlier version stay `Pending` with no sequence,
and installations never pull them; redeploying does not repair them. Have the
pilot resubmit, or delete the stuck entry and enter it again. There is no
backfill.

## Machines and bursts

The app runs one always-on machine (`shared-cpu-1x`, 512 MB, iad) and two more
of the same size that sit stopped until they are needed. `fly.toml` sets
`min_machines_running = 1`, `auto_start_machines = true`,
`auto_stop_machines = "stop"` and a concurrency soft limit of 10 requests (hard
limit 25). Fly's proxy starts a stopped machine when the running ones pass the
soft limit and stops it again when load falls, so no schedule is needed for a
contest weekend. A start takes a few seconds, which the always-on machine
covers. A stopped machine costs only its small root disk; a running one is
billed by the second.

Creating machines is an account change, so it is done by hand, once, after the
first deploy with this configuration:

```sh
fly machine list --app rc-soar-score-api          # note the existing machine id
fly machine clone <machine-id> --app rc-soar-score-api
fly machine clone <machine-id> --app rc-soar-score-api
fly machine stop <new-machine-id> --app rc-soar-score-api   # for each clone
```

(`fly machine clone` starts the new machine; stop each clone so it only runs
when Fly wakes it.) Clones inherit the image, size and settings, and a later
deploy updates them with the first machine. `--ha=false` only stops a first
deploy from creating spare machines; it does not remove existing ones. To
remove a burst machine: `fly machine destroy <machine-id> --force`.

Things to know:

- Every machine opens its own database connection to Neon, and the
  per-contest advisory lock keeps simultaneous writes safe across machines.
- Extra machines add CPU, not database speed: they share one Neon database
  and each runs statements one at a time. Region and batching still matter
  most (issue #846, epic #838).
- An in-memory cache, if added later, would be per machine.
- Neon's free plan suspends the database after 5 minutes idle; the first
  request after that waits for it to wake. Before a contest, load any API
  page a few minutes ahead.

## Request limits

The API refuses work a caller should not need, so one account or one bad
client cannot use up the 512 MB machine. The limits live in
`packages/soar_score_api_handlers/lib/middleware/request_limits.dart`.

| Limit                            | Value                           | Answer                                |
| -------------------------------- | ------------------------------- | ------------------------------------- |
| JSON body, most routes           | 1 MiB                           | 413 `payload_too_large`               |
| `POST /sync/exchange` body       | 16 MiB                          | 413 `payload_too_large`               |
| `POST /sync/first-upload` body   | 16 MiB                          | 413 `payload_too_large`               |
| Mutations in one of these        | 10,000                          | 400                                   |
| Entries in one bulk score save   | 100                             | 400                                   |
| Draws and redraws (previews too) | 20 per minute per account       | 429 `rate_limited` with `retry-after` |
| Results recalculation            | 10 per minute per account       | 429 `rate_limited` with `retry-after` |
| Pilot group and overall results  | 60 per minute per guest session | 429 `rate_limited` with `retry-after` |

The native app cuts its pending changes into exchanges that fit both sync
limits (the body is measured in bytes, request envelope included), stores each
exchange's results before sending the next, and leaves a change that depends on
a refused one queued. A single change too large to ever fit is marked rejected
with `payload_too_large` and stays in the outbox with that reason. The first
upload of a contest may span several exchanges: each says `first_upload`, the
creating exchange opens the upload on the contest's activation, and a final
empty exchange saying `finish` closes it. The contest's history is exempt from
the lock and completed rules only while the upload is open, and only for
changes made no later than the activation (plus 10 minutes of clock
difference), so an interrupted upload can be finished later. The contest's own
creation stays pending on the client until the finish is sent, so an
interrupted upload resumes.

A body is refused from its declared length, or as soon as the bytes read pass
the limit, before anything is decoded or parsed. Rate counts are in memory per
machine, so a restart or another machine starts a fresh count. Fly's proxy
sets no body limit of its own; the Next.js `/api` rewrite on the public site
has its own cap, so check it before sending the largest sync uploads through
that path.

## Public read cache policy

The `/public` reads are the only API responses meant to be cached (#906):

| Response                                                     | `Cache-Control`      |
| ------------------------------------------------------------ | -------------------- |
| `GET /public/publications` and `/public/publications/{id}`   | `public, max-age=30` |
| Any `/public` error (404 unknown, 403 `contest_not_visible`) | `no-store`           |
| `/api/v1/*` (signed-in data)                                 | `no-store`           |

For the next API read, a new publication, a delisting, or a change to hidden
results shows within **30 seconds** and no later. A results page that is
already open does not read again until it is reloaded or another contest is
opened (`ContestProvider` fetches once per contest id), so an open page can
keep showing what it loaded until the reader refreshes. The site's Refresh
button bypasses the browser cache for the listing. Errors are never cached, so
a contest that becomes visible shows at once.

The Next.js `/api` rewrite on the public site passes these headers through
unchanged (`proxy-config.test.ts` runs the real Next.js server against a stub
upstream and checks status, headers and body). Vercel's CDN ignores `max-age` and only caches on `s-maxage`, so the
browser is the only cache between a reader and the API.

An unknown id (404) and an id that exists but is not shown (403
`contest_not_visible`) are deliberately different answers (#463); the 403
body carries nothing about the contest.

## Rollback

```sh
fly releases --app rc-soar-score-api
fly deploy --remote-only --ha=false \
  --config apps/soar_score_server/fly.toml \
  --dockerfile apps/soar_score_server/Dockerfile   # from a checkout of the earlier tag
```

Or run the Deploy workflow by hand (Actions > Deploy > Run workflow) with the
earlier tag.

The server migrates its database on start with numbered, data-preserving
upgrade steps, and upgrades are not rolled back. A rollback across a release
that raised the schema version therefore needs a Neon restore (point-in-time
history) as well, and the earlier server only accepts clients of its own
schema version. Check the release's schema version first.

## Backups and restore

The database is on Neon's free plan, which takes no scheduled backups that we
can download. What it gives us is a history window: Neon keeps recent changes
for **6 hours** (capped at 1 GB of changes) and can restore the database to any
moment inside it. Anything older cannot be recovered from Neon. Check Neon's
[history window page](https://neon.com/docs/introduction/history-window) for
the current figure, as it has changed before.

**Restore inside the window.** In the Neon console open Branches, then Restore,
and pick the time. Time Travel Assist runs queries at that time first, to
confirm it is the right moment. Restoring replaces the branch's data and
`DATABASE_URL` stays the same. For a rollback across a schema upgrade, restore
first and then deploy the earlier tag (see [Rollback](#rollback)).

**Manual backups (our option beyond 6 hours).** Dump with the direct
connection string, and keep the file somewhere safe:

```sh
pg_dump --format=custom --no-owner "$DATABASE_URL" -f rcss-$(date +%F).dump
```

Take one before any release that raises the schema version, and before a
contest whose results matter. To restore, create a new empty Neon database, run
`pg_restore --no-owner -d "<new url>" rcss-<date>.dump`, then
`fly secrets set DATABASE_URL='<new url>' --app rc-soar-score-api`.

**Restore drill.** Not yet done; it is tracked in #1093. Record the date here
when it has been run.

**Accepted limit.** A loss older than 6 hours with no manual dump cannot be
recovered. Mike accepted this while the project stays on the free plan (#846,
2026-11-30). Neon's Launch plan has a 7-day window; revisit it when real
contest data matters.

## Moving to another host

Take a `pg_dump` of the Neon database (see [Backups and restore](#backups-and-restore)), restore it on the new PostgreSQL, set
`DATABASE_URL` on the new host, run the same image there, and point the `api`
DNS record at it.

## Public support form (#220)

`POST /public/support` sends the public support form through Amazon SES (Ohio,
`us-east-2`, SES v2 API). It answers 503 `support_unavailable` until every
setting below is valid. Disabling it never stops the rest of the API.

| Variable                                     | Behaviour                                                                                                                                                                                                       |
| -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `MAIL_DELIVERY_MODE`                         | On `rc-soar-score-api`, only `live` enables delivery. Elsewhere unset or `redirect` selects redirect (mail goes only to `test@rcsoarscore.com`, subject prefixed `[TEST] `); any other value disables delivery. |
| `SES_ACCESS_KEY_ID`, `SES_SECRET_ACCESS_KEY` | A dedicated IAM key pair scoped to `ses:SendEmail` on the verified `rcsoarscore.com` identity, `FromAddress` `notifications@rcsoarscore.com`. Production uses its own pair, installed with `fly secrets set`.   |
| `TURNSTILE_SECRET_KEY`                       | Server-only Turnstile secret for the widget. Cloudflare's published dummy secrets are refused in live mode.                                                                                                     |
| `SUPPORT_ALLOWED_HOSTNAMES`                  | Comma-separated exact hostnames the widget may report, without scheme or port (for example `localhost` locally, the public site host in production).                                                            |
| `SUPPORT_THROTTLE_SECRET`                    | At least 32 characters; keys the shared per-caller attempt count (5 attempts per 10 minutes).                                                                                                                   |

Invitation emails (`POST /api/v1/contests/{id}/invitations/email`, #790) use
only the first two variables, the delivery mode and the SES key pair, so they
work as soon as those are valid, with or without the support settings. They are
sent from `notifications@rcsoarscore.com` with no Reply-To. In redirect mode
every invitation email goes to `test@rcsoarscore.com` with a `[TEST]` subject.
A director may start at most 300 new invitation emails per contest per hour (a counter in the service database, shared by every instance; retries of a request id are not counted); past it a pilot comes back `limited` and nothing is sent. Without valid mail settings the route answers 409 `email_not_available` and the
server logs "Invitation email disabled" at startup. Outcomes are stored per
invitation (no address, text or link); a bounce or complaint reported by SES is
recorded later (see [Bounce and complaint reports](#bounce-and-complaint-reports-790)),
so `accepted` never means delivered.

The public site needs the matching Turnstile site key, `NEXT_PUBLIC_TURNSTILE_SITE_KEY`,
in its Vercel production environment before the production build (see
[deploying.md](deploying.md), "Environment variables on each host"). The site key is
public and is not stored in this API's secrets.

Live mail goes to `support@rcsoarscore.com` with Reply-To set to the submitter.
Attempts are counted in the database before the body is read, so every machine
shares one limit. Support content is not stored.

Production IAM for the sender must allow `ses:SendEmail` only for the
`notifications@rcsoarscore.com` From address and the `support@rcsoarscore.com`
recipient, as described in the setup plan for #220. Rotate the key pair by
installing and testing a replacement before retiring the old one.

## Bounce and complaint reports (#790)

SES tells an SNS topic when a message bounced or the recipient complained. SNS
posts the report to `POST /webhooks/ses-feedback`, which marks the invitation
email `bounced` or `complained`. The contest app then shows the pilot as not
emailed, and the director copies the link or prints the QR code. The link
itself never changes. The endpoint is anonymous because SNS sends no
credentials, so it accepts only messages with a valid SNS signature from the
configured topic (the signing certificate is fetched only from
`sns.<region>.amazonaws.com`). Anything else answers 400 or 403 and changes
nothing; a report about mail that is not an invitation (a support message, a
delivery event) answers 200 and changes nothing.

The mail the identity already forwards to `operations@rcsoarscore.com` stays on
as the operator's copy. The endpoint adds the automatic update beside it; it
does not replace it. Reports are recorded even if sending is switched off.

### One-time AWS setup (Ohio, `us-east-2`)

1. **Create the topic.** SNS > Topics > Create topic > Standard, name
   `rcsoarscore-ses-feedback`. Under Access policy add a statement that lets SES
   publish, with your account id in place of `123456789012`:

   ```json
   {
     "Sid": "AllowSesPublish",
     "Effect": "Allow",
     "Principal": { "Service": "ses.amazonaws.com" },
     "Action": "sns:Publish",
     "Resource": "arn:aws:sns:us-east-2:123456789012:rcsoarscore-ses-feedback",
     "Condition": { "StringEquals": { "AWS:SourceAccount": "123456789012" } }
   }
   ```

   Optionally set the topic's `SignatureVersion` attribute to `2` (SHA-256); the
   server accepts both versions.

2. **Point SES at it.** SES > Configuration > Identities > `rcsoarscore.com` >
   Notifications > Feedback notifications > Edit. Choose the topic for **Bounce
   feedback** and **Complaint feedback**. Leave "Include original email headers"
   off, and leave email feedback forwarding to `operations@` on.
3. **Tell the server the topic.**
   `fly secrets set SES_FEEDBACK_TOPIC_ARN='arn:aws:sns:us-east-2:123456789012:rcsoarscore-ses-feedback' --app rc-soar-score-api`
   (restarts the machine). A malformed ARN stops the server at start.
4. **Subscribe the endpoint.** SNS > the topic > Create subscription > Protocol
   HTTPS, endpoint `https://api.rcsoarscore.com/webhooks/ses-feedback`. The
   server confirms the subscription itself; refresh until the status is
   Confirmed. If it stays Pending, check `fly logs` for "Feedback subscription".
   Do step 3 first: the server must already know the topic.
5. **Try it.** In the contest app, add a pilot with the address
   `bounce@simulator.amazonses.com` to a contest in production, send
   invitations, and within a minute the pilot shows as not emailed.
   `complaint@simulator.amazonses.com` does the same for a complaint. These
   simulator addresses do not count against the SES bounce rate. Run this
   against production (live mode); in redirect mode the mail goes to `test@`
   and never reaches the simulator.

The IAM key the server uses to send needs no new permission: SNS calls the
endpoint, and the server calls nothing but the public SNS certificate address.

### Operating notes

- The log has one line per recorded report ("An invitation email was reported
  as bounce") and one per subscription event. Message ids, addresses, headers
  and links are never logged.
- The endpoint answers 503 when it should be asked again: the SNS signing
  certificate could not be fetched, a subscription confirmation request failed,
  or a report arrived while an invitation email was still being sent (SES can
  report before the send's own answer is stored). SNS retries a 5xx delivery
  (its default HTTP policy makes a few attempts over about a minute; raise it
  with a topic delivery policy if reports are ever lost during a long outage).
  A 403 or 400 is never retried, and is only given to messages that are not
  genuine. A repeated report is harmless.
- A bounce marks the email, whatever its type; `bounce_type` (`permanent`,
  `transient` or `undetermined`) is kept on the stored entry.
- The message id is looked up by scanning the invitations' delivery outcomes
  once per report. Reports are rare, so there is no index; if bounces ever
  arrive in volume, add one.
- Reports about mail the server did not send as an invitation email are
  acknowledged and ignored.
