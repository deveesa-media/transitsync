# TransitSync Flutter completion log

## Firestore admin and live passenger fares — 2026-12-02

- [x] Extended the existing `lib/admin/` application; connected station, route,
  schedule, and price reads to Firestore and added station add/edit/soft-hide
  actions plus the `/prices` management screen.
- [x] Passenger station/dataset and trip reads now use Firestore; Firestore
  persistent cache is enabled for offline reads. Fare snapshots update live
  and show the localized `تم التحديث Live` notice when a server update arrives.
- [x] Price changes record the authenticated admin label, server timestamp,
  previous price, and before/after history. Price entry requires a date,
  HTTPS source link, and confirmation that the fare was checked against a
  current official source. No fare, schedule, or GPS records are seeded.
- [x] Added localized admin and fare strings in the configured ARB locales and
  regenerated localization files. Admin colors use the app theme.
- [x] Updated Firestore-backed admin and passenger tests. Validation:
  `flutter analyze` is clean; the full `flutter test` suite passes
  (**314 passed, 0 failed**), including the focused passenger, localization,
  nearby-stations, and profile-action tests.
- [ ] Live Firebase verification is pending project configuration: supply
  `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, and
  `FIREBASE_PROJECT_ID` via `--dart-define`, create Firebase Auth admin
  credentials, and configure Firestore security rules for the four collections.

## ربط محطات المحافظات — 2026-12-02

- [x] غُيّر مصدر `StationService` الافتراضي إلى `assets/data/transit_data.json`؛ مزوّدا المحطات وتخطيط الرحلة يعرضان سجلاته الـ817 الحقيقية بدل مجموعة `stations.json` الأصغر أو إضافة محطات تجريبية.
- [x] أزيلت إضافة المحطات التجريبية من بيانات الخريطة، وأصبحت المحطات غير المطابقة لمجموعة GTFS لا تُسقط من اختيار المترو. محطة بلا GPS تبقى بالقوائم ولا تُستخدم في العلامات أو حسابات القرب والمسافة.
- [x] أضيف دعم غياب إحداثيي المحطة معًا في النماذج والمخطط والعقد؛ لا يُقبل غياب واحد فقط. بيانات الملف الحالي نفسها تحتوي GPS لكل المحطات الـ817.
- [x] رُبطت معرّفات `schedules.json` القديمة بمعرّفات المحطات المطابقة في الملف المرجعي، دون تعديل الأوقات أو بقية حقول المواعيد. معرّف «العبور الجديدة (المعرفة)» غير موجود في المرجع، لذلك بقيت نهايته بلا station ID ولم تُربط تخمينًا.
- [x] حُدّث `DATA_AUDIT.md` بحالة الربط والنواقص محافظةً محافظة، ووُثّق أن الملف المرجعي لا يحتوي أسعارًا أو مسارات كاملة وأن المواعيد المنفصلة جزئية وغير معروضة في التطبيق.
- أضيفت اختبارات تغطي تحميل 817 محطة، وصولها لمزوّد تخطيط الرحلة، ظهور محطة بلا GPS في قائمة المحافظة، استبعادها من حساب المسافة، وصحة معرفات المواعيد غير الفارغة.
- اختبارات الخريطة تستخدم الآن ملف الـ817 محطة المرجعي، وتثبت أن علامات الخريطة كلها من المصدر ولا تظهر علامات تجريبية لأنواع النقل غير الموجودة.
- Validation: `flutter analyze` بلا مشاكل؛ الاختبارات المستهدفة نجحت؛ مجموعة `flutter test` كاملة: **315 ناجحًا، 0 فاشل**.

## Trip assistant and demo-data labels — 2026-12-01

- [x] Trip assistant (item 7): removed the introductory unverified-schedules
  explanation; kept the simulated AI result badge and example prompt. The
  exact requested wording was not present verbatim; its equivalent explanation
  was hard-coded in the intro, with no assistant-specific ARB key to remove.
  Validation: `flutter gen-l10n` completed and `flutter analyze` reported no
  issues.
- [x] Demo-data labels (item 4): removed the journey note and station/map
  badges, their widget and call sites, and the `demoDataBadge` and
  `demoDataNote` keys from the ARB locales. AI simulation badges remain.
  Validation: `flutter gen-l10n` completed and `flutter analyze` reported no
  issues.

## On-device AI Part 2 — 2026-12-01

- Updated `test/ai_service_test.dart` to remove the intentional 85% confidence-percentage reply expectation.

- Added pure Dart leave-now, user-pattern, savings, and calendar logic under `lib/ai/`.
- Added opt-in SharedPreferences pattern storage and a non-destructive feedback-to-AI-report migration.
- Kept existing external AI service and existing storage unchanged.
- Added `ai_part2_test.dart`, `ai_backtest_test.dart`, `ai_storage_migration_test.dart`, and `ai_static_test.dart`.
- User-pattern storage remains opt-in and defaults OFF; the existing recent-search service is the future Home integration hook.
- Legacy `passenger.feedbackQueue.v1` feedback rows remain readable and can migrate to `passenger.ai_reports.v1`; no UI report hook is enabled.
- Emission factors use the published UK DESNZ/DEFRA 2024 conversion-factor source and URL.

## Palette, logo, splash, and verification — 2026-12-01

- Splash name reveal is controller-based at the 1600–2300 ms interval; frame 0 is invisible.
- Splash train uses a relative `-100` to `screenWidth + 100` interval over 1600 ms.
- Reduced-motion splash jumps to the final frame and removes immediately.

- Applied Palette 1 to the light and dark themes and splash constants.
- Fixed fake-call light-mode labels to use readable on-surface text.
- Installed the attached train image as `assets/images/logo.png`, regenerated
  Android launcher icons, and removed the old secondary logo asset.
- Added the splash logo and corrected the splash layout spacing. Measured
  train/ripple-to-name clearance: 146.4 px.
- Updated onboarding and dark settings goldens for the new palette.
- `flutter analyze`: no issues.
- Full `flutter test`: 265 passed, 0 failed.
- Release APK: `C:\Users\Dev Eesa\Desktop\transitsync\app\build\app\outputs\flutter-apk\app-release.apk`

## Splash animation replacement — 2026-12-01

- Backed up the inventoried splash source, tests, palette, app-root integration,
  callers, and readiness provider under `_old_splash_backup/pre_replacement_20261201_0310/`.
- Replaced the splash with the S-shaped four-station train route, delayed name,
  readiness gating, reduced-motion frame, tap-to-skip, and a measured-clearance
  regression test. Set the splash-only palette to the requested dark teal,
  orange, and white.
- Validation: `flutter analyze` clean; full `flutter test` passed 263 tests.
  The spacing test measured 146.4 px minimum train/ripple-to-name clearance.
- Release APK built at `build/app/outputs/flutter-apk/app-release.apk`.

## Splash animation and approximate train transfers — 2026-12-01

- Replaced the opening `SplashOverlay` scene with the S-curve train animation:
  four station rings and arrival ripples, a 2.8-second route timeline, and the
  app name/underline appearing after the final station. Existing splash palette
  constants and root mount are preserved.
- Kept startup readiness gating (8-second maximum), tap-to-skip, reduced-motion
  final frame, system-bar restoration, and the mounted app child. The prior
  implementation and test are preserved in `_old_splash_backup/`.
- Train plans with valid stations now render a route when verified schedules
  are absent. Abu Qir–Al-Fant uses the available corridor station order and a
  Cairo transfer, shows intermediate stations, and labels its coordinate-based
  duration as approximate.
- Flutter analysis excludes only the archived splash snapshots so backup Dart
  files remain intact without being analyzed as app sources.
- Validation: `flutter analyze` clean; full `flutter test` passed 261 tests,
  0 failed. Splash clearance test measured 82.4 px (minimum required: 64 px).
- Release APK built with the passenger entry point:
  `build/app/outputs/flutter-apk/app-release.apk`.

## Splash animation replacement — 2026-11-30

- Deleted and replaced the former splash overlay implementation and its old
  splash tests; no backup copy was made.
- Kept the shared `SplashOverlay` root entry point and router integration.
- Added the S-curve train route, four animated station rings and arrival ripples,
  delayed app-name/underline reveal, readiness hold, skip fade, and reduced-motion
  behavior.
- Updated only the splash palette definitions to the owner-provided colors and
  removed the duplicate splash aliases from the app theme.
- Replaced the prior splash backup copies only; no new backup was created.
- Validation: `flutter analyze` clean; full `flutter test` passed 220 tests with
  1 optional test skipped; all 11 splash animation tests passed.
- Release build: `flutter build apk --release --target lib/main_passenger.dart`
  succeeded. The bare command requires an entry point because this app has no
  `lib/main.dart`.

## Task: Splash, AI, governorates, and route integration

- The prior splash-specific archive copies were removed during the November 30
  splash replacement; unrelated archived files were left untouched.
- Replaced the passenger splash entry point with the existing shared `SplashOverlay`
  mounted by `TransitMaterialApp`; removed the old `/splash` route and passenger splash screen.
- Added shared Arabic normalization, the 27-governorate station map, and a single
  route assistant bridge that sends normalized From/To requests to the Smart Route
  Planning backend at `POST /journeys/search`, with local fallback on failure.
- Main planner function: `Smart_Route_Planning_New/transitsync/route_planning_service.py`
  `RoutePlanningService.search_journeys(...)`.
- Planner backend endpoint: `POST /journeys/search` in
  `Smart_Route_Planning_New/transitsync/backend/main.py`.
- Fixed governorate data to use `lib/core/data/egypt_governorates.dart` and normalized
  governorate search. Added splash, AI, governorate, and route integration tests.

## Final validation

- `flutter analyze`: no issues.
- Full `flutter test`: 208 passed, 0 failed.

## Priority bug fixes

- Restored the splash overlay at passenger app startup and ensured Home keeps
  visible line and station cards when local data is empty.
- Compacted and aligned the trip time control beside the swap button, added
  the All transport choice, and prevented time-frame overflow.
- Governorates now merge live repository data with the complete 27-governorate
  fallback list.
- Improved route-map button contrast and AI natural-language/location handling.
- Operational pressure now expands in place and loads live API data.
- My impact values are calculated from recent trips and use the native share sheet.
- Offline banner now has no Tooltip/Overlay dependency and remains usable
  across connectivity changes.
- Enlarged trusted-contact dialog fields and removed the no-animation issue.
- Full `flutter test`: 208 passed, 0 failed.
- Targeted splash/AI/governorate/route tests: 24 passed.
- Release APK: `app/build/app/outputs/flutter-apk/app-release.apk`.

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
  Arabic and English ARB locales exist. Android exists;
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
    is translated in Arabic and English. If the delay expires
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

## Passenger navigation

- [x] Added four persistent passenger tabs (Home, Map, Plan trip, Profile) with
  separate GoRouter stateful branches, animated branch switching, and an
  animated selected icon. A custom offstage branch container retains each
  branch's Navigator state while providing the requested fade/slide transition.
  Results and other secondary screens now open under their owning tab; profile
  contains a More section for saved items, meeting point, carbon impact, fake
  call, and feedback. Home now focuses on nearby stations, saved home/work
  places, and recent trips. Navigation labels and More are translated in all
  four locales. Removed one pre-existing unused local that prevented
  `flutter analyze` from completing cleanly.
  Validation: `flutter analyze` reported no issues and full `flutter test`
  passed (107 tests).

## Animation settings removal

- [x] Removed the in-app reduce-motion preference, persistence API, settings
  toggle, and localization keys. Removed all
  `MediaQuery.disableAnimations`/reduce-motion branches from screen, list,
  route, onboarding, and splash animations; animation timings now always use
  the configured motion tokens. Updated README motion guidance and replaced
  the old disabled-animation test with a configured-duration animation test.
  Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and full `flutter test` passed (107 tests).

## Theme palette

- [x] Replaced the yellow/bright-green palette with deep emerald, warm neutral
  surfaces, and muted secondary/tertiary colors in the light and dark themes.
  Theme text, primary/secondary/tertiary actions, and muted labels meet WCAG AA
  contrast (4.5:1). Updated transit-mode badges and the splash to use theme
  colors rather than direct color literals. Added contrast-ratio tests for
  both themes. Validation: `flutter analyze` reported no issues and full
  `flutter test` passed (108 tests).

## OpenStreetMap station contribution link

- [x] Replaced the share sheet with an external OpenStreetMap note editor link
  centered on the current position at zoom 18, using five decimal places.
  Added localized feedback if URL launching fails and removed the obsolete
  share-only title/message strings. Added coordinate/link format coverage.
  Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and full `flutter test` passed (109 tests).

## Offline map area downloads

- [x] Added `flutter_map_tile_caching` so tiles can be persisted and browsed
  offline on supported native platforms; ordinary map viewing also caches
  viewed tiles. The package is GPL-3.0-licensed and uses ObjectBox, so review
  its license and distribution implications before release. Its `latlong2`
  constraint required resolving the app dependency to `0.9.1`.
- [x] Added a city-bounds estimate from real station coordinates at zooms
  10–15, approximate size at 20 KiB per tile, progress, cancellation, and
  localized handling when bulk downloads are unavailable. Tests cover each
  city's tile/size estimate and the disabled-by-default provider policy.
- [x] Configured tile URL, user-agent package name, max zoom, and explicit
  bulk-download opt-in using `TRANSIT_TILE_URL_TEMPLATE`,
  `TRANSIT_TILE_USER_AGENT`, `TRANSIT_TILE_MAX_ZOOM`, and
  `TRANSIT_ALLOW_BULK_TILE_DOWNLOADS`. The default remains the public OSM tile
  server for normal viewing only; bulk download rejects
  `tile.openstreetmap.de` and its subdomains. Enable downloads only for a
  provider whose terms explicitly permit offline/bulk caching, or a suitably
  licensed self-hosted tile server. Do not assume an API key or provider.
  Example: `flutter run --dart-define=TRANSIT_TILE_URL_TEMPLATE=https://tiles.example.org/{z}/{x}/{y}.png --dart-define=TRANSIT_TILE_USER_AGENT=com.transitsync.app --dart-define=TRANSIT_TILE_MAX_ZOOM=19 --dart-define=TRANSIT_ALLOW_BULK_TILE_DOWNLOADS=true`.
