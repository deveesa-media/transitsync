"""FastAPI integration tests for multi-modal endpoints and frontend UI."""

from __future__ import annotations

from fastapi.testclient import TestClient

from transitsync.backend.main import app


def test_multimodal_endpoints_and_ui():
    with TestClient(app) as client:
        # 1. Frontend UI serves cleanly
        root_res = client.get("/")
        assert root_res.status_code == 200
        assert "TransitSync Egypt" in root_res.text

        css_res = client.get("/static/styles.css")
        assert css_res.status_code == 200

        # 2. /modes reports all 4 modes and data sources
        modes_res = client.get("/modes")
        assert modes_res.status_code == 200
        modes_body = modes_res.json()
        assert set(modes_body["modes"].keys()) == {"Metro", "Rail", "Monorail", "BRT"}
        assert modes_body["interchanges_count"] >= 14

        # 3. /stops?multimodal=true returns stations across all 4 modes
        stops_res = client.get("/stops?multimodal=true&include_non_routable=true")
        assert stops_res.status_code == 200
        stops_body = stops_res.json()
        assert stops_body["count"] > 100
        modes_seen = {s["mode"] for s in stops_body["data"]}
        assert modes_seen == {"Metro", "Rail", "Monorail", "BRT"}

        # 4. /multimodal/journeys/search routes Metro -> BRT -> Monorail
        search_res = client.post(
            "/multimodal/journeys/search",
            json={
                "origin_name": "Sadat",
                "destination_name": "Arts and Culture City",
                "departure_time": "08:00:00",
                "service_date": "2026-11-27",
                "preference": "balanced",
                "max_alternatives": 3,
                "multimodal": True,
            },
        )
        assert search_res.status_code == 200
        payload = search_res.json()
        assert payload["status"] == "success"
        assert len(payload["data"]) >= 1
        top = payload["data"][0]
        assert "Metro" in top["metrics"]["modes_used"]
        assert "Monorail" in top["metrics"]["modes_used"]

        # 5. /journeys/search auto-promotes non-Metro endpoints seamlessly
        auto_res = client.post(
            "/journeys/search",
            json={
                "origin_name": "Maadi",
                "destination_name": "Alexandria Misr Station",
                "departure_time": "07:15:00",
                "service_date": "2026-11-27",
            },
        )
        assert auto_res.status_code == 200
        auto_top = auto_res.json()["data"][0]
        assert auto_top["metrics"]["modes_used"] == ["Metro", "Rail"]
