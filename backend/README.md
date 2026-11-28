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