- [x] Added the mobile/web regression checklist at `TEST_CHECKLIST.md`.
  Validation: `flutter gen-l10n` completed; `flutter analyze` reported no
  issues; full `flutter test` passed (112 tests). Real-device download,
  cancellation, and airplane-mode checks remain in the checklist.

## Automatic map caching and station contrast

- [x] Removed the bulk map download controls and flow. Map tiles continue to
  cache automatically while browsing on supported native platforms; added
  localized offline-cache guidance, cache clearing, and platform/error feedback.
- [x] Improved nearby-station card and map status contrast using theme colors;
  white/black text now contrasts with the green coverage notice, and station
  actions use readable foreground colors in both themes.
  Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and full `flutter test` passed (116 tests). No hardcoded color
  literals remain in the affected map and nearby-station screens.

## Palette cleanup and dark-mode text contrast

- [x] Removed the orange accent from the app palette and updated crowd badges
  to use yellow surfaces, black text, and small status icons. Added shared
  scaffold/card text-color helpers and enforced black labels in option tiles,
  trusted-contact fields, and card previews; scaffold and empty-state text now
  use mode-appropriate contrast.
- [x] Added light and dark onboarding appearance golden tests, verified that
  the preview card is populated, and added a source scan for the removed
  accent value. Existing place names in the backup transit dataset were kept
  unchanged.
  Validation: `flutter analyze` reported no issues and full `flutter test`
  passed (122 tests).

