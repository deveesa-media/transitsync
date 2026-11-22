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

## Structure

```
lib/
├── core/            shared by both apps
│   ├── app/         bootstrap + MaterialApp (theme, language, text scale)
│   ├── config/      build-time settings (--dart-define), no secrets
│   ├── data/        TransitRepository (interface) + MockTransitRepository
│   ├── models/      Trip, Station, LineStatus, analytics...
│   ├── providers/   Riverpod: settings (saved), data providers
│   ├── theme/       colors, spacing, ThemeData (day + night)
│   ├── utils/       formatters, BuildContext helpers
│   └── widgets/     TicketCard, BorderedCard, CrowdBadge, SettingsPanel...
├── l10n/            app_en/ar/fr/es.arb  (+ generated/ after gen-l10n)
├── passenger/       router + 5 screens
└── admin/           router + shell + 5 screens
```

## Rules we follow

- **Screens never talk to the network.** They read providers, providers use `TransitRepository`.
  Mock today; real API later by adding `ApiTransitRepository` and switching it in
  `core/providers/transit_providers.dart`.
- **No text inside widgets.** Every visible string is in the `.arb` files.
- **Crowd level is never color alone**: color + icon shape + words (+ "live" / "estimated").
- **Big touch targets** (56 to 64dp), real text scaling (phone setting + "Large text").
- **Day and night** for every screen; **RTL and LTR** come from the language.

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
- "My places" (save Home and Work) for one-tap trips.
- `ApiTransitRepository` once the backend and `docs/api-contract.md` are agreed.
