import sqlite3
from datetime import datetime, time, timedelta, timezone
from time import monotonic
from zoneinfo import ZoneInfo

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient
from starlette.websockets import WebSocketDisconnect

from backend.api import attach_backend, router
from ratings import RatingStore, router as ratings_router


ADMIN_TOKEN = "test-admin-token"


def _client(database_path, monkeypatch, token=ADMIN_TOKEN):
    if token is None:
        monkeypatch.delenv("TRANSITSYNC_ADMIN_TOKEN", raising=False)
    else:
        monkeypatch.setenv("TRANSITSYNC_ADMIN_TOKEN", token)
    app = FastAPI()
    attach_backend(app, database_path)
    app.include_router(router)
    return TestClient(app)


def _schedule_payload(
    from_code,
    to_code,
    departure,
    arrival,
    verified=True,
    service_days=None,
):
    return {
        "from_code": from_code,
        "to_code": to_code,
        "departure_at": departure.isoformat(),
        "arrival_at": arrival.isoformat(),
        "service_days": service_days or [],
        "verified": verified,
        "source_url": "https://transit.example/schedule" if verified else None,
    }


def _auth():
    return {"Authorization": f"Bearer {ADMIN_TOKEN}"}


def test_empty_store_reports_unavailable_without_invented_values(tmp_path, monkeypatch):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        next_trip = client.get("/api/trips/next", params={"from": "A", "to": "B"})
        prediction = client.get("/api/ai/prediction", params={"from": "A", "to": "B"})
        crowd = client.get("/api/crowd/A")
        carbon = client.get("/api/carbon/summary")
        schedules = client.get("/api/admin/schedules", headers=_auth())
        fares = client.get("/api/admin/fares", headers=_auth())
        factors = client.get("/api/admin/emission-factors", headers=_auth())

    assert next_trip.json() == {"status": "unavailable", "schedules": []}
    assert prediction.json()["model"] == "AI تجريبي - Simulated"
    assert prediction.json()["model_type"] == "rule_based_not_lstm"
    assert prediction.json()["status"] == "unavailable"
    assert prediction.json()["prediction"] is None
    assert crowd.json()["status"] is None
    assert crowd.json()["report_count"] == 0
    assert carbon.json()["total_emission_kg_co2e"] is None
    assert carbon.json()["total_money_saved"] is None
    assert carbon.json()["total_time_saved_minutes"] is None
    assert schedules.json()["items"] == []
    assert fares.json()["items"] == []
    assert factors.json()["items"] == []


def test_legacy_ai_reports_migrate_to_ai_reports(tmp_path, monkeypatch):
    database_path = tmp_path / "backend.sqlite3"
    with sqlite3.connect(database_path) as connection:
        connection.execute(
            """
            CREATE TABLE ai_user_reports (
                id TEXT PRIMARY KEY,
                schedule_id TEXT NOT NULL,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                scheduled_arrival_at TEXT NOT NULL,
                actual_arrival_at TEXT NOT NULL,
                delay_seconds INTEGER NOT NULL,
                reported_at TEXT NOT NULL
            )
            """
        )
        connection.execute(
            """
            INSERT INTO ai_user_reports VALUES (
                'legacy-report', 'legacy-schedule', 'A', 'B',
                '2026-11-30T12:00:00+00:00',
                '2026-11-30T12:10:00+00:00', 600,
                '2026-11-30T12:15:00+00:00'
            )
            """
        )

    with _client(database_path, monkeypatch) as client:
        response = client.get("/api/admin/ai/reports", headers=_auth())

    assert response.status_code == 200
    assert response.json()["reports"] == [
        {
            "id": "legacy-report",
            "schedule_id": "legacy-schedule",
            "from_code": "A",
            "to_code": "B",
            "report_type": "arrival",
            "scheduled_arrival_at": "2026-11-30T12:00:00+00:00",
            "actual_arrival_at": "2026-11-30T12:10:00+00:00",
            "delay_seconds": 600,
            "note": None,
            "reported_at": "2026-11-30T12:15:00+00:00",
            "day_type": "weekday",
            "delay_minutes": 10,
        }
    ]


