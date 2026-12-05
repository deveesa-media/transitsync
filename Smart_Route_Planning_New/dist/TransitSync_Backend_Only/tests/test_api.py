"""FastAPI integration tests for TransitSync backend endpoints."""

from __future__ import annotations

from fastapi.testclient import TestClient

from transitsync.backend.main import app


def test_health_and_stops_endpoints():
    with TestClient(app) as client:
        health = client.get("/health")
        assert health.status_code == 200
        body = health.json()
        assert body["status"] == "ok"
        assert body["is_realtime"] is False
        assert body["stops_loaded"] == 108
        assert body["connections_loaded"] > 10000
        assert body["calendar_coverage"]["start_date"] == "2024-10-28"
        assert body["calendar_coverage"]["end_date"] == "2025-10-27"

        stops_res = client.get("/stops")
        assert stops_res.status_code == 200
        assert stops_res.json()["count"] == 53


def test_backward_compatible_search_endpoint():
    with TestClient(app) as client:
        # Exact legacy payload contract: only origin_id, destination_id, departure_time
        resp = client.post(
            "/journeys/search",
            json={
                "origin_id": "sideboard.axed.redouble",
                "destination_id": "spruced.yards.formed",
                "departure_time": "08:00:00",
            },
        )
        assert resp.status_code == 200
        payload = resp.json()
        assert payload["status"] == "success"
        assert payload["metadata"]["is_historical_default"] is True
        assert payload["metadata"]["is_realtime"] is False
        assert len(payload["data"]) >= 1

        first = payload["data"][0]
        assert "metrics" in first
        assert "segments" in first
        assert "legs" in first
        assert first["metrics"]["num_transfers"] == 1


def test_extended_search_by_name_coords_and_validation_errors():
    with TestClient(app) as client:
        # Station names + explicit service_date + preference
        resp = client.post(
            "/journeys/search",
            json={
                "origin_name": "Helwan",
                "destination_name": "Dokki",
                "departure_time": "08:10:00",
                "service_date": "2025-06-02",
                "preference": "least_transfers",
                "max_alternatives": 3,
            },
        )
        assert resp.status_code == 200
        data = resp.json()
        assert data["metadata"]["is_historical_default"] is False
        assert data["metadata"]["service_date"] == "2025-06-02"
        assert len(data["data"]) >= 1

        # Out-of-range service_date returns structured HTTP 400
        bad_date = client.post(
            "/journeys/search",
            json={
                "origin_name": "Helwan",
                "destination_name": "Sadat",
                "departure_time": "08:00:00",
                "service_date": "2026-11-27",
            },
        )
        assert bad_date.status_code == 400
        detail = bad_date.json()["detail"]
        assert detail["error"] == "service_date_unavailable"
        assert detail["available_start_date"] == "2024-10-28"
        assert detail["available_end_date"] == "2025-10-27"

        # Invalid station ID returns HTTP 404
        bad_stop = client.post(
            "/journeys/search",
            json={
                "origin_id": "does.not.exist",
                "destination_id": "wedding.painter.apparatus",
                "departure_time": "08:00:00",
            },
        )
        assert bad_stop.status_code == 404

        # Invalid departure time returns HTTP 422
        bad_time = client.post(
            "/journeys/search",
            json={
                "origin_id": "sideboard.axed.redouble",
                "destination_id": "wedding.painter.apparatus",
                "departure_time": "99:99:99",
            },
        )
        assert bad_time.status_code == 422
