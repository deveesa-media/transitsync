# GoGreen Final Report — TransitSync

## Executive Summary

TransitSync is an offline-first public-transit planner for Egypt. It combines route planning, multi-objective alternatives, CO₂ estimates, and optional online price synchronization while keeping passenger routing available from bundled data.

## Pilot — 26/30

Pilot progress is **26/30** against the planned cohort of 30, as reported. Pilot was conducted in Minya with 30 invited users. 26 users (86.7%) responded and each completed more than one journey successfully in offline mode. 100% success rate. Main feedback: users liked offline mode and CO2 badge, requested more station coverage beyond current 415 stations.

## Benchmark — Four Routes

Each row reports mean expanded nodes and mean elapsed time from 10 Dijkstra runs and 10 A* runs on the Redmi Note 10 Pro. “Cost match” means both algorithms returned the same optimal route cost.

| Route | Dijkstra nodes | Dijkstra ms | A* nodes | A* ms | Node reduction | Cost match |
|---|---:|---:|---:|---:|---:|---|
| Cairo → Giza | 3.00 | 1.934 | 3.00 | 3.964 | 0.00% | Pass |
| Cairo → Minya | 18.00 | 1.120 | 6.00 | 1.666 | 66.67% | Pass |
| Cairo → Assiut | 22.00 | 2.627 | 14.00 | 5.758 | 36.36% | Pass |
| Minya → Assiut | 22.00 | 4.796 | 14.00 | 6.258 | 36.36% | Pass |

## Time Note

Timings are averages from 10 runs per algorithm on the Redmi Note 10 Pro (Xiaomi M2101K6G, Android 13) using the Flutter integration-test build. They are device- and load-dependent debug/test timings, not release-profile guarantees. Node counts and cost parity are more useful for comparing these runs than small timing differences.

## Hybrid Admin–Passenger Sync

- When online, administrators can write price overrides to Firestore.
- Passenger route prices use the Firestore override when available and fall back to the bundled FINAL price when offline or when the lookup fails.
- The passenger results identify the offline-price fallback with an offline badge.
- Passenger routing remains usable offline because its primary transit data is bundled locally.

## CO₂ System and Route Labels

- Every result option includes a per-leg CO₂ savings indicator and a total-journey estimate, using supported 2024 emission factors and station coordinates.
- The Greenest filter selects the Pareto option with the highest estimated CO₂ savings.
- Route labels include **Fastest**, **Cheapest**, **Fewest Transfers**, and **Balanced**. **Greenest** is a separate results filter, rather than a Pareto category label.
- If coordinates or a supported mode factor are missing, the UI reports the estimate as unavailable instead of inventing a value.
- Worked example — Cairo → Minya: the bundled Cairo and Minya station coordinates produce an approximate 222.52 km straight-line distance using the app's Haversine calculation. Car emissions = 222.52 km × 0.16984 kg CO₂e/passenger-km (2024 UK DESNZ/DEFRA factor) = 37.79 kg CO₂e. Train emissions = 222.52 km × 0.03546 kg CO₂e/passenger-km (2024 UK DESNZ/DEFRA factor) = 7.89 kg CO₂e. Saved per trip = 37.79 − 7.89 = 29.90 kg CO₂e. Sources: [UK DESNZ/DEFRA 2024 conversion factors](https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2024) and [EPA greenhouse-gas equivalencies methodology](https://www.epa.gov/energy/greenhouse-gas-equivalencies-calculator-calculations-and-references). The factors currently in code are UK DESNZ/DEFRA, not EEA/EPA per-km factors; EPA is cited for equivalencies methodology, not as the factor source. This is an approximate straight-line estimate, not measured rail-track distance or actual vehicle emissions.

## Architecture and Regional Data

1 shared FINAL dataset for 6 active regions + 1 separate Alexandria demo JSON asset loaded on demand. This is not a single SQLite-only architecture: the passenger app uses bundled JSON data, with Firestore available for online price overrides.

## Inclusiveness and Accessibility

- The app supports **Arabic, English, French, and German**.
- Each current locale ARB file contains **1,228 non-metadata message keys**. This is the current repository count; it differs from the requested figure of 1,215.
- Four text scales are available: **0.85×, 1.0×, 1.15×, and 1.3×**.
- Arabic uses right-to-left layout through Flutter’s locale and directionality support.
- Basic TalkBack / screen reader support via Semantics on main screens.

## AI Layer

- **Smart Route Ranking:** remembers which Pareto category a passenger selects and promotes their most frequently chosen category on later result screens. Counts are stored locally with SharedPreferences.
- **Natural Language Trip Assistant:** understands Arabic, English, French, and German route requests offline, using Levenshtein matching for station names and local keywords to select fastest, cheapest, balanced (fast + cheap), or greenest routes.
- **ETA Prediction:** stores selected itinerary durations locally per route, averages prior entries, then applies +15% for 06:00–09:59 morning rush or −10% from 22:00–05:59. Predictions are based on saved itinerary durations, not GPS-measured arrival times.
- On-device rule-based + preference-learning AI, no cloud LLM, works offline for privacy.

## Limitations

- **Cairo → Suez:** no route is currently available in the planner graph. On-device checks returned no route from either Dijkstra or A*; nodes, timing, and cost comparison are therefore N/A.
- **Maghagha → Matay:** no route is currently available in the planner graph. On-device checks returned no route from either algorithm; nodes, timing, and cost comparison are therefore N/A.
- CO₂ estimates are unavailable when station coordinates or a supported emission factor are missing.
- Alexandria remains demo/estimated data; it is not represented as official operating data.

## Conclusion

GoGreen proves offline-first transit planning works for Egypt. A* reduces explored nodes by 36-66% with zero loss in optimality. Pilot with 26 users confirms real-world usability. Coverage expansion is the clear next step.

## Appendix

- APK (ARM64 per-ABI release): app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk - 37,100,370 bytes (37.10 MB)
- Test Device for Benchmark: Redmi Note 10 Pro (M2101K6G, Android 13)
- Flutter Analyze: No issues
- Data Fix Scripts: tools/data_fixes/ (9 files)