def test_admin_auth_fails_closed_and_crud_persists(tmp_path, monkeypatch):
    database_path = tmp_path / "backend.sqlite3"
    with _client(database_path, monkeypatch, token=None) as client:
        assert client.get("/api/admin/schedules").status_code == 503

    with _client(database_path, monkeypatch) as client:
        assert client.get("/api/admin/schedules").status_code == 401
        assert client.get(
            "/api/admin/schedules",
            headers={"Authorization": "Bearer wrong"},
        ).status_code == 401
        future = datetime.now(timezone.utc) + timedelta(hours=2)
        created = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A", "B", future, future + timedelta(minutes=30)
            ),
        )
        assert created.status_code == 201
        schedule_id = created.json()["id"]
        fare = client.post(
            "/api/admin/fares",
            headers=_auth(),
            json={
                "from_code": "A",
                "to_code": "B",
                "amount": 12,
                "currency": "EGP",
                "source_url": "https://transit.example/fares",
            },
        )
        assert fare.status_code == 201
        updated_fare = client.put(
            f"/api/admin/fares/{fare.json()['id']}",
            headers=_auth(),
            json={
                "from_code": "A",
                "to_code": "B",
                "amount": 15,
                "currency": "EGP",
                "source_url": "https://transit.example/fares",
            },
        )
        assert updated_fare.status_code == 200
        assert updated_fare.json()["amount"] == 15
        assert client.get(
            f"/api/admin/fares/{fare.json()['id']}", headers=_auth()
        ).json()["amount"] == 15
        assert client.delete(
            f"/api/admin/fares/{fare.json()['id']}", headers=_auth()
        ).status_code == 204
        event_list = client.get("/api/admin/events", headers=_auth())
        assert event_list.status_code == 200
        assert any(
            event["resource_id"] == schedule_id
            and event["event_type"] == "schedule.created"
            for event in event_list.json()["events"]
        )

    with _client(database_path, monkeypatch) as client:
        persisted = client.get(
            f"/api/admin/schedules/{schedule_id}", headers=_auth()
        )
        assert persisted.status_code == 200
        assert persisted.json()["source_url"] == "https://transit.example/schedule"
        assert client.delete(
            f"/api/admin/schedules/{schedule_id}", headers=_auth()
        ).status_code == 204
        assert client.get(
            f"/api/admin/schedules/{schedule_id}", headers=_auth()
        ).status_code == 404


def test_admin_stations_persist_and_duplicate_posts_are_skipped(tmp_path, monkeypatch):
    station = {
        "arabic_name": "محطة الاختبار",
        "english_name": "Test Station",
        "city": "Cairo",
        "governorate": "Cairo",
        "modes": ["Metro"],
        "is_active": True,
        "station_order": 22,
        "arrival_time": "06:05:33",
        "departure_time": "06:06:03",
        "line_schedules": [
            {
                "line": "Line 1",
                "station_order": 22,
                "arrival_time": "06:05:33",
                "departure_time": "06:06:03",
                "train_number": "T_L1_N_summer_std",
            }
        ],
    }
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        assert client.get("/api/admin/stations").status_code == 401
        created = client.post(
            "/api/admin/stations", headers=_auth(), json=station
        )
        duplicate = client.post(
            "/api/admin/stations",
            headers=_auth(),
            json={**station, "arabic_name": f" {station['arabic_name']} "},
        )
        updated = client.patch(
            f"/api/admin/stations/{created.json()['id']}",
            headers=_auth(),
            json={"line": "Line 1 + Line 2", "is_transfer": True},
        )
        batch_updated = client.patch(
            "/api/admin/stations/metadata",
            headers=_auth(),
            json={
                "items": [
                    {
                        "station_id": created.json()["id"],
                        "line": "Line 1 + Line 2",
                        "is_transfer": True,
                    }
                ]
            },
        )
        replaced = client.put(
            f"/api/admin/stations/{created.json()['id']}",
            headers=_auth(),
            json={
                **station,
                "arabic_name": "محطة الاختبار المعدلة",
                "line": "Line 1 + Line 2",
                "is_transfer": True,
            },
        )
        listing = client.get("/api/admin/stations", headers=_auth())
        transfers = client.get("/api/stations/transfers")

    assert created.status_code == 201
    assert created.json()["duplicate"] is False
    assert duplicate.status_code == 200
    assert duplicate.json()["duplicate"] is True
    assert updated.status_code == 200
    assert batch_updated.status_code == 200
    assert replaced.status_code == 200
    assert listing.status_code == 200
    assert len(listing.json()["items"]) == 1
    assert listing.json()["items"][0]["modes"] == ["Metro"]
    assert listing.json()["items"][0]["arabic_name"] == "محطة الاختبار المعدلة"
    assert listing.json()["items"][0]["line"] == "Line 1 + Line 2"
    assert listing.json()["items"][0]["station_order"] == 22
    assert listing.json()["items"][0]["arrival_time"] == "06:05:33"
    assert listing.json()["items"][0]["departure_time"] == "06:06:03"
    assert listing.json()["items"][0]["line_schedules"] == station[
        "line_schedules"
    ]
    assert len(transfers.json()["items"]) == 1


