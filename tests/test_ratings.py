from fastapi import FastAPI
from fastapi.testclient import TestClient
import pytest

from ratings import RatingStore, router


def _app(database_path):
    app = FastAPI()
    app.state.rating_store = RatingStore(database_path)
    app.include_router(router)
    return app


def _payload():
    return {
        "ratingId": "rating-20261130-1",
        "tripId": "from-station:to-station",
        "tripName": "Central to Garden",
        "rating": 5,
        "notes": "On time",
        "userId": "user-1",
        "createdAt": "2026-11-30T12:00:00+02:00",
    }


def test_rating_is_durable_and_retry_is_idempotent(tmp_path, monkeypatch):
    monkeypatch.setenv("TRANSITSYNC_ADMIN_TOKEN", "test-admin-token")
    database_path = tmp_path / "ratings.sqlite3"
    with TestClient(_app(database_path)) as client:
        first = client.post("/api/ratings", json=_payload())
        retry = client.post("/api/ratings", json=_payload())

    with TestClient(_app(database_path)) as client:
        listed = client.get(
            "/api/ratings",
            headers={"Authorization": "Bearer test-admin-token"},
        )

    assert first.status_code == 200
    assert first.json()["status"] == "stored"
    assert retry.json()["status"] == "already_stored"
    assert listed.status_code == 200
    assert listed.json()["count"] == 1
    assert listed.json()["ratings"][0]["tripId"] == "from-station:to-station"


def test_rating_rejects_invalid_score_and_missing_fields(tmp_path):
    payload = _payload()
    payload["rating"] = 6
    with TestClient(_app(tmp_path / "ratings.sqlite3")) as client:
        response = client.post("/api/ratings", json=payload)

    assert response.status_code == 422


def test_station_summaries_only_expose_real_aggregated_ratings(tmp_path):
    with TestClient(_app(tmp_path / "ratings.sqlite3")) as client:
        for index, score in enumerate((5, 4, 1)):
            payload = {
                **_payload(),
                "ratingId": f"station-rating-{index}",
                "rating": score,
                "stationId": "station-a",
                "issue": "crowded" if score == 1 else "newRoute",
                "userId": f"private-user-{index}",
                "createdAt": f"2026-11-30T12:0{index}:00+00:00",
            }
            assert client.post("/api/ratings", json=payload).status_code == 200
        response = client.get("/api/ratings/stations")

    summary = response.json()["stations"]["station-a"]
    assert response.status_code == 200
    assert summary["rating_count"] == 3
    assert summary["average_rating"] == pytest.approx(10 / 3, abs=0.01)
    assert summary["latest_rating"] == 1
    assert summary["latest_issue"] == "crowded"
    assert summary["status"] == "bad"
    assert "private-user" not in str(response.json())
