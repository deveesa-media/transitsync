# TransitSync app (Flutter)

Two apps in one Flutter project, sharing theme, languages, models and data layer:

| App | Entry point | Platform |
|---|---|---|
| Passenger | `lib/main_passenger.dart` | Android + web |
| Admin dashboard | `lib/main_admin.dart` | web |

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
flutter run -t lib/main_passenger.dart -d chrome
flutter run -t lib/main_admin.dart -d chrome
```

In VS Code use the ready-made launch configurations (Run and Debug panel).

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

The local API URL is selected by platform: Android Emulator uses
`http://10.0.2.2:8000`, iOS Simulator uses `http://localhost:8000`, and a
physical iPhone uses `BACKEND_LAN_HOST`. Set that define to the computer's LAN
IP (for example `--dart-define=BACKEND_LAN_HOST=192.168.1.50`) and keep the
iPhone and computer on the same network. For a physical Android device, use
`--dart-define=ANDROID_EMULATOR=false` or set `API_BASE_URL` to the computer's
LAN address. `API_BASE_URL` and `TRIPS_API_BASE_URL` override platform defaults.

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
  The service reads the bundled asset by default and switches to the backend with `API_BASE_URL`.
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

## Add a language

1. Copy `lib/l10n/app_en.arb` to `app_xx.arb`, set `"@@locale": "xx"`, translate the values.
2. Add the language to `SettingsPanel._languages` (`core/widgets/settings_panel.dart`).
3. `flutter gen-l10n`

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
