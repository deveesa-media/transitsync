from pathlib import Path
import sys

from fastapi.testclient import TestClient

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from trips import app


def test_trips_returns_real_gtfs_metro_journeys():
    with TestClient(app) as client:
        response = client.get(
            "/trips",
            params={
                "from_code": "M1-Ain-Helwan",
                "to_code": "M1-Shohadaa",
            },
        )

    assert response.status_code == 200
    journeys = response.json()
    assert journeys
    assert all(
        journey["from_code"] == "M1-Ain-Helwan"
        and journey["from_name_ar"] == "\u0639\u064a\u0646 \u062d\u0644\u0648\u0627\u0646"
        and journey["to_code"] == "M1-Shohadaa"
        and journey["to_name_ar"] == "\u0627\u0644\u0634\u0647\u062f\u0627\u0621"
        and journey["line"] == "M1"
        and journey["transfers"] == 0
        and journey["duration_min"] > 0
        and len(journey["departure_time"]) == 5
        and len(journey["arrival_time"]) == 5
        for journey in journeys
    )


def test_trips_returns_empty_for_enr_stations():
    with TestClient(app) as client:
        for from_code, to_code in (
            ("M1-Shohadaa", "ENR-SIDI-GABER"),
            ("ENR-SIDI-GABER", "M1-Shohadaa"),
        ):
            response = client.get(
                "/trips",
                params={"from_code": from_code, "to_code": to_code},
            )
            assert response.status_code == 200
            assert response.json() == []


def test_trips_returns_empty_for_unknown_metro_code():
    with TestClient(app) as client:
        response = client.get(
            "/trips",
            params={
                "from_code": "UNKNOWN-CODE",
                "to_code": "M1-Shohadaa",
            },
        )

    assert response.status_code == 200
    assert response.json() == []
