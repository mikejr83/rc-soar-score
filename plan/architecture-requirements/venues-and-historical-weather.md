# RC Soar Score Architecture Requirements - Venues and Historical Weather

This document defines the architecture requirements for the reusable **Venues Repository**, **Offline-First Venue Sync**, **Map-Based Location Capture**, and **Historical Weather** features of RC Soar Score.

## 1. Architectural Goals & Constraints

- **Offline-First Contest Setup:** Contest directors (CDs) running the Windows desktop client without internet access must be able to search cached venues, create new local draft venues, and link them to contests without blocking on external services.
- **Public Catalog Integrity:** The public venue catalog is authoritative for published contests; self-service modification of published venues is disallowed in v1.
- **Zero-Disruption Degradation:** Missing venue or weather data must never break public results pages or legacy contest views.
- **Minimal Operating Cost:** Geocoding, map tiles, and historical weather data should target free or minimal-cost tiers with no hard vendor lock-in.

## 2. Data Model

### 2.1 `venues` Table (Local `drift` SQLite & Server PostgreSQL)

| Column            | Type                | Notes                                                                                                     |
| ----------------- | ------------------- | --------------------------------------------------------------------------------------------------------- |
| `id`              | `UUID` (PK)         | Client-generated for offline creation; preserved on sync unless reconciled to a public record on publish. |
| `name`            | `TEXT` (not null)   | Human-readable flying field name (e.g., `"Flying Gators Field"`).                                         |
| `city`            | `TEXT` (nullable)   | City or town name.                                                                                        |
| `region_or_state` | `TEXT` (nullable)   | State, province, or region code (e.g., `"FL"`).                                                           |
| `country_code`    | `TEXT` (nullable)   | ISO 3166-1 alpha-2 country code (e.g., `"US"`).                                                           |
| `latitude`        | `DOUBLE` (nullable) | WGS84 latitude. Nullable for offline draft venues awaiting a map pin.                                     |
| `longitude`       | `DOUBLE` (nullable) | WGS84 longitude. Nullable for offline draft venues awaiting a map pin.                                    |
| `elevation_m`     | `DOUBLE` (nullable) | Optional field elevation in meters.                                                                       |
| `coord_status`    | `TEXT`              | `'complete'` when `latitude`/`longitude` are set; `'needs_coordinates'` when flagged missing.             |
| `visibility`      | `TEXT`              | `'local_draft'` or `'public'`.                                                                            |
| `sync_status`     | `TEXT`              | `'synced'`, `'pending'`, or `'reconciled'`.                                                               |
| `source`          | `TEXT`              | `'autocomplete'`, `'geocoder'`, `'map_pin'`, or `'legacy_extract'`.                                       |
| `updated_at`      | `TIMESTAMP`         | Server-authoritative timestamp used for delta sync.                                                       |

### 2.2 Contest Linkage (`contests` table)

- Add nullable `venue_id` (`UUID`, FK → `venues.id`).
- Contests retain their `venue_id` linkage permanently. Historical venue relocations (same club name, new coordinates) are **out of scope for v1**; major errors on published venues are corrected out-of-band via support request.

### 2.3 Historical Weather Storage (`contest_weather` table, Server PostgreSQL)

Weather is stored **per contest** (immutable once finalized) rather than on the venue.

- **Key:** `contest_id` (PK / FK → `contests.id`).
- **Metadata:**
  - `status`: `'preliminary'` | `'final'` | `'failed'`
  - `provider`: `'open_meteo_forecast'` | `'open_meteo_archive'`
  - `start_date`, `end_date` (`DATE`, local contest dates)
  - `timezone` (`TEXT`, IANA timezone returned by Open-Meteo)
  - `fetched_at` (`TIMESTAMP`)
  - `last_error` (`TEXT`, nullable)
- **Daily Summary Columns (canonical metric units: °C, km/h or m/s, mm):**
  - `daily_summaries_json` (`JSONB`): array of per-day summaries (`date`, `temp_max`, `temp_min`, `wind_speed_max`, `wind_gusts_max`, `precipitation_sum`, `dominant_wind_direction`).
- **Hourly Time-Series Data:**
  - `hourly_data_json` (`JSONB`): hourly arrays (`time`, `temperature_2m`, `relative_humidity_2m`, `wind_speed_10m`, `wind_gusts_10m`, `wind_direction_10m`, `precipitation`, `cloud_cover`) stored now so future timer and display hardware integrations can correlate round start times directly to exact hourly conditions.

## 3. Venue Ownership, Permissions & Publish-Time Reconciliation