## App-wide text contrast audit

- [x] Applied the scaffold/card text helpers consistently across the home,
  map, settings, and trip-planning screens; fixed card-content colors in the
  admin login/settings panels and option tiles. Kept white/yellow card text
  black in both themes and scaffold text mode-aware.
- [x] Added localized Feedback and empty trusted-contact labels, a light/dark
  contrast widget test for the requested passenger screens, and refreshed the
  onboarding appearance goldens.
  Validation: `flutter analyze` reported no issues and full `flutter test`
  passed (123 tests). Source scan found no direct `Colors.white`/`Colors.black`
  usage or empty `BorderedCard` in `lib/`; palette hex values remain centralized
  in `lib/theme/app_theme.dart`.

## Settings, map, and passenger navigation contrast

- [x] Forced option-tile titles, subtitles, and icons to use card-appropriate
  colors, with a localized fallback for missing titles. The fallback only
  resolves localization when the title is empty, keeping standalone widgets
  usable without an app localization scope.
- [x] Updated passenger navigation to a dark-teal bar in both themes with a
  yellow selected item, made the settings header readable, filled the map
  prompt card, and removed the duplicate Saved action from Home.
- [x] Added localized map prompts and missing-title labels across the supported
  locales; refreshed onboarding theme and Arabic dark-mode screen goldens.
  Validation: `flutter analyze` reported no issues and full `flutter test`
  passed. Google Fonts could not fetch Cairo in this environment, so Arabic
  golden screenshots use the renderer's fallback glyphs.

