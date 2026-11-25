# Transit data sources

The canonical dataset is `assets/data/transit_data.json`. Its current
`meta.counts` are 13,184 stations, 747 lines, and 0 complete timetable routes.
See [`assets/data/DATA_CONTRACT.md`](../assets/data/DATA_CONTRACT.md) for all
field and validation rules.

| Data group | Records | Source and license | Limits |
|---|---:|---|---|
| Cairo Metro | 61 stations; 3 lines (35, 20, and 9 stations) | [Transport for Cairo Metro GTFS](https://github.com/transportforcairo/Metro-GTFS), CC BY-NC 4.0 | 2016 feed. Its README says schedules and dates are estimates, so no timetable routes are included. Non-commercial restriction applies. |
| Egypt, OSM | Remaining Egyptian stations and 5 mapped lines; connected route geometry is available for 4 relations | [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0 | Community-mapped; coverage and correctness vary. OSM is not an official transport authority or operator source. The Alexandria–Aswan rail relation has gaps and is not drawn as a complete line. |
| Other countries, OSM | 8,687 stations and mapped lines across 9 countries | [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0 | Community-mapped and unevenly complete; not official service inventories. Attribution and ODbL requirements apply. |

Source IDs, retrieval dates, licenses, and known caveats are in `meta.sources`.
Records use `source_ref` where available. OSM records are labeled `osm`, never
`official`.

## Timetable gap

`routes` is empty because no source currently provides a complete journey
record with origin, destination, departure, and arrival without inference.
The separate `assets/data/schedules.json` contains first/last operating times
republished from a news article quoting a Ministry/National Authority
announcement, but has no complete from/to journey times and requires primary
source verification. It is not part of the canonical contract or Flutter asset
bundle. Do not derive arrivals, durations, or intermediate schedules from it.

## Flutter runtime status

The active passenger repository obtains typed station data through
`ApiService` (bundled JSON by default, backend when `API_BASE_URL` is set).
Because the canonical dataset has no complete timetable routes, the active
repository returns no trip results rather than estimating departure/arrival
times. The existing screen remains in place and requires sourced route data
before it can display services.