- **Editing Published Venues:** CDs cannot directly edit a published global venue. Corrections (e.g., wrong pin, club relocation, or name discrepancy) are submitted as a **support request** for admin handling.
- **Offline Creation & Draft Retention:** A CD may create a venue locally while offline (with or without coordinates). If coordinates are omitted, the venue is marked `coord_status = 'needs_coordinates'` until explicitly pinned on a map. No blind auto-geocoding of imprecise RC club names is performed.
- **Duplicate Warning & Publish Reconciliation:**
  - When a local venue matches or falls within proximity (\~1–2 km) of an existing public venue, the CD may **keep their local draft** while working offline/privately.
  - The UI displays a clear notice that **upon publishing the contest, it will be linked to the existing public venue**, with a prompt to contact support for any discrepancies.
  - When a contest transitions to **public** (whether via direct CD action or async sync), the backend checks whether a matching public venue exists (including any published by another CD after this contest was created locally) and links `contests.venue_id` to the authoritative public record.

## 4. Offline-First Sync & Client Autocomplete

- **Global Delta Sync:** Because dedicated RC sailplane contest venues globally total on the order of 300–600 sites, the client performs a simple delta sync when online:
  - `GET /api/venues?updated_after=<last_sync_timestamp>`
  - Upserts returned rows into the local `drift` SQLite `venues` table and persists `last_sync_timestamp`.
  - Release builds may bundle an initial JSON seed snapshot so fresh offline installs have immediate autocomplete coverage.
- **Region-Aware UI Ranking (Not Sync Sharding):**
  - Store `home_country` / `home_region` (or default map center) in local app settings.
  - Autocomplete queries local SQLite first and ranks matches by: (1) home region/country, (2) same country, (3) international.

## 5. Geocoding & Map Picker

- **Geocoding Provider:** Target **OpenStreetMap Nominatim** as the initial candidate, gated by a **pre-implementation research spike** to evaluate alternatives and rate-limit/usage policies before committing.
- **Map Picker:** Use `flutter_map` (`latlong2`) with **free or minimal-cost OSM-compatible tiles**. Must include a valid `userAgentPackageName`, visible attribution, compliant caching, and **no bulk offline tile caching** against public tile servers.
- **Default Center:** Center the map picker on the CD's configured home region or last-used contest venue when adding a new venue.

## 6. Historical Weather Pipeline

### 6.1 Scope & Trigger

- **Public Contests Only:** Historical weather is fetched and stored **only for contests that are published as public**. Private and unlisted contests are excluded.
- **Trigger:** Enqueued/triggered by the same server-side transition that makes a completed contest **public** (either via direct user publish action or async sync). The weather HTTP call must not block the publish/sync response.

### 6.2 Two-Stage Backfill (Handling ERA5 Reanalysis Lag)

Because Open-Meteo's ERA5 reanalysis Archive API has an update delay of approximately 2–5 days:

1. **Stage 1 — Preliminary Backfill (Immediate):** On publish/completion, fetch recent daily and hourly data from Open-Meteo's **Forecast API** (`past_days`, supporting up to 92 past days) and persist with `status = 'preliminary'` and `provider = 'open_meteo_forecast'`.
2. **Stage 2 — Finalization (`end_date + 5 days`):** Once the contest end date is at least 5 days in the past, fetch finalized ERA5 reanalysis data from Open-Meteo's **Historical Weather (Archive) API** (`archive-api.open-meteo.com/v1/archive`), overwrite the stored snapshot, and set `status = 'final'` and `provider = 'open_meteo_archive'`.
   - Finalization can run via a lightweight scheduled check on `api.rcsoarscore.com` or opportunistically on read when `status == 'preliminary'` and `end_date + 5 days` has elapsed.

### 6.3 Manual Refresh & Failure Handling

- On API failure or incomplete responses, mark `status = 'failed'` and record `last_error` without failing the contest publish.
- Provide a **manual refresh** action (API endpoint + UI trigger) so an admin/CD can re-fetch and update weather data on demand.

### 6.4 Unit Handling

- Persist all weather values in canonical metric units in the database; perform °C/°F and km/h/m/s/mph conversions in the Next.js/Flutter presentation layer.

## 7. Legacy Data Migration & Graceful UI Display

- **Locale Extraction Script:** Provide a one-time extraction script to inspect existing contests for legacy locale/venue strings and flag records that need venue creation or coordinate assignment.
- **Conditional Display Rule:** On both the public results site (`rcsoarscore.com`) and the app UI:
  - If a contest has **no linked venue** (either unstored, not migrated, or omitted by the CD), hide the venue section cleanly.
  - If a contest has **no recorded weather**, hide the weather section cleanly.
  - No empty placeholders, error banners, or broken layout blocks should appear when either dataset is absent.

## 8. Deferred / Pre-Implementation Action Items

- Complete geocoding provider evaluation spike (Nominatim vs. alternatives) before implementing lookup code.
- Select and confirm exact free/low-cost OSM-compatible tile URL and usage policy for `flutter_map`.
- Define admin support-request workflow for published venue edits and duplicate discrepancy resolution.
