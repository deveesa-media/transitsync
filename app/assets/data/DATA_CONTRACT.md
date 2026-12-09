# TransitSync transit data: DATA CONTRACT v1.2.0

**للـ Backend:** الملف `transit_data.json` هو المصدر المرجعي، والـ endpoint يرجّع **نفس الشكل تماماً**. أسماء الحقول جزء ثابت من العقد. الـ JSON Schema في `transit_data.schema.json` (draft-07).

Files in this folder
- `transit_data.json`: the full structured dataset used by the main map and `GET /api/v1/transit-data`.
- `stations.json`: a smaller legacy/local station set; it is not the default station source.
- `transit_data.schema.json`: machine-checkable schema.
- `DATA_CONTRACT.md`: this file.

`stations.json` preserves selected sourced station records and metadata from
this contract, excludes ordinary bus and other non-rail stops, and includes
map-specific OpenStreetMap and Google Maps-verified rail records. It must not be
treated as a replacement for the canonical 818-station governorate dataset.

The passenger place picker uses a separate `GET /stations` endpoint. That
endpoint returns IDs, names, and coordinates from the repository-root
`stations.json` (360 records); it does not merge records from
`transit_data.json`. Descriptive metadata is matched only from this folder's
`stations.json`, while coordinate values always come from the root file. This
does not change the `GET /api/v1/transit-data` contract above.

## 1. Rules (no exceptions)

1. **No invented data.** Every station, line and route comes from a source listed in `meta.sources`. If something is missing, it is left out. Nothing is estimated "to fill the gap". Stations without a real Arabic name are excluded.
2. **Field names never change.** Optional fields may be absent; they are never renamed.
3. Every record has `source`, so the app can always show where a fact comes from.
4. Coordinates are WGS84 decimal degrees. Text is UTF-8.
5. This app dataset is Egypt-only: every station and line has `country: "EG"`;
   any route must reference Egyptian stations and a retained Egyptian line.
   Missing Egyptian coverage is not filled with records from another country.

## 2. Top level

```json
{
  "meta":     { },
  "stations": [ ],
  "lines":    [ ],
  "routes":   [ ]
}
```

`routes` may be empty. **Empty means "no complete timetable record is available in this contract", not "no service"**. Do not generate times to fill the gap.

## 3. `source` (on stations, lines, routes)

| value | meaning | example |
|---|---|---|
| `official` | published by the operator or transport authority | an operator's own GTFS feed or timetable |
| `google_maps` | station listing used to verify a station name and map coordinates; not an open-data license | Menoufia railway station listings |
| `open_data` | a third-party open dataset; not an operator endorsement | Transport for Cairo GTFS |
| `osm` | OpenStreetMap contributors (ODbL); community-mapped, not official | stops and route relations from Overpass or an OSM extract |

`open_data` is intentionally distinct: the Cairo Metro GTFS is not published by the operator, so labeling it `official` would be inaccurate. Google Maps listings are also kept distinct and are not represented as an open-data source.

## 4. `stations[]`

| field | type | required | notes |
|---|---|---|---|
| `id` | string | yes | unique, stable, pattern `^[a-z0-9][a-z0-9_.-]*$`. Examples: `eg-metro-helwan`, `osm-n123456` |
| `name_ar` | string | yes | Real Arabic station name. Records without one are excluded; do not invent a translation. |
| `name_en` | string | yes | Source-provided English name when available; may be empty. |
| `city` | string | yes | city in English, e.g. `Cairo`, `Giza`, `Alexandria`, `Minya`. For `osm` data it is the **nearest city of `tool/osm_cities.json`** to the stop (OSM routes cross city borders), so a stop between two cities gets the closer one |
| `governorate` | string | yes | Arabic name of the Egyptian governorate containing the station. |
| `last_updated` | string | yes | ISO date from the station's source `retrieved_at` value. |
| `country` | string | yes | ISO 3166-1 alpha-2, upper case; this dataset currently permits only `EG` |
| `lat` | number | no | -90 to 90; omit together with `lng` when coordinates are unavailable |
| `lng` | number | no | -180 to 180; omit together with `lat` when coordinates are unavailable |
| `types` | string[] | yes | The station's transport type(s): one or more of `metro, train, monorail, electric_train, lrt, brt, cta, tram, bus, ferry` |
| `source` | string | yes | see section 3 |
| `source_ref` | string | no | `"<meta.sources[].id>:<id inside that source>"`, for traceability |
| `lit` | boolean | no | station lighting status only when explicitly verified by the source; absent means unknown |
| `approx` | boolean | no | true when coordinates are approximate; map pins are amber and labeled "موقع تقريبي - جاري التأكد". false marks an explicitly supplied coordinate as non-approximate and uses a blue pin. |

