# TransitSync – CSA Routing & Data Handoff Specification (`CSA_SPEC.md`)

This document specifies the exact runtime behavior of TransitSync's Connection Scan Algorithm (CSA) routing engine, API contracts, data provenance rules, and handoff artifacts for Backend integration.

---

## 1. Time, Date, and Timezone Semantics

| Field | Format | Semantics & Rules |
|---|---|---|
| `departure_time` | `HH:MM` or `HH:MM:SS` | Local wall-clock time on `service_date`. Converted to integer seconds since `00:00:00` of `service_date` (`time_to_seconds`). Supports post-midnight GTFS hours (`24:00:00+`, e.g. `24:30:00` = `88200` s). Negative seconds, `minutes >= 60`, or `seconds >= 60` raise `422 Unprocessable Entity`. |
| `service_date` | `YYYY-MM-DD` (optional) | Operating calendar date used to select active trips/services (`schedule_manager.py`, providers). Invalid formats raise `422` (multi-modal) or `400` (`ServiceDateError`). |
| Omitted `service_date` | `null` / omitted | **Legacy Metro-only (`/journeys/search` without promotion):** defaults to latest active historical GTFS date (`2025-10-27`) and sets `metadata.is_historical_default = true`.<br>**Multi-modal (`/multimodal/journeys/search` or promoted `/journeys/search`):** defaults to today's local ISO date (`date.today().isoformat()`) and sets `is_historical_default = false`. |
| Timezone | `Africa/Cairo` | Defined in `data/raw/agency.txt` (`agency_timezone = Africa/Cairo`). All schedule inputs, connections, and outputs are **local Cairo wall-clock times** anchored to `service_date` (no UTC conversion is performed internally). |

### Out-of-Range Service Dates
- **Legacy Metro-only (`/journeys/search`):** Dates outside `2024-10-28 .. 2025-10-27` return `HTTP 400` with `detail.error = "service_date_unavailable"`.
- **Multi-modal (`GTFSProvider(align_out_of_range_dates=True)`):** Dates outside the Metro GTFS range are aligned by **weekday** (Fri/Sat weekend vs Sun–Thu weekday) and **minimum cyclic day-of-year distance** (`winter_*` vs `summer_*`). Aligned Metro connections and `cairo_metro_gtfs` are flagged `is_estimated = true` (`schedule_source = "historical_gtfs_weekday_aligned"`).

---

## 2. Mode Selection & Operational Status Gating

- **Supported canonical modes (`TransportMode`):**
  - `Metro` (aliases: `metro`, `subway`)
  - `Rail` (aliases: `rail`, `train`, `trains`, `enr`)
  - `Monorail` (alias: `monorail`)
  - `BRT` (aliases: `brt`, `bus rapid transit`)
  - `Bus` (alias: `bus`, supported in GTFS feeds)
- **`allowed_modes` filter:**
  - When `null`/omitted: all routable modes are allowed.
  - When provided as an empty list `[]` (or whitespace-only strings): **rejected with `HTTP 422`** (`allowed_modes cannot be empty when provided`).
  - Filters station-name resolution (`MultiModalCatalog.resolve_stop_ids_by_name`), GPS nearby-stop lookup, single-stop identity checks, and CSA connection scanning (`conn.mode not in allowed_modes`).
- **`operational_status` gating:**
  - Routable statuses: `operational`, `partially_operational`.
  - Non-routable statuses: `testing`, `planned` (e.g., all 13 `MONO_WEST` stations are `testing`).
  - Non-routable stops/lines **never generate connections**, are excluded from `/stops` by default (unless `?include_non_routable=true`), and querying them directly as origin/destination raises `HTTP 404` explaining their `testing`/`planned` status.
- **Auto-promotion on `POST /journeys/search`:**
  - Routes to the multi-modal engine whenever `multimodal=true`, `allowed_modes` is set, an `origin_id`/`destination_id`/`*_name` belongs to a non-Metro mode, or GPS coordinates have no Metro stop within `max_walk_distance_m` but do have a multi-modal stop nearby.

---

## 3. Walking & Transfers

| Parameter / Rule | Default | Allowed Range / Behavior |
|---|---|---|
| Pedestrian walking speed | `1.25 m/s` (`4.5 km/h`) | `DEFAULT_WALKING_SPEED_MPS` in `transitsync/utils/geo_utils.py`. Walking time is `ceil(distance_m / 1.25)`. |
| GPS access / egress radius (`max_walk_distance_m`) | `1200.0 m` | `0.0 < max_walk_distance_m <= 5000.0`. Selects up to `8` nearest routable stops in multi-modal mode (`5` in Metro-only). Access walk starts at `query_time` (`start_time_sec`); egress walk is added after final alighting. |
| Minimum transfer buffer (`min_transfer_time_sec`) | `180 s` (3 min) | `0 <= min_transfer_time_sec <= 3600`. Enforced by `CSARouter` (`ready_time = arr_time + transfer_buffer`) and validated by `JourneyBuilder.validate_journey()`. |
| Intra-station platform transfers | `>= 180 s` | Automatically generated between platforms sharing `parent_station` or normalized `stop_name` (`max(min_platform_transfer_sec, walk_sec)` with `min_seconds=60`). |
| Inter-station street walking (intra-Metro) | `<= 650.0 m` | Enabled within `Metro` only (`max_metro_walk_distance_m = 650.0 m`). Global automatic Haversine street-walking across non-Metro modes is **disabled** (`enable_inter_station_walks=False`) to prevent unrealistic highway/rail crossings. |
| Curated inter-modal interchanges | `data/interchanges/transfers.csv` | Only `verified=1` links between routable stops are loaded. Transfer buffer is `max(edge.min_transfer_time_sec, transfer_buffer)` and duration is `max(min_transfer_time_sec, explicit_duration_sec)`. |

