<<<<<<< HEAD
# TransitSync data API

The FastAPI application in the repository root mounts these endpoints from
`backend.api`. The SQLite database is selected with
`TRANSITSYNC_BACKEND_DB` (default: `data/backend.sqlite3`). Admin routes and the
admin WebSocket require `TRANSITSYNC_ADMIN_TOKEN`; without it, admin access
fails closed.

## Verified data and predictions

- `GET /api/trips/next?from=...&to=...` returns only future schedules marked
  verified and carrying a source URL. An optional timezone-aware `at` parameter
  selects the lookup time.
- `GET /trips?from_code=...&to_code=...` exposes those same verified schedules
  in the passenger app's trip-list format, so a newly added schedule appears on
  the next route lookup without requiring a second data store.
- `POST /api/ai/report` records an actual arrival or a passenger-reported delay
  against a verified schedule. Delay reports accept 1–1440 minutes and an
  optional note.
- `GET /api/ai/prediction` and `GET /api/trips/next` use a Rule-Based average
  of positive reports from three distinct trips in the previous seven days and
  the target service's weekday/weekend type. Schedules with explicit
  `service_days` are filtered using Cairo local time.
  Available predictions include expected delay, crowd label, confidence
  percentage, and the `[AI] متوقع` label. The API identifies the model as
  `AI تجريبي - Simulated` / `rule_based_not_lstm`; it is not an LSTM and its
  confidence percentage is a heuristic, not a calibrated probability.
- Schedules, fares, and emission factors start empty and can be managed through
  authenticated `/api/admin/*` routes. Mark records verified only after
  checking them against an authoritative source.
- Stations can be listed or imported through authenticated
  `GET`/`POST /api/admin/stations`. The payload uses `arabic_name`,
  `english_name`, `city`, `governorate`, `modes`, and `is_active`. Reposting a
  station with the same names, city, and governorate returns the existing
  record instead of creating a duplicate.
- Run `python import_cairo.py` to load the provided CSV from the repository root
  or `~/Downloads`; set `TRANSITSYNC_ADMIN_TOKEN` in the environment first.
- Cairo fare bands are stored separately from route-specific fare records.
  `GET /api/fares` lists the bands, `GET /api/fares/calculate?mode=Metro&stations=12`
  calculates a matching price, and authenticated `POST /api/admin/fares` accepts
  either format. `cairo_fares.csv` and `python import_fares.py` contain and load
  the 11 supplied bands; repeated imports skip existing mode/range keys.
- Operating hours and headways are stored separately from trip schedules.
  `GET /api/schedules` accepts optional `mode` and `line` filters, while
  authenticated `POST /api/admin/schedules` accepts either an operating
  schedule or the existing trip-schedule payload. `cairo_schedules.csv` and
  `python import_schedules.py` load the five supplied rows idempotently.
- Train routes are stored independently from station records. `GET /api/trains`
  lists routes with ordered stops, arrival/departure times, and either VIP
  first/second-class fares or regular minimum/maximum fares. Authenticated
  `POST /api/admin/trains` stores one route idempotently by train number and
  endpoints. `python import_trains.py` repairs a blank first CSV header,
  groups rows by `TrainNumber` + `From` + `To`, and imports the routes from the
  Downloads folder or repository root. Set `TRANSITSYNC_ADMIN_TOKEN` before
  running it; train imports do not create or update station records.
- Station records expose `line`, `is_transfer`, `station_order`, `arrival_time`,
  `departure_time`, and per-line `line_schedules`. Authenticated
  `PATCH /api/admin/stations/metadata` applies line/transfer metadata to a
  batch, `PUT /api/admin/stations/{station_id}` replaces one record, and
  `GET /api/stations/transfers` lists transfer stations. The batch patch does
  not add or re-import stations. `import_metro_cairo.py` reads
  `Metro Cairo - Sheet1.csv` from the repository root or `~/Downloads`, uses
  only `T_L1_N_summer_std` and `T_L2_S_winter_std`, and deduplicates by
  `StationName` plus `TransportType` before syncing station records. The
  selected trips contain 55 unique line-station entries (53 physical station
  names); repeated Cairo University on Line 2 is kept once at its first
  `StationOrder`. The import stores the selected trip's order and times,
  including separate per-line values at interchanges. Fare columns in this
  CSV are ignored; the official 27 March 2026 fare bands remain in
  `cairo_fares.csv`. Attaba is included and exposed as a Line 2 + Line 3
  transfer; rerun the importer with `TRANSITSYNC_ADMIN_TOKEN` set to refresh
  these records idempotently.