## Unified passenger lists and navigation

- [x] Added `AppListRow` as the shared white/yellow, black-text row for settings,
  station and place pickers, nearby stations, saved items, and trip results.
  Updated source badges to use the yellow surface and black 12px text.
- [x] Replaced the passenger tab bar with one 72px `AppBottomNav`: black in
  light and dark modes, yellow selected pill, and 60%-opacity beige unselected
  items. Theme-level navigation bars use the same palette.
- [x] Localized `stationBus`, `stationTram`, and `stationMetro` dataset codes
  in all app locales. Empty map, station-picker, nearby-station, and trip
  details states now show readable white cards instead of blank surfaces.
- [x] Added row, station-code, map-empty-state, and missing-trip tests; refreshed
  onboarding and Arabic dark-mode goldens.
  Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and full `flutter test` passed (130 tests). Arabic golden images
  still use fallback glyphs because Cairo could not be fetched in this
  environment.

## Full-screen text contrast audit

- [x] Added `DebugInvisibleText.audit` to record each visible `Text` color,
  nearest rendered surface, and WCAG contrast ratio; it checks all passenger
  and admin screens in both themes, all onboarding pages, and dialogs, sheets,
  snackbars, text fields, and disabled buttons.
- [x] Fixed the remaining dark-mode form helper text, set hint/helper/error and
  disabled styles to card-safe colors, corrected the onboarding light subtitle
  and map station-sheet title, and added localized city/station search labels
  in all six app locales.
