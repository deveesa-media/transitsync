# Importable Unified GTFS Snapshot (2026-11-27)

Materialized GTFS-compatible export across all 4 TransitSync modes (Cairo Metro L1/L2, ENR Rail, Cairo Monorail, and Cairo Ring Road BRT):

- `agency.txt`, `stops.txt`, `routes.txt`: Unified network inventory (including `operational_status` & `data_source_id`).
- `calendar.txt`, `calendar_dates.txt`: Service calendar & calendar exceptions schema.
- `trips.txt`, `stop_times.txt`: Materialized trips & stop schedules with `is_estimated` and `is_synthetic` provenance.
- `transfers.txt`: Intra-station platforms, Metro walkable footpaths, and verified inter-modal interchanges.
- `fare_attributes.txt`, `fare_rules.txt`: Cairo Metro GTFS fare rules (`8-20 EGP`).
- `sources.json`: Source provenance (`source_id`, `is_estimated`, `is_synthetic`, `is_realtime=false`).

Regenerate for any target date with:
```powershell
.\.venv\Scripts\python.exe -m transitsync.data_pipeline.handoff_exporter
```
