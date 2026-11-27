# TransitSync – Final QA Report (Backend-Only Deliverable)

**Audit & Verification Date:** 2026-11-27  
**Platform Scope:** Backend-only multi-modal Smart Route Planning API & Routing Engine covering Cairo Metro (L1 & L2), Egyptian National Railways (ENR), Cairo Monorail (East Nile & West Nile), and Cairo Ring Road BRT (التردد السريع).  
**Excluded Scope:** `transitsync/frontend/` (all HTML, CSS, JS frontend development and UI ownership are excluded from this Backend-only deliverable).

---

## 1. Executive Summary

- **Backend-Only Default (`transitsync/backend/main.py`):** Confirmed only `main.py` optionally references `transitsync/frontend/`. Set `TRANSITSYNC_ENABLE_FRONTEND` to default to `False`, so static UI serving is disabled by default (`GET /` returns JSON `mode="backend_only"`, `/static/*` returns `404`) and frontend assets are only served if explicitly enabled (`TRANSITSYNC_ENABLE_FRONTEND=1` / `enable_frontend=True`).
- **Backend Fixes Retained (6/6):** All 6 confirmed backend bugs remain fixed, active, and regression-tested: GPS access-walk timeline gap, `allowed_modes` overlap/identity/empty filtering, coordinate auto-promotion on `/journeys/search`, Metro winter/summer alignment, partial multi-modal Metro fare preservation, and BRT/Monorail closing departure generation.
- **Automated Pytest Suite Separation:**
  - **Backend-Only Delivery Verification (inside `dist/TransitSync_Backend_Only`, `frontend/` physically absent):** **`43 passed`** with `-k "not test_multimodal_endpoints_and_ui"`, verifying all 34 pure-Backend baseline tests + all 9 Backend regression/integration tests without frontend files.
  - **Original 35-Test UI-Asset Separation:** `tests/test_multimodal_api.py::test_multimodal_endpoints_and_ui` (1 of the original 35 tests) asserts `/` HTML and `/static/styles.css` and fails as expected under default `TRANSITSYNC_ENABLE_FRONTEND=False` or when `frontend/` is absent; it is preserved intact without deletion/weakening and passes (`44 / 44`) in the working tree when `TRANSITSYNC_ENABLE_FRONTEND=1`.
- **12 Directed Mode Pairs Verification:** **12 / 12** multi-modal route scenarios covering all **12 directed transportation mode pairs** passed time-conservation, transfer-buffer, and chronology assertions (`total_duration == waiting + in_vehicle + walking`).
- **Live Backend-Only Server Probe (from delivery copy with `frontend/` physically absent):** Verified live `uvicorn` startup serving `/`, `/docs`, `/health`, `/modes`, `/stops`, `/journeys/search`, and `/multimodal/journeys/search` while returning `404` for `/static/app.js` by default.

---

## 2. Test Execution Breakdown

| Suite | Count | Result | Scope |
|---|---|---|---|
| `tests/test_api.py` | 3 | **3 Passed** | Legacy Metro `/health`, `/stops`, `/journeys/search` compatibility & validation |
| `tests/test_routing.py` | 1 | **1 Passed** | `CSARouter` minimum transfer buffer handling |
| `tests/test_gtfs_and_transfers.py` | 6 | **6 Passed** | `time_utils`, `geo_utils`, `ScheduleManager`, `GTFSParser`, `TransferManager`, `route_planner` |
| `tests/test_journey_scenarios.py` | 11 | **11 Passed** | Metro scenarios, midnight crossing, GPS access/egress, alternatives, CSA reconstruction |
| `tests/test_enr.py` | 2 | **2 Passed** | ENR station/route/timetable parsing & invalid row resilience |
| `tests/test_monorail.py` | 2 | **2 Passed** | East Nile 22 operational stations vs West Nile 13 `testing` gating |
| `tests/test_brt.py` | 2 | **2 Passed** | 30 Ring Road BRT stations, 05:00–23:00 span, peak/off-peak headways |
| `tests/test_multimodal_integration.py` | 4 | **4 Passed** | 4-mode catalog, 12 directed pairs, peak/off-peak wait, `testing` station rejection |
| `tests/test_edge_cases.py` | 3 | **3 Passed** | Invalid IDs, impossible mode filters, post-closing, coords validation, duplicate stops |
| `tests/test_multimodal_api.py` | 1 | **Separated** (Passes with `TRANSITSYNC_ENABLE_FRONTEND=1`) | Preserved original test asserting `/` HTML + `/static/styles.css`; separated from Backend-only verification where `frontend/` is absent |
| `tests/test_regressions_and_expanded_qa.py` | 9 | **9 Passed** | 6 backend bug regressions, GPS searches across 4 modes, dataset/transfer integrity, default backend-only operation without frontend |
| **Total** | **44** | **43 Backend-only Passed** / **44 Full (`TRANSITSYNC_ENABLE_FRONTEND=1`)** | **0 Failed, 0 Skipped in matching mode** |

---

## 3. Transportation Mode Readiness (Backend & Data)

| Mode | Status | Routable / Total Stops | Active Connections (`2026-11-27`) | Provenance |
|---|---|---|---|---|
| **Cairo Metro** | **Implemented & Tested** | `108 / 108` (53 stations, L1 & L2) | `21,149` (winter weekday aligned) | `official_gtfs` (`is_estimated=True` when seasonally aligned) |
| **ENR Rail** | **Implemented & Tested** | `23 / 23` stations (5 routes, 19 trains) | `41` | `published_timetable` (`is_estimated=False`) + OSM coords |
| **Monorail** | **Implemented & Tested** (East active; West `testing`) | `22 / 35` stations (`13` West Nile `testing`) | `4,998` | OSM Relations + `published_frequency_estimate` (`is_estimated=True`) |
| **Ring Road BRT** | **Implemented & Tested** | `30 / 30` stations (`BRT_RING`) | `9,454` | OSM Ring Road + `published_frequency_estimate` (`is_estimated=True`) |

---

## 4. Remaining Backend Limitations

1. **Cairo Metro Line 3 Absent from `data/raw/`**: Preserved Metro GTFS contains Lines 1 & 2 only; cross-modal Metro links operate via Lines 1 & 2 hubs (`Al-Shohadaa`, `El-Giza`, `Shubra El-Kheima`, `New El-Marg`, `El-Zahraa`, `El-Mounib`).
2. **ENR Partial National Coverage**: No public bulk ENR GTFS exists; dataset covers 19 verified mainline/regional trains on 5 core corridors.
3. **West Nile Monorail Non-Operational**: All 13 West Nile stations remain in `testing` status and are excluded from active passenger routing.
4. **Modeled Monorail & BRT Schedules**: Per-station arrival tables are not publicly released by NAT/ECBRT; segment durations and headways are modeled from published spans and labeled `is_estimated=True`.
5. **Partial Multi-Modal Fares**: Metro GTFS fares (`8–20 EGP`) are preserved on multi-modal trips as partial fares (`scope="partial"`); Rail, Monorail, and BRT fares are not modeled in GTFS `fare_rules.txt`.
6. **Legacy Test Coupling in `tests/test_multimodal_api.py`**: Preserved unchanged from the baseline 35-test suite; its first two assertions (`/` HTML & `/static/styles.css`) assume optional static files are present when tested without `TRANSITSYNC_ENABLE_FRONTEND=0`, whereas `test_backend_operates_independently_without_frontend` verifies full backend operation with `frontend/` absent or disabled.