def test_cairo_fares_and_schedules_are_idempotent_and_filterable(tmp_path, monkeypatch):
    fare = {
        "mode": "Metro",
        "min_stations": 10,
        "max_stations": 16,
        "price_egp": 12,
        "source": "وزارة النقل 27 مارس 2026",
    }
    schedule = {
        "mode": "Metro",
        "line": "Line 1",
        "first_trip": "05:15",
        "last_trip": "00:30",
        "frequency_peak_min": 3,
        "frequency_offpeak_min": 5,
        "notes": "حلوان - المرج الجديدة",
    }
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        created_fare = client.post("/api/admin/fares", headers=_auth(), json=fare)
        duplicate_fare = client.post("/api/admin/fares", headers=_auth(), json=fare)
        fare_list = client.get("/api/fares")
        calculated = client.get(
            "/api/fares/calculate", params={"mode": "Metro", "stations": 12}
        )
        updated_fare = client.put(
            f"/api/admin/fares/{created_fare.json()['id']}",
            headers=_auth(),
            json={**fare, "price_egp": 14},
        )
        updated_fare_list = client.get("/api/fares")
        created_schedule = client.post(
            "/api/admin/schedules", headers=_auth(), json=schedule
        )
        duplicate_schedule = client.post(
            "/api/admin/schedules", headers=_auth(), json=schedule
        )
        schedule_list = client.get(
            "/api/schedules", params={"mode": "Metro", "line": "Line 1"}
        )
        updated_schedule = client.put(
            f"/api/admin/schedules/{created_schedule.json()['id']}",
            headers=_auth(),
            json={**schedule, "first_trip": "05:00"},
        )
        updated_schedule_list = client.get("/api/schedules")
        deleted_fare = client.delete(
            f"/api/admin/fares/{created_fare.json()['id']}", headers=_auth()
        )
        deleted_schedule = client.delete(
            f"/api/admin/schedules/{created_schedule.json()['id']}",
            headers=_auth(),
        )
        empty_fare_list = client.get("/api/fares")
        empty_schedule_list = client.get("/api/schedules")

    assert created_fare.status_code == 201
    assert duplicate_fare.status_code == 200
    assert duplicate_fare.json()["duplicate"] is True
    assert len(fare_list.json()["items"]) == 1
    assert calculated.json()["price_egp"] == 12
    assert updated_fare.status_code == 200
    assert updated_fare_list.json()["items"][0]["price_egp"] == 14
    assert created_schedule.status_code == 201
    assert duplicate_schedule.status_code == 200
    assert duplicate_schedule.json()["duplicate"] is True
    assert len(schedule_list.json()["items"]) == 1
    assert updated_schedule.status_code == 200
    assert updated_schedule_list.json()["items"][0]["first_trip"] == "05:00"
    assert deleted_fare.status_code == 204
    assert deleted_schedule.status_code == 204
    assert empty_fare_list.json()["items"] == []
    assert empty_schedule_list.json()["items"] == []


def test_next_trips_excludes_unverified_and_unsourced_schedules(tmp_path, monkeypatch):
    now = datetime.now(timezone.utc)
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        unverified = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A", "B", now + timedelta(minutes=10), now + timedelta(minutes=40), False
            ),
        )
        verified = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A", "B", now + timedelta(minutes=20), now + timedelta(minutes=50)
            ),
        )
        response = client.get("/api/trips/next", params={"from": "A", "to": "B"})

    assert unverified.status_code == verified.status_code == 201
    assert response.json()["status"] == "available"
    assert [row["id"] for row in response.json()["schedules"]] == [verified.json()["id"]]


