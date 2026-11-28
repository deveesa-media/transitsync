# TransitSync – Smart Route Planning Module

The **Smart Route Planning** module computes schedule-accurate, multimodal public transit journeys from GTFS datasets, distinguishing waiting time, in-vehicle travel time, transfer time, walking time, and total journey duration while offering ranked alternative routes.

---

## Architecture & Data Flow

```text
GTFS Raw Feed (data/raw/*.txt)
   │
   ▼
ScheduleManager + GTFSParser (transitsync/data_pipeline/)
   ├─ Validates service_date against calendar.txt / calendar_dates.txt / feed_info.txt
   ├─ Expands frequencies.txt headway windows into concrete scheduled trip instances
   └─ Loads stops, routes, modes, and optional fare_attributes/fare_rules
   │
   ▼
TransferManager (transitsync/routing_engine/transfer_manager.py)
   ├─ Ingests transfers.txt when available
   ├─ Connects same-station platforms (shared parent_station or stop_name)
   └─ Builds walkable inter-station footpaths using Haversine distance
   │
   ▼
CSARouter (transitsync/routing_engine/schedule_router.py)
   ├─ Time-dependent Connection Scan Algorithm (CSA)
   ├─ Supports multi-stop origin/destination sets & access/egress walking
   ├─ Enforces minimum transfer buffers & supports midnight-crossing (24:00+)
   └─ Maintains exact immutable trip-entry PathNodes for valid reconstruction
   │
   ▼
JourneyBuilder + RouteOptimizer + JourneyEvaluator
   ├─ Consolidates consecutive hops into transit legs & walking/transfer legs
   ├─ Validates timeline invariants (total_duration == waiting + in_vehicle + walking)
   ├─ Discovers distinct structural alternatives (transfer/route blocking + departure waves)
   └─ Ranks & explains trade-offs (fastest, least_transfers, least_walking, balanced)
   │
   ▼
RoutePlanningService (transitsync/route_planning_service.py)
   └─ FastAPI Backend (transitsync/backend/main.py & schemas.py)
```

---

## File Responsibilities

| Path | Responsibility |
|---|---|
| `transitsync/utils/time_utils.py` | GTFS `HH:MM` / `HH:MM:SS` (including `24:00+`) conversion and duration formatting |
| `transitsync/utils/geo_utils.py` | Coordinate validation, Haversine distance, walking time estimation, nearest-stop lookup |
| `transitsync/data_pipeline/schedule_manager.py` | Calendar range validation, active service resolution, `frequencies.txt` expansion |
| `transitsync/data_pipeline/gtfs_parser.py` | GTFS ingestion (`routes`, `stops`, `trips`, `stop_times`, `fares`) into sorted `Connection`s |
| `transitsync/routing_engine/transfer_manager.py` | `transfers.txt`, intra-station platform links, and walkable inter-station footpaths |
| `transitsync/routing_engine/schedule_router.py` | Schedule-based Connection Scan Algorithm (`CSARouter`) |
| `transitsync/routing_engine/journey_builder.py` | Leg consolidation, exact time-breakdown metrics, and `JourneyValidationError` checks |
| `transitsync/routing_engine/route_optimizer.py` | Multi-criteria scoring, ranking, and human-readable alternative explanations |
| `transitsync/routing_engine/alternative_routes.py` | Structural alternative discovery, deduplication, and formatting (`JourneyEvaluator`) |
| `transitsync/route_planning_service.py` | High-level cached service facade for backend, AI/demand, and fleet modules |
| `transitsync/backend/schemas.py` | Pydantic request/response contracts |
| `transitsync/backend/main.py` | FastAPI endpoints (`/health`, `/stops`, `/journeys/search`) |
| `transitsync/route_planner.py` | Backward-compatible static helper functions (no import-time side effects) |

---

## Algorithm Choice: Connection Scan Algorithm (CSA)

Transit routing accuracy depends on exact scheduled departures, headway windows, transfer buffers, and post-midnight GTFS times (`24:00:00+`). Static shortest-path algorithms (e.g. unweighted/static Dijkstra) cannot enforce missed-connection buffers or compute true waiting times.

**CSA** scans chronologically ordered `Connection` objects in a single linear pass ($O(|C| + |F|)$), directly yielding earliest feasible arrival times, exact waiting and transfer durations, multi-stop access/egress support (for station names and GPS coordinates), and fast alternative discovery by selectively blocking transfer stations or routes.

---

## GTFS Calendar & Schedule Provenance

The bundled Cairo Metro GTFS feed (`data/raw/`) covers **`2024-10-28` through `2025-10-27`**.
- Requests specifying a `service_date` outside this range receive a structured **HTTP 400** (`service_date_unavailable`) error stating the available range.
- When `service_date` is omitted, the service explicitly defaults to the latest active date in the feed (`2025-10-27`) and marks responses with `"is_realtime": false` and `"is_historical_default": true`.

---

## Running the System

### 1. Activate Virtual Environment & Install Dependencies
```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

### 2. Start the FastAPI Server
```powershell
.\.venv\Scripts\python.exe -m uvicorn transitsync.backend.main:app --reload
```

### 3. Example `POST /journeys/search` Requests

Backward-compatible stop-ID request:
```json
{
  "origin_id": "sideboard.axed.redouble",
  "destination_id": "spruced.yards.formed",
  "departure_time": "08:00:00"
}
```

Station-name or coordinate request with date and preference:
```json
{
  "origin_name": "Helwan",
  "destination_name": "Shubra El-Kheima",
  "departure_time": "08:00:00",
  "service_date": "2025-06-02",
  "preference": "balanced",
  "max_alternatives": 3
}
```

### 4. Run Tests
```powershell
.\.venv\Scripts\python.exe -m pytest -v
```
