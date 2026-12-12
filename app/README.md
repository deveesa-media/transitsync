# TransitSync app (Flutter)

Two apps in one Flutter project, sharing theme, languages, models and data layer:

| App | Entry point | Platform |
|---|---|---|
| Passenger | `lib/main_passenger.dart` | Android + web |
| Admin dashboard | `lib/main_admin.dart` | web |

## Admin dashboard

The web dashboard provides Overview, Stations, Fares, Missing Coordinates,
Train Schedules & Prices, and Bulk Import. Transit station and trip data come
from the canonical `assets/data/egypt_transit_FINAL.json` dataset. Station forms
validate names and Egypt coordinate bounds before saving. Excel imports accept
`.xlsx` files with `name_ar`, `name_en`, `mode`, `city`, `lat`, `lng`, and
`source` columns; invalid rows are reported without stopping valid rows.

## First-time setup

```bash
cd app
flutter pub add flutter_riverpod go_router shared_preferences google_fonts fl_chart
flutter pub add flutter_localizations --sdk=flutter
flutter pub add intl:any
```

Open `pubspec.yaml` and add `generate: true` under `flutter:`:

```yaml
flutter:
  uses-material-design: true
  generate: true
```

Then delete the files from the default template (they point to a `MyApp` that no longer exists):

```bash
rm lib/main.dart test/widget_test.dart      # Windows: del lib\main.dart test\widget_test.dart
flutter gen-l10n
flutter analyze
flutter test
```

## Run

```bash
# Passenger requires Firebase; no local backend is required.
flutter run -t lib/main_passenger.dart
flutter run -t lib/main_passenger.dart -d chrome
flutter run -t lib/main_admin.dart -d chrome
```

In VS Code use the ready-made launch configurations (Run and Debug panel).

## Passenger planning, routing, and price sync

Passenger screens read data through Riverpod providers in `lib/core/providers/`.
Passenger stations and prices stream directly from the shared Firestore
project. Prices use the `prices` collection and update as Firestore snapshots
arrive. Journey results are computed locally by `JourneyPlanner` from the
bundled `assets/data/egypt_transit_FINAL.json`; a local API server is not
required.

The Plan Trip index contains Greater Cairo as a combined region and six named
governorate options: Alexandria, Minya, Assiut, Port Said, Ismailia, and Suez.
The Alexandria demo asset is loaded only after Alexandria is selected; it is not
loaded at passenger-app startup. Other areas continue to use the FINAL dataset.
Alexandria currently contains estimated tram and microbus examples only. It is
not official transit data, has no reused train records, and every result is
marked estimated.

`JourneyPlanner` keeps Dijkstra as a comparison search and provides A* for
route search. Pareto filtering removes dominated choices and presents up to
five non-dominated alternatives; datasets with fewer alternatives are not
filled with invented routes.

Admin fare edits are written by `FirestoreTransitService` to Firestore's
`prices` collection. Passenger prices come from the live Firestore stream; when
Firestore is offline and its local cache is empty, the bundled FINAL fares are
used as an offline fallback. An online Firestore response with no matching fare
still displays that the price is unavailable. Passenger delay and arrival
reports are written directly to Firestore's `reports` collection.

## One-time fare and station replacement

The migration utility reads `assets/data/egypt_transit_FINAL.json`, replaces all
documents in Firestore `prices` and `stations`, and verifies the resulting
counts and fare bounds. It requires Firebase anonymous authentication to be
enabled and Firestore rules that authorize the signed-in user to delete and
write these collections. Do not deploy permissive rules to enable a migration.

Run from `app/` in PowerShell and keep the browser open until verification
finishes:

```powershell
flutter run -d chrome -t lib/scripts/migrate_fares.dart --dart-define=MIGRATE_APPLY=true
```

## Verify and build

Run these commands from `app/`:

```bash
flutter gen-l10n
flutter analyze
flutter test
flutter test test/hybrid_sync_e2e_test.dart
flutter test test/graceful_fallbacks_test.dart
```

Build the passenger Android release APK with:

```bash
flutter build apk --release --target lib/main_passenger.dart
```

Flutter writes the APK to
`build/app/outputs/flutter-apk/app-release.apk`. This is a build instruction;
no APK is produced as part of the automated Hybrid Sync test.

## iOS Simulator

iOS builds require macOS with Xcode installed. From the repository root:

```bash
cd app
flutter clean
flutter pub get
cd ios
pod install
cd ..
flutter devices
flutter run -t lib/main_passenger.dart -d <simulator-id>
```

The Passenger app uses Firebase project `transitsync-bd4f3` for Firestore
prices, stations, routes, schedules, and reports. Passenger fare sync does not
depend on a local API server.

Debug iOS builds permit local HTTP for development; release builds do not enable
arbitrary HTTP. The app uses the same Flutter splash animation on iOS, preceded
by the native launch screen and TransitSync logo.

## Structure