def test_next_trips_respect_schedule_service_days(tmp_path, monkeypatch):
    cairo = ZoneInfo("Africa/Cairo")
    target_date = datetime.now(cairo).date() + timedelta(days=1)
    target_weekday = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")[
        target_date.weekday()
    ]
    other_weekday = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")[
        (target_date.weekday() + 1) % 7
    ]
    query_at = datetime.combine(target_date, time(10, 15), tzinfo=cairo)
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        wrong_day = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "مغاغة",
                "القاهرة",
                datetime.combine(target_date, time(11), tzinfo=cairo),
                datetime.combine(target_date, time(12), tzinfo=cairo),
                service_days=[other_weekday],
            ),
        )
        matching_day = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "مغاغة",
                "القاهرة",
                datetime.combine(target_date, time(12), tzinfo=cairo),
                datetime.combine(target_date, time(13), tzinfo=cairo),
                service_days=[target_weekday],
            ),
        )
        response = client.get(
            "/api/trips/next",
            params={"from": "مغاغة", "to": "القاهرة", "at": query_at.isoformat()},
        )

    assert wrong_day.status_code == 201
    assert matching_day.status_code == 201
    assert [item["id"] for item in response.json()["schedules"]] == [
        matching_day.json()["id"]
    ]


def test_next_trips_honors_requested_local_time(tmp_path, monkeypatch):
    now = datetime.now(timezone.utc)
    first_departure = now + timedelta(minutes=10)
    second_departure = now + timedelta(minutes=30)
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A",
                "B",
                first_departure,
                first_departure + timedelta(minutes=30),
            ),
        )
        second = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A",
                "B",
                second_departure,
                second_departure + timedelta(minutes=30),
            ),
        ).json()
        response = client.get(
            "/api/trips/next",
            params={
                "from": "A",
                "to": "B",
                "at": (first_departure + timedelta(minutes=5)).isoformat(),
            },
        )

    assert response.status_code == 200
    assert [row["id"] for row in response.json()["schedules"]] == [second["id"]]


def test_trip_comparison_only_uses_verified_fares_and_never_guesses_best(
    tmp_path, monkeypatch
):
    departure = datetime.now(timezone.utc) + timedelta(hours=1)
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        schedule = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json={
                **_schedule_payload(
                    "A", "B", departure, departure + timedelta(minutes=30)
                ),
                "transport_type": "train",
            },
        )
        client.post(
            "/api/admin/fares",
            headers=_auth(),
            json={
                "from_code": "A",
                "to_code": "B",
                "amount": 9,
                "currency": "EGP",
                "transport_type": "train",
                "source_url": None,
            },
        )
        verified_fare = client.post(
            "/api/admin/fares",
            headers=_auth(),
            json={
                "from_code": "A",
                "to_code": "B",
                "amount": 12,
                "currency": "EGP",
                "transport_type": "train",
                "verified": True,
                "source_url": "https://transit.example/fares",
            },
        )
        client.post(
            "/api/crowd/report",
            json={"station_code": "A", "crowd_level": "medium"},
        )
        comparison = client.get(
            "/api/trips/compare", params={"from": "A", "to": "B"}
        )

    assert schedule.status_code == 201
    assert verified_fare.status_code == 201
    result = comparison.json()
    assert result["status"] == "available"
    assert result["options"][0]["fare"]["amount"] == 12
    assert result["options"][0]["crowd"]["status"] == "medium"
    assert [mode["transport_type"] for mode in result["modes"]] == [
        "train",
        "microbus",
        "bus",
    ]
    assert result["recommendation"]["transport_type"] == "train"
    assert result["recommendation"]["reason"] == (
        "lowest_verified_fare_with_verified_schedule"
    )