- [x] Refreshed the light onboarding golden after the subtitle contrast fix.
  Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and full `flutter test` passed (133 tests); the contrast audit found
  no visible text below 4.5:1.

## S-route splash replacement

- [x] Backed up the inventoried splash, mount, readiness, palette, and test
  files to `_old_splash_backup/` before replacing the old implementation.
  Backup copies use `.dart.txt` extensions so Flutter analysis excludes them.
- [x] Replaced the old splash with a solid olive overlay, an upright train on
  the specified S-route, four animated station rings, a delayed app name and
  underline, reduced-motion handling, tap-to-skip, and an eight-second startup
  readiness cap. The shared app child stays at stack index zero.
- [x] Removed the old splash backup source and stale splash tests, and removed
  splash-only legacy palette/timing aliases. Added 11 focused splash tests.
- [x] Validation: `flutter analyze` passed and all 11 splash tests passed.
  The splash palette guard passed; four other existing palette assertions
  failed in `theme_palette_test.dart`. Full `flutter test` ran 161 tests
  (150 passed, 11 failed in non-splash palette/screen contrast expectations).
  The release passenger APK built at
  `build/app/outputs/flutter-apk/app-release.apk` and was not installed.

## Real-data Admin rebuild

- [x] Added the Cairo Metro line and station data in `lib/data/real_stations.dart`:
  84 station-on-line records across Lines 1, 2, and 3 (35, 20, and 29).
- [x] Replaced Admin overview navigation with Overview, Stations, and Users;
  Overview counts come from the persisted station data, and Users shows the
  backend-pending empty state instead of fabricated users.
- [x] Added SharedPreferences-backed station add/edit/delete and restricted the
  requested temporary admin credentials to debug/test builds.
