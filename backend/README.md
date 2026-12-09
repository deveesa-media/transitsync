# TransitSync backend

The active passenger API is the FastAPI application mounted by the repository
root's `trips.py`, with endpoint implementations in `backend/api.py`. Start it
from the repository root:

```powershell
python -m uvicorn trips:app --reload --host 0.0.0.0 --port 8000
```

The SQLite database defaults to `data/backend.sqlite3`; set
`TRANSITSYNC_BACKEND_DB` to use another path. Admin endpoints and the admin
WebSocket require `TRANSITSYNC_ADMIN_TOKEN`. Admin access fails closed when the
token is missing.

The Flutter app uses `app/assets/data/egypt_transit_FINAL.json` as its sole
bundled transit dataset. When available, it can read the same dataset from the
Firestore document `transit_data/FINAL`; it falls back to the bundled file.
Transit schedules and fares are not marked verified without an authoritative
source. Estimated information must remain labeled as estimated.

Run the API test suite from the repository root:

```powershell
python -m pytest tests
```