## Comparison, crowding, and carbon

- `GET /api/trips/compare` returns available sourced schedules, verified fares,
  and recent observed crowd reports. Its recommendation remains `null` until
  enough verified fare, crowd, and rating data exists to support one.
- `POST /api/crowd/report` and `GET /api/crowd/{station_code}` store and
  summarize user reports; an empty report set has no crowd status.
- `POST /api/carbon/journeys` and `GET /api/carbon/summary` store carbon
  records. Emission factors and journey-distance inputs must be sourced;
  savings require source URLs. Unavailable inputs produce `null`, not a
  default estimate.

## Live events and feedback sync

- `/api/admin/events` provides persisted event metadata and
  `/api/admin/events/ws` streams committed events to authenticated admins.
  Event messages omit note and user details; authorized clients load those
  from the protected ratings and AI-report endpoints.
  Admin access requires `TRANSITSYNC_ADMIN_TOKEN`. The Flutter admin sign-in
  validates a token entered at runtime; it is kept in memory, not embedded in
  the app. WebSocket clients may authenticate with the
  `transitsync-admin` subprotocol followed by that token.
- Passenger ratings use `POST /api/ratings`; the client keeps pending feedback
  locally and retries submission when connectivity returns. `ratingId` makes
  retries idempotent.

=======
# TransitSync ASP.NET Core backend

This .NET 10 modular monolith contains the API, application contracts, domain
model, SQL Server persistence, data importer, admin seeder, and tests. Runtime
database access uses EF Core with SQL Server. SQLite is used only by automated
tests against the same EF Core model.

## Local setup

Set a local SQL Server connection string in the current PowerShell session:

```powershell
$env:ConnectionStrings__TransitSync = 'Server=.\SQLEXPRESS;Database=TransitSync_Dev;Integrated Security=True;TrustServerCertificate=True;Encrypt=False'
```

Restore the EF command-line tool and apply migrations:

```powershell
Push-Location backend
dotnet tool restore
dotnet ef database update `
  --project TransitSync.Infrastructure\TransitSync.Infrastructure.csproj `
  --startup-project TransitSync.Api\TransitSync.Api.csproj
Pop-Location
```

In Visual Studio's **Package Manager Console** (not a regular PowerShell
terminal), run:

```powershell
Update-Database -Context TransitSyncDbContext -Project TransitSync.Infrastructure -StartupProject TransitSync.Api
```

The design-time factory loads the API's Development User Secrets, including
`ConnectionStrings:TransitSync`.

Import the canonical Flutter dataset. The importer also applies pending EF
migrations and validates the full strict JSON contract before writing rows:

```powershell
dotnet run --project backend\TransitSync.DataImporter\TransitSync.DataImporter.csproj -- app\assets\data\transit_data.json
```

Run the API in Development:

```powershell
$env:ASPNETCORE_ENVIRONMENT = 'Development'
dotnet run --project backend\TransitSync.Api\TransitSync.Api.csproj --urls http://localhost:5180
```

Swagger UI is available at `/swagger` in every environment, including production.
Development CORS allows the local Flutter Web origins listed in
`appsettings.Development.json`.
Production browser origins are denied until explicit `Cors:AllowedOrigins`
values are configured.

## Development admin account setup

In Development, the API bootstraps the configured admin account before it starts
serving requests. The Application layer applies pending migrations, creates the
Admin role and account when missing, and adds the Admin role to an existing
account. It does not replace an existing account's password. Keep the password
in User Secrets:

```powershell
dotnet user-secrets set "BootstrapAdmin:Email" "your-admin@example.com" --project backend\TransitSync.Api\TransitSync.Api.csproj
dotnet user-secrets set "BootstrapAdmin:Password" "your-12-character-or-longer-password" --project backend\TransitSync.Api\TransitSync.Api.csproj
```

The password must be at least 12 characters and include uppercase, lowercase,
and a digit. Restart the API after setting both values.

## Manual admin account setup

There are no checked-in credentials and no public account registration route.
For manual setup outside Development, set these environment variables before
running the admin seeder:

- `ConnectionStrings__TransitSync`
- `TRANSITSYNC_BOOTSTRAP_ADMIN_EMAIL`
- `TRANSITSYNC_BOOTSTRAP_ADMIN_PASSWORD`

The same password policy applies. The seeder creates or assigns the `Admin`
role without printing the password.

Run it from the repository root after setting those variables:

```powershell
dotnet run --project backend\TransitSync.AdminSeeder\TransitSync.AdminSeeder.csproj
```

Production API deployments must also set `Authentication__Jwt__SigningKey` to
a secret of at least 32 bytes, plus `Authentication__Jwt__Issuer` and
`Authentication__Jwt__Audience`. Development generates an in-memory signing
key; tokens from a prior process stop working after restart.

## Current API coverage

- `GET /api/v1/health`
- `POST /api/v1/auth/login` and `GET /api/v1/auth/me`
- `GET /api/v1/transit-data` with the exact four-root-key Flutter data shape
- `GET /api/v1/stations`
- `GET /api/v1/trips/search` currently returns no options because the source
  transit-data file contains no complete timetable routes
- `GET /api/v1/trips/{id}`
- `POST /api/v1/trips/{id}/feedback`

The schedule tables, provenance model, and station/line crosswalk tables are
ready for the route-planning import. The route-spec and crosswalk are still
needed before the CSA behavior can be ported. AI forecast import/query and the
remaining Admin dashboard endpoints are the next backend modules.

## Build and tests

```powershell
dotnet build backend\TransitSync.sln
dotnet test backend\TransitSync.sln
```
>>>>>>> origin/main


---

## Legacy Python API (kept for reference)

# TransitSync data API

The FastAPI application in the repository root mounts these endpoints from
`backend.api`. The SQLite database is selected with
`TRANSITSYNC_BACKEND_DB` (default: `data/backend.sqlite3`). Admin routes and the
admin WebSocket require `TRANSITSYNC_ADMIN_TOKEN`; without it, admin access
fails closed.

## Verified data and predictions

- `GET /api/trips/next?from=...&to=...` returns only future schedules marked
  verified and carrying a source URL. An optional timezone-aware `at` parameter
  selects the lookup time.
- `GET /trips?from_code=...&to_code=...` exposes those same verified schedules
  in the passenger app's trip-list format, so a newly added schedule appears on
  the next route lookup without requiring a second data store.
- `POST /api/ai/report` records an actual arrival or a passenger-reported delay
  against a verified schedule. Delay reports accept 1ΓÇô1440 minutes and an
  optional note.
- `GET /api/ai/prediction` and `GET /api/trips/next` use a Rule-Based average
  of positive reports from three distinct trips in the previous seven days and
  the target service's weekday/weekend type. Schedules with explicit
  `service_days` are filtered using Cairo local time.
  Available predictions include expected delay, crowd label, confidence
  percentage, and the `[AI] ┘à╪¬┘ê┘é╪╣` label. The API identifies the model as
  `AI ╪¬╪¼╪▒┘è╪¿┘è - Simulated` / `rule_based_not_lstm`; it is not an LSTM and its
  confidence percentage is a heuristic, not a calibrated probability.
- Schedules, fares, and emission factors start empty and can be managed through
  authenticated `/api/admin/*` routes. Mark records verified only after
  checking them against an authoritative source.
- Stations can be listed or imported through authenticated
  `GET`/`POST /api/admin/stations`. The payload uses `arabic_name`,
  `english_name`, `city`, `governorate`, `modes`, and `is_active`. Reposting a
  station with the same names, city, and governorate returns the existing
  record instead of creating a duplicate.
