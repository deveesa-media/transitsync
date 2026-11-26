# TransitSync Flutter completion log

## Repository facts checked

- Branch: `feature/real-data`; app entry points are `lib/main_passenger.dart` and
  `lib/main_admin.dart`, bootstrapped by `lib/core/app/bootstrap.dart` (there is
  no `lib/main.dart`).
- Riverpod, `shared_preferences`, `flutter_map`, `latlong2`, and `fl_chart` are
  already in `pubspec.yaml`; `geolocator` was added in Phase 1 and
  `connectivity_plus`/`share_plus` in Phase 2. Existing settings are read synchronously from shared
  preferences by `settingsProvider`; the settings UI is `SettingsPanel`.
- Both `lib/admin/` and `lib/passenger/` are present. Shared startup is in
  `lib/core/app/bootstrap.dart`, not a root-level `lib/main.dart`.
- Reusable UI exists: `AsyncView`, `TransitAppBar`, `place_picker_sheet.dart`,
  `station_picker_sheet.dart`, `context_extensions.dart`, and the theme tokens.
  Four ARB locales exist: Arabic, English, French, and Spanish. Android exists;
  no iOS directory was found.
- AI output files found under `../ai/results/`: `metrics.json`,
  `model_comparison.csv`, `day_type_index.csv`, `cv_summary.csv`,
  `cv_folds.csv`, `peak_hours_by_route.csv`, `route_ranking.csv`,
  `avg_daily_by_day_of_week.csv`, and analysis images. The AI README and
  metadata identify these as synthetic. There is no tabular hourly forecast
  output or vehicle-capacity output.
- `simulation/` contains only `.gitkeep`; there are no traditional-vs-TransitSync
  simulation results. `assets/data/` has transit datasets but no AI metrics yet.
- The requested initial checkpoint was committed as `b872e14` before Flutter
  changes; this included the already-staged workspace changes.

## Work checklist

- [x] Phase 0 — checkpoint, confirm project facts, fix the two const warnings,
  and record discovered AI data. Files: `lib/core/data/json_transit_repository.dart`,
  `lib/passenger/screens/settings_screen.dart`, `PROGRESS.md`.
- [x] Phase 1 — persisted preferences, first-run onboarding, and settings.
  Added `PreferencesService`, a Riverpod service provider, first-run routing,
  six setup steps, settings controls, place selection, and foreground location
  permission. Files: `lib/core/services/preferences_service.dart`,
  `lib/core/providers/settings_provider.dart`,
  `lib/passenger/screens/onboarding_screen.dart`,
  `lib/passenger/router.dart`, `lib/core/widgets/settings_panel.dart`,
  `lib/l10n/app_*.arb`, `test/preferences_service_test.dart`, Android manifest.
- [x] Phase 2 — added API response caching with bundled-data fallback, an offline
  status banner, persisted named places, saved route snapshots, station/line
  favorites, recent-trip history (deduplicated and capped at 20), and saved-items
  UI. Station source badges use the dataset's existing `source` field. Files:
  `lib/core/services/api_service.dart`,
  `lib/core/services/local_transit_services.dart`,
  `lib/core/providers/local_transit_provider.dart`,
  `lib/core/providers/connectivity_provider.dart`,
  `lib/core/widgets/offline_banner.dart`,
  `lib/core/models/local_transit_data.dart`,
  `lib/core/models/network.dart`,
  `lib/core/models/preferred_place.dart`,
  `lib/core/models/trip.dart`,
  `lib/passenger/screens/saved_items_screen.dart`,
  `lib/passenger/screens/search_screen.dart`,
  `lib/passenger/screens/results_screen.dart`,
  `lib/passenger/screens/trip_detail_screen.dart`,
  `lib/passenger/screens/map_screen.dart`,
  `lib/passenger/router.dart`, `lib/passenger/screens/home_screen.dart`,
  `lib/l10n/app_*.arb`, and `test/local_transit_services_test.dart`,
  `test/api_service_offline_test.dart`. Validation: targeted tests including
  `transit_data_contract_test.dart` passed; `flutter analyze` reported no issues.
