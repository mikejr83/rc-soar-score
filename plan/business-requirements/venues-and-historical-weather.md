# RC Soar Score Business Requirements - Venues and Historical Weather

The RC Soar Score solution is a set of applications and APIs to track, score, and publish results for radio controlled sailplane contests. Because sailplane performance and round scores are heavily influenced by local flying conditions, the application maintains a shared repository of flying venues and attaches historical weather conditions to completed contests.

The following sections describe the requirements for managing venues, selecting or adding a venue during contest configuration, synchronizing venue data for offline use, and retrieving historical weather conditions for completed contests.

## Venues

A venue represents a physical flying field or site where a contest is held. Venues are managed as a reusable repository rather than freeform text on individual contests, allowing contest directors to select existing sites quickly and ensuring consistent location data for weather lookups and public reporting.

### Venue Information

Each venue record contains the following core information:

- **Name:** The common name of the flying field or host club site.
- **City / Locality:** The nearest city or town.
- **Region / State:** The state, province, or administrative region.
- **Country:** The country in which the venue is located.
- **Coordinates:** The latitude and longitude of the flying field.
- **Elevation (Optional):** The elevation of the field above sea level, providing additional context for soaring conditions.

Venues created in the desktop application while offline are assigned a unique identifier locally so they can be linked to contests immediately without requiring a server connection.

### Selecting A Venue During Contest Configuration

When creating or editing a contest, the contest director associates the contest with a venue.

- **Autocomplete Search:** As the contest director types in the venue field, the application displays matching venues from the local repository. Results are ranked to prioritize venues in the contest director's home region or country, followed by other matches in the same country, and then international venues. A contest director may expand or filter the search to view venues from all regions.
- **Selecting An Existing Venue:** Choosing a match links the venue and its stored coordinates directly to the contest.
- **Adding A New Venue:** If the desired venue does not appear in the autocomplete results, the application presents an option to add a new venue (for example, _"Can't find it? Drop a pin on the map"_). The application does not interrupt typing by automatically opening a map on every unmatched keystroke.
- **Map Picker:** When adding a new venue while online, the application opens a map centered on the contest director's home region or last-used contest venue. The contest director places a pin at the flying field to capture its latitude and longitude and confirms the venue name and locality details.
- **Duplicate Check:** When a pin is placed on the map, the application checks whether an existing venue is already located nearby (within approximately 1–2 km). If a nearby venue exists, the application prompts the contest director to reuse the existing venue rather than creating a duplicate.
- **Offline Venue Creation:** If the contest director has no internet connection when creating a contest, they may save a draft venue with only the name and optional city/region text. Coordinates may remain blank until the application is back online and the contest director confirms the pin or the system resolves the location.

### Correcting Venue Locations

A contest director may update the map pin or location details of a venue if an earlier entry was inaccurate. Updating a venue's coordinates does not alter historical weather snapshots that have already been recorded for previously completed contests.

### Offline Synchronization Of Venues

Because the total number of dedicated RC sailplane contest venues worldwide is relatively small, the desktop application maintains a local copy of the global venue repository so autocomplete works reliably offline at the flying field.

- **Initial Seed:** New installations of the desktop application include an initial snapshot of known venues so autocomplete is usable immediately without prior internet access.
- **Delta Sync:** When the application connects to the API, it retrieves only venues that have been created or updated since the last successful sync and updates the local repository.
- **Uploading Local Venues:** Venues created offline are queued and uploaded to the API when connectivity is restored.
- **Regional Scoping:** Although the local repository stores venues across regions, the contest director's configured home country or region determines how autocomplete results are prioritized and where the map picker initially centers.

### Duplicate Prevention And Moderation

When a newly created venue is uploaded to the API, the system checks for existing venues with a similar name located nearby (within approximately 1–2 km) to prevent duplicate entries in the shared repository. Contests linked to a draft venue remain intact if an administrator or contest director later merges it into an existing venue.

## Historical Weather

Historical weather conditions provide context for anyone viewing past contest results on the public site. Weather data is tied to the contest itself rather than the venue, ensuring that a contest's recorded conditions remain unchanged over time.

### Retrieval Timing

Weather conditions are retrieved by the server API after a contest is marked completed and synchronized online. The desktop application does not need to fetch weather data directly while at the flying field.

- **Date Range:** The system retrieves weather conditions covering the contest's configured start date through end date, aligned to the venue's local time zone.
- **Prerequisites:** A contest must have a linked venue with valid latitude and longitude coordinates before weather can be retrieved. If a venue only has freeform location text from an offline contest, the system attempts to approximate coordinates from the city/region before requesting weather data, or waits until coordinates are provided.
- **Preliminary And Finalized Data:** Because finalized historical weather reanalysis data typically lags by several days (commonly 2–5 days), weather retrieval operates in two states:
  1. **Preliminary:** Immediately after a contest is completed and synced, the system fetches recent observed/short-range weather data so published results display conditions right away.
  2. **Final:** Once the contest end date is past the reanalysis lag window, the system updates the stored snapshot with finalized historical weather data.

### Stored Weather Data

Weather data is saved as a snapshot attached to the contest so that viewing past contest results on the public site does not require live calls to external weather services.

The snapshot stores raw values in a consistent canonical unit (such as Celsius and km/h or m/s) so the public site can display imperial (°F, mph) or metric (°C, m/s, km/h) units based on viewer preference.

At a minimum, the weather snapshot captures the following soaring-relevant conditions for each day of the contest:

- **Wind:** Minimum and maximum sustained wind speed, peak wind gusts, and predominant wind direction.
- **Temperature:** Daily high and low temperatures.
- **Sky And Precipitation:** Cloud cover percentage and total precipitation.
- **Hourly Detail (Optional):** Hourly wind speed, wind direction, gusts, temperature, relative humidity, cloud cover, and precipitation during contest hours so viewers can see how conditions changed throughout the day.

### Public Site Display

On published contest results pages, the weather snapshot is presented as a compact summary associated with the contest dates (for example: _Wind 8–14 mph (G21) NW, High 74°F / Low 58°F, Mostly Clear_). When hourly detail is available, viewers may optionally expand it to inspect wind and condition trends across the flying day.
