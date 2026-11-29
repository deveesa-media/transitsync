# IDs Crosswalk (Backend Canonical <-> GTFS <-> Flutter <-> AI)

- `stations_crosswalk.csv`: Maps every stop/platform (`canonical_stop_id`, `canonical_station_key`) across all 4 modes (183 routable stops + 13 `testing` West Nile Monorail stops).
- `routes_crosswalk.csv`: Maps all 10 routes/corridors (`canonical_route_id`).
- `canonical_stop_id` and `canonical_route_id` are the authoritative IDs used by the Backend Routing API (`/stops`, `/modes`, `/journeys/search`, `/multimodal/journeys/search`).
- `gtfs_stop_id` and `gtfs_route_id` are pre-filled for Cairo Metro GTFS (`data/raw/`).
- `flutter_station_id`, `ai_station_id`, `flutter_route_id`, and `ai_route_id` are reserved columns ready to be filled with the external Flutter and AI team IDs (or set equal to `canonical_*_id` if those teams consume `/stops` and `/modes` directly).
