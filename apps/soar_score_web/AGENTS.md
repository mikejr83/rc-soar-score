# Public Site Agent Guide (`soar_score_web`)

The public web site: product marketing and information, documentation and help, support, and the published contest results. Next.js (App Router, TypeScript), no UI framework; plain CSS with the brand kit's tokens. See ADR 0005 (`docs/adr/0005-public-site-nextjs.md`).

## Commands

- `npm install` once, then `npm run dev` (http://localhost:3000), `npm run build`, `npm run lint`, `npm test` (vitest, `src/**/*.test.ts`).
- CI runs lint, test and build in the `public-site` job of `.github/workflows/ci.yml`. Melos does not manage this app.
- Deployed to Vercel by the Deploy workflow when a GitHub release is published (docs/deploying.md); the app is a standard Next.js build (no static export, the contest routes are dynamic). Hosts are set per deployment with `SOAR_SCORE_API_URL` (server-side proxy target for `/api/*`, in `src/proxy.ts`), `TRUSTED_PROXY_SECRET` (the visitor's address is forwarded to the API with it, #904), `NEXT_PUBLIC_SOAR_SCORE_API_BASE_URL`, `NEXT_PUBLIC_CONTEST_APP_URL`, `NEXT_PUBLIC_SELF_SCORE_APP_URL` and `NEXT_PUBLIC_DOWNLOAD_URL` (`src/lib/site.ts` holds the ADR 0003 defaults).

## Structure (`src/`)

- `app/` — `layout.tsx` (fonts, metadata, header and footer), `not-found.tsx`, `robots.ts`, and `sitemap.ts` remain at the root. Page routes are under `app/[locale]/`: `page.tsx` (homepage), `docs/*`, `support/`, `open-source/`, and `results/contests/*`. English URLs have no prefix; Spanish, German, French, and Italian URLs start with `/es`, `/de`, `/fr`, and `/it`. `src/proxy.ts` routes page requests through `next-intl` and preserves the `/api/*` rewrite. `next.config.ts` redirects `/results` and `/help` in each language.
- `app/fonts.ts` and `fonts/` — the three brand fonts (OFL), copied from `packages/soar_score_ui/assets/fonts`. `public/brand/` — the logo SVGs from `packages/soar_score_ui/assets/logos`. Change them there first, then copy.
- `app/globals.css` — the kit colours as fixed names, the semantic tokens (light and the dark mapping, which is a guess for the product owner to override; `data-theme="light"` or `"dark"` on `<html>` overrides the OS scheme, set by `components/theme-toggle` and restored before paint by the inline script in `layout.tsx` from the `theme` key in localStorage), type helpers (`.eyebrow`, `.stencil`, `.num`), `.btn`, `.card`, `.panel`, `.pill`, form classes and the `[data-reveal]` scroll animation. Components add CSS modules beside themselves; do not add globals for one component.
- `components/` — `site-header`, `site-footer`, `theme-toggle`, `brand-logo` (`BrandMark`, `BrandLockup`), `reveal` (IntersectionObserver, sets `data-inview`), `home/*` (hero with the working-time instrument, stations, flight plan, score anatomy, help links, closing panel), `docs/*` (nav, prose, topic cards), `support/*` (the form), `results/*` (contest search, header, round selector, the three tables, not-found, not-visible, states).
  - `docs/figure` — `Figure`, a constrained inline screenshot that opens in a `yet-another-react-lightbox` lightbox on click.
  - `docs/figures` — `Figures`, a group of screenshots as 96px thumbnails that open in one shared `yet-another-react-lightbox` lightbox starting at the clicked image.
- `lib/site.ts` — site name, external hosts and the primary navigation. `lib/results/` — the port of the Flutter results models: `publication.ts` (API shapes as served, snake_case), `api.ts` (fetch and `ApiHttpError`), `published-contest.ts` (standings, teams, flight groups as of a round), `contest-summary.ts`, `contest-filters.ts`, `contest-load.ts`, `format.ts`, `paths.ts`, with tests and `__fixtures__/fake-publication.ts` (F5J) and `__fixtures__/fake-f3k-publication.ts` (F3K, #1329).

## Search and sharing (#679, #680)

- `app/robots.ts` and `app/sitemap.ts` serve `/robots.txt` and `/sitemap.xml`; add new static pages to the sitemap list. `siteUrl` in `lib/site.ts` (`NEXT_PUBLIC_SITE_URL`, default the apex) is the canonical origin; `next.config.ts` redirects `www.rcsoarscore.com` to it. The root layout sets `metadataBase`, a per-page canonical (`"./"`), Open Graph and Twitter tags with `public/brand/share-image.png`; a page sets its own with `pageMetadata(title, description?)` from `lib/page-metadata.ts` (a page's `openGraph` replaces the root's, so never set it by hand without the image) (1200x630, the dark lockup on night; regenerate from the lockup SVG if the brand changes).
- `public/.well-known/security.txt` (#681) points at the GitHub advisory route and support@rcsoarscore.com. Its `Expires` date lapses: renew it at least yearly (the test fails once it is past or more than a year out).

## Open source licences (`/open-source`, #687)

- `src/app/[locale]/open-source/page.tsx` renders `src/content/licences.json` through `components/open-source/open-source-view.tsx`; `lib/licences.ts` holds the types and helpers. The page has the anchors `#contest-app`, `#self-scoring`, `#server` and `#public-site`; the apps link to them, so keep the ids stable.
- The JSON is generated, never edited by hand: `scripts/generate-licences.sh` (or `.ps1`) from the repo root, after `dart pub get` and `npm ci`. Overrides for packages with missing metadata are in `scripts/licence-overrides.json`; vendored standard texts in `scripts/licence-texts/`.
- The committed JSON is only a snapshot so CI and local runs need no Dart. It may lag the lockfiles; there is no staleness test. `.github/workflows/deploy.yml` regenerates it from the release tag before `vercel build`. To refresh the snapshot, run the generator (optional).
- Details, copyleft review and open actions: `docs/open-source-licences.md`.

## Rules

- **Read-only.** The site never writes contest data; it reads `GET /public/publications` and `GET /public/publications/{id}` only.
- **Brand.** One orange element per area of a screen; small text on orange uses deep orange (`--deep-orange`), the brand orange is for graphics and large headings. Never retype the wordmark; use the logo files (`BrandLockup compact` below about 120px, where the lockup's tagline line is unreadable; the full lockup in the footer). The panel tokens follow the theme; the header pins the night values and the dial stays black. Status is always text plus an icon, never colour alone.
- **Motion.** Every animation sits under `prefers-reduced-motion: no-preference` or is cancelled by the global reduce rule; scroll-driven CSS animations are wrapped in `@supports (animation-timeline: ...)` with a static fallback. Content is never hidden behind an animation without JavaScript.
- **Results behaviour** follows `plan/ui/public-site/*.md`. Rounds, ties (`2=`), dropped rounds, re-flights, the coming-Sunday rule, the 30-day summary and the not-visible re-check are the Flutter pages' rules; change them in `lib/results` with a test.
- Keep files small and single-purpose; one route per file, shared bits in `components/`.
- Page copy that is unreviewed carries the "Draft, pending review (#165)" note; keep it until Mike signs the content off.

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->