- [x] Phase 3 — added a Haversine-based nearest-station service with iterative
  bounding-box narrowing, transport filters (including tram and ferry), walking
  time/range estimates from settings, current-location and manual-map selection,
  live walking progress with arrival notification, and map focus/navigation.
  Config: nearest-results limit and arrival radius in `lib/core/config/app_config.dart`.
  Files: `lib/core/services/nearest_station_service.dart`,
  `lib/core/services/location_service.dart`,
  `lib/core/providers/nearby_stations_provider.dart`,
  `lib/passenger/screens/nearby_stations_screen.dart`,
  `lib/passenger/screens/map_screen.dart`, `lib/passenger/screens/home_screen.dart`,
  `lib/passenger/screens/search_screen.dart`, `lib/passenger/router.dart`,
  `lib/core/models/enums.dart`, `lib/core/widgets/mode_ui.dart`,
  `lib/core/data/json_transit_repository.dart`, `lib/l10n/app_*.arb`, and
  `test/nearest_station_service_test.dart`. Validation: Haversine/filter/range
  tests, a 10,000-station performance check (<1 second), the transit data
  contract tests, and `flutter analyze` all passed. GPS/arrival behavior still
  requires the Android device checks below.
- [x] Phase 4 — added the operator AI dashboard using only copied, synthetic AI
  outputs: test/validation WAPE comparison, stored metrics, route filters, and
  synthetic peak-hour/ranking summaries. Hourly forecast/capacity, heatmap, and
  traditional-versus-TransitSync comparison show explicit unavailable states
  because those files/results do not exist. Added a transparency view that
  calculates transit-record source shares separately from the synthetic AI
  notice, and share/import codes that preserve full saved-trip snapshots.
  Admin navigation now includes AI insights and routes to transparency,
  comparison, map, and nearest stations; trip search is hidden on admin nearby
  results. Files: `assets/data/ai_metrics.json`,
  `assets/data/model_comparison.csv`, `assets/data/peak_hours_by_route.csv`,
  `assets/data/route_ranking.csv`, `assets/data/source_config.json`,
  `assets/data/DATA_CONTRACT.md`, `pubspec.yaml`,
  `lib/admin/screens/ai_dashboard_screen.dart`,
  `lib/admin/screens/comparison_screen.dart`,
  `lib/admin/screens/transparency_screen.dart`, `lib/admin/router.dart`,
  `lib/admin/screens/admin_shell.dart`,
  `lib/core/{data/ai_results_repository.dart,models/ai_results.dart,providers/ai_results_provider.dart,services/transparency_service.dart,services/saved_route_codec.dart}`,
  `lib/core/widgets/data_source_badge.dart`,
  `lib/passenger/screens/{nearby_stations_screen.dart,saved_items_screen.dart,trip_detail_screen.dart}`,
  `lib/l10n/app_*.arb`, generated localizations, and
  `test/{transit_data_contract_test.dart,local_transit_services_test.dart}`.
  Validation: AI data-contract tests and saved-route codec tests passed;
  `flutter analyze` reported no issues.
- [x] Phase 5 — startup now waits for persisted settings, saved places, and the
  transit dataset before dismissing the splash (2.6-second animation minimum,
  6-second maximum wait, and an error/timeout fallback). Replaced generic
  loading spinners with theme-based skeletons, expanded Home with one-tap saved
  destination prefill, recent trips, favorites and saved routes, completed
  source badges for those station views, and
  added a responsive operator pitch screen whose model comparison and relative
  WAPE change are computed from the copied result file. Small-screen operator
  navigation groups secondary views under More. Files:
  `lib/core/providers/startup_provider.dart`,
  `lib/core/motion/splash_overlay.dart`,
  `lib/core/widgets/{async_view.dart,skeleton_loader.dart,data_source_badge.dart}`,
  `lib/core/services/ai_comparison_service.dart`,
  `lib/admin/screens/pitch_screen.dart`, `lib/admin/router.dart`,
  `lib/admin/screens/admin_shell.dart`,
  `lib/passenger/screens/{home_screen.dart,search_screen.dart,results_screen.dart,saved_items_screen.dart}`,
  `lib/passenger/widgets/place_picker_sheet.dart`, `lib/passenger/router.dart`,
  `lib/l10n/app_*.arb`, generated localizations, and
  `test/ai_comparison_service_test.dart`. Validation: full `flutter test`
  passed (62 tests); `flutter analyze` reported no issues.

## Fixes

- [x] Part 1 — fixed the saved-route import crash by moving the text controller
  into a stateful dialog that owns its lifecycle. Empty, corrupt, and malformed
  route payloads now show a translated inline error without closing the dialog;
  duplicate routes are reported without overwriting the saved copy, and a
  clipboard paste action is available. The codec normalizes malformed nested
  route structures to `FormatException`. Files: `lib/passenger/screens/saved_items_screen.dart`,
  `lib/core/services/saved_route_codec.dart`, `lib/l10n/app_*.arb`,
  generated localizations, and `test/saved_route_import_test.dart`.