def test_rule_prediction_uses_verified_schedule_and_recent_actual_report(
    tmp_path, monkeypatch
):
    now = datetime.now(timezone.utc)
    next_departure = now + timedelta(hours=1)
    next_arrival = now + timedelta(hours=1, minutes=30)
    database_path = tmp_path / "backend.sqlite3"
    with _client(database_path, monkeypatch) as client:
        old_schedules = []
        for hours_ago in (4, 3, 2):
            past_departure = now - timedelta(hours=hours_ago)
            past_arrival = past_departure + timedelta(minutes=30)
            old_schedules.append(
                client.post(
                    "/api/admin/schedules",
                    headers=_auth(),
                    json=_schedule_payload("A", "B", past_departure, past_arrival),
                ).json()
            )
        next_schedule = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload("A", "B", next_departure, next_arrival),
        ).json()
        before_report = client.get(
            "/api/ai/prediction", params={"from": "A", "to": "B"}
        ).json()
        assert before_report["status"] == "unavailable"
        assert before_report["prediction"] is None
        for index, old_schedule in enumerate(old_schedules):
            past_arrival = datetime.fromisoformat(old_schedule["arrival_at"])
            report = client.post(
                "/api/ai/report",
                json={
                    "schedule_id": old_schedule["id"],
                    "actual_arrival_at": (
                        past_arrival + timedelta(minutes=7)
                    ).isoformat(),
                },
            )
            assert report.status_code == 201
            if index < 2:
                prediction_before_threshold = client.get(
                    "/api/ai/prediction", params={"from": "A", "to": "B"}
                ).json()
                assert prediction_before_threshold["status"] == "unavailable"
        prediction = client.get("/api/ai/prediction", params={"from": "A", "to": "B"})

    assert report.json()["report"]["delay_seconds"] == 420
    result = prediction.json()
    assert result["model"] == "AI تجريبي - Simulated"
    assert result["model_type"] == "rule_based_not_lstm"
    assert result["status"] == "available"
    assert result["prediction"]["schedule_id"] == next_schedule["id"]
    assert result["prediction"]["delay_seconds"] == 420
    assert result["prediction"]["based_on_report_count"] == 3
    assert result["prediction"]["confidence_percent"] == 85
    assert result["prediction"]["label"] == "[AI] متوقع"
    with _client(database_path, monkeypatch) as reopened:
        admin_reports = reopened.get(
            "/api/admin/ai/reports", headers=_auth()
        ).json()["reports"]
        predictions = reopened.get(
            "/api/admin/ai/predictions", headers=_auth()
        ).json()["predictions"]
    assert admin_reports[0]["id"] == report.json()["report"]["id"]
    assert predictions[0]["schedule_id"] == next_schedule["id"]


def test_duplicate_reports_for_one_trip_do_not_meet_three_trip_threshold(
    tmp_path, monkeypatch
):
    now = datetime.now(timezone.utc)
    past_departure = now - timedelta(hours=2)
    next_departure = now + timedelta(hours=1)
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        past_schedule = client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A",
                "B",
                past_departure,
                past_departure + timedelta(minutes=30),
            ),
        ).json()
        client.post(
            "/api/admin/schedules",
            headers=_auth(),
            json=_schedule_payload(
                "A",
                "B",
                next_departure,
                next_departure + timedelta(minutes=30),
            ),
        )
        for _ in range(3):
            report = client.post(
                "/api/ai/report",
                json={
                    "schedule_id": past_schedule["id"],
                    "report_type": "delay",
                    "delay_minutes": 10,
                },
            )
            assert report.status_code == 201
        prediction = client.get(
            "/api/ai/prediction", params={"from": "A", "to": "B"}
        ).json()

    assert prediction["status"] == "unavailable"
    assert prediction["reason"] == (
        "requires_three_distinct_delayed_trips_for_day_type"
    )