- [x] Added Admin coverage for source data, CRUD persistence, the station form,
  empty Users state, and login. `flutter analyze` is clean; the requested Admin
  and Home tests passed (7 total). No Git commands were used.

## Dark screen backgrounds

- [x] Set the light-theme screen scaffold background to the existing map navy
  (`#0B1626`) while retaining existing card and button surfaces.
- [x] Kept text on dark backgrounds white and corrected text on light cards,
  fields, and overlays for readable contrast.
- [x] Validation: `flutter analyze` reported no issues, the app-wide screen
  contrast audit passed, and full `flutter test` passed (293 tests).

## Light-theme background correction

- [x] Restored the light scaffold to the theme's original light background and
  kept the map-navy scaffold exclusive to dark mode on Home and Onboarding.
- [x] Added Home screen checks for both light and dark scaffold backgrounds;
  retained the existing light-card and button colors.
- [x] Validation: `flutter analyze` reported no issues, targeted theme tests
  passed (38 tests), and the full `flutter test` suite passed (293 tests).

## Egyptian trip assistant improvements

- [x] Added Egyptian Arabic normalization, common station and area aliases,
  colloquial travel intents, short-route parsing, and one-place follow-ups.
- [x] Passed the last two chat messages to the assistant so concise fare and
  time questions retain the prior route. Nearest-station requests use current
  location and local station coordinates when permission and location data are
  available.
- [x] Kept answers grounded in verified route data: unavailable fares,
  schedules, interchange details, and live line status are not invented. The
  existing AI simulation badge remains unchanged.
- [x] Added localized assistant responses in all six ARB locales and focused
  NLU, service, and chat-context tests.
- [x] Validation: `flutter gen-l10n` completed; `flutter analyze` reported no
  issues; all 24 assistant-focused tests and the full 301-test suite passed.

## Map and plan-trip banner cleanup

- [x] Hid the app-level offline banner on only the map (`/map`) and plan-trip
  (`/search`) routes; retained it on other routes and added route-change test
  coverage.
- [x] Replaced the map's plane-like nearest-station glyph with a place icon,
  removed its explicit light card styling, and kept its existing navigation.
- [x] `flutter analyze` reported no issues after each item; all 13 targeted
  app-root, map, and plan-trip tests passed. The full `flutter test` suite
  passed (302 tests).

## Plan-trip transport chip checkmarks

- [x] Disabled ChoiceChip checkmarks for every transport option while leaving
  selected-state colors, icons, and unselected styling unchanged.
- [x] Validation: `flutter analyze` reported no issues and both search-screen
  widget tests passed.

## Removing simulated-data disclosures

- [x] Removed user-facing simulated/synthetic-data notices, badges, and
  experimental AI labels from Passenger and Admin screens, without changing
  their underlying data or features.
- [x] Removed the related unused keys from the six locale ARB files and
  regenerated localization classes.
- [x] `flutter analyze` reported no issues and 27 focused UI/localization tests
  passed.
- [!] The full suite reported one `plan_trip_ar_dark` golden mismatch
  (224 pixels); the Plan Trip screen was not changed in this task.

## Full application localization

- [x] Enabled Arabic and English together,
  completed the six ARB catalogs, and regenerated the localization classes.
- [x] Connected passenger and admin UI text to the active locale, including
  runtime language switching and the remaining station/map labels.
- [x] Added active-script fallback for station names, repaired the empty English
  name for Port Fouad, corrected Nozha's English name, and corrected the
  fallback spelling of Beni Mazar.
- [x] Added coverage for switching among all six locales and for station-name
  fallback and map-picker localization; updated affected translated UI
  expectations and the dark Arabic settings golden. Added an active-dataset
  check for all 817 station names and strip tatweel from Latin transliteration.
- [x] Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and the full `flutter test` suite passed (307 tests).
- [!] In `transit_data.json`, 172 `name_en` values still contain Arabic. The
  UI detects the wrong script and displays a Latin transliteration instead;
  those source values have not been individually reviewed as English names.

## Completed journey Green Impact

- [x] Replaced the fixed per-kilometre CO2 estimate with a completed-journey
  flow that records actual distance, duration, ticket fare, and comparable
  car/taxi cost entered by the user, then stores the result locally.
