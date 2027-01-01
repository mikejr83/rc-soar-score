# Server Agent Guide

Thin executable that wires dependencies, starts the shelf_io server, and exposes the API.

## Structure

- `lib/main.dart` — entry point; parse flags, wire, call `shelf_io.serve`
- `lib/server.dart` — startup, dependency injection, port binding
- `lib/auth/` — Auth0 token verification (JWKS) and the `/userinfo` profile source
- `tool/e2e_server.dart` — test-only server for the web E2E tests: SQLite, demo data, **no token checks**. Never deploy it. With `--profile server` it also has a pilot account (Penny Pilot, verified email): a request with `Authorization: Bearer e2e-pilot` acts as it, any other as the director, and `POST /__e2e/pilot-account-link` (`tool/e2e_pilot_account.dart`) puts it in front of a participation as an "Is this you?" candidate or a confirmed link, for the signed-in self-scoring journeys (#546). With `--publishing` the native profile gains the directory tables and the two listed pilots of `tool/e2e_directory.dart`, so the contest lifecycle journey's directory lookups, copies and refreshes answer as a hosted server would; `POST /__e2e/directory-update` changes one pilot's club or city for the "newer details" offer.
- `tool/e2e_directory.dart` — the two listed directory pilots the `--publishing` E2E server seeds (Wren Voss, Remy Osei).
- `lib/handler.dart` — wires `soar_score_api_handlers` to the repositories

## Boundaries

- **Must NOT contain business logic**. All routing and handler logic lives in `soar_score_api_handlers`; this app only wires and serves.
- Depends on: `soar_score_api`, `soar_score_data` (PostgreSQL executor), `soar_score_api_handlers`
- No Flutter dependencies. Pure Dart CLI executable.

## Authentication and Authorization

`bearerAuth` (from `soar_score_api_handlers`) guards every `/api/v1/*` request; `/health` and `/public/*` stay open. `Auth0TokenVerifier` checks the RS256 signature against the tenant's public JWKS, `exp`, `iss` (`https://<AUTH0_DOMAIN>/`) and `aud`. `AccountPrincipalResolver` maps the issuer and subject to a registered account, creating it on first sign-in from `/userinfo`, and sets the request's `Principal`. Both `AUTH0_DOMAIN` and `API_AUDIENCE` are required; the server does not start without them.

## Testing

- In-process only. Tests spin up the shelf handler in memory and issue synthetic HTTP requests; no socket/port binding in tests.
- Tests mock repositories from the `soar_score_core` interfaces. The `createServerHandler` wiring group in `test/handler_test.dart` is the exception: it creates and drops a scratch PostgreSQL database per test, and skips when no instance is configured.
- Run: `scripts/test-scenarios.ps1 server` for the fast suite (the PostgreSQL slice groups skip), or `dart test` for a targeted run. `scripts/test-scenarios.ps1 server --pg sensitive` runs the backend-sensitive slice files against PostgreSQL (requires a configured server; the registry lives in `scripts/test_scenarios.dart`); the `full` scenario runs every slice file on both backends (nightly, `.github/workflows/test-nightly.yml`).

## Auth0 Config

- Server verifies JWKS from `AUTH0_DOMAIN` (public)
- Valid audience: `https://soar-score.com/server` (the API identifier in Auth0; set as `API_AUDIENCE`)
- No Auth0 roles or scopes: authorization comes from backend relationships (ownership, invitations), see `plan/architecture-requirements/data/accounts.md`

## Guest sessions

`/api/v1/self-scoring/*` is mounted before `/api/v1`, so it skips the Auth0 layer and answers to its own guest session (`guestSessionAuth`, a `ParticipantPrincipal`). `INVITATION_SECRET` turns it on; without it the routes answer 409 `invitations_not_available`. The director's side is `GET`/`POST /api/v1/contests/{id}/invitations` (`invitation_handlers.dart`): list the active links, issue for the listed pilots, never email (#790); links are built from `SELF_SCORING_BASE_URL`. Opening a link is throttled per caller address by `InvitationThrottle`, with counters in the `request_throttles` table (shared by every machine); `TRUSTED_PROXY_SECRET` lets the site's `/api` proxy name the visitor (docs/deploy-api-fly.md, "Throttling invitation links"). The slice test `test/api_slice/invitations_slice_test.dart` runs it on SQLite and PostgreSQL.

## Pilot retirement

`GET`/`POST /api/v1/self-scoring/retirement` (`participant_retirement_handlers.dart`, #1119): the pilot of the session retires from rule R, the round after their last official or waiting entry (round 1 with none), worked out by `ParticipantRetirementService` inside the contest score gate; the client sends no round. `GET` previews (writes nothing, reports `unavailable`), `POST` is 201 the first time and 200 for a repeat or an already retired pilot (stored round, nothing written). It is the same participation row the director edits, so an older director edit is refused by the stale-revision rule. The audit event is the existing `StateTransition` with `; by pilot` in the text. Results recalculate like a director retirement. Self-retirement is only offered in synced contests by the client; the routes exist only on the server. `test/api_slice/participant_retirement_slice_test.dart` runs on SQLite and PostgreSQL.

## Account links

`ParticipantLinkService` (core) links a pilot's account to a director's participant profile: from the directory, from an invitation, or by a confirmed email match. Confirming a link claims the entries of the profile's guest accounts in one transaction; ending one hands the invitations back to their guests. The pilot's account routes (`account_link_handlers.dart`, behind Auth0, 409 `invitations_not_available` without an invitation secret): `GET /account/participations` (each row also carries `start_date`/`end_date`, the contest's days in its own zone, and `public_results_url` when the contest is published and Public, else null; the base is `defaultPublicSiteBaseUrl`), `GET /account/link-candidates`, `POST /account/link-candidates/{id}/confirm` and `/decline` (`{id}` is the candidate's own opaque `id`, never the director's profile id), `GET /account/links`, `POST /account/links/{id}/end`. `GET /account/history` (the account's past contests, #1048). The pilot's own directory entry: `GET`/`PUT`/`DELETE /account/directory-entry`. The director side (`directory_lookup_handlers.dart`): `POST /directory/lookups` (exact match on email, FAI number or national organization ID, listed entries only), `POST /directory/copies` (copies a listed entry into the director's profile and links the pilot's account) and `POST /directory/refreshes` (not used by an app yet, #651). Reads write nothing; `already_linked` is 409 and any id that is not the caller's own is 404 `link_not_found`. `POST /account/invitation-claims` (body `{credential}`, "Continue as ...?" after opening a link while signed in) confirms the link, claims the guests' entries and answers like `/self-scoring/invitations/resolve`, with a session that acts as the account; it shares the anonymous link's `InvitationThrottle` (same 404 `invalid_invitation`, same 429). `POST /account/participations/{id}/session` opens a contest of the list the same way (404 `link_not_found` for any participation not on the caller's list). An account session (its `acct` is not the invitation's own guest) is checked against the Confirmed link on every request, so ending the link ends it at once, and the link then opens anonymously again as the guest. `test/api_slice/participant_links_slice_test.dart` (service) and `account_links_slice_test.dart` (routes) and `account_sessions_slice_test.dart` (claim, open-from-list, session) run on SQLite and PostgreSQL. A column that a guest can write must be listed in `guestAccountReferences` (`soar_score_data`), or a test fails.

## Email

Invitation email sends the HTML and plain-text templates in `email/` (see `email/README-email-template.md`). They are read at startup from `email/` beside `lib/` (beside `bin/` in the container image); keep the Dockerfile copy in step when adding templates.

## Pending public updates and test seams (#1187)

A score that becomes official marks its round in `publication_pending_updates` (service-only), in the transaction that writes it (`OfficialScoreRepository.recordEntry`/`recordPromotion`), when the contest has a publication. A publish marks the versions it read before building as published (rows stay, so a version is never reused and the publication key of a pending state never repeats). `PublicUpdateService.recoverPending` publishes what the update mode allows (RoundCompletion: the pending rounds that are complete, already public or in a completed contest; the projection withholds every other round and the cumulative standings from it on (`holdBack`, `heldBackRounds`), and a withheld round stays marked; Manual: never). It runs under the contest score gate, so the marker, the eligibility check, the projection and the clearing see one state and two recoveries run one after the other; the review decision route, `afterScoreEntry` (the same path, no key of its own) and `recoverAll` at server start (it recalculates stale standings first) call it, so a failed automatic publish needs no new score. The write's response carries `public_update_warning` (`PublicUpdateService.pendingWarning`) when the publish failed, on the review decision, the single and the bulk score entry, Mark official and the group promotion (#1194). A route that makes scores official needs no publish logic of its own beyond calling it.

Slice tests inject faults with `GatedRepository.failOnce`/`pauseOnce` (`GatedOperation.publish`, `recordEntry`, `recordPromotion`, `saveSlot`, `currentOfficial`, `listSlots`), pass it as `createServerHandler(repository:)`, make it the client's stack with `SliceClient.useHandler`, and fail only the automatic acceptance pass with a `RecalculationService(officialize: ...)` passed as `recalculation:` (see `director_review_decision_slice_test.dart`).