def test_next_train_prediction_includes_delay_crowd_confidence_and_label(
    tmp_path, monkeypatch
):
    now = datetime.now(timezone.utc)
    cairo = ZoneInfo("Africa/Cairo")
    target_date = now.astimezone(cairo).date() + timedelta(days=1)
    while target_date.weekday() in (4, 5):
        target_date += timedelta(days=1)
    next_departure = datetime.combine(target_date, time(11), tzinfo=cairo)
    next_arrival = next_departure + timedelta(hours=1)
    target_weekday = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")[
        target_date.weekday()
    ]
    past_weekdays = []
    for offset in range(1, 8):
        past_date = now.astimezone(cairo).date() - timedelta(days=offset)
        if past_date.weekday() not in (4, 5):
            past_weekdays.append(past_date)
        if len(past_weekdays) == 3:
            break

    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        for past_date in past_weekdays:
            departure = datetime.combine(past_date, time(6), tzinfo=cairo)
            schedule = client.post(
                "/api/admin/schedules",
                headers=_auth(),
                json=_schedule_payload(
                    "مغاغة",
                    "القاهرة",
                    departure,
                    departure + timedelta(minutes=60),
                    service_days=[
                        ("mon", "tue", "wed", "thu", "fri", "sat", "sun")[
                            past_date.weekday()
                        ]
                    ],
                ),
            ).json()
            report = client.post(
                "/api/ai/report",
                json={
                    "schedule_id": schedule["id"],
                    "report_type": "delay",
                    "delay_minutes": 10,
                    "note": "تأخير",
                },
            )
            assert report.status_code == 201

        client.post(
            "/api/crowd/report",
            json={"station_code": "مغاغة", "crowd_level": "medium"},
        )
        with client.websocket_connect(
            "/api/admin/events/ws", headers=_auth()
        ) as websocket, client.websocket_connect(
            "/api/schedules/events/ws"
        ) as passenger_websocket:
            started = monotonic()
            next_schedule = client.post(
                "/api/admin/schedules",
                headers=_auth(),
                json=_schedule_payload(
                    "مغاغة",
                    "القاهرة",
                    next_departure,
                    next_arrival,
                    service_days=[target_weekday],
                ),
            )
            pushed = websocket.receive_json()
            passenger_event = passenger_websocket.receive_json()
            live_elapsed = monotonic() - started
            response = client.get(
                "/api/trips/next",
                params={
                    "from": "مغاغة",
                    "to": "القاهرة",
                    "at": datetime.combine(
                        target_date, time(10, 15), tzinfo=cairo
                    ).isoformat(),
                },
            )
            passenger_trips = client.get(
                "/trips",
                params={
                    "from_code": "مغاغة",
                    "to_code": "القاهرة",
                    "at": datetime.combine(
                        target_date, time(10, 15), tzinfo=cairo
                    ).isoformat(),
                },
            )
            passenger_websocket.close()
            websocket.close()
        events = client.get("/api/admin/events", headers=_auth()).json()["events"]
        predictions = client.get(
            "/api/admin/ai/predictions", headers=_auth()
        ).json()["predictions"]

    result = response.json()
    passenger_result = passenger_trips.json()
    assert next_schedule.status_code == 201
    assert pushed["resource"] == "schedules"
    assert pushed["resource_id"] == next_schedule.json()["id"]
    assert passenger_event == {"type": "schedule_changed"}
    assert live_elapsed < 2
    assert result["status"] == "available"
    assert result["next_train"]["departure_time"] == "11:00"
    assert result["ai_prediction"]["predicted_departure_time"] == "11:10"
    assert result["ai_prediction"]["expected_delay_minutes"] == 10
    assert result["ai_prediction"]["crowd_label"] == "متوسط"
    assert result["ai_prediction"]["confidence_percent"] == 85
    assert result["ai_prediction"]["day_type"] == "weekday"
    assert result["ai_prediction"]["label"] == "[AI] متوقع"
    assert "أكيد" not in str(result)
    assert passenger_result[0]["from_name_ar"] == "مغاغة"
    assert passenger_result[0]["to_name_ar"] == "القاهرة"
    assert passenger_result[0]["departure_time"] == "11:00"
    assert any(event["resource"] == "ai_report" for event in events)
    assert len(predictions) == 1


