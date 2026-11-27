# TransitSync – Backend Bugs Found & Fixes Retained

This document records all confirmed Backend defects reproduced during QA and fixed & retained in the Backend-only deliverable. Frontend development and `transitsync/frontend/` are excluded from this deliverable.

---

## Backend Bugs Fixed & Retained (6 / 6)

### 1. Phantom Pre-Walk Gap on GPS `next_wave` & `delayed` Alternatives
- **Location:** `transitsync/routing_engine/schedule_router.py` (`CSARouter.find_journey_plan`) and `transitsync/routing_engine/alternative_routes.py` (`JourneyEvaluator.get_alternatives`)
- **Reproduction:** Query GPS coordinates (`origin_lat=30.0415, origin_lon=31.2357`, `destination_name="Dokki"`, `departure_time="08:00:00"`, `max_alternatives=4`).
- **Expected Behavior:** Access walk begins at `query_time` (`08:00:00`), followed by waiting at the stop until the next train departs.
- **Root Cause:** `get_alternatives()` shifted `start_time_sec` forward to `first_board_dep + 1` / `start_time_sec + 900`, leaving the `"access"` `PathNode` timestamps shifted.
- **Fix Applied:** Added `min_board_time_sec: Optional[int]` to `CSARouter.find_journey_plan()`. `JourneyEvaluator` now preserves `start_time_sec` and passes `min_board_time_sec`.
- **Regression Test:** `test_regression_next_wave_gps_access_walk_has_no_phantom_gap`

### 2. `allowed_modes` Filtering Failures (Name Overlap, Identity Stop, Empty List `[]`)
- **Location:** `transitsync/data_pipeline/multimodal_catalog.py`, `transitsync/route_planning_service.py`, `transitsync/routing_engine/alternative_routes.py`, `transitsync/backend/schemas.py`, `transitsync/backend/main.py`
- **Fix Applied:**
  - `MultiModalCatalog.resolve_stop_ids_by_name()` prioritizes mode-eligible stations (`"El-Marg BRT"` when `allowed_modes={"BRT"}`).
  - `JourneyEvaluator.get_alternatives()` checks `allowed_modes` on identity stops (`origin_id == destination_id`).
  - `SearchRequest` and `RoutePlanningService.search_journeys()` reject empty `allowed_modes` (`[]` / `set()`) with `ValueError` / HTTP `422`.
- **Regression Tests:** `test_regression_allowed_modes_filtering`, `test_regression_coordinate_auto_promotion_and_api_edge_cases`

### 3. Coordinate Queries Outside Metro Coverage Not Auto-Promoted on `/journeys/search`
- **Location:** `transitsync/backend/main.py` (`_should_use_multimodal`)
- **Fix Applied:** Checks `find_nearby_stops()` against Metro vs multi-modal catalogs and promotes coordinate searches outside Metro L1/L2 walking range when multi-modal stops are nearby.
- **Regression Test:** `test_regression_coordinate_auto_promotion_and_api_edge_cases`

### 4. Metro Historical Alignment Picked `summer_vac` for Winter Dates
- **Location:** `transitsync/data_pipeline/providers/gtfs_provider.py` (`GTFSProvider._resolve_effective_date`)
- **Fix Applied:** Ranked active weekday matches by minimum cyclic day-of-year distance (`2026-11-27` aligns to `2024-11-29`, `winter_vac`, producing `21,149` winter Metro connections).
- **Regression Test:** `test_regression_metro_seasonal_alignment`

### 5. Multi-Modal Journeys Dropped Metro Leg Fare (`fare: None`)
- **Location:** `transitsync/routing_engine/alternative_routes.py` (`JourneyEvaluator._build_with_fare`)
- **Fix Applied:** Computes contiguous fare-covered Metro spans when end-to-end GTFS fare lookup returns `None`, returning `scope="partial"`, `covered_modes`, `uncovered_modes`, and explanatory `note`.
- **Regression Test:** `test_regression_multimodal_partial_metro_fare`

### 6. Exclusive `range()` Excluded Final Closing Departures on BRT (`23:00:00`) & Monorail (`18:00:00`)
- **Location:** `transitsync/data_pipeline/providers/brt_provider.py` and `transitsync/data_pipeline/providers/monorail_provider.py`
- **Fix Applied:** Included `end_sec` closing departure on the latest active service window of each day.
- **Regression Test:** `test_regression_brt_and_monorail_closing_boundaries`

---

## Backend-Only Scope Adjustment (`transitsync/backend/main.py`)
- Set `TRANSITSYNC_ENABLE_FRONTEND` to default to `False` and added optional `frontend_dir` / `enable_frontend` parameters to `create_app()`, ensuring the Backend starts cleanly without `transitsync/frontend/`, serves JSON `mode="backend_only"` on `/`, and never serves frontend assets by default.
- **Test:** `test_backend_operates_independently_without_frontend`
