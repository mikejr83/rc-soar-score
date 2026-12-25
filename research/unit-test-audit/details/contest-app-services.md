# Contest App Unit Test Audit — `apps/soar_score_contest/test/` (services, platform, server, auth, support, root)

Method: every file inventoried via glob; every `test(`/`testWidgets(` declaration scanned via grep (counts below are exact declaration counts); LOC estimated from line-count sampling of ~25 representative files scaled by case counts. Integration/E2E excluded.

## 1. INVENTORY

| Area                                                                                                                | Files | ~LOC   | ~Cases | Covers                                                                                                                                                                                                        |
| ------------------------------------------------------------------------------------------------------------------- | ----- | ------ | ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| services/scoring                                                                                                    | 17    | ~4,300 | ~250   | Scoring controller lifecycles: mark-official, prefill/revert, promotion retry, sync-refresh races, bulk save, row draft (per-discipline rules), retire impact, time entry, score check, preview parity        |
| services/workspace (facts, next_step, attention, progress, checklist, controls, activity)                           | ~35   | ~5,200 | ~330   | Workspace decision logic: next-step resolution/precedence/locks, needs-attention rows, progress summary/text, setup checklist, transition availability, activity log paging                                   |
| services/participants + pilot_import                                                                                | 11    | ~3,400 | ~150   | Participant field rules, storage, review merge, directory update/lookup matching, pilot account finder (country/ID/email matching), CSV import, API import store                                              |
| services/new_contest                                                                                                | 10    | ~2,000 | ~70    | Draft store/codec/persistence/validation/dates/copy, contest creator (idempotent create), participant rules, wizard text                                                                                      |
| services/other (connectivity, sync, preferences, theme, text_size, startup, window, config, matrix, exchange, misc) | ~48   | ~3,500 | ~125   | App connectivity polling, revision sync scheduler, prefs/zone, theme/text-size controllers, startup runner, close warning, house rules, matrix grid/move/fairness models, support bundle, API failure mapping |
| platform                                                                                                            | 29    | ~6,000 | 154    | Native sync engine wiring, account claiming races, profile-bound sync, auth epoch/token binding, account-bound gateway, installation id, app log, two-installation scenarios, web closure guard               |
| server                                                                                                              | 15    | ~1,900 | 74     | Embedded server (health, guard/token, Host/Origin checks, demo seed, DB lifecycle, close), auth callback server, embedded API behavior (teams, participants, matrix, acting account), inspection visibility   |
| auth                                                                                                                | 5     | ~800   | 36     | Auth0 Windows session (token refresh/rotation, offline restore), URL scheme registry, sign-in/navigation flows, landing sign-in                                                                               |
| root-level                                                                                                          | 18    | ~1,400 | 91     | Shell/landing/router widget tests, bootstrap, client version/update, identity provider check, CSP headers, theme, provider wiring                                                                             |
| support (harness, not tests)                                                                                        | 38    | ~6,500 | —      | Domain fakes: ScoringServer (1,671-line fake API server), MatrixServer, fake sessions, recording HTTP client, widget pump helpers, fixtures                                                                   |

Total in-scope: **~209 test files, ~1,278 test cases, ~23k LOC of tests + ~6.5k harness**.

## 2. VALUE ASSESSMENT

**HIGH value**

- `services/scoring/*` (esp. `scoring_promotion_retry_test.dart`, `scoring_sync_refresh_test.dart`, `scoring_prefill_test.dart`, `scoring_mark_official_test.dart`): deep race-condition and lifecycle coverage (stale reads vs syncs, queued mark-official, retry retargeting). These assert real outcomes (row state, request payloads, revision ids), not absence of errors.
- `services/workspace/next_step|attention|progress|checklist`: business decision logic (drift beats scoring-open, 48h completion reminder, missing-round folding). Behavior tables, high regression value.
- `platform/` account-isolation tests (`auth_epoch_test.dart`, `account_bound_sync_gateway_test.dart`, `local_account_claimer_interleaving_test.dart`, `profile_*`): security-critical "B's token never rides A's request" invariants. Rare, valuable.
- `auth/auth0_windows_session_test.dart`: refresh-token rotation, concurrent exchange sharing, offline restore — real logic, injected clock (`now:`), MockClient.
- `server/embedded_server_test.dart` + `embedded_guard_test.dart` + `auth_callback_server_test.dart`: the Windows offline product's actual entry points (token guard, Host/Origin checks, port-0 binding, demo seed, DB close ordering).
- `services/participants/directory_pilot_source_test.dart`, `directory_updates_test.dart`, `pilot_account_finder_test.dart`: identifier-matching semantics (FAI numbers, country aliases) with many edge cases.