def test_crowd_and_carbon_only_aggregate_observed_or_sourced_values(
    tmp_path, monkeypatch
):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        client.post(
            "/api/crowd/report",
            json={"station_code": "A", "crowd_level": "high"},
        )
        crowd = client.get("/api/crowd/A")
        missing_factor_journey = client.post(
            "/api/carbon/journeys",
            json={
                "from_code": "A",
                "to_code": "B",
                "mode": "metro",
                "distance_km": 10,
            },
        )
        unavailable_summary = client.get("/api/carbon/summary")
        factor = client.post(
            "/api/admin/emission-factors",
            headers=_auth(),
            json={
                "mode": "bus",
                "kg_co2e_per_km": 0.2,
                "verified": True,
                "source_url": "https://transit.example/factors",
            },
        )
        sourced_journey = client.post(
            "/api/carbon/journeys",
            json={
                "from_code": "A",
                "to_code": "B",
                "mode": "bus",
                "distance_km": 10,
                "distance_source_url": "https://transit.example/distances",
                "money_saved": 4.5,
                "money_source": "https://transit.example/fares",
                "time_saved_minutes": 8,
                "time_source": "https://transit.example/times",
            },
        )
        final_summary = client.get("/api/carbon/summary")

    assert crowd.json()["status"] == "high"
    assert crowd.json()["report_count"] == 1
    assert missing_factor_journey.json()["journey"]["emission_kg_co2e"] is None
    assert unavailable_summary.json()["total_emission_kg_co2e"] is None
    assert factor.status_code == 201
    assert sourced_journey.json()["journey"]["emission_kg_co2e"] == pytest.approx(2)
    assert sourced_journey.json()["journey"]["co2_saved_kg"] == pytest.approx(1.2)
    assert final_summary.json()["emissions_status"] == "unavailable"
    assert final_summary.json()["total_emission_kg_co2e"] is None
    assert final_summary.json()["total_money_saved"] is None
    assert final_summary.json()["total_co2_saved_kg"] == pytest.approx(2.4)
    assert final_summary.json()["total_time_saved_minutes"] is None


def test_carbon_summaries_scope_device_totals_and_dedupe_journeys(
    tmp_path, monkeypatch
):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        payload = {
            "journey_id": "device-1:trip-1",
            "trip_id": "trip-1",
            "user_id": "device-1",
            "from_code": "A",
            "to_code": "B",
            "mode": "train",
            "distance_km": 10,
        }
        first = client.post("/api/carbon/journeys", json=payload)
        duplicate = client.post("/api/carbon/journeys", json=payload)
        personal = client.get(
            "/api/carbon/summary", params={"user_id": "device-1"}
        )
        community = client.get("/api/carbon/summary")

    assert first.status_code == 201
    assert first.json()["status"] == "stored"
    assert duplicate.json()["status"] == "already_stored"
    assert personal.json()["journey_count"] == 1
    assert personal.json()["total_co2_saved_kg"] == pytest.approx(1.2)
    assert personal.json()["total_distance_km"] == pytest.approx(10)
    assert personal.json()["trip_ids"] == ["trip-1"]
    assert community.json()["total_co2_saved_kg"] == pytest.approx(1.2)


def test_websocket_broadcasts_persisted_metadata_event(tmp_path, monkeypatch):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        with client.websocket_connect(
            "/api/admin/events/ws", headers=_auth()
        ) as websocket:
            response = client.post(
                "/api/crowd/report",
                json={"station_code": "A", "crowd_level": "medium"},
            )
            pushed = websocket.receive_json()
        events = client.get("/api/admin/events", headers=_auth()).json()["events"]

        assert response.status_code == 201
        assert pushed["event_type"] == "report.created"
        assert pushed["resource"] == "station_crowd_report"
        assert pushed["resource_id"] == response.json()["report"]["id"]
        assert "station_code" not in pushed
        assert events[0] == pushed


def test_websocket_requires_admin_authentication(tmp_path, monkeypatch):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        with pytest.raises(WebSocketDisconnect):
            with client.websocket_connect("/api/admin/events/ws"):
                pass


def test_websocket_accepts_browser_admin_subprotocol_auth(tmp_path, monkeypatch):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        with client.websocket_connect(
            "/api/admin/events/ws",
            subprotocols=["transitsync-admin", ADMIN_TOKEN],
        ) as websocket:
            response = client.post(
                "/api/crowd/report",
                json={"station_code": "A", "crowd_level": "medium"},
            )
            pushed = websocket.receive_json()

        assert response.status_code == 201
        assert pushed["resource"] == "station_crowd_report"


