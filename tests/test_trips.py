from pathlib import Path
import json
import sys

from fastapi.testclient import TestClient

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from trips import app


def test_root_and_health_report_backend_status():
    with TestClient(app) as client:
        assert client.get("/").json() == {"status": "ok"}
        assert client.get("/health").json() == {"status": "ok"}


def test_stations_returns_coordinate_file_records_without_merging_datasets():
    dataset_path = ROOT / "stations.json"
    with dataset_path.open(encoding="utf-8") as file:
        expected = json.load(file)

    with TestClient(app) as client:
        response = client.get("/stations")

    assert response.status_code == 200
    stations = response.json()
    assert len(stations) == len(expected) == 360
    assert len({station["id"] for station in stations}) == 360
    expected_by_id = {station["id"]: station for station in expected}
    assert {station["id"] for station in stations} == set(expected_by_id)
    assert sum(station["lat"] is not None for station in stations) == 168
    assert all(
        isinstance(station["id"], str)
        and isinstance(station["name"], str)
        and (station["lat"] is None) == (station["lng"] is None)
        and station["name"] == expected_by_id[station["id"]]["name"]
        and station["lat"] == expected_by_id[station["id"]]["lat"]
        and station["lng"] == expected_by_id[station["id"]]["lng"]
        for station in stations
    )


def test_stations_endpoint_allows_cross_origin_requests():
    with TestClient(app) as client:
        response = client.options(
            "/stations",
            headers={
                "Origin": "http://192.168.1.25:5000",
                "Access-Control-Request-Method": "GET",
            },
        )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "*"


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


def test_minya_to_abu_qirqas_direct():
    with TestClient(app) as client:
        stations_response = client.get("/stations")
        response = client.get(
            "/trips",
            params={
                "from_code": "enr-cairo-aswan-022",
                "to_code": "enr-cairo-aswan-023",
            },
        )

    assert stations_response.status_code == 200
    stations_by_id = {station["id"]: station for station in stations_response.json()}
    minya = stations_by_id["enr-cairo-aswan-022"]
    abu_qirqas = stations_by_id["enr-cairo-aswan-023"]
    assert (minya["lat"], minya["lng"]) == (28.109, 30.750)
    assert (abu_qirqas["lat"], abu_qirqas["lng"]) == (27.9339, 30.8415)

    assert response.status_code == 200
    journeys = response.json()
    assert len(journeys) == 1
    journey = journeys[0]
    assert journey["transfers"] == 0
    assert journey.get("transfer_city") != "Cairo"
    assert 20 <= journey["duration_min"] <= 25
    assert 18 <= journey["distance_km"] <= 25
    assert len(journey["legs"]) == 1
    assert journey["legs"][0]["station_ids"] == [
        "enr-cairo-aswan-022",
        "enr-cairo-aswan-023",
    ]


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