- [x] Part 2 — made the splash start after its first rendered frame and wait
  for both startup readiness (or the six-second fallback) and the 2.6-second
  minimum animation. Reduced-motion mode shows a static splash for 400 ms;
  dismissal fades out, and tapping only completes the animation without
  bypassing readiness or the minimum. Files: `lib/core/motion/splash_overlay.dart`
  and `test/splash_overlay_test.dart`.
- [x] Part 3 — added shared motion duration/curve tokens and applied them to
  existing animation widgets. Passenger and admin routes now share the same
  RTL-aware fade/slide transition; results, saved-item, and nearby lists stagger
  only their first eight keyed items and retain them across scrolling. Save and
  favorite icons scale-switch, with reduced-motion behavior covered by tests.
  Files: `lib/core/motion/`, both routers, related passenger/admin screens and
  widgets, and `test/motion_tokens_test.dart`.

## Fixes — map and data quality

- [x] Part 1 — traced the blank map background to a missing repeated-tile-error
  fallback; the motion-system changes did not touch `TileLayer`. The OSM tile
  URL and `userAgentPackageName` (`com.transitsync.app`) are valid for this app,
  but the main Android manifest lacked `INTERNET`. Added the permission,
  repeated-error counter, theme-colored map background fallback, a small
  translated retry message above the map, and zoom-based marker sampling while
  preserving polylines and station markers. Alexandria has 174 stations and
  one train line record, but that line has no shape and there are no tram
  routes, so no route geometry is drawn; no geometry was fabricated. Files:
  `lib/passenger/screens/map_screen.dart`, `android/app/src/main/AndroidManifest.xml`,
  `lib/l10n/app_*.arb`, generated localizations, and
  `test/map_screen_test.dart`. Validation: `flutter analyze` passed with no
  issues and the full `flutter test` suite passed (72 tests).
- [x] Part 2 — added `tools/audit_data.py`, which emits a JSON audit grouped by
  city/source, including invalid-name details and exact-name duplicate
  candidates. On the untouched 13,184-station dataset it found 8,557 missing
  Arabic names, 8,616 stations with at least one invalid name field, and 3,394
  duplicate-name candidate groups; only five Egyptian records lack `name_ar`.
  Candidate groups are audit leads only and do not imply a merge. The app now
  preserves missing translations rather than copying English into Arabic,
  labels English-only names in Arabic, and displays a translated placeholder
  for empty, numeric-only, `Unnamed`, symbol-only, or corrupted names. The
  existing place picker and station picker search all available language
  values; the station picker now includes bilingual search. No dataset fields
  or `DATA_CONTRACT.md` entries changed. Files: `tools/audit_data.py`,
  `lib/core/data/json_transit_repository.dart`,
  `lib/core/widgets/{station_name_label.dart,async_view.dart}`,
  passenger station-name views and pickers, `lib/l10n/app_*.arb`,
  generated localizations, and `test/{transit_data_contract_test.dart,station_name_label_test.dart,station_picker_sheet_test.dart}`.
  Validation: `flutter analyze` passed with no issues and full `flutter test`
  passed (76 tests).
- [x] Part 3 — added `tools/clean_data.py` with an original backup at
  `tools/backup/transit_data.original.json`. It merges only valid-name records
  with a shared transport type and distance strictly below 50 m, prefers
  `official` then `open_data` then `osm`, unions types, and remaps all line and
  route station references. The reproducible cleanup changed stations from
  13,184 to 10,096: 3,088 records merged across 2,487 groups, and 3,071 line
  station references remapped; routes remain empty. A repeat dry-run reports
  zero remaining matching groups. `DATA_CONTRACT.md` and the contract tests
  now document/check the merge rule, metadata counts, retained references, and
  sourced line shapes. JSON field names/schema were not changed. Files:
  `tools/clean_data.py`, `tools/backup/transit_data.original.json`,
  `assets/data/transit_data.json`, `assets/data/DATA_CONTRACT.md`, and
  `test/transit_data_contract_test.dart`. Validation: `flutter analyze` passed
  with no issues and full `flutter test` passed (78 tests).
