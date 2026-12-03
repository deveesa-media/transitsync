from __future__ import annotations

import csv
from datetime import datetime, timedelta, timezone

from fastapi import FastAPI
from fastapi.testclient import TestClient

from transitsync.backend.forecasts import ForecastStore, router


LINE_IDS = ["test_line_alpha", "test_line_beta"]


def _batch() -> dict:
    generated_at = datetime(2026, 11, 30, 0, 0, tzinfo=timezone.utc)
    target_start = generated_at + timedelta(hours=1)
    predictions = []
    for line_id in LINE_IDS:
        for horizon in range(1, 4):
            predictions.append(
                {
                    "line_id": line_id,
                    "target_start": (
                        target_start + timedelta(hours=horizon - 1)
                    ).isoformat(),
                    "horizon": horizon,
                    "predicted_count": float(horizon),
                    "crowd_level": "high",
                    "confidence": 0.9,
                    "source_id": "test_source",
                    "is_synthetic": True,
                    "is_estimated": True,
                }
            )
    return {
        "schema_version": "1.0",
        "forecast_run_id": "4e086f81-6d3e-4547-bf21-99dc25e2a56a",
        "model_name": "test-model",
        "model_version": "1.0.0",
        "training_time": "2026-11-29T20:00:00+00:00",
        "generated_at": generated_at.isoformat(),
        "metrics": {"MAE": 1.2, "RMSE": 1.8, "WAPE": 0.05},
        "predictions": predictions,
    }


def _write_crosswalk(path):
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=["model_route_id", "line_id"])
        writer.writeheader()
        writer.writerows(
            [
                {"model_route_id": f"test_route_{index}", "line_id": line_id}
                for index, line_id in enumerate(LINE_IDS, start=1)
            ]
        )
    return path


def _test_app(database_path, crosswalk_path) -> FastAPI:
    application = FastAPI()
    application.state.forecast_store = ForecastStore(
        database_path,
        crosswalk_path,
    )
    application.include_router(router)
    return application


def test_batch_persists_and_get_returns_only_crosswalk_line(tmp_path):
    database_path = tmp_path / "forecasts.sqlite3"
    crosswalk_path = _write_crosswalk(tmp_path / "crosswalk_routes.csv")
    payload = _batch()
    with TestClient(_test_app(database_path, crosswalk_path)) as client:
        response = client.post("/api/ai/forecast/batch", json=payload)
        assert response.status_code == 200
        assert response.json() == {
            "status": "stored",
            "forecast_run_id": payload["forecast_run_id"],
            "predictions_count": 6,
        }

    with TestClient(_test_app(database_path, crosswalk_path)) as client:
        latest = client.get(
            "/api/ai/forecast",
            params={"line_id": "test_line_beta"},
        )
        assert latest.status_code == 200
        response_forecast = latest.json()
        assert response_forecast["forecast_run_id"] == payload["forecast_run_id"]
        assert response_forecast["model_name"] == "test-model"
        assert response_forecast["metrics"] == payload["metrics"]
        assert len(response_forecast["predictions"]) == 3
        assert {
            prediction["line_id"]
            for prediction in response_forecast["predictions"]
        } == {"test_line_beta"}
        runs = client.get("/api/ai/forecast/runs")
        assert runs.status_code == 200
        assert runs.json()["count"] == 1


def test_unknown_line_id_cannot_be_ingested_or_served(tmp_path):
    crosswalk_path = _write_crosswalk(tmp_path / "crosswalk_routes.csv")
    payload = _batch()
    payload["predictions"][0]["line_id"] = "not_in_crosswalk"
    with TestClient(
        _test_app(tmp_path / "forecasts.sqlite3", crosswalk_path)
    ) as client:
        ingestion = client.post("/api/ai/forecast/batch", json=payload)
        lookup = client.get(
            "/api/ai/forecast",
            params={"line_id": "not_in_crosswalk"},
        )
    assert ingestion.status_code == 400
    assert ingestion.json()["prediction_index"] == 0
    assert lookup.status_code == 404


def test_missing_hamza_crosswalk_fails_closed(tmp_path):
    with TestClient(
        _test_app(
            tmp_path / "forecasts.sqlite3",
            tmp_path / "missing_crosswalk_routes.csv",
        )
    ) as client:
        response = client.get(
            "/api/ai/forecast",
            params={"line_id": "test_line_alpha"},
        )
    assert response.status_code == 503
    assert response.json()["detail"]["error"] == "route_crosswalk_unavailable"


def test_invalid_confidence_is_reported_with_prediction_index(tmp_path):
    crosswalk_path = _write_crosswalk(tmp_path / "crosswalk_routes.csv")
    payload = _batch()
    payload["predictions"][4]["confidence"] = 1.2
    with TestClient(
        _test_app(tmp_path / "forecasts.sqlite3", crosswalk_path)
    ) as client:
        response = client.post("/api/ai/forecast/batch", json=payload)
    assert response.status_code == 400
    error = response.json()["errors"][0]
    assert error["field"] == "confidence"
    assert error["prediction_index"] == 4


def test_run_id_retry_is_idempotent_and_conflicting_reuse_is_rejected(tmp_path):
    crosswalk_path = _write_crosswalk(tmp_path / "crosswalk_routes.csv")
    payload = _batch()
    with TestClient(
        _test_app(tmp_path / "forecasts.sqlite3", crosswalk_path)
    ) as client:
        first = client.post("/api/ai/forecast/batch", json=payload)
        retry = client.post("/api/ai/forecast/batch", json=payload)
        changed = _batch()
        changed["metrics"]["MAE"] = 2.0
        conflict = client.post("/api/ai/forecast/batch", json=changed)
    assert first.status_code == 200
    assert retry.json()["status"] == "already_stored"
    assert conflict.status_code == 409
