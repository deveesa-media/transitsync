# TransitSync – Backend API Test Report

**Verification Date:** 2026-11-27  
**Tools Executed:** `pytest` (`tests/test_api.py`, `tests/test_multimodal_api.py`, `tests/test_regressions_and_expanded_qa.py`) and live Backend-only `uvicorn` HTTP probes from the frontend-free delivery copy (`TRANSITSYNC_ENABLE_FRONTEND` unset → defaults to `False`).

---

## 1. Backend Endpoint Verification Summary (Default Backend-Only Configuration)

| Method & Path | Scenario / Parameters | HTTP Status | Verified Output |
|---|---|---|---|
| `GET /` | Default config (`TRANSITSYNC_ENABLE_FRONTEND` unset → `False`) or missing `frontend/` | `200 OK` | JSON `{"service": "TransitSync Multi-Modal Smart Routing API", "mode": "backend_only", "docs": "/docs", "health": "/health"}` |
| `GET /static/*` | Default config (`TRANSITSYNC_ENABLE_FRONTEND` unset → `False`) | `404` | Static frontend assets are not served by default |
| `GET /docs` | OpenAPI / Swagger UI documentation | `200 OK` | Interactive OpenAPI schema UI for backend consumers |
| `GET /health` | Baseline Metro + multi-modal counts | `200 OK` | `stops_loaded=108`, `connections_loaded=30171` (Metro baseline), `multimodal_enabled=True`, `multimodal_modes=['BRT','Metro','Monorail','Rail']`, `multimodal_stops_loaded=183`, `multimodal_connections_loaded=35642` |
| `GET /modes` | Mode breakdown & `DataSource` registry | `200 OK` | Returns stats & provenance for all 4 modes + `interchanges_count=28` |
| `GET /modes?service_date=bad-date` | Invalid date format | `422` | Structured validation error |
| `GET /stops` | Legacy Metro-only default | `200 OK` | `count=53` unique Metro stations |
| `GET /stops?mode=Rail` | Mode filter: ENR | `200 OK` | `count=23` |
| `GET /stops?mode=BRT` | Mode filter: BRT | `200 OK` | `count=30` |
| `GET /stops?mode=Monorail` | Mode filter: Monorail (routable only) | `200 OK` | `count=22` (East Nile operational only) |
| `GET /stops?mode=Monorail&include_non_routable=true` | Include `testing` West Nile stops | `200 OK` | `count=35` (22 operational + 13 `testing`) |
| `GET /stops?multimodal=true&include_non_routable=true` | Full catalog | `200 OK` | `count=141` unique mode-grouped stations |
| `POST /journeys/search` | Legacy `{origin_id, destination_id, departure_time}` | `200 OK` | Preserves `is_historical_default=True`, `num_transfers=1` |
| `POST /journeys/search` | Metro out-of-range date (`2026-11-27`) | `400` | `error="service_date_unavailable"` (`2024-10-28..2025-10-27`) |
| `POST /journeys/search` | Non-Metro names (`Maadi` → `Alexandria Misr Station`) | `200 OK` | Auto-promotes to multi-modal (`modes_used=['Metro','Rail']`) |
| `POST /journeys/search` | Non-Metro GPS coords (`30.01725,31.68915` → `30.00803,31.72558`) | `200 OK` | Auto-promotes to Monorail (`modes_used=['Monorail']`) |
| `POST /journeys/search` | Invalid `origin_id="does.not.exist"` | `404` | Unknown stop error |
| `POST /journeys/search` | Invalid `departure_time="99:99:99"` | `422` | Validation error |
| `POST /multimodal/journeys/search` | `Sadat` → `Arts and Culture City` (`08:00:00`) | `200 OK` | Multi-modal `Metro → BRT → Monorail` route with legs, metrics & provenance |
| `POST /multimodal/journeys/search` | `Alexandria Misr Station` → `Maadi Carrefour BRT` (`06:00:00`) | `200 OK` | Multi-modal `Rail → Metro → BRT` route |
| `POST /multimodal/journeys/search` | `El Hosary Square` (`testing` West Nile Monorail) | `404` | Non-operational `testing` station rejection |
| `POST /multimodal/journeys/search` | `allowed_modes: []` | `422` | `"Value error, allowed_modes cannot be empty when provided."` |
| `POST /multimodal/journeys/search` | `preference: "invalid_pref"` | `422` | `"Unsupported optimization preference 'invalid_pref'..."` |