- [x] Part 4 — extended `tools/clean_data.py --egypt-only` to retain only
  Egyptian stations/lines and routes whose endpoints are retained, remove
  unreferenced foreign source metadata, and synchronize `source_config.json`.
  Reproduced from the preserved original: stations 13,184 → 10,096 after
  deduplication → 3,210 Egypt-only; lines 747 → 8; routes remain 0. Filtering
  removed 6,886 stations and 739 lines: Dubai (71/7), Istanbul (344/23),
  London (1,697/251), Mexico City (226/17), Nairobi (33/7), New York
  (1,183/77), Paris (1,456/193), Singapore (189/9), and Tokyo (1,687/155).
  There are no orphan station references; source metadata and transparency
  sources were reduced from 25 to the 3 sources used by retained records.
  The original source configuration is backed up at
  `tools/backup/source_config.original.json`. The city selector now shows the
  data-provided English city name, station count, and a translated limited-data
  note below 20 stations; it remembers the last city. Stale saved home/work
  places, places, routes, recent trips, and favorites remain stored and display
  an unavailable label instead of being silently removed or causing a crash.
  `DATA_CONTRACT.md` and the contract test document/assert Egypt-only scope and
  active provenance; no JSON field names/schema were changed. Files:
  `tools/clean_data.py`, `tools/backup/source_config.original.json`,
  `assets/data/{transit_data.json,source_config.json,DATA_CONTRACT.md}`,
  `lib/core/services/preferences_service.dart`,
  `lib/core/widgets/settings_panel.dart`,
  `lib/passenger/screens/{map_screen.dart,home_screen.dart,saved_items_screen.dart}`,
  `lib/l10n/app_*.arb`, generated localizations, and related tests. Validation:
  `flutter analyze` reported no issues and full `flutter test` passed (80 tests).

## Fixes — Minya coverage (in progress; Overpass blocked)

- [x] Added `tools/audit_coverage.py`. On the Egypt-only file it reports 3,210
  stations, 8 lines, and 28 city labels. The Minya city label has 19 station
  rows (9 train, 10 bus) and no lines; the records currently use Cairo/Geofabrik
  source references, not `osm_eg-minya`. This replaces the earlier assumption
  that only one Minya station exists.
  Lowest-coverage city labels (all currently have 0 lines):

  | City | Stations | Type counts |
  |---|---:|---|
  | North Sinai | 1 | bus 1 |
  | Shubra El-Kheima | 2 | metro 2 |
  | New Valley | 4 | train 2, bus 2 |
  | Beheira | 6 | train 5, bus 1 |
  | Fayoum | 10 | train 6, bus 4 |
  | Beni Suef | 12 | train 10, bus 2 |
  | Port Said | 12 | train 8, bus 3, ferry 1 |
  | Ismailia | 13 | train 11, bus 2 |
  | Monufia | 16 | train 13, bus 3 |
  | Sohag | 18 | train 6, bus 11, ferry 1 |
  | Assiut | 19 | train 6, bus 13 |
  | Gharbia | 19 | train 12, bus 7 |
  | Kafr El-Sheikh | 19 | train 13, bus 6 |
  | Minya | 19 | train 9, bus 10 |
- [x] Added `tools/fetch_osm_region.py` with one Overpass POST per run, a
  90-second client timeout, explicit TransitSync User-Agent, station/route tag
  parsing, ODbL source metadata, a default report-only mode, and an opt-in
  reference-safe merge using the existing <50 m/name/type deduplication rule.
  Added offline parser/merge tests; `python -B tools\test_fetch_osm_region.py`
  passes all three tests, including ID remapping and orphan-reference checks.
- [ ] Overpass collection and data merge are blocked: the request to
  `https://overpass-api.de/api/interpreter` returned HTTP 502. The script made
  no dataset changes. Whether `العزبة` exists in the live Minya OSM response is
  therefore unverified; no absence/presence claim or station data was
  fabricated.
- [x] Added the translated >10 km nearby-station warning, manual station
  selection, shareable missing-station report with current coordinates, and
  widget tests. `tools/fetch_osm_region.py` now accepts repeatable `--endpoint`
  values and retries built-in Overpass servers after a failure. Live OSM
  collection remains unverified; no station records or dataset files changed.
  Review `azba_matches` and fetched station coordinates in its JSON output;
  only after verification, rerun with `--apply` to update the dataset and
  `source_config.json`.

## AI data contract required from the AI team

- Current files are only aggregate metrics/model comparisons and analysis
  summaries. The app can show these with a simulation badge, but cannot draw
  hourly predicted demand versus capacity or a heatmap from the current files.
- Needed for the forecast chart/heatmap: a JSON or CSV export with one row per
  line and timestamp/hour, predicted passengers/crowding, and capacity if
  capacity comparison is expected. Preserve the AI team's field names in the
  export contract.
- Needed for traditional-vs-TransitSync comparisons: simulation result rows
  containing the exact metric name, baseline value, TransitSync value, unit,
  and run/source metadata. No values will be fabricated in the app.