def test_bad_rating_from_miny_to_cairo_reaches_live_admin_feed(
    tmp_path, monkeypatch
):
    database_path = tmp_path / "backend.sqlite3"
    monkeypatch.setenv("TRANSITSYNC_ADMIN_TOKEN", ADMIN_TOKEN)
    app = FastAPI()
    attach_backend(app, database_path)
    app.state.rating_store = RatingStore(tmp_path / "ratings.sqlite3")
    app.include_router(ratings_router)
    app.include_router(router)
    payload = {
        "ratingId": "client-rating-1",
        "tripId": "minya:cairo",
        "tripName": "المنيا → القاهرة",
        "rating": 1,
        "notes": "تأخير شديد",
        "stationId": "minya",
        "issue": "delay",
        "userId": "private-user-id",
        "createdAt": datetime.now(timezone.utc).isoformat(),
    }

    with TestClient(app) as client:
        with client.websocket_connect(
            "/api/admin/events/ws", headers=_auth()
        ) as websocket:
            started = monotonic()
            response = client.post("/api/ratings", json=payload)
            pushed = websocket.receive_json()
            live_elapsed = monotonic() - started
        events = client.get("/api/admin/events", headers=_auth()).json()["events"]
        ratings = client.get("/api/ratings", headers=_auth()).json()["ratings"]
        station = client.get("/api/ratings/stations").json()["stations"]["minya"]

    assert response.status_code == 200
    assert set(response.json()) == {"status", "rating"}
    assert response.json()["status"] == "stored"
    assert live_elapsed < 2
    assert pushed["event_type"] == "rating.created"
    assert pushed["resource"] == "rating"
    assert pushed["resource_id"] == payload["ratingId"]
    assert events[0]["event_type"] == "rating.created"
    assert events[0]["resource_id"] == payload["ratingId"]
    assert "private-user-id" not in str(events[0])
    assert ratings[0]["tripName"] == "المنيا → القاهرة"
    assert ratings[0]["notes"] == "تأخير شديد"
    assert station["status"] == "bad"


def _train_route_payload(train_number, fare_class="Regular"):
    payload = {
        "transport_type": "Train",
        "train_number": train_number,
        "from_station": "Cairo",
        "to_station": "Alexandria",
        "fare_class": fare_class,
        "price_first_egp": None,
        "price_second_egp": None,
        "price_min_egp": 150,
        "price_max_egp": 250,
        "booking_link": "https://tickets.example/train",
        "source_url": "https://source.example/train",
        "stops": [
            {
                "station_name": "Cairo",
                "station_order": 1,
                "arrival_time": None,
                "departure_time": "06:00",
            },
            {
                "station_name": "Alexandria",
                "station_order": 2,
                "arrival_time": "08:00",
                "departure_time": None,
            },
        ],
    }
    if fare_class == "VIP":
        payload.update(
            price_first_egp=300,
            price_second_egp=200,
            price_min_egp=None,
            price_max_egp=None,
        )
    return payload


def test_train_routes_persist_idempotently_without_changing_stations(
    tmp_path, monkeypatch
):
    with _client(tmp_path / "backend.sqlite3", monkeypatch) as client:
        station_response = client.post(
            "/api/admin/stations",
            headers=_auth(),
            json={
                "arabic_name": "القاهرة",
                "english_name": "Cairo",
                "city": "Cairo",
                "governorate": "Cairo",
                "modes": ["Metro"],
            },
        )
        assert station_response.status_code == 201
        stations_before = client.get(
            "/api/admin/stations", headers=_auth()
        ).json()["items"]

        regular = _train_route_payload("187")
        vip = _train_route_payload("900", fare_class="VIP")
        unauthorized = client.post("/api/admin/trains", json=regular)
        regular_response = client.post(
            "/api/admin/trains", headers=_auth(), json=regular
        )
        duplicate_response = client.post(
            "/api/admin/trains", headers=_auth(), json=regular
        )
        vip_response = client.post(
            "/api/admin/trains", headers=_auth(), json=vip
        )
        listed_routes = client.get("/api/trains").json()["items"]
        stations_after = client.get(
            "/api/admin/stations", headers=_auth()
        ).json()["items"]

    assert unauthorized.status_code == 401
    assert regular_response.status_code == 201
    assert regular_response.json()["price_min_egp"] == 150
    assert regular_response.json()["price_max_egp"] == 250
    assert duplicate_response.status_code == 200
    assert duplicate_response.json()["duplicate"] is True
    assert vip_response.status_code == 201
    assert vip_response.json()["price_first_egp"] == 300
    assert vip_response.json()["price_second_egp"] == 200
    assert len(listed_routes) == 2
    assert listed_routes[0]["stops"][0]["departure_time"] == "06:00"
    assert listed_routes[0]["stops"][1]["arrival_time"] == "08:00"
    assert stations_after == stations_before
