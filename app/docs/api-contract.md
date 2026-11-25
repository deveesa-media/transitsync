# TransitSync API contract (v0.1)

This file is the agreement between the app, the backend, the AI and the simulation.
Change it **only by pull request**, and tell the team when it changes.

Conventions
- JSON, UTF-8. Times are `"HH:mm"` (24h). Durations are whole minutes.
- Names that people read (stations, lines) are objects with a language code:
  `{ "en": "Maadi", "ar": "المعادي" }`. The app falls back to `en`.
- Station ids and line codes are stable strings (`"maadi"`, `"M1"`). They come
  from GTFS (`stop_id`, `route_short_name`) when real data is imported.
- Errors: `{ "error": { "code": "string", "message": "string" } }` with a proper
  HTTP status. Never return stack traces.

## Passenger

### GET /api/stations
```json
[{ "id": "maadi", "name": { "en": "Maadi", "ar": "المعادي" } }]
```

### GET /api/trips/search?from=maadi&to=sadat&time=08:30
`time` is optional (default: now). Returns options, any order (the app sorts).
```json
{
  "trips": [{
    "id": "maadi~sadat~510~1",
    "departure": "08:33",
    "totalMinutes": 38,
    "waitMinutes": 3,
    "transfers": 1,
    "crowdLevel": "medium",
    "crowdSource": "live",
    "crowdConfidence": 0.78,
    "isLive": true,
    "legs": [
      { "mode": "metro", "line": "M1",
        "from": { "en": "Maadi", "ar": "المعادي" },
        "to":   { "en": "Sadat", "ar": "السادات" }, "minutes": 22 },
      { "mode": "bus", "line": "B7",
        "from": { "en": "Sadat", "ar": "السادات" },
        "to":   { "en": "Ramses", "ar": "رمسيس" }, "minutes": 13 }
    ]
  }]
}
```
Enums
- `mode`: `metro | bus | microbus | walk`
- `crowdLevel`: `low | medium | high`
- `crowdSource`: `live | predicted`
- `isLive`: `true` = departure time comes from vehicle tracking, `false` = timetable.

### GET /api/trips/{id}
Same object as one item of `trips`. `404` if unknown.

### POST /api/trips/{id}/feedback
```json
{ "crowdLevel": "high" }
```
Backend must rate-limit per user/device and average several reports before
changing the public crowd level.

## Admin (every call needs a valid admin token, checked by the backend)

### GET /api/admin/overview
```json
{ "passengersToday": 14210, "avgWaitMinutes": 6.8, "busyLines": 2, "fleetUsePercent": 79 }
```

### GET /api/admin/demand
```json
[{ "line": "M1", "mode": "metro",
   "points": [{ "hour": 8, "predicted": 3980, "actual": 4120 }] }]
```
`actual` is omitted for hours that have not happened yet.

### GET /api/admin/lines
```json
[{ "code": "M1", "mode": "metro",
   "name": { "en": "Helwan – New El-Marg", "ar": "حلوان – المرج الجديدة" },
   "loadPercent": 86, "vehicles": 18, "health": "normal" }]
```
`health`: `normal | delayed`.

### GET /api/admin/fleet
```json
[{ "line": "M1", "mode": "metro", "current": 18, "suggested": 20 }]
```

### GET /api/admin/performance
```json
[{ "id": "avgWait", "traditional": 11.4, "transitSync": 6.8, "lowerIsBetter": true },
 { "id": "utilization", "traditional": 58, "transitSync": 79, "lowerIsBetter": false },
 { "id": "crowdedHours", "traditional": 34, "transitSync": 19, "lowerIsBetter": true }]
```
`id`: `avgWait | utilization | crowdedHours`. Always label results as coming from
the simulation until real data exists.