- Proactive saved-line crowd alerts remain deferred: the current transit data
  contract has no crowd/load field, and `JsonTransitRepository` returns no line
  statuses. Adding alerts without a sourced status feed would invent live data.

  ## Phase 6 — local passenger features (started)

  - [x] Feature 1 — added local carbon-impact estimates using only exact,
    unique matches to sourced station names and coordinates. Each ride distance
    uses Haversine between boarding and alighting stations, explicitly labeled
    approximate and straight-line; ambiguous stations and unsupported modes
    show unavailable rather than a guessed value. Factors are named in
    `lib/core/config/emission_factors.dart`: 2024 UK DESNZ factors (average
    petrol car, local bus, national rail, London Underground) and EPA 2024's
    average urban-tree uptake. These are marked approximate and not Egypt-specific.
    Users explicitly record completed journeys locally, once per trip; merely
    viewing a route does not change the cumulative total. Added a shared,
    non-error `BackendPendingNotice` for the city-wide carbon card and future
    server-dependent screens. The bundled dataset has zero timetable routes;
    no station coordinates or journey distances are invented.
    Sources: DESNZ 2024 conversion factors
    (https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2024)
    and EPA 2024 equivalencies methodology
    (https://www.epa.gov/energy/greenhouse-gas-equivalencies-calculator-calculations-and-references).
    Added proposed JSON/endpoints for city impact, live sharing, feedback,
    driver ratings, and consent-based automatic safety notifications to
    `assets/data/DATA_CONTRACT.md`. No server code or new package was added.
  - [ ] Feature 2 — local meeting-point selection and ranking not started.
  - [x] Feature 3 — added an offline fake-call flow from Home with an editable
    caller and 1–3600 second delay (defaults: “اتصال وارد”, 10 seconds), both saved
    locally in `PreferencesService`. The incoming-call screen uses neutral,
    theme-based UI, a repeated haptic and audio ringtone, answer/decline
    controls, and an elapsed call timer. Added `audioplayers` because Flutter's
    one-shot system alert sound cannot loop a bundled ringtone; the original
    WAV was generated locally by `tools/generate_fake_call_tone.py` rather than
    copied from a copyrighted source. Its original ring pattern is two
    overlapping 440/480 Hz sine pulses with smooth 30 ms fades and a
    1.5-second
    pause. Audio errors are logged and do not stop vibration. All feature text
    is translated in Arabic, English, French, and Spanish. If the delay expires
    while the app is backgrounded, the app shows an in-app notice when resumed;
    no OS notification is sent and no notification package was added. Widget
    tests cover delay, persisted edits, incoming-call display, and ring-effect
    lifecycle. The default caller label and Arabic wording are neutral. The
    admin sign-in remains unavailable until authentication is connected; no
    sample credentials are accepted.
  * Meeting point: added locally computed suggestions from verified station
    coordinates, selected/map-shared starting locations, user walking speed,
    and departure time. The interface shows the top three walking-only
    estimates as approximate, with source labels, waiting differences, map
    markers, WhatsApp sharing, and a copy fallback. Transit arrival times remain
    unavailable because the current trip repository has no timetable records.
    Service and location-code tests pass; the next pending feature is safety
    scoring.
  * Safety-ranked search: added named weights and scores from actual walking
    distance to the nearest station, departure time, and selected station data
    source. Optional verified `lit` values are preserved; missing values remain
    unknown and reduce confidence. Results include factor reasons, confidence,
    a no-guarantee disclaimer, and backend-pending driver-rating/live-lighting
    notices. Scoring and contract tests pass; passenger feedback is next.
  - [ ] Feature 4 — estimated safe-trip scoring not started.
  - [x] Feature 5 — added local trusted contacts with explicit, revocable
    consent and edit/delete controls. Trip details monitor sourced destination
    coordinates while open, trigger an arrival or expected-duration + 15-minute
    in-app prompt, and open a prefilled WhatsApp link; the rider must press
    Send. No background tracking, automatic send, or location upload is used.
    Added `url_launcher` to open the external `wa.me` link and check whether
    WhatsApp can handle its scheme; if unavailable, the UI offers to copy the
    message. Coverage includes contact persistence, message URL encoding, and
    simulated arrival/delay positions.
  - [ ] Feature 6 — live-share consent UI and disconnected service not started.
  - [ ] Feature 7 — local feedback queue and admin view not started.
  - [ ] Feature 8 — driver eligibility logic and backend-pending UI not started.

## Device checks

- Airplane-mode check (pending): install/run on Android arm64, load the home
  screen and a route once online, enable airplane mode, reopen the app, and
  confirm bundled transit data, cached API data, saved routes, and the offline
  banner remain usable. Re-enable networking and confirm the banner clears.
- GPS check (pending): test permission denied, GPS disabled, and arrival
  geofence on a physical Android device.
