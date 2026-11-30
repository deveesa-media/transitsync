# Transit data sources

## Canonical dataset

`app/assets/data/transit_data.json` is the canonical transit dataset. Its current
`meta.counts` are 817 stations, 8 lines, and 0 complete timetable routes.
The values are mapped/imported source records, not an official inventory of
services. `DATA_CONTRACT.md` beside the file documents its schema and limits.

| Data group | Records | Source and license | Limits |
|---|---:|---|---|
| Cairo Metro | 61 stations; 3 lines (35, 20, and 9 stations) | [Transport for Cairo Metro GTFS](https://github.com/transportforcairo/Metro-GTFS), CC BY-NC 4.0 | 2016 feed. Its README says schedules and dates are estimates, so no timetable routes are included. Non-commercial restriction applies. |
| Egypt, OSM | 756 stations and 5 mapped lines; connected route geometry is available for 4 relations | [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0 | Community-mapped; coverage and correctness vary. OSM is not an official transport authority or operator source. |

Only Arabic-only station names are retained; mixed-script, numeric, symbol,
and placeholder labels are excluded rather than translated or replaced.
Duplicate normalized names within a governorate are merged with line references
remapped. Each station includes its Arabic governorate, transport type(s),
source, and source retrieval date as `last_updated`. Passenger views retain OSM
stations even when timetable records are absent.

The dataset includes source IDs, retrieval dates, licenses, and known caveats in
`meta.sources`; records link back using `source_ref` where available. OSM
records are labeled `osm`, never `official`.

## Timetable gap

`routes` is empty because no source currently provides a complete journey record
that fits the contract's required origin, destination, departure, and arrival
fields without inference. The workspace's separate `app/assets/data/schedules.json`
contains first/last operating times republished from a news article quoting a
Ministry/National Authority announcement, but does not include complete
from/to journey times and requires primary-source verification. It is not part
of the canonical contract or Flutter asset bundle. Do not derive arrivals,
durations, or intermediate schedules from it.

## Flutter runtime status

The active passenger repository obtains typed station data through
`ApiService` (bundled JSON by default, backend when `API_BASE_URL` is set).
Because the canonical dataset has no complete timetable routes, the active
repository returns no trip results rather than estimating departure/arrival
times. The existing screen remains in place and requires sourced route data
before it can display services.