```json
{
  "id": "eg-metro-sadat",
  "name_ar": "السادات (وسط البلد)",
  "name_en": "Sadat (Downtown)",
  "city": "Cairo",
  "governorate": "القاهرة",
  "last_updated": "2026-11-23",
  "country": "EG",
  "lat": 30.043924,
  "lng": 31.23566,
  "types": ["metro"],
  "source": "open_data",
  "source_ref": "tfc_cairo_metro_gtfs_2016:86_SAD_METRO"
}
```

An interchange is **one** station record. Lines point to it.

`name_ar` contains Arabic letters and Arabic punctuation only. Names with
Latin letters, numerals, placeholders, or other symbols are excluded; invisible
directional marks are stripped and the Persian kaf is normalized to Arabic kaf.
Station names are unique within each governorate after normalizing punctuation,
spacing, diacritics, and common Arabic letter variants. When duplicates are
merged, the record closest to sourced line-shape endpoints is retained; source
priority (`official`, `google_maps`, `open_data`, then `osm`) breaks ties. Transport types
from records within 100 metres of the retained coordinates are preserved, and
all line/route station references are remapped. Sourced line shapes remain
unchanged, so their endpoints may be within 100 metres of the retained station.

## 5. `lines[]`

| field | type | required | notes |
|---|---|---|---|
| `id` | string | yes | unique |
| `code` | string | no | short label shown on the badge: `M1`, `B7`, `Victoria` |
| `name_ar`, `name_en` | string | yes | same rule as stations |
| `transport_type` | string | yes | one value from section 4 |
| `company` | string | yes | operator name. `""` if the source does not say |
| `city`, `country` | string | yes | as stations |
| `station_ids` | string[] | yes | ordered, at least 2, every id exists in `stations` |
| `shape` | `[lat, lng][]` | no | sourced route geometry for the map, in `[latitude, longitude]` order. Draw a line only when this field exists; never substitute straight station-to-station segments. |
| `source` | string | yes | |
| `source_ref` | string | no | |
| `notes` | string | no | human remark, e.g. `"PARTIAL: ..."` |

A line with a branch (a fork) is stored as **two lines**, one per branch, because `station_ids` is a single ordered list.

## 6. `routes[]`: official services (timetable)

A route is **one service between two stations with real times**. It is the part that answers "when does it leave".

| field | type | required | notes |
|---|---|---|---|
| `id` | string | yes | unique |
| `line_id` | string | no | the line it belongs to (must exist) |
| `from_station_id`, `to_station_id` | string | yes | must exist in `stations` |
| `transport_type` | string | yes | |
| `company` | string | yes | `""` if unknown |
| `departure`, `arrival` | string | yes | `"HH:mm"`, 24h, **local time of the city**. Hours `24` to `47` are allowed for services after midnight (GTFS convention) |
| `headway_min` | number | no | if the service repeats all day, minutes between vehicles. Then `departure` = first departure of the day |
| `service_days` | string[] | no | any of `mon tue wed thu fri sat sun`. Absent = every day |
| `source` | string | yes | one of `official`, `google_maps`, `open_data`, `osm`; see section 3 |
| `source_ref` | string | no | source ID and source record ID, e.g. `source-id:trip-id` |

The current file has no real record that satisfies all these fields. Its `routes` array is `[]`; no route example is supplied here rather than inventing times, a company, or station pair.

## 7. `meta`

```json
{
  "schema_version": "1.2.0",
  "dataset_id": "transitsync-transit-data",
  "generated_at": "2026-11-25T09:58:39Z",
  "generator": "free text",
  "sources": [ { "id": "...", "name": "...", "publisher": "...", "url": "...",
                 "license": "...", "type": "open_data", "retrieved_at": "2026-11-23", "notes": "..." } ],
  "counts": { "stations": 818, "lines": 8, "routes": 0 }
}
```

- `sources[].id` is what `source_ref` starts with.
- `counts` must equal the real array lengths.
- `license` and `notes` carry the legal text. **Keep attribution** and respect "non-commercial" where the licence says so.
- Bump `schema_version`: patch for fixes, minor for new optional fields. A new major version means a breaking change and needs the frontend to agree first.

| `meta` field | type | required | meaning |
|---|---|---|---|
| `schema_version` | string | yes | contract version |
| `dataset_id` | string | yes | stable dataset identifier |
| `generated_at` | ISO 8601 date-time string | yes | time this dataset document was assembled |
| `generator` | string | no | tool or process that assembled it |
| `sources` | object[] | yes | source descriptions listed below |
| `counts` | object | yes | exact counts for the three top-level arrays |

