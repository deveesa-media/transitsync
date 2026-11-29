# TransitSync – Backend Multi-Modal Smart Route Planning API

The **TransitSync** Backend Smart Route Planning module computes schedule-accurate, multi-modal public transit journeys across Egypt's four fixed-route public transportation systems:

1. **Cairo Metro** (Lines 1 & 2, bundled GTFS v1.1.1 from Transport for Cairo)
2. **Egyptian National Railways (ENR)** (23 stations across Cairo–Alexandria, Cairo–Aswan, Cairo–Mansoura, Adly Mansour–Suez, and Cairo–Shibin Al-Qanater)
3. **Cairo Monorail** (East Nile 22 operational stations; West Nile 13 stations marked `testing` and gated from passenger routing)
4. **Cairo Ring Road BRT (التردد السريع)** (30 operational Phase 1 & Phase 2 stations from Alexandria Agricultural Rd to Sun Capital)

*(Note: Frontend UI implementation and `transitsync/frontend/` are outside scope and excluded from the Backend-only deliverable. The Backend API starts and operates independently via REST endpoints and OpenAPI `/docs` for integration with any externally developed frontend.)*

---

## Backend-Only Project Structure

```text
Smart_Route_Planning/
├─ data/
│  ├─ raw/                 # Metro GTFS (GTFSProvider / GTFSParser + ScheduleManager)
│  ├─ rail/                # ENR stations, routes, schedules (ENRProvider)
│  ├─ monorail/            # East/West Monorail + status gating (MonorailProvider)
│  ├─ brt/                 # Ring Road BRT span & headway model (BRTProvider)
│  └─ interchanges/        # Verified inter-modal transfers.csv
├─ transitsync/
│  ├─ backend/
│  │  ├─ main.py           # FastAPI application (optional static serving disabled via TRANSITSYNC_ENABLE_FRONTEND=0)
│  │  └─ schemas.py        # Pydantic request/response models & validation
│  ├─ data_pipeline/       # gtfs_parser, schedule_manager, multimodal_catalog, providers/
│  ├─ models/              # Unified Station, Route, Connection, Transfer, DataSource models
│  ├─ routing_engine/      # CSARouter, TransferManager, JourneyBuilder, RouteOptimizer, JourneyEvaluator
│  ├─ utils/               # geo_utils, time_utils
│  ├─ route_planner.py     # Legacy single-mode Metro wrapper
│  └─ route_planning_service.py  # Unified single-mode & multi-modal service API
└─ tests/                  # Automated unit, integration, API, and regression tests (44 tests)
```

---

## Backend API Endpoints

| Endpoint | Purpose |
|---|---|
| `GET /` | Service descriptor JSON (`mode="backend_only"`, `/docs`, `/health`) by default |
| `GET /docs` | Interactive OpenAPI / Swagger API documentation |
| `GET /health` | Metro baseline status + live multi-modal mode & connection counts |
| `GET /modes` | Per-mode station/route/connection breakdown and `DataSource` provenance |
| `GET /stops` | Metro stations by default; supports `?multimodal=true`, `?mode=Rail\|BRT\|Monorail\|Metro`, `?include_non_routable=true` |
| `POST /journeys/search` | Backward-compatible journey search; auto-promotes non-Metro endpoints/coordinates and supports `multimodal=true` |
| `POST /multimodal/journeys/search` | Unified multi-modal journey search across Metro, Rail, Monorail, and BRT |

Static UI serving in [main.py](transitsync/backend/main.py) defaults to disabled (`TRANSITSYNC_ENABLE_FRONTEND=False`) and can only be enabled explicitly via `TRANSITSYNC_ENABLE_FRONTEND=1` or `create_app(..., enable_frontend=True)` when an external frontend directory is supplied.

---

## Data Provenance & Known Limitations

- **Cairo Metro (`data/raw/`)**: Official/TfC GTFS v1.1.1 covers `2024-10-28` through `2025-10-27` for **Lines 1 & 2 only** (Line 3 is not bundled). Legacy Metro-only queries outside that range return `HTTP 400` (`service_date_unavailable`). Multi-modal queries align out-of-range dates seasonally by weekday (`winter_*` vs `summer_*`) and explicitly flag legs `is_estimated=true`.
- **Egyptian National Railways (`data/rail/`)**: Station coordinates sourced from OpenStreetMap (`ODbL 1.0`). Because ENR publishes no public bulk GTFS feed, schedules cover 19 verified mainline/regional trains on 5 core corridors (`verification_level="published_timetable"`, `is_estimated=false`).
- **Cairo Monorail (`data/monorail/`)**: East Nile (22 stations) uses verified OSM coordinates (`Relation 13186211`) with published `06:00–18:00` span and modeled segment/headway estimates (`is_estimated=true`). West Nile (13 stations) is in `testing` status and excluded from passenger routing.
- **Cairo Ring Road BRT (`data/brt/`)**: 30 active Phase 1 & Phase 2 stations mapped to OSM coordinates with published `05:00–23:00` span, `300s` peak / `600s` off-peak headway, and `35 km/h` modeled segment travel times (`is_estimated=true`).
- **Fares**: GTFS fare rules cover Metro legs only; multi-modal trips surface partial Metro fares (`scope="partial"`) without inventing Rail, Monorail, or BRT fares.

---

## Setup, Running & Testing

### 1. Install Dependencies
```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

### 2. Start the Backend-Only API Server
```powershell
.\.venv\Scripts\python.exe -m uvicorn transitsync.backend.main:app --reload
```
Open `http://127.0.0.1:8000/docs` for OpenAPI / Swagger interactive endpoints.

### 3. Run the Test Suite
```powershell
# Backend-only test verification (excluding the preserved UI-asset test in test_multimodal_api.py)
.\.venv\Scripts\python.exe -m pytest -v -k "not test_multimodal_endpoints_and_ui"
```
*(Note: On Windows, `FastAPI TestClient` uses `anyio` socketpairs and should be executed outside restricted sandboxes with local loopback access. Preserved original baseline test `tests/test_multimodal_api.py::test_multimodal_endpoints_and_ui` asserts HTML `/` and `/static/styles.css` and only runs when `TRANSITSYNC_ENABLE_FRONTEND=1` in the full working tree.)*
