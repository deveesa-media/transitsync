# Transit data sources

The canonical dataset is `assets/data/transit_data.json`. Its current
`meta.counts` are 817 stations, 8 lines, and 0 complete timetable routes.
See [`assets/data/DATA_CONTRACT.md`](../assets/data/DATA_CONTRACT.md) for all
field and validation rules.

| Data group | Records | Source and license | Limits |
|---|---:|---|---|
| Cairo Metro | 61 stations; 3 lines (35, 20, and 9 stations) | [Transport for Cairo Metro GTFS](https://github.com/transportforcairo/Metro-GTFS), CC BY-NC 4.0 | 2016 feed. Its README says schedules and dates are estimates, so no timetable routes are included. Non-commercial restriction applies. |
| Egypt, OSM | 756 stations and 5 mapped lines; connected route geometry is available for 4 relations | [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0 | Community-mapped; coverage and correctness vary. OSM is not an official transport authority or operator source. |

Only Arabic-only station names are retained; mixed-script, numeric, symbol,
and placeholder labels are excluded rather than translated or replaced.
Duplicate normalized names within a governorate are merged with line references
remapped. Each station carries its Arabic governorate, transport type(s),
source, and the source retrieval date as `last_updated`. Passenger views retain
OSM stations even when timetable records are absent.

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

The separate admin seed `assets/data/train_routes.json` contains legacy
entries without a verifiable source URL. They remain stored for review, but are
treated as unverified: the admin view labels their timetable details as
pending confirmation, and passenger search excludes them until an HTTPS source
is recorded and an administrator confirms the data.

The seed also includes 11 additional Cairo-Alexandria train-number/type entries
and the stop-name sequence supplied for this route. They are explicitly
unverified; class, price, departure/arrival, duration, air-conditioning, and
operating status are null and shown as pending confirmation. The official
[ENR website](https://www.enr.gov.eg/) and
[ticketing portal](https://obs.enr.gov.eg/) were checked, but no public
train-specific timetable or fare record was available to substantiate those
fields. Do not mark these entries verified or expose them as passenger
services until a matching official record is available. The original 18 seed
records remain unchanged.

The seed adds the requested numbered Cairo-Aswan and Cairo-Luxor candidates
with the supplied stop sequences, plus one pending corridor record for each of
Cairo-Damietta, Cairo-Port Said, Cairo-Suez, and Alexandria-Aswan. The latter
four corridors had no train numbers or types in the supplied information, so
those fields are explicitly pending confirmation; they are not represented as
confirmed train services. Timetables, fares, class, air-conditioning, and
operating status remain null for every added candidate. The Port Said endpoint
uses an internal pending ID because no matching station record exists in the
canonical station catalog.

## Canonical FINAL dataset

`assets/data/egypt_transit_FINAL.json` is the canonical bundled transit source:
412 stations and 912 verified manual ENR trips. The app reads this file offline
and uses the matching Firestore document `transit_data/FINAL` when it is
available. The legacy master dataset is no longer bundled or read by the app.

Stations: 973 verified list, 1670 was old estimate and is deprecated.
`assets/data/missing_coords.csv` is the authoritative coordinate-missing list:
125 unique stations, excluding `station_review_records`, which tracks name
review and not missing coordinates. The dashboard metric and the CSV row count
must remain aligned. Verified coordinates remain 58 out of the 221-record
review target.

Urban-network fare values are retained as previously configured values and
shown as approximate pending confirmation. Missing operating hours and
headways remain pending confirmation; no schedule is inferred from station
order or estimated travel times.

The urban-network seed preserves the supplied M1/M2/M3 lists and adds the
supplied LRT, monorail, and BRT stop names without fabricating missing stops.
The map uses line-specific coordinates from `assets/data/transit_network.json`,
an OpenStreetMap-derived community dataset; it is not an official operator
source. Exact line matches provide coordinates for the listed M1/M2/M3
stations, with any unmatched or ambiguous coordinates left null. The supplied
monorail and BRT lists have no complete line-specific coordinate source, so
their coordinates remain null. The East monorail list has 20 positions versus
the stated 22, West monorail has 10 versus 13, and the BRT list has 36 supplied
positions versus 47; their admin records display “بانتظار التأكيد” for the
missing station-list details. Repeated stop names remain separate ordered
entries and are not assigned guessed coordinates.

## National OSM Firestore seed

`assets/data/egypt_transit_seed.json` is a separate Overpass snapshot; it does
not replace the canonical `transit_data.json` contract. The snapshot was
retrieved from `overpass.openstreetmap.fr` on 2026-06-07 and includes 27 OSM
governorate relations, 1,310 station records, 45 OSM route relations, and no
trip records. Station records cover all governorates, with Cairo (248), Giza
(166), and Alexandria (153) having the largest urban-network coverage. The
data contains OSM tags and geometry only; names are not translated.
All 1,310 station records had coordinates in this snapshot. A total of 710
records are flagged for review, primarily for missing one or both localized
names. Three records intersect multiple governorate areas, so their
`governorate_id` is null and both OSM governorate candidates are retained
instead of choosing one. Records with neither localized name are stored as
hidden from passenger station lists until they can be identified.

The route relations are grouped as train (8), metro (9), tram (22), and bus
(6). They describe mapped OSM relations, not verified journey
timetables. Where ENR/operator data is unavailable, the seed now adds
user-directed fallback templates: trains about hourly, Cairo Metro about every
4 minutes from 05:00 to 01:00. Templates
are marked `is_estimated: true` and `is_live: false`; they are not live service
data, and no route is fabricated.

The seed reuses only fare values already present in the project: the Metro
station-count bands (10/12/15/20 EGP), the existing LRT bands (10/15/20 EGP),
and the legacy Cairo–Mansoura second-class value (55 EGP). These values carry
`is_estimated: true`, `is_live: false`, and a `price_source_ref`; the train
value has no recorded verification date and must not be presented as a current
official fare. Other route fares and durations remain null where no matching
value exists. Numeric-only OSM duration/interval tags are omitted because
their units are unclear. `trips` is empty rather than synthesized. All records
retain their OSM object reference and URL, and the file includes OpenStreetMap
contributor attribution under ODbL 1.0. OSM is community-mapped, not an
official operator source.

The admin “تحديث الكل” action uploads this bundled snapshot to Firestore
collections `governorates`, `stations`, `routes`, and `trips`. It creates
missing document IDs only and skips existing IDs; it does not replace or
delete records. Incomplete route relations are marked `needs_review` and
excluded from passenger route parsing. This action does not fetch Overpass at
runtime. Firestore rules were syntax-checked with a dry run but were not
deployed, and no Firestore upload was performed.

## Flutter runtime status

The active passenger repository obtains typed station data through
`ApiService` (bundled JSON by default, backend when `API_BASE_URL` is set).
Because the canonical dataset has no complete timetable routes, the active
repository returns no trip results rather than estimating departure/arrival
times. The existing screen remains in place and requires sourced route data
before it can display services.