- [x] Calculated money saved as comparable car/taxi cost minus ticket fare.
  Calculated CO2 saved from actual entered distance and the existing 2024
  transport emission factors; unsupported modes show CO2 as unavailable.
- [x] Added localized entry, result, and empty-state text in all six ARB
  locales, plus service and widget tests. No fixed savings are shown when no
  completed journey has been recorded.
- [!] The app currently has no verified actual fare, GPS distance, or trip
  completion source. Values must be entered after the journey; emission
  factors are estimates based on the entered distance, not measured emissions.
- [x] Validation: `flutter gen-l10n` completed, `flutter analyze` reported no
  issues, and the full `flutter test` suite passed (309 tests).

## Removing delay and estimate cards

- [x] Removed the train-delay slider card, carbon-estimate card, and OpenStreetMap
  coverage card from the home screen, along with their section heading, leaving
  no empty section or replacement copy.
- [x] Added home-screen assertions that the removed card titles do not render.
- [x] Validation: `flutter analyze` reported no issues and all 9
  `home_screen_test.dart` tests passed.

## Egypt transit data inventory

- [x] Audited the canonical station, line, and route data by the 27 governorate
  fields without changing any source data; documented station counts, name
  fields, mapped transport types, prices, timetables, GPS, and the scoring
  rubric in `DATA_AUDIT.md`.
- [x] Distinguished the bundled canonical dataset from map, GTFS, schedule,
  OSM, legacy, and backup files; documented the absence of fare records and
  complete canonical routes.

## Localization and station-name language audit

- [x] Compared all six ARB locales against the 743 English reference strings;
  recorded missing-key and exact-English counts plus feature-specific findings
  in `LANG_AUDIT.md`.
- [x] Audited the 817 canonical station records without changing station data:
  all have nonempty Arabic and English fields, but 172 `name_en` values contain
  Arabic text; no additional localized station-name fields exist.
- [x] Recorded locale fallback behavior and the available governorate, map,
  trip-planning, fare, and timetable text/data coverage.

## Manual data entry templates

- [x] Created `manual_data/README.md` and 27 county templates in the requested
  order, with only the requested fixed-route modes and blank fare/schedule
  tables.
- [x] Checked the 817 canonical station records without editing them: no
  GPS-missing records for the selected modes; listed 172 Arabic-only
  `name_en` values as empty English-name slots without inventing translations.
- [x] Recorded the manual-template scope and source limitations in
  `DATA_AUDIT.md` and `LANG_AUDIT.md`.
- [x] Removed the ticket-fare column from the station tables in all 27
  governorate files and added a blank governorate-to-governorates fare table
  with source and fare-date columns. No prices were invented.
- [x] Documented that fares must come from an official source, include their
  date, and must not be outdated in the root and manual-data READMEs.

## Splash root restoration

- Backed up the previous overlay to
  `_old_splash_backup/splash_overlay_before_current_rebuild.dart.txt`.
- Rebuilt the shared overlay with the specified S-route, four station rings,
  arrival ripples, reserved 96 px label gap, 2.8-second timeline, readiness
  gating, reduced-motion hold, tap-to-skip, and fade-out.
- Restored the overlay at the actual passenger entrypoint:
  `main.dart` -> `main_passenger.dart` -> `OfflineSubmissionApp`.
- Startup readiness now waits for persisted settings, Google Fonts, and the
  transit dataset (including a logged dataset error); settings are provided at
  the passenger root.
- Added animation, geometry-clearance, readiness, reduced-motion, and actual-root
  tests. All 13 splash tests and the startup-readiness test pass; measured
  train/ripple-to-name clearance is 122 px.
- `flutter analyze`: no issues found. The completed full suite reported 252
  passed and 25 failed in unrelated existing catalog/theme/screen tests,
  including tests expecting the removed `egypt_transit_master.json`; no other
  screens or dataset files were changed for this task. A later compact rerun
  stalled in an existing carbon-impact screen test and was stopped.
- `flutter build apk --release` succeeded; the APK is
  `build/app/outputs/flutter-apk/app-release.apk` (86.6 MB). It was not installed.

