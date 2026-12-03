"""Export model forecasts using only line IDs in Hamza's route crosswalk."""

from __future__ import annotations

import csv
import json
import os
import uuid
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

import joblib
import numpy as np
import pandas as pd

from src.features import (
    CALENDAR_FEATURES,
    ROOT,
    add_calendar_features,
)

TIMEZONE_NAME = "Africa/Cairo"
CAIRO = ZoneInfo(TIMEZONE_NAME)
MODEL_PATH = ROOT / "models" / "transitsync_model.pkl"
EXPORT_DIR = ROOT / "models" / "forecasts" / "v1"
EXPORT_PATH = EXPORT_DIR / "latest.json"
SCHEMA_PATH = EXPORT_DIR / "forecast_export.schema.json"
DEFAULT_CROSSWALK_PATH = (
    ROOT.parent / "Smart_Route_Planning_New" / "data" / "crosswalk_routes.csv"
)
MODEL_ROUTE_COLUMN = "model_route_id"
LINE_ID_COLUMN = "line_id"


def load_route_crosswalk(path: str | Path) -> list[tuple[str, str]]:
    crosswalk_path = Path(path)
    if not crosswalk_path.is_file():
        raise FileNotFoundError(
            f"Required Hamza route crosswalk is missing: {crosswalk_path}"
        )

    with crosswalk_path.open(encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)
        required = {MODEL_ROUTE_COLUMN, LINE_ID_COLUMN}
        if reader.fieldnames is None or not required.issubset(reader.fieldnames):
            raise ValueError(
                "crosswalk_routes.csv must contain model_route_id and line_id columns."
            )
        mappings = []
        seen_pairs = set()
        for row_number, row in enumerate(reader, start=2):
            model_route_id = (row.get(MODEL_ROUTE_COLUMN) or "").strip()
            line_id = (row.get(LINE_ID_COLUMN) or "").strip()
            if not model_route_id or not line_id:
                raise ValueError(
                    f"crosswalk_routes.csv row {row_number} has an empty route ID."
                )
            mapping = (model_route_id, line_id)
            if mapping in seen_pairs:
                raise ValueError(
                    f"crosswalk_routes.csv row {row_number} duplicates a route mapping."
                )
            seen_pairs.add(mapping)
            mappings.append(mapping)

    if not mappings:
        raise ValueError("crosswalk_routes.csv contains no route mappings.")
    line_models: dict[str, set[str]] = {}
    for model_route_id, line_id in mappings:
        line_models.setdefault(line_id, set()).add(model_route_id)
    ambiguous = sorted(line_id for line_id, routes in line_models.items() if len(routes) > 1)
    if ambiguous:
        raise ValueError(
            "Each crosswalk line_id must map to one model_route_id; ambiguous IDs: "
            + ", ".join(ambiguous)
        )
    return mappings


def _calendar_prediction(artifact: dict, route_id: str, target: datetime) -> float:
    calendar = artifact.get("calendar_flags", {}).get(target.date().isoformat(), {})
    row = pd.DataFrame(
        [
            {
                "route_id": route_id,
                "date": pd.Timestamp(target.date()),
                "hour": target.hour,
                "day_of_week": target.weekday(),
                "is_weekend": int(target.weekday() in (4, 5)),
                "is_holiday": int(calendar.get("is_holiday", 0)),
                "is_ramadan": int(calendar.get("is_ramadan", 0)),
            }
        ]
    )
    row = add_calendar_features(row)
    matrix = pd.get_dummies(
        row[["route_id"] + CALENDAR_FEATURES],
        columns=["route_id"],
        dtype=int,
    )
    matrix = matrix.reindex(
        columns=artifact["calendar_feature_columns"],
        fill_value=0,
    )
    return max(0.0, float(artifact["calendar_model"].predict(matrix)[0]))


def _crowd_level(route_id: str, predicted_count: float, thresholds: dict) -> str:
    if route_id not in thresholds:
        raise ValueError(
            f"Model has no relative crowd thresholds for route {route_id!r}."
        )
    low, high = thresholds[route_id]
    if predicted_count <= low:
        return "low"
    if predicted_count <= high:
        return "medium"
    return "high"


def _load_crosswalk() -> list[tuple[str, str]]:
    path = Path(
        os.environ.get("TRANSITSYNC_CROSSWALK_ROUTES", DEFAULT_CROSSWALK_PATH)
    )
    return load_route_crosswalk(path)


