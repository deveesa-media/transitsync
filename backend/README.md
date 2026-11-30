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

