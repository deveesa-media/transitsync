import json
from datetime import datetime, timezone
from pathlib import Path

import pytest

from generate_forecast_batch import generate_forecast_batch, load_route_crosswalk


def test_route_crosswalk_preserves_only_declared_line_ids(tmp_path):
    crosswalk = tmp_path / "crosswalk_routes.csv"
    crosswalk.write_text(
        "model_route_id,line_id\nmodel_route_a,hamza_line_a\n",
        encoding="utf-8",
    )

    assert load_route_crosswalk(crosswalk) == [("model_route_a", "hamza_line_a")]


def test_route_crosswalk_requires_mapping_columns(tmp_path):
    crosswalk = tmp_path / "crosswalk_routes.csv"
    crosswalk.write_text("route,line\nmodel_route_a,hamza_line_a\n", encoding="utf-8")

    with pytest.raises(ValueError, match="model_route_id and line_id"):
        load_route_crosswalk(crosswalk)


def test_route_crosswalk_rejects_missing_file(tmp_path):
    with pytest.raises(FileNotFoundError, match="Required Hamza route crosswalk"):
        load_route_crosswalk(tmp_path / "missing_crosswalk_routes.csv")


def test_versioned_export_schema_requires_forecast_metadata_and_provenance():
    schema_path = (
        Path(__file__).parents[1]
        / "models"
        / "forecasts"
        / "v1"
        / "forecast_export.schema.json"
    )
    schema = json.loads(schema_path.read_text(encoding="utf-8"))
    assert schema["properties"]["schema_version"]["const"] == "1.0"
    assert {
        "forecast_run_id",
        "model_name",
        "model_version",
        "training_time",
        "generated_at",
        "metrics",
    }.issubset(schema["required"])
    prediction_required = set(schema["properties"]["predictions"]["items"]["required"])
    assert {
        "line_id",
        "target_start",
        "horizon",
        "predicted_count",
        "crowd_level",
        "confidence",
        "source_id",
        "is_synthetic",
        "is_estimated",
    }.issubset(prediction_required)


def test_export_uses_crosswalk_ids_and_training_relative_crowd_thresholds(
    tmp_path,
    monkeypatch,
):
    crosswalk = tmp_path / "crosswalk_routes.csv"
    crosswalk.write_text(
        "model_route_id,line_id\nroute_a,hamza_line_a\nroute_b,hamza_line_b\n",
        encoding="utf-8",
    )
    model_path = tmp_path / "trained_model.pkl"
    model_path.touch()
    artifact = {
        "model_name": "test-regressor",
        "model_version": "1.0.0",
        "training_time": "2026-11-29T20:00:00Z",
        "source_id": "test_source_id",
        "test_metrics": {"MAE": 10.0, "RMSE": 15.0, "WAPE_%": 6.0},
        "test_mean_actual_count": 100.0,
        "crowding_thresholds": {"route_a": [2.0, 4.0], "route_b": [1.0, 3.0]},
        "data_source": "synthetic",
    }
    monkeypatch.setattr("generate_forecast_batch.joblib.load", lambda _: artifact)
    monkeypatch.setattr(
        "generate_forecast_batch._calendar_prediction",
        lambda *_args: 3.5,
    )

    batch = generate_forecast_batch(
        crosswalk_path=crosswalk,
        model_path=model_path,
        generated_at=datetime(2026, 11, 30, tzinfo=timezone.utc),
    )

    assert batch["metrics"] == {"MAE": 10.0, "RMSE": 15.0, "WAPE": 0.06}
    assert {row["line_id"] for row in batch["predictions"]} == {
        "hamza_line_a",
        "hamza_line_b",
    }
    route_a = next(
        row for row in batch["predictions"] if row["line_id"] == "hamza_line_a"
    )
    route_b = next(
        row for row in batch["predictions"] if row["line_id"] == "hamza_line_b"
    )
    assert route_a["crowd_level"] == "medium"
    assert route_b["crowd_level"] == "high"
    assert route_a["source_id"] == "test_source_id"
    assert route_a["is_synthetic"] is True
    assert route_a["is_estimated"] is True
