# TransitSync API contract (v0.2 draft)

This is the shared backend and client contract. The ASP.NET Core API is under
`/api/v1`. Breaking changes require agreement from the app, route-planning, and
AI owners before the contract version changes. Contract changes are proposed on
a branch and merged by pull request before the team adopts them.

## IDs and provenance

- `StationId` is the stable `id` already published in
  `app/assets/data/transit_data.json`, such as `eg-metro-helwan` or
  `osm-n123456`. Keep these IDs unchanged. They are lowercase strings matching
  `^[a-z0-9][a-z0-9_.-]*$`.
- GTFS stop IDs, AI station IDs, and other source IDs belong in a namespaced
  external-ID crosswalk. They do not replace canonical `StationId` values.
- `TransitLine.id` is the canonical line ID. A line-code crosswalk will map
  names such as AI `M1` and GTFS `L1` to that canonical ID. Do not rely on a
  displayed `code` as a unique key.
- Persisted operational records carry `source_id`, `is_estimated`, and
  `is_synthetic` provenance fields. The transit-data document remains the
  strict Flutter schema and therefore does not gain extra record fields.
- Historical or estimated schedules must return `isLive: false`. Relative
  crowd labels are not vehicle occupancy or capacity measurements.

Errors use this JSON shape and never contain stack traces:

```json
{"error":{"code":"string","message":"string"}}
```

## Available in the backend foundation

### `GET /api/v1/health`

Returns `{"status":"ok"}` when the API process is running.

### Authentication

`POST /api/v1/auth/login` accepts `{ "email": "...", "password": "..." }`
and returns an ASP.NET Identity backed bearer token:

```json
{"access_token":"<token>","token_type":"Bearer","expires_at_utc":"2026-11-28T12:30:00Z"}
```

`GET /api/v1/auth/me` requires that token and returns the account ID, email,
and role names. Admin APIs require the `Admin` role. Accounts are created only
by the backend admin seeder; there is no public registration route.

Passwords require at least 12 characters, including uppercase, lowercase, and
a digit. Identity locks an account after five failed passwords for 15 minutes;
the login endpoint also allows at most 10 attempts per minute from an IP.
Production must set `Authentication:Jwt:SigningKey` to a secret with at least
32 bytes. Development generates a temporary signing key at startup.

### `GET /api/v1/transit-data`

Returns the committed transit-data document directly, with exactly these four
root keys and no wrapper: `meta`, `stations`, `lines`, and `routes`. Record
fields, attribution, and ordering follow `app/assets/data/transit_data.json`.
The importer validates the current JSON contract and stores its records in SQL
Server before the API serves them.

If no document has been imported, the API returns HTTP `503` with
`transit_data_unavailable`.

### `GET /api/v1/stations`

Returns the passenger station list. `/api/stations` remains as a compatibility
alias for the original contract.

```json
[{"id":"eg-metro-maadi","name":{"en":"Maadi","ar":"المعادي"}}]
```

### `GET /api/v1/trips/search?from=&to=&time=&date=&modes=`

`from` and `to` are canonical `StationId` values. `time` is optional `HH:mm`;
`date` is optional `YYYY-MM-DD`; `modes` is an optional comma-separated list
of supported transport types.

```json
{"trips":[]}
```

The response contract is in place, but route search currently returns an empty
list. The published transit dataset has zero complete timetable routes, and
the schedule-based route planner still needs its porting specification and
station/line crosswalk. The API will not create sample departures to fill this
gap.

When journey results are available, each trip follows this shape:

```json
{
  "id":"journey-id",
  "departure":"08:33",
  "totalMinutes":38,
  "waitMinutes":3,
  "transfers":1,
  "crowdLevel":"medium",
  "crowdSource":"predicted",
  "crowdConfidence":0.78,
  "isLive":false,
  "isEstimated":true,
  "is_synthetic":true,
  "source_id":"forecast-or-schedule-source-id",
  "source":"open_data",
  "legs":[{
    "mode":"metro",
    "line":"M1",
    "from":{"en":"Maadi","ar":"المعادي"},
    "to":{"en":"Sadat","ar":"السادات"},
    "minutes":22,
    "source_id":"schedule-source-id",
    "is_estimated":true,
    "is_synthetic":false
  }]
}
```

`GET /api/v1/trips/{id}` returns the same object for a known trip and `404`
when the ID is unknown.

### `POST /api/v1/trips/{id}/feedback`

Stores passenger feedback and requires `consent_version`. The body uses the
current Flutter field names, and a report can be retried with the same `id`:

```json
{
  "id":"feedback-id",
  "from_station_id":"eg-metro-maadi",
  "to_station_id":"eg-metro-sadat",
  "station_id":"eg-metro-maadi",
  "region_id":"Cairo",
  "line_id":"eg-metro-m1",
  "rating":4,
  "driver_feedback":"good",
  "issue":"crowded",
  "note":"",
  "created_at":"2026-11-28T09:30:00Z",
  "consent_version":"2026-01"
}
```

Returns `201` for a new report, `200` for an identical retry, and `409` if the
same ID is reused with different content. Station and line IDs must exist.
Reports are tagged with backend source ID `passenger-app`,
`is_estimated: false`, and `is_synthetic: false`. The endpoint allows 20
requests per hour per `X-Device-Id` (hashed in memory), falling back to IP.

## AI forecast contract (next API milestone)

The backend stores offline forecasts; Python remains the training and
evaluation environment. AI line IDs must resolve through the line crosswalk
before import.

`POST /api/v1/admin/ai/forecasts/import` will require an Admin token. The
request is a versioned batch. The values below show field types only; they are
not a forecast output or a claim about future passenger counts:

```json
{
  "forecast_run": {
    "forecast_run_id":"run-id",
    "model_name":"history-based",
    "model_version":"1.0.0",
    "training_cutoff":"2025-12-31T23:00:00Z",
    "generated_at":"2026-01-01T00:00:00Z",
    "source_id":"synthetic-demand-v1",
    "is_synthetic":true,
    "metrics":{"mae":0,"rmse":0,"wape":0.078084}
  },
  "predictions":[{
    "line_id":"M1",
    "target_start":"2026-01-01T01:00:00Z",
    "interval_minutes":60,
    "predicted_count":1200,
    "crowd_label":"high",
    "confidence":0.8,
    "source_id":"synthetic-demand-v1",
    "is_synthetic":true
  }]
}
```

`GET /api/v1/ai/forecasts?line_id=&from=&to=` returns forecast runs and
predictions in the requested time range. Crowd labels are relative model
estimates, not real occupancy. Import and query endpoints are not implemented
yet.

## Other planned endpoints

Admin overview, stations, lines, users, demand, fleet, and simulation endpoints
are not implemented yet. When added, they will require an `Admin` bearer token.
The AI forecast import and query contracts above are also pending the Python
export and canonical line-ID crosswalk.

The local API uses the `Cors:AllowedOrigins` setting. Production defaults to
denying browser origins; set only the deployed Flutter Web and admin origins.