Each `meta.sources[]` object has required string fields `id`, `name`, `publisher`,
`url`, `license`, `type`, and `retrieved_at`; `notes` is an optional string.
`type` uses the values in section 3. `retrieved_at` is an ISO date. `counts`
contains required non-negative integer fields `stations`, `lines`, and `routes`.

## 8. Integrity rules (checked by `flutter test`)

1. All `id`s are unique inside their array. Arabic station names are valid and
   unique within each governorate.
2. Every `lines[].station_ids[]`, `routes[].from_station_id`, `routes[].to_station_id` exists in `stations`.
3. `routes[].line_id`, when present, exists in `lines`.
4. The part of `source_ref` before `:` (or the whole value) is an `id` in `meta.sources`.
5. `meta.counts` equals the array lengths.
6. Coordinates are either both present and valid WGS84 numbers or both absent.
   A station without coordinates remains a valid station record; it is listed
   normally but is not placed on maps or used for distance calculations.
7. No text containing `demo`, `mock`, `fake`, `dummy` or `sample`.

Run the app tests from `app\` with `flutter test`. The model parser additionally
rejects unknown fields, invalid or unpaired WGS84 coordinates, invalid source
values, and malformed source/line/route references before data reaches the
repository.

## 9. How the backend serves it

`GET /api/v1/transit-data` returns this exact document (`Content-Type: application/json`).
The app reads it in `lib/core/services/api_service.dart`. Until the backend is ready it reads `assets/data/transit_data.json` instead; switching needs **no code change**:

```
flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
```

For large datasets the backend may also add `?city=Alexandria&country=EG` filters later (a minor version bump).

## 10. How the file is produced

| source | tool (run on a machine with internet) |
|---|---|
| any GTFS folder (agency feeds, Alexandria, Giza, Cairo bus...) | `dart run tool/import_gtfs.dart --input <folder> ...` |
| OpenStreetMap (all governorates, other countries) | `dart run tool/fetch_osm_transit.dart --cities tool/osm_cities.json` |

Both tools **merge** into `assets/data/transit_data.json` (they replace only what they previously wrote for the same source), update `meta`, and print a summary. Run `flutter test` afterwards.

## 11. What this version contains

The bundled file currently contains **817 stations, 8 lines, and 0 routes**:

- **Egypt:** 817 stations and 8 lines, including Cairo Metro stations from Transport for Cairo and OSM community-mapped stations. OSM coverage is uneven and is not an official inventory.
- **Station names:** every retained record has a sourced Arabic-only name. Records with no usable Arabic name, mixed-script/numeric labels, or placeholders are excluded; no translation is invented.
- **Sources:** Each record's `source` and optional `source_ref` identify its provenance in `meta.sources`. Only sources referenced by retained Egyptian records remain in `meta.sources` and the app's `source_config.json`.
- **Timetables:** `routes` is empty. The referenced Transport for Cairo GTFS is from 2016 and explicitly says its schedule/date information is estimated, so its times were not used. The separate workspace file `schedules.json` contains first/last operating times republished from a news article quoting a Ministry/National Authority announcement, but does not contain a complete from/to journey with an arrival time; it is not part of this contract and is not imported.
- The sample station above is from the file. No real complete `routes[]` example is available yet.

The local map snapshot contains 534 stations after removing invalid names and
same-name duplicates: 118 metro, 334 national-train, 6 OSM-tagged monorail,
10 electric-train, 3 OSM-tagged BRT, and 64 tram station-type records. Some
interchange records have more than one type. The monorail and BRT records are partial OSM coverage, not complete
inventories or route definitions; Cairo Metro Line 6 is not represented.
Filters remain available for those modes, but these counts must not be presented
as complete service coverage.

### Map-only partial coverage provenance

The 6 monorail and 3 BRT station markers in `stations.json` are mapped OSM
objects from the **OpenStreetMap Egypt extract (Geofabrik)**, retrieved on
**2026-11-24**. Source page:
https://download.geofabrik.de/africa/egypt.html. OSM attribution and license:
https://www.openstreetmap.org/copyright (ODbL 1.0). Their `source_ref` values
identify the corresponding OSM node IDs. This is community-mapped data, not an
official inventory; no additional stations are inferred from the planned
networks. The current snapshot therefore discloses 6 monorail and 3 BRT
stations, and does not include Cairo Metro Line 6 because no verified station
inventory is present in the cited sources.

## 12. AI results and source configuration

These are separate, copied AI result assets. They do not extend or alter the
`transit_data.json` schema. Files copied from `../ai/results/` retain their
original field names and values:

- `ai_metrics.json` is the AI team's `metrics.json`. Its top-level fields are
  `model_name`, `feature_columns`, `calendar_model_name`,
  `calendar_feature_columns`, `calendar_test_metrics`, `data_source`,
  `train_period`, `test_metrics`, `sklearn_version`,
  `crowding_percentiles`, and `crowding_thresholds`. The test metric keys are
  `MAE`, `RMSE`, `R2`, and `WAPE_%`; `data_source` is `synthetic`.
- `model_comparison.csv` has columns `model,split,MAE,RMSE,R2,WAPE_%`. `split`
  identifies the reported validation or test period.
- `peak_hours_by_route.csv` has columns
  `route_id,peak_hour_1,avg_passengers_1,peak_hour_2,avg_passengers_2,peak_hour_3,avg_passengers_3`.
- `route_ranking.csv` has columns
  `route_id,route_name,total_passengers,avg_per_hour,max_in_one_hour,avg_per_day`.
- `source_config.json` contains `transit_sources`, copied from the current
  transit dataset's actively referenced `meta.sources` entries without renaming their fields, and
  `ai_data_source`, which identifies the AI results as `synthetic`.

The current AI output does not include row-level hourly predictions, service
capacity, confidence intervals, or traditional-versus-TransitSync simulation
results. The app must show an unavailable/empty state for those views rather
than derive or invent their values. All numeric AI output is synthetic and
must carry a simulation notice.

## 13. Required from the Backend (proposed; not implemented)

The following server-backed features are not available in the current app.
Their UI must continue to show an explicit pending state until these APIs and
their real data exist. These proposals do not change the `transit_data.json`
schema in version 1.0.0.

### City-wide carbon aggregation

`GET /api/v1/impact/cities/{city_id}?period=...`

```json
{
  "city_id": "cairo",
  "period": "2026-01",
  "completed_trips": 0,
  "net_avoided_kg_co2e": 0.0,
  "methodology_version": "..."
}
```

Return only server-aggregated, consent-compliant trip data, with the factor
version and period. The current client stores user-recorded estimates locally;
it must not present them as a city total.

### Live location sharing

- `POST /api/v1/live-shares` creates a trip share after explicit rider consent
  and returns a high-entropy, unguessable share URL and expiry.
- `PATCH /api/v1/live-shares/{share_id}/position` updates coordinates only
  while the share is active.
- `DELETE /api/v1/live-shares/{share_id}` immediately stops sharing.

The server must expire a share no later than ten minutes after confirmed trip
arrival (and enforce a bounded maximum lifetime), revoke the URL on stop, and
avoid exposing rider identity or location to unauthorized clients.

### Passenger feedback

- `POST /api/v1/feedback` accepts the rider's rating, issue category, optional
  short comment, trip/line reference, and optional location only with separate
  consent.
- `GET /api/v1/admin/feedback?filters=...` returns authorized, filterable
  feedback and privacy-safe aggregation for the admin map/repeated-issue logic.

The client queues feedback locally while offline and must not claim delivery
until the server confirms it.

### Driver ratings and eligibility

`GET /api/v1/admin/drivers/{driver_id}/ratings?limit=...` (plus an authorized
driver/line listing endpoint) must return real rating values, rating
timestamps, and stable driver/line identifiers. The client must not mark a
driver ineligible or imply a safety score when these records are unavailable.

### Automatic safety notifications

The current check-in is local-only: location is processed while the trip screen
is open and is not uploaded. The client opens an encoded `wa.me` link; the
rider reviews the prepared text and must press WhatsApp's Send button. The app
does not send messages automatically or claim delivery.

Any future server-sent WhatsApp or other automatic safety message requires a
separate, explicit and revocable rider opt-in, a verified international-format
recipient, an approved message purpose/template, delivery status, idempotency,
rate limits, and auditable consent revocation. Proposed endpoint:
`POST /api/v1/safety-notifications`. The endpoint must never infer consent from
the locally saved trusted contacts.

### Trip geometry for local estimates

If a future trip-planning API supplies journey legs, each leg may include a
`geometry` array of sourced `[latitude, longitude]` points. It must represent
the actual route for that leg, not a straight line between stations. The local
carbon estimate currently uses Haversine distances between uniquely matched,
sourced boarding/alighting station coordinates and labels them approximate
straight-line distances; route-safety distances remain unavailable without
actual route geometry.