**MEDIUM value**

- `services/matrix/*` view-model tests (`matrix_grid_model`, `move_plan`, `fairness_view`, `team_marker`, `draw_form_check`): display-logic, decent.
- `services/connectivity/app_connectivity_test.dart`: real polling logic but 12 real-time delays (see flakiness).
- Root shell/landing/router widget tests: useful navigation smoke, partially redundant (below).
- `server/embedded_server_{teams,participants,matrix}_test.dart`: valuable as _wiring_ checks, partially redundant with `packages/soar_score_api_handlers` handler tests.

**LOW value / padding patterns**

- `test/widget_test.dart` (12 cases): "displays sign in button", "displays create account button", "displays continue offline button" are near-duplicates of `auth/landing_sign_in_test.dart` and `landing_page_states_test.dart`, and its guard cases (lines 125–161) duplicate `router_test.dart` (lines 51–124). Hard-coded English copy instead of `AppLocalizationsEn()` (violates the app's own AGENTS.md testing rule).
- `test/app_theme_test.dart` (2 cases): asserts `ThemeData.brightness`/colorScheme — trivial.
- `test/services/workspace/participant_number_range_test.dart` (2 cases, 19 lines): min/max of a list — trivial but harmless.
- Provider-wiring smokes: `app_api_client_test.dart` (3), `publication_client_provider_test.dart` (2), `local_ui_store_provider_test.dart` (1), `bootstrap_support_test.dart` (2) — thin, though cheap.
- No copyWith/toString/==/hashCode tests, no generated-model JSON round-trip tests, no "does not throw"-only tests found (grep for `doesNotThrow|isNot(throwsA` returned nothing in scope). `contest_draft_codec_test.dart` round-trip is a _hand-written versioned codec_ — legitimate migration protection, not padding. `fail_next_write_test.dart` tests production code (`lib/server/fail_next_write.dart`), not a fake. `web_closure_test.dart` is an architecture guard (sync engine never reaches web build) — keep.

## 3. FLAKINESS RISKS

1. **Real-time sleeps in platform tests** (biggest CI-time and flake risk):
   - `test/platform/native_sync_test.dart:85` — `settle() => Future.delayed(Duration(seconds: 2))` used by all 13 tests, plus `discoveryDelay: 300ms` per `setUp` (line 52) → ~30s+ of pure waiting.
   - `test/platform/inspection_sync_test.dart:100` — 1s settle × 10 tests.
   - `test/platform/app_log_test.dart:48` (150ms), `native_sync_close_test.dart:82` (300ms), `two_installations_sync_test.dart:212` (100ms).
     These are wall-clock waits, not `fakeAsync`; under CI load a 2s settle can still miss a sync tick (flake) and always costs time.
2. **Real-time delays in connectivity tests**: `test/services/connectivity/app_connectivity_test.dart` lines 69, 219, 256, 276, 301, 355, 372, 380, 402, 424, 522 — 10–350ms polling waits; the 30s delay at line 219 is inside a fake hanging server (safe), but the 200–350ms ones gate timer-driven behavior.
3. **Massive `Future<void>.delayed(Duration.zero)` microtask drains**: `test/services/scoring/scoring_promotion_retry_test.dart` has ~50 of them (lines 186–724), also `scoring_sync_refresh_test.dart`, `participants_sync_refresh_test.dart`. Not time-flaky, but _order-brittle_: any added `await` in the implementation changes drain counts and breaks tests in confusing ways.
4. **Real sockets/ports**: `server/embedded_server_test.dart:44–47,107–110` (binds port 0, `Socket.connect`, rebind probe), `auth_callback_server_test.dart:8`, `auth_callback_with_embedded_server_test.dart:14`. Port-0 mitigates collisions; Windows firewall/AV interference remains a low-probability risk. ~20 files start a real `EmbeddedServer` (real SQLite + shelf) per test.
5. **Filesystem + SQLite**: all platform/server tests create `Directory.systemTemp` + real DBs (e.g. `native_sync_test.dart:27–29`). `tearDown` does `dir.deleteSync(recursive: true)` (line 59) — on Windows a still-open DB handle makes deletion fail and can leak temp dirs; ordering bugs would surface as flakes.
6. **`DateTime.now()` in test data**: `inspection_sync_test.dart:132–134,317`, `native_sync_test.dart:79` (mutation-id uniqueness only — low risk); `app_connectivity_test.dart:313` records `DateTime.now()` for ordering assertions — mild.
7. **No unseeded `Random`** in tests (`addRandom()` at `re_flight_draw_embedded_test.dart:62` delegates to core's seeded draw). **No golden files.** **One conditional skip**: `auth/url_scheme_registrar_test.dart:122` (`skip:` off-Windows) — fine. No retry loops found.
8. `pumpAndSettle` is used heavily in root/auth widget tests; no continuous animations observed in landing/shell, so low risk, but any future spinner on the landing page would hang these.

## 4. QUALITY OBSERVATIONS

- **Assertion strength**: predominantly strong — tests assert state, ordering, counts, error kinds, request payloads, and id reuse (e.g. `publication_actions_test.dart:38` "retrying after a lost response reuses the mutation id"; `api_failure_test.dart` classifies every code). Weak spots confined to `widget_test.dart` (findsOneWidget on copy) and `app_theme_test.dart`.
- **Fakes vs mocks**: no mocktail/mockito anywhere in scope. Hand-rolled fakes + `http/testing.dart` MockClient + `support/recording_http_client.dart` (23 lines). A few tests assert _which paths the engine requested_ (`native_sync_test.dart:36–37`) — interaction-leaning, but defensible as the sync engine's wire contract.
- **Brittleness**: `widget_test.dart:30,39,46,53–59` and `auth/landing_sign_in_test.dart:75,84` hard-code English strings ('Sign-in was cancelled.', the offline blurb) although AGENTS.md mandates `AppLocalizationsEn()` in tests. Widget-key dependence in support (`new_contest_test_support.dart:124–151`, `participant_test_support.dart:105–119`) is per convention and stable.
- **Setup duplication**: the temp-dir + `startEmbeddedServer` + `NativeSync.start` + `tearDown` block is copy-pasted across ~15 platform/server files; `claimed_profile_harness.dart` proves a shared harness pattern works but is only used by one domain. ID-builder helpers are triplicated (`matrix_test_support.dart:26`, `participants_page_support.dart:25`, `scoring_test_support.dart:28`), as are `pump*Page`/`*App` helpers (~10 variants).
- **Naming**: excellent throughout — behavior sentences ("A's claim is never sent with B's token"), no numbered tests. `test/services/scoring/scoring_refresh_test.dart:56` mixes `testWidgets` into a services file (minor layering smell).

## 5. CONSOLIDATION CANDIDATES

1. **Delete/merge `test/widget_test.dart`** (12 cases, 166 lines): landing-button cases duplicate `auth/landing_sign_in_test.dart`; guard/redirect cases duplicate `router_test.dart:51–124`; shell cases duplicate `contest_shell_test.dart`. Keep at most the M3-theme smoke. **−10 cases, −130 lines**, removes the worst copy-string brittleness.
2. **Merge auth navigation tests**: `auth/auth_navigation_test.dart` (3) and `auth/sign_in_navigation_test.dart` (4) overlap on signed-out→landing and sign-out→landing. **−3 cases, −70 lines.**
3. **Merge provider smokes**: `app_api_client_test.dart` (3) + `publication_client_provider_test.dart` (2) + `local_ui_store_provider_test.dart` (1) + `bootstrap_support_test.dart` (2) → one `providers_test.dart`. **−2 files, ~−60 lines** (case count preserved).
4. **Prune embedded-server API-behavior duplicates**: `server/embedded_server_matrix_test.dart` ("a second draw is a conflict") and `matrix_embedded_flow_test.dart:105–130` re-assert what `packages/soar_score_api_handlers/test/handlers/matrix_handlers_test.dart:210` ("a second draw is a 409") and `matrix_redraws_handlers_test.dart` already prove at handler level. Keep the _embedded-specific_ assertions (guard, port, demo seed, acting account, DB close). **−4–6 cases.** Similarly `embedded_server_teams_test.dart`/`embedded_server_participants_test.dart` CRUD flows overlap `api_handlers` participant/role tests — keep one happy-path wiring test each, drop the rest (**−5 cases**).
5. **Merge `platform/two_installations_{claim,preferences,sync}_test.dart`** (3 files, 8 cases, ~600 lines): all build the same two-embedded-server harness; one file + one shared harness. **−2 files, −150–200 lines.**
6. **Share the sync race harness**: `scoring_promotion_retry_test.dart`, `scoring_sync_refresh_test.dart`, `participants_sync_refresh_test.dart`, `directory_*` tests each rebuild fake-server + drain helpers; extracting one `support/sync_race_support.dart` would cut ~300–400 harness lines (no case deletion).
7. **Already-covered behavior (do not re-add)**: discipline scoring math is owned by `packages/soar_score_core/test/scoring/*` (f3j/f5j/ales/duration rules, `gliderscore_parity_test.dart`). `score_preview_parity_test.dart` is an intentional app↔server parity check — keep, but it must not grow case-by-case copies of core rules. Handler-level matrix/config/participant behavior belongs in `soar_score_api_handlers`, not the contest app.

Estimated total reduction: **~25–30 cases, ~600–900 lines**, plus ~40–60s of CI wall time if platform `settle()` sleeps are converted to condition-polling or `fakeAsync` (the larger, non-deletion win).

## 6. NOTABLE GAPS (lib/ without direct in-scope tests)

- `lib/services/configuration/`: `setting_catalog.dart`, `configuration_validation.dart`, `discipline_settings.dart`, `section_status.dart`, `readiness_summary.dart`, `matrix_summary.dart`, `config_phase.dart` — only `house_rules_test.dart` and root `configuration_draft_test.dart` exist; catalog/validation logic appears covered only indirectly via `pages/contest_configuration_page_test.dart`.
- `lib/services/matrix/`: `draw_form_controller.dart`, `config_drift.dart`, `matrix_rounds_plan.dart`, `round_progress_view.dart` — no service-level tests (drift is asserted indirectly in `next_step_rules_test.dart`).
- `lib/services/scoring/`: `pilot_history.dart`, `re_flight_link.dart`, `re_flight_repeat.dart`, `score_lock_target.dart`, `score_grid_options.dart`, `scoring_page_data.dart` — no dedicated tests found.
- `lib/services/participants/`: `participant_editor_controller.dart`, `participant_lists.dart`, `participant_form_values.dart`, `participant_kept_values.dart` — likely only via pages tests.
- `lib/platform/`: `app_bootstrap.dart`, `bootstrap.dart`, `sync_pin.dart`, `native_promotion_intents.dart`, `native_competition_import_store.dart`, `native_pilot_import_store.dart`, `web_bootstrap.dart` (only the import-boundary guard `web_closure_test.dart` covers web isolation), `inspection_owner_guard.dart` (indirect via `inspection_visibility_test.dart`).
- `lib/server/`: `switchable_promotion_policy.dart`, `owner_scoped_principal.dart`, `profile_access.dart` — covered only indirectly.
- `lib/auth/`: `auth0_web_session.dart` has no unit test in scope (web path relies on E2E); `win32_registry_store.dart` tested only through a fake registry (acceptable — it is a thin win32 wrapper).
- `lib/services/bundled_licences.dart`, `lib/services/exchange/contest_exchange.dart` (latter covered via `platform/native_contest_exchange_test.dart`), `lib/services/client_update/store_link.dart` (covered via `client_update_page_test.dart:86`).

**Bottom line**: this suite is unusually behavior-driven for its size — genuine padding is confined to `widget_test.dart`, `app_theme_test.dart`, and the provider smokes (~20 cases). The CI-cost problem is not case count but (a) ~20 files spinning real embedded servers + SQLite per test, (b) ~50s of wall-clock `Future.delayed` settles in `platform/`, and (c) the 1,671-line `ScoringServer` harness plus per-file setup duplication that makes the suite slow to run and slow to change.
