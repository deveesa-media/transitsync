"""HTTP-level tests for the FastAPI demand-prediction service."""
import pytest
from fastapi.testclient import TestClient

from src.api import app
from src.operational_pressure import load_operational_model


@pytest.fixture()
def client():
    with TestClient(app) as test_client:
        yield test_client


def test_health_reports_loaded_model(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok", "operational_pressure_model_loaded": True}


def test_predict_returns_operational_pressure_contract(client):
    artifact = load_operational_model()
    station_id = next(iter(artifact["station_thresholds"]))
    response = client.post(
        "/predict",
        json={
            "station_id": station_id,
            "date": "2025-03-20",
            "hour": 8,
            "day_of_week": 3,
            "is_holiday": False,
        },
    )

    assert response.status_code == 200
    result = response.json()
    assert set(result) == {
        "scheduled_trips_per_hour",
        "operational_pressure",
        "confidence",
        "data_source",
    }
    assert result["scheduled_trips_per_hour"] >= 0
    assert result["operational_pressure"] in {"low", "medium", "high"}
    assert 0 <= result["confidence"] <= 1
    assert result["confidence"] < 1
    assert result["data_source"] == "gtfs_real"


def test_predict_accepts_app_station_id_and_minimal_request(client):
    response = client.post(
        "/predict",
        json={
            "station_id": "eg-metro-attaba",
            "date": "2025-03-30",
            "hour": 8,
        },
    )

    assert response.status_code == 200
    assert response.json()["operational_pressure"] in {"low", "medium", "high"}
    assert response.json()["data_source"] == "gtfs_real"


@pytest.mark.parametrize(
    ("station_id", "expected_city"),
    [
        ("ENR_SIDI_GABER", "Alexandria"),
        ("ENR_MINYA", "Minya"),
    ],
)
def test_predict_uses_estimated_rules_for_non_gtfs_stations(
    client, station_id, expected_city
):
    artifact = load_operational_model()
    station = next(
        entry for entry in artifact["station_catalog"]
        if entry["station_id"] == station_id
    )
    assert station["city"] == expected_city
    response = client.post(
        "/predict",
        json={
            "station_id": station_id,
            "date": "2025-03-20",
            "hour": 8,
            "day_of_week": 3,
            "is_holiday": False,
        },
    )

    assert response.status_code == 200
    result = response.json()
    assert result["operational_pressure"] == "high"
    assert result["scheduled_trips_per_hour"] is None
    assert result["confidence"] == 0.55
    assert result["data_source"] == "rule_estimated"


def test_predict_rejects_unsupported_station_and_mismatched_weekday(client):
    payload = {
        "station_id": "UNKNOWN_STATION",
        "date": "2025-03-20",
        "hour": 8,
        "day_of_week": 3,
        "is_holiday": False,
    }
    assert client.post("/predict", json=payload).status_code == 422

    payload["station_id"] = next(iter(load_operational_model()["station_thresholds"]))
    payload["day_of_week"] = 4
    assert client.post("/predict", json=payload).status_code == 422


def test_predict_validates_service_hour(client):
    station_id = next(iter(load_operational_model()["station_thresholds"]))
    response = client.post(
        "/predict",
        json={
            "station_id": station_id,
            "date": "2025-03-20",
            "hour": 2,
            "day_of_week": 3,
            "is_holiday": False,
        },
    )

    assert response.status_code == 422


def test_predict_rejects_mismatched_holiday_candidate_flag(client):
    station_id = next(iter(load_operational_model()["station_thresholds"]))
    response = client.post(
        "/predict",
        json={
            "station_id": station_id,
            "date": "2025-01-07",
            "hour": 8,
            "day_of_week": 1,
            "is_holiday": False,
        },
    )

    assert response.status_code == 422


def test_chat_route_plans_arabic_shohadaa_to_heliopolis(client):
    response = client.post(
        "/chat/route",
        json={"question": "عايز اروح من الشهداء لمصر الجديدة"},
    )

    assert response.status_code == 200
    result = response.json()
    assert result["route_found"] is True
    assert result["origin"] == "الشهداء"
    assert result["destination"] == "مصر الجديدة (هليوبوليس)"
    assert result["lines"] == ["M2", "M3"]
    assert result["stations_count"] == 11
    assert result["duration_min"] == 27
    assert result["transfers"] == 1
    assert [step["line"] for step in result["steps"]] == ["M2", "M3"]


@pytest.mark.parametrize(
    ("question", "expected_origin", "expected_destination", "city_leg"),
    [
        ("عايز اروح القاهره وانا في المنيا", "المنيا", "القاهرة", "من المنيا لحلوان"),
        ("اسيوط القاهره", "أسيوط", "القاهرة", "من أسيوط لحلوان"),
        ("من القاهره الى المنيا", "القاهرة", "المنيا", "إلى المنيا"),
        ("من الجيزه إلى الاسكندرية", "الجيزة", "الإسكندرية", "من الجيزة"),
        ("من القاهرة ل المنيا", "القاهرة", "المنيا", "إلى المنيا"),
        ("ازاي اروح القاهرة من المنيا", "المنيا", "القاهرة", "من المنيا"),
    ],
)
def test_chat_route_understands_city_queries_and_nearest_metro(
    client,
    question,
    expected_origin,
    expected_destination,
    city_leg,
):
    response = client.post("/chat/route", json={"question": question})

    assert response.status_code == 200
    result = response.json()
    assert result["route_found"] is True
    assert result["origin"] == expected_origin
    assert result["destination"] == expected_destination
    assert result["steps"]
    assert city_leg in result["reply"]
    assert "لم أتمكن من تحديد مسار" not in result["reply"]
    if expected_origin in {"المنيا", "أسيوط"}:
        assert "حلوان" in result["reply"]
        assert "مواعيدها غير متاحة" in result["reply"]
        assert f"{expected_origin} مفيهاش مترو" in result["reply"]
        assert f"اركب مواصلة من {expected_origin} لحلوان" in result["reply"]
    if expected_destination == "المنيا":
        assert "حلوان" in result["reply"]
        assert "مواعيدها غير متاحة" in result["reply"]
        assert "بعد المترو، اركب مواصلة من حلوان إلى المنيا" in result["reply"]


def test_chat_route_returns_arabic_message_when_stations_are_unknown(client):
    response = client.post(
        "/chat/route",
        json={"question": "من محطة غير موجودة إلى وجهة غير موجودة"},
    )

    assert response.status_code == 200
    result = response.json()
    assert result["route_found"] is False
    assert "لم أتمكن" in result["reply"]
