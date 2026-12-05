# TransitSync – Final Data Quality Report

**Verification Date:** 2026-11-27  
**Audit Script:** `qa_data_and_transfers_audit.py` + `tests/test_regressions_and_expanded_qa.py::test_all_datasets_and_transfers_integrity`

---

## 1. Unified Network Totals (`2026-11-27`)

- **Total Routable Stops:** `183` (representing `141` unique station entries across 4 modes when including `13` non-routable `testing` West Nile Monorail stations)
- **Total Chronological Connections:** `35,642`
- **Duplicate Connections:** `0`
- **Broken Foreign Keys:** `0`
- **Invalid Coordinates:** `0`

---

## 2. Mode-by-Mode Data Quality & Geographic Audit

### A. Cairo Metro (`data/raw/`)
- **Source:** Transport for Cairo GTFS v1.1.1 (`feed_info.txt`, `2024-10-28` to `2025-10-27`, `https://cairometro.gov.eg/`)
- **Coverage:** Lines 1 & 2 only (`L1`, `L2`), `108` platform `stop_id`s (`53` unique stations), `16` template trips, `444` `stop_times`, `121` headway windows, `fare_attributes` (`8`, `10`, `15`, `20 EGP`) & `fare_rules` (`6,766` pairs).
- **Integrity & Geometry:** `53` consecutive template segments checked (`539.0 m`–`2487.7 m`); `0` coordinate or speed anomalies.
- **Provenance Accuracy:** `verification_level = official_gtfs`; for dates outside `2024-10-28..2025-10-27`, `GTFSProvider` aligns seasonally by weekday (`2026-11-27` → `2024-11-29`, `winter_vac`) and marks `is_estimated = True` (`historical_gtfs_weekday_aligned`).

### B. Egyptian National Railways (`data/rail/`)
- **Sources:**
  - `enr_osm_stations`: OpenStreetMap (`ODbL 1.0`, retrieved `2026-11-27`, `osm_geographic_reference`, `is_estimated=False`)
  - `enr_published_timetables`: Published ENR departures (`enr.gov.eg` / EgyTrains cross-reference, retrieved `2026-11-27`, `published_timetable`, `is_estimated=False`)
- **Coverage:** `23` stations, `5` routes (`ENR_CAIRO_ALEX`, `ENR_CAIRO_ASWAN`, `ENR_CAIRO_MANSOURA`, `ENR_ADLY_SUEZ`, `ENR_CAIRO_SHIBIN`), `19` verified trains (`60` schedule rows, `41` directed connections).
- **Geographic & Speed Check:** All consecutive stop speeds fall in realistic Egyptian rail ranges (`14.0 km/h`–`78.0 km/h` chord speed; central Cairo–Giza approach `20–30 min` for `7.0 km` and regional Adly Mansour–Suez `295–315 min` for `107.9 km` match published ENR runtimes).

### C. Cairo Monorail (`data/monorail/`)
- **Sources:**
  - `nat_monorail_osm`: OSM Relations `13186211` / `20384125` & West Cairo Monorail OSM features (`ODbL 1.0`, retrieved `2026-11-27`, `osm_geographic_reference`, `is_estimated=False`)
  - `nat_monorail_service_model`: NAT / SIS published operating span `06:00–18:00` and ~65 min end-to-end duration (`published_frequency_estimate`, `is_estimated=True`)
- **Coverage & Status Gating:**
  - `MONO_EAST`: `22` operational stations (`Cairo Stadium` → `Justice City`), chord length `49.55 km`, `4,998` connections (`06:00:00`–`18:00:00`, `300s` peak / `480s` off-peak).
  - `MONO_WEST`: `13` stations (`Wadi El-Nil` → `New October HSR`), chord length `37.84 km`, strictly marked `operational_status = testing` (`0` routable connections).

### D. Cairo Ring Road BRT (`data/brt/`)
- **Sources:**
  - `garblt_brt_osm`: OSM Ring Road `busway`/`bus_station`/`junction` coordinates (`ODbL 1.0`, retrieved `2026-11-27`, `osm_geographic_reference`, `is_estimated=False`)
  - `ecbrt_service_model`: ECBRT / SIS published `05:00–23:00` span and `1.5–5 min` peak / `~10 min` off-peak headway profile (`published_frequency_estimate`, `is_estimated=True`)
- **Coverage:** `30` active Phase 1 & Phase 2 stations (`Alexandria Agricultural Road BRT` → `Sun Capital BRT`), `29` consecutive segments (`719 m`–`7,779 m`, chord `65.77 km`, modeled road length `71.03 km` at `1.08` curvature), `9,454` connections (`05:00:00`–`23:00:00`, `300s` peak / `600s` off-peak).

---

## 3. Inter-Modal Transfers Audit (`data/interchanges/transfers.csv`)

All `14` rows (`28` bidirectional edges) were audited and verified:

| Hub | From → To | Haversine Distance | Duration / Min Buffer | Status |
|---|---|---|---|---|
| Ramses / Al-Shohadaa | `ENR_RAMSES` ↔ Metro L1/L2 (2 platforms) | `208.5–214.7 m` | `300s / 300s` (`~0.7 m/s`) | Verified |
| Giza | `ENR_GIZA` ↔ `El-Giza` Metro L2 (2 platforms) | `174.3–174.7 m` | `240s / 240s` (`0.73 m/s`) | Verified |
| Shubra El-Kheima | `ENR_SHUBRA` ↔ `Shubra El-Kheima` Metro L2 (2 platforms) | `17.4–21.0 m` | `240s / 240s` (integrated) | Verified |
| New El-Marg | `BRT_EL_MARG` ↔ `New El-Marg` Metro L1 (2 platforms) | `292.2–306.9 m` | `300s / 300s` (`~1.0 m/s`) | Verified |
| El-Zahraa | `BRT_EL_ZAHRAA` ↔ `El-Zahraa` Metro L1 (2 platforms) | `513.5–513.8 m` | `420s / 420s` (`1.22 m/s`) | Verified |
| El-Mounib / Bahr El-Azam | `BRT_BAHR_EL_AZAM` ↔ `El-Mounib` Metro L2 (2 platforms) | `624.2–632.7 m` | `507s / 480s` (`~1.24 m/s`) | Verified |
| Adly Mansour | `BRT_ADLY_MANSOUR` ↔ `ENR_ADLY_MANSOUR` | `230.6 m` | `300s / 300s` (`0.77 m/s`) | Verified |
| Tantawi / 90th Axis | `BRT_MARSHAL_TANTAWI` ↔ `MONO_E_08` (`One Ninety`) | `822.1 m` | `660s / 660s` (`1.25 m/s`) | Verified (`>800m` long walk noted) |
