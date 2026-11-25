# TransitSync Flutter completion log

## Repository facts checked

- Branch: `feature/real-data`; app entry points are `lib/main_passenger.dart` and
  `lib/main_admin.dart`, bootstrapped by `lib/core/app/bootstrap.dart` (there is
  no `lib/main.dart`).
- Riverpod, `shared_preferences`, `flutter_map`, `latlong2`, and `fl_chart` are
  already in `pubspec.yaml`. `geolocator`, `connectivity_plus`, and `share_plus`
  are not present. Existing settings are read synchronously from shared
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
- [ ] Phase 2 — offline cache/status, saved places/routes/favorites, and recent trips.
- [ ] Phase 3 — nearest-station lookup, filters, walking estimates, and arrival mode.
- [ ] Phase 4 — AI dashboard, model comparison, simulation empty states, and transparency.
- [ ] Phase 5 — home/splash/pitch polish, full tests/analyze, and remaining limitations.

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

## Device checks

- Airplane-mode check (pending): install/run on Android arm64, load the home
  screen and a route once online, enable airplane mode, reopen the app, and
  confirm bundled transit data, cached API data, saved routes, and the offline
  banner remain usable. Re-enable networking and confirm the banner clears.
- GPS check (pending): test permission denied, GPS disabled, and arrival
  geofence on a physical Android device.