- Run `python import_cairo.py` to load the provided CSV from the repository root
  or `~/Downloads`; set `TRANSITSYNC_ADMIN_TOKEN` in the environment first.
- Cairo fare bands are stored separately from route-specific fare records.
  `GET /api/fares` lists the bands, `GET /api/fares/calculate?mode=Metro&stations=12`
  calculates a matching price, and authenticated `POST /api/admin/fares` accepts
  either format. `cairo_fares.csv` and `python import_fares.py` contain and load
  the 11 supplied bands; repeated imports skip existing mode/range keys.
- Operating hours and headways are stored separately from trip schedules.
  `GET /api/schedules` accepts optional `mode` and `line` filters, while
  authenticated `POST /api/admin/schedules` accepts either an operating
  schedule or the existing trip-schedule payload. `cairo_schedules.csv` and
  `python import_schedules.py` load the five supplied rows idempotently.
- Train routes are stored independently from station records. `GET /api/trains`
  lists routes with ordered stops, arrival/departure times, and either VIP
  first/second-class fares or regular minimum/maximum fares. Authenticated
  `POST /api/admin/trains` stores one route idempotently by train number and
  endpoints. `python import_trains.py` repairs a blank first CSV header,
  groups rows by `TrainNumber` + `From` + `To`, and imports the routes from the
  Downloads folder or repository root. Set `TRANSITSYNC_ADMIN_TOKEN` before
  running it; train imports do not create or update station records.
- Station records expose `line`, `is_transfer`, `station_order`, `arrival_time`,
  `departure_time`, and per-line `line_schedules`. Authenticated
  `PATCH /api/admin/stations/metadata` applies line/transfer metadata to a
  batch, `PUT /api/admin/stations/{station_id}` replaces one record, and
  `GET /api/stations/transfers` lists transfer stations. The batch patch does
  not add or re-import stations. `import_metro_cairo.py` reads
  `Metro Cairo - Sheet1.csv` from the repository root or `~/Downloads`, uses
  only `T_L1_N_summer_std` and `T_L2_S_winter_std`, and deduplicates by
  `StationName` plus `TransportType` before syncing station records. The
  selected trips contain 55 unique line-station entries (53 physical station
  names); repeated Cairo University on Line 2 is kept once at its first
  `StationOrder`. The import stores the selected trip's order and times,
  including separate per-line values at interchanges. Fare columns in this
  CSV are ignored; the official 27 March 2026 fare bands remain in
  `cairo_fares.csv`. Attaba is included and exposed as a Line 2 + Line 3
  transfer; rerun the importer with `TRANSITSYNC_ADMIN_TOKEN` set to refresh
  these records idempotently.

## Comparison, crowding, and carbon

- `GET /api/trips/compare` returns available sourced schedules, verified fares,
  and recent observed crowd reports. Its recommendation remains `null` until
  enough verified fare, crowd, and rating data exists to support one.
- `POST /api/crowd/report` and `GET /api/crowd/{station_code}` store and
  summarize user reports; an empty report set has no crowd status.
- `POST /api/carbon/journeys` and `GET /api/carbon/summary` store carbon
  records. Emission factors and journey-distance inputs must be sourced;
  savings require source URLs. Unavailable inputs produce `null`, not a
  default estimate.

## Live events and feedback sync

- `/api/admin/events` provides persisted event metadata and
  `/api/admin/events/ws` streams committed events to authenticated admins.
  Event messages omit note and user details; authorized clients load those
  from the protected ratings and AI-report endpoints.
  Admin access requires `TRANSITSYNC_ADMIN_TOKEN`. The Flutter admin sign-in
  validates a token entered at runtime; it is kept in memory, not embedded in
  the app. WebSocket clients may authenticate with the
  `transitsync-admin` subprotocol followed by that token.
- Passenger ratings use `POST /api/ratings`; the client keeps pending feedback
  locally and retries submission when connectivity returns. `ratingId` makes
  retries idempotent.