```
lib/
├── core/            shared by both apps
│   ├── app/         bootstrap + MaterialApp (theme, language, text scale)
│   ├── config/      build-time settings (--dart-define), no secrets
│   ├── data/        TransitRepository + JSON-backed repository
│   ├── models/      Trip, Station, LineStatus, analytics...
│   ├── providers/   Riverpod: settings and data providers
│   ├── services/    ApiService: bundled JSON or backend API
│   ├── theme/       colors, spacing, ThemeData (day + night)
│   ├── utils/       formatters, BuildContext helpers
│   └── widgets/     TicketCard, BorderedCard, CrowdBadge, SettingsPanel...
├── l10n/            app_en/ar/fr/es.arb  (+ generated/ after gen-l10n)
├── passenger/       router + 5 screens
└── admin/           router + shell + 5 screens
```

## Rules we follow

- **Screens never talk to the network or parse JSON.** They read providers, which use
  `TransitRepository`; the JSON repository loads the shared typed dataset through `ApiService`.
  The service reads `all_transit_data.dart` locally and uses the backend with `API_BASE_URL`.
- **No text inside widgets.** Every visible string is in the `.arb` files.
- **Crowd level is never color alone**: color + icon shape + words (+ "live" / "estimated").
- **Big touch targets** (56 to 64dp), real text scaling (phone setting + "Large text").
- **Day and night** for every screen; **RTL and LTR** come from the language.

## Real data layer (Phase 1)

```
assets/data/
├── transit_data.json          the real data (send this to the backend)
├── transit_data.schema.json   machine-checkable schema
└── DATA_CONTRACT.md           what every field means
lib/core/models/transit_data.dart        typed model of the file
lib/core/services/api_service.dart       the ONLY place that knows where data comes from
lib/core/providers/transit_data_provider.dart   what screens read
tool/                                    scripts that build/extend the file
```

The `http` dependency and transit asset are already declared in `pubspec.yaml`.
Keep the asset declaration:

```yaml
flutter:
  assets:
    - assets/data/transit_data.json
```

Then `flutter pub get` and `flutter test` (the contract test must be green before the file goes anywhere).

Switch to the backend with no code change: `flutter run --dart-define=API_BASE_URL=https://your-backend.example.com`.

## Unified bundled transit data

`lib/data/all_transit_data.dart` contains the bundled station and line snapshot,
the six supported transport-mode catalogs, and the schemas for prices and train
schedules. Passenger data reads use it as the offline fallback. After a
verified admin session starts, Firestore is seeded only when the known transit
collections are empty; existing records are never overwritten, and interrupted
seeds resume by creating only missing documents.

The current source dataset has 818 stations and 8 lines, but no verified fare
records or train timetables. Those lists intentionally remain empty rather than
inventing prices or departure times. The `address_ar` value is an administrative
station/governorate label, not a street address; `landmark` remains unavailable
until a reliable source is added. Only schedules with a verified ENR source URL
are labeled in the app as fixed official timetables.

`firestore.rules` restricts the seed marker to admins and requires admin access
to edit train schedules. Deploy the reviewed rules to the intended Firebase
project before using the new seed and train-schedule editor.

Extend the file (needs internet, run from `app/`):

```bash
dart run tool/import_gtfs.dart --input <gtfs folder> --city Alexandria --country EG ...   # see the header of the file
dart run tool/fetch_osm_transit.dart --contact you@example.com --only eg-alexandria,eg-tanta
dart run tool/fetch_osm_transit.dart --contact you@example.com                            # all 27 capitals + world cities
```

Both tools merge into the file, re-check the contract and refuse to write if it breaks.

## Governorates

All 27 governorates are in the app (names in 4 languages), but station coverage
depends on the records in the canonical dataset and varies by area. Trip results
remain empty until complete, sourced timetable routes are available; no
departure or arrival times are estimated. See `docs/data-sources.md`.

## Motion

- Opening animation: `core/motion/splash_overlay.dart` (an overlay, so it never touches navigation).
- Screen transitions: `appPage()`. Lists enter one by one: `Reveal`. Numbers count up: `CountUp`.
- Animations always run and use `MotionTokens` for consistent timing.
- No extra package is needed for animation.

## Supported languages

Arabic, English, French, German, and Italian are defined in
`lib/l10n/app_*.arb`. Keep the resource keys and placeholder metadata aligned
across all five files, then regenerate `lib/l10n/generated/` with
`flutter gen-l10n`. The supported locale list and Settings language labels are
maintained in `lib/core/localization/app_languages.dart`.

## Security notes

- The admin login in this project is a **demo flag**. Anything in a web or mobile app can be
  inspected, so real protection (login, roles, tokens, which data each user may read) must be
  enforced by the **backend on every request**.
- Never put keys or passwords in the app. Use `--dart-define` for build-time values and keep
  secrets on the server.
- Crowd feedback from passengers can be spammed: the backend must rate-limit it and average
  several reports.

## Known gaps (next steps)

- Map on the trip screen (`flutter_map`).
- Real GTFS import for Cairo, Giza and Alexandria (backend), see `docs/data-sources.md`.
- "My places" (save Home and Work) for one-tap trips.
- Complete, verified timetables are not in the current dataset (`routes` is empty);
  see `docs/data-sources.md` before importing any schedule.
