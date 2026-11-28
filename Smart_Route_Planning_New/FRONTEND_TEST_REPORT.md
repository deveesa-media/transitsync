# TransitSync – Frontend Scope Notice (Excluded from Deliverable)

**Status:** Excluded / Out of Scope  
**Deliverable Mode:** Backend-only (`transitsync/backend/`, `transitsync/routing_engine/`, `transitsync/data_pipeline/`, `transitsync/models/`, `transitsync/utils/`)

- `transitsync/frontend/` is **outside the deliverable scope** and is excluded from the Backend-only module. No HTML, CSS, or JavaScript frontend code is maintained, modified, or guaranteed as part of this Backend deliverable.
- In [transitsync/backend/main.py](transitsync/backend/main.py), static frontend serving is optional (`create_app(..., frontend_dir=..., enable_frontend=...)` / `TRANSITSYNC_ENABLE_FRONTEND=0`). When disabled or when `transitsync/frontend/` is omitted from deployment, `GET /` returns JSON service metadata (`{"service": ..., "mode": "backend_only", "docs": "/docs", "health": "/health"}`) and `/static/*` is not mounted.
- External frontends should integrate exclusively via documented JSON endpoints (`/health`, `/modes`, `/stops`, `/journeys/search`, `/multimodal/journeys/search`, `/docs`) documented in [API_TEST_REPORT.md](API_TEST_REPORT.md).