---

## 4. Alternative Generation, Deduplication, and Ranking

### Candidate Generation (`JourneyEvaluator.get_alternatives`)
1. **Primary:** Earliest-arrival CSA scan from `origin` to `destination` at `start_time_sec`. If `None`, returns `[]` (API responds `HTTP 404`).
2. **Transfer-station blocking:** Re-runs CSA blocking each transfer station used by the primary journey (`blocked_transfer_stations`).
3. **Route blocking:** Re-runs CSA blocking each transit `route_id` used by the primary journey (`blocked_routes`).
4. **Later departure waves:**
   - Next departure wave: `min_board_time_sec = primary_first_dep + 1` (preserves `start_time_sec` for initial GPS access walk so no phantom time gap occurs).
   - Delayed wave: `min_board_time_sec = start_time_sec + 900` (if `> primary_first_dep + 121`).

### Deduplication
- Exact transit leg sequence deduplication via `(route_id, from_stop_id, to_stop_id, departure_time_sec, arrival_time_sec)`.
- Later-wave candidates sharing an already-seen `(routes, stop_name_pairs)` corridor are skipped once `len(built_journeys) >= max_alternatives`.

### Ranking Formulas (`RouteOptimizer.score`, lower is better)
Let `T = total_duration_sec`, `X = num_transfers`, `W = walking_sec`, `Q = waiting_time_sec`:
- `fastest`: `(T, X, W, Q)`
- `least_transfers` (alias `fewest_transfers`): `(T + X * 1800.0, X, T, W)`
- `least_walking`: `(T + W * 8.0, X, T, Q)`
- `balanced`: `(T + X * 300.0 + W * 1.5 + Q * 0.25, X, W, T)`

Any other preference raises `ValueError` (`HTTP 422`).

### Time Conservation Invariant
Every returned journey satisfies:
- `total_duration_sec == waiting_time_sec + in_vehicle_sec + walking_sec`
- `waiting_time_sec == initial_waiting_sec + transfer_waiting_sec`
- `arrival_time_sec == query_time_sec + total_duration_sec`

---

## 5. Result Limits

- `max_alternatives`: defaults to `3`, validated to `1 <= max_alternatives <= 10` (`HTTP 422` outside range).
- Output is sliced to `ranked[:max_alternatives]` and annotated with `rank = 1..N` and human-readable trade-off `explanation`.

---

## 6. Midnight-Crossing Trips

- All schedules use GTFS extended-day seconds (`>= 86400` represents times after `23:59:59` on the same service day, e.g. `24:15:00` = `87300` s).
- `seconds_to_time(sec, wrap_24h=False)` preserves `24:xx:xx` / `25:xx:xx` formatting in `departure_time`, `arrival_time`, and leg timestamps.
- `crosses_midnight` is set to `true` whenever `final_arrival_sec >= 86400`.
- Connections remain anchored to the originating `service_date`; the router does **not** automatically stitch into the next calendar date's morning schedule.

---

## 7. Data Provenance & Real-Time Policy

Every data source defines:
- `source_id`: stable identifier (e.g. `cairo_metro_gtfs`, `enr_published_timetables`, `nat_monorail_service_model`, `ecbrt_service_model`).
- `is_estimated`:
  - `false` for exact in-range Metro GTFS, OSM coordinates, and published ENR train timetables.
  - `true` for modeled BRT/Monorail headway & segment-time schedules, and for Metro GTFS when aligned out-of-range by weekday.
- `is_synthetic`:
  - `false` for all production/published/modeled Cairo datasets (no fabricated mock schedules in production data).
  - `true` reserved strictly for synthetic test fixtures.
- `is_realtime`: always `false` across `/health`, `/modes`, `/journeys/search`, `/multimodal/journeys/search`, and every journey option (`schedule_note` explicitly states schedule-based / estimated provenance—never labeled as live or real-time).
- `fare`: Metro GTFS `fare_rules.txt` covers Metro legs (`8–20 EGP`). Multi-modal trips with Metro + non-Metro legs report `fare.scope = "partial"`, `covered_modes = ["Metro"]`, and `uncovered_modes`.