def generate_forecast_batch(
    *,
    crosswalk_path: str | Path | None = None,
    model_path: str | Path = MODEL_PATH,
    generated_at: datetime | None = None,
) -> dict:
    model_file = Path(model_path)
    if not model_file.is_file():
        raise FileNotFoundError(
            f"Missing trained model at {model_file}; train the Python model first."
        )

    artifact = joblib.load(model_file)
    crosswalk = (
        load_route_crosswalk(crosswalk_path)
        if crosswalk_path is not None
        else _load_crosswalk()
    )
    thresholds = artifact.get("crowding_thresholds")
    if not isinstance(thresholds, dict) or not thresholds:
        raise ValueError("Trained model is missing route-relative crowd thresholds.")

    supported_routes = set(thresholds)
    unsupported = sorted(
        {model_route_id for model_route_id, _ in crosswalk}
        - supported_routes
    )
    if unsupported:
        raise ValueError(
            "Crosswalk contains model_route_id values not covered by this model: "
            + ", ".join(unsupported)
        )

    training_time = artifact.get("training_time")
    if not isinstance(training_time, str):
        raise ValueError(
            "Trained model is missing training_time; rerun Python model training."
        )
    training_timestamp = datetime.fromisoformat(
        training_time.replace("Z", "+00:00")
    )
    if training_timestamp.tzinfo is None or training_timestamp.utcoffset() is None:
        raise ValueError("Trained model training_time must include a timezone.")
    model_name = artifact.get("model_name")
    model_version = artifact.get("model_version")
    if not isinstance(model_name, str) or not model_name.strip():
        raise ValueError("Trained model is missing model_name.")
    if not isinstance(model_version, str) or not model_version.strip():
        raise ValueError("Trained model is missing model_version.")
    source_id = artifact.get("source_id")
    if not isinstance(source_id, str) or not source_id.strip():
        raise ValueError("Trained model is missing source_id.")

    test_metrics = artifact.get("test_metrics")
    if not isinstance(test_metrics, dict):
        raise ValueError("Trained model is missing held-out test metrics.")
    try:
        metrics = {
            "MAE": float(test_metrics["MAE"]),
            "RMSE": float(test_metrics["RMSE"]),
            "WAPE": float(test_metrics["WAPE_%"]) / 100,
        }
    except (KeyError, TypeError, ValueError) as error:
        raise ValueError("Trained model has incomplete test metrics.") from error
    if not all(np.isfinite(value) and value >= 0 for value in metrics.values()):
        raise ValueError("Trained model contains invalid test metrics.")
    mean_actual_count = artifact.get("test_mean_actual_count")
    if not isinstance(mean_actual_count, (int, float)) or mean_actual_count <= 0:
        raise ValueError("Trained model is missing a valid test_mean_actual_count.")

    generated = generated_at or datetime.now(timezone.utc)
    if generated.tzinfo is None or generated.utcoffset() is None:
        raise ValueError("generated_at must be timezone-aware.")
    generated = generated.astimezone(timezone.utc).replace(microsecond=0)
    first_target = generated.astimezone(CAIRO).replace(
        minute=0,
        second=0,
        microsecond=0,
    ) + timedelta(hours=1)
    normalized_mae = metrics["MAE"] / mean_actual_count
    predictions = []

    for model_route_id, line_id in crosswalk:
        for horizon in range(1, 7):
            target = first_target + timedelta(hours=horizon - 1)
            predicted_count = round(
                _calendar_prediction(artifact, model_route_id, target),
                2,
            )
            confidence = round(
                min(1.0, max(0.0, 1.0 - normalized_mae - 0.025 * (horizon - 1))),
                4,
            )
            predictions.append(
                {
                    "line_id": line_id,
                    "target_start": target.isoformat(),
                    "horizon": horizon,
                    "predicted_count": predicted_count,
                    "crowd_level": _crowd_level(
                        model_route_id,
                        predicted_count,
                        thresholds,
                    ),
                    "confidence": confidence,
                    "source_id": source_id,
                    "is_synthetic": artifact.get("data_source") == "synthetic",
                    "is_estimated": True,
                }
            )

    return {
        "schema_version": "1.0",
        "forecast_run_id": str(uuid.uuid4()),
        "model_name": model_name,
        "model_version": model_version,
        "training_time": training_timestamp.isoformat(),
        "generated_at": generated.isoformat().replace("+00:00", "Z"),
        "metrics": metrics,
        "predictions": predictions,
    }


def main() -> None:
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    batch = generate_forecast_batch()
    EXPORT_PATH.write_text(
        json.dumps(batch, ensure_ascii=False, indent=2, allow_nan=False) + "\n",
        encoding="utf-8",
    )
    print(f"Generated {EXPORT_PATH}")
    print(f"forecast_run_id={batch['forecast_run_id']}")
    print(f"predictions={len(batch['predictions'])}")


if __name__ == "__main__":
    main()
