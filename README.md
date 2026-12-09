# TransitSync

Offline-first public transit planner for Egypt: multi-modal routing with A-star and Pareto optimization, hybrid admin-passenger price sync, and 4-language support.

## Run the offline passenger app

cd app
flutter run -t lib/main_passenger.dart

Demo entry point:

cd app
flutter run -t lib/demo.dart

## Build release APK

cd app
flutter build apk --release -t lib/main_passenger.dart

The APK is tested on Redmi Note 10 Pro (Android). See app/README.md for full build and install steps.

Current APK: app-release.apk - 102.2 MiB (107,167,622 bytes)
APK size is mainly Flutter + MapLibre native libs for 3 ABIs (arm64-v8a, armeabi-v7a, x86_64) + DEX files.
The existing APK was not rebuilt for this update; the Results CO2 estimates and filters are source changes only until a future release build.

## What is implemented

- Offline-first passenger flow using bundled master JSON
- A-star routing with Pareto multi-objective optimization (time, cost, transfers, CO2)
- Plan Trip dropdown options: Greater Cairo (Cairo, Giza, and Qalyubia), Alexandria (demo), Minya, Assiut, Port Said, Ismailia, and Suez. Beni Suef is not currently an option.
- Alexandria demo: tram + microbus only, estimated data, lazy-loaded, labeled "Alexandria (Demo - Estimated Data)"
- Results show estimated CO2 saved per route and total using supported 2024 emission factors and straight-line station distances; estimates are unavailable when coordinates or a supported mode factor are missing.
- Results offer Cheapest, Fastest, and Greenest filters over the Pareto candidates.
- Hybrid Sync: admin prices sync via Firestore when online, FINAL bundled prices used offline with offline-price badge
- Basic Semantics labels on 5 main passenger screens: Home, Plan Trip, Results, Nearest Station, Station Picker
- Graceful fallbacks for GPS unavailable, Firestore failure, and empty journey results
- 4 languages, 4 text sizes, light / dark theme

## What is NOT done yet

- Remaining fares: TODO_MANUAL - fetch manually from ENR booking site. Prices change every 3 months, older prices are not hardcoded as current fares.
- Remaining coordinates: TODO_MANUAL - monorail and BRT stations under construction are not all available in OSM and require official maps.
- Live API: TODO_MANUAL - to be connected manually after the hackathon. No official API key obtained yet. Passenger flow reads bundled master JSON offline.
- Manual Hybrid Sync verification on two devices: pending. Automated E2E test passes.
- Full TalkBack / VoiceOver audit: pending.
- Official Alexandria data: pending. Current Alexandria data is estimated demo only.
- Demand forecasting and fleet scheduling: not implemented. Current app is routing + price sync only.

## Why null is correct

A wrong coordinate is worse than a null coordinate. We chose honesty over completeness.

## Data update strategy (proposed)

FINAL dataset is versioned (v1.0, v1.1) and updated every 6 months from official Ministry of Transport timetables and fare decrees. App checks for new version on Wi-Fi only and prompts user to update. Offline users keep last cached version. Each update is drop-in JSON replacement with no code change.

This is a proposed operating strategy. Automatic Wi-Fi-only version checks and update prompts are not implemented yet. Current app supports bundled / offline data and caching.

## Accessibility and operating cost

Accessibility: Basic screen-level Semantics labels on 5 main passenger screens. Full TalkBack / VoiceOver audit is pending.

Operating cost (planning estimate, not measured): Offline-first, no server required for passenger flow. Maintenance is data update every 6 months (1 engineer, 2 days). Estimated cost per user per year is under 0.10 EGP for offline use, because there are no cloud or API calls in passenger flow.

This is an unverified target assumption, not a measured current cost. This repository includes optional backend, Firebase, and API integrations, so actual costs depend on deployment and usage.

## Benchmark

A* expands 66.7% fewer nodes than Dijkstra on Cairo->Minya.

## Current verification status

- flutter analyze: clean
- Focused tests 30/30 passed. Full suite has 45 pre-existing legacy failures unrelated to submitted features.
- Hybrid Sync: Automated E2E PASS. Admin writes 10 EGP then 12 EGP, passenger reads 12 online and FINAL 10 offline. Manual two-device verification pending.
- Pilot: In progress on Redmi Note 10 Pro. Target n=30 users. Guided routes only: Cairo to Giza, Cairo to Minya, Maghagha to Matay, Mansheya to Sidi Gaber.

## Architecture and verification

Passenger / admin architecture, lazy-loaded Alexandria demo note, A-star and Pareto routing, Hybrid Sync status, test commands, and passenger APK build instructions are documented in app/README.md.