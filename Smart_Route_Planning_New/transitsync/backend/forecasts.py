"""Versioned forecast storage and API; model training remains in Python/AI."""

from __future__ import annotations

import csv
import json
import sqlite3
from contextlib import closing
from datetime import timezone
from pathlib import Path
from typing import Annotated, Literal
from uuid import UUID

from fastapi import APIRouter, HTTPException, Query, Request
from fastapi.responses import JSONResponse
from pydantic import (
    AwareDatetime,
    BaseModel,
    ConfigDict,
    Field,
    FiniteFloat,
    ValidationError,
    field_validator,
    model_validator,
)


class ForecastModel(BaseModel):
    model_config = ConfigDict(extra="forbid")

    schema_version: Literal["1.0"]
    forecast_run_id: UUID
    model_name: Annotated[str, Field(min_length=1, max_length=160)]
    model_version: Annotated[str, Field(min_length=1, max_length=80)]
    training_time: AwareDatetime
    generated_at: AwareDatetime
    metrics: dict[str, FiniteFloat]
    predictions: Annotated[list["ForecastPrediction"], Field(min_length=1)]

    @field_validator("metrics")
    @classmethod
    def validate_metrics(cls, metrics: dict[str, float]) -> dict[str, float]:
        if set(metrics) != {"MAE", "RMSE", "WAPE"}:
            raise ValueError("metrics must contain exactly MAE, RMSE, and WAPE")
        if any(value < 0 for value in metrics.values()):
            raise ValueError("forecast metrics cannot be negative")
        return metrics

    @model_validator(mode="after")
    def validate_timestamps_and_predictions(self):
        if self.training_time > self.generated_at:
            raise ValueError("training_time cannot be later than generated_at")
        keys = {
            (item.line_id, item.target_start, item.horizon)
            for item in self.predictions
        }
        if len(keys) != len(self.predictions):
            raise ValueError("predictions contain duplicate line/time/horizon keys")
        return self


class ForecastPrediction(BaseModel):
    model_config = ConfigDict(extra="forbid")

    line_id: Annotated[str, Field(min_length=1, max_length=120)]
    target_start: AwareDatetime
    horizon: Annotated[int, Field(ge=1)]
    predicted_count: Annotated[FiniteFloat, Field(ge=0)]
    crowd_level: Literal["low", "medium", "high"]
    confidence: Annotated[FiniteFloat, Field(ge=0, le=1)]
    source_id: Annotated[str, Field(min_length=1, max_length=160)]
    is_synthetic: bool
    is_estimated: bool


ForecastModel.model_rebuild()


class DuplicateForecastRunError(Exception):
    """Raised when a run ID is reused for different content."""


class CrosswalkError(Exception):
    """Raised when Hamza's route crosswalk is missing or invalid."""


def load_crosswalk_line_ids(path: str | Path) -> set[str]:
    crosswalk_path = Path(path)
    if not crosswalk_path.is_file():
        raise CrosswalkError(
            f"Required crosswalk_routes.csv is missing: {crosswalk_path}"
        )
    try:
        with crosswalk_path.open(encoding="utf-8-sig", newline="") as file:
            reader = csv.DictReader(file)
            if reader.fieldnames is None or "line_id" not in reader.fieldnames:
                raise CrosswalkError(
                    "crosswalk_routes.csv must contain a line_id column."
                )
            line_ids = []
            for row_number, row in enumerate(reader, start=2):
                line_id = (row.get("line_id") or "").strip()
                if not line_id:
                    raise CrosswalkError(
                        f"crosswalk_routes.csv row {row_number} has an empty line_id."
                    )
                line_ids.append(line_id)
    except UnicodeDecodeError as error:
        raise CrosswalkError("crosswalk_routes.csv must be UTF-8 encoded.") from error

    if not line_ids:
        raise CrosswalkError("crosswalk_routes.csv contains no line IDs.")
    return set(line_ids)


class ForecastStore:
    def __init__(
        self,
        database_path: str | Path,
        crosswalk_path: str | Path,
    ):
        self.database_path = Path(database_path)
        self.crosswalk_path = Path(crosswalk_path)

    def line_ids(self) -> set[str]:
        return load_crosswalk_line_ids(self.crosswalk_path)

    def _connect(self) -> sqlite3.Connection:
        self.database_path.parent.mkdir(parents=True, exist_ok=True)
        connection = sqlite3.connect(self.database_path, timeout=10)
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys = ON")
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS ai_forecast_runs (
                forecast_run_id TEXT PRIMARY KEY,
                schema_version TEXT NOT NULL,
                model_name TEXT NOT NULL,
                model_version TEXT NOT NULL,
                training_time_utc TEXT NOT NULL,
                generated_at_utc TEXT NOT NULL,
                metrics_json TEXT NOT NULL,
                payload_json TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS ai_forecast_runs_latest
                ON ai_forecast_runs(generated_at_utc DESC, forecast_run_id DESC);
            CREATE TABLE IF NOT EXISTS ai_forecast_predictions (
                forecast_run_id TEXT NOT NULL,
                line_id TEXT NOT NULL,
                target_start_utc TEXT NOT NULL,
                horizon INTEGER NOT NULL,
                predicted_count REAL NOT NULL,
                crowd_level TEXT NOT NULL
                    CHECK (crowd_level IN ('low', 'medium', 'high')),
                confidence REAL NOT NULL,
                source_id TEXT NOT NULL,
                is_synthetic INTEGER NOT NULL,
                is_estimated INTEGER NOT NULL,
                payload_json TEXT NOT NULL,
                PRIMARY KEY (forecast_run_id, line_id, target_start_utc, horizon),
                FOREIGN KEY (forecast_run_id)
                    REFERENCES ai_forecast_runs(forecast_run_id) ON DELETE CASCADE
            );
            CREATE INDEX IF NOT EXISTS ai_forecast_predictions_latest
                ON ai_forecast_predictions(line_id, target_start_utc);
            """
        )
        return connection

    def save(self, forecast: ForecastModel) -> bool:
        run_id = str(forecast.forecast_run_id)
        allowed_line_ids = self.line_ids()
        unknown = sorted(
            {prediction.line_id for prediction in forecast.predictions}
            - allowed_line_ids
        )
        if unknown:
            raise ValueError(
                "line_id values are not in crosswalk_routes.csv: "
                + ", ".join(unknown)
            )

        payload = forecast.model_dump(mode="json")
        serialized = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
        with closing(self._connect()) as connection, connection:
            existing = connection.execute(
                "SELECT payload_json FROM ai_forecast_runs WHERE forecast_run_id = ?",
                (run_id,),
            ).fetchone()
            if existing is not None:
                if existing["payload_json"] == serialized:
                    return False
                raise DuplicateForecastRunError(run_id)

            connection.execute(
                """
                INSERT INTO ai_forecast_runs (
                    forecast_run_id, schema_version, model_name, model_version,
                    training_time_utc, generated_at_utc, metrics_json, payload_json
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id,
                    forecast.schema_version,
                    forecast.model_name,
                    forecast.model_version,
                    forecast.training_time.astimezone(timezone.utc).isoformat(),
                    forecast.generated_at.astimezone(timezone.utc).isoformat(),
                    json.dumps(payload["metrics"], separators=(",", ":")),
                    serialized,
                ),
            )
            for prediction in forecast.predictions:
                item = prediction.model_dump(mode="json")
                target_start_utc = prediction.target_start.astimezone(
                    timezone.utc
                ).isoformat()
                connection.execute(
                    """
                    INSERT INTO ai_forecast_predictions (
                        forecast_run_id, line_id, target_start_utc, horizon,
                        predicted_count, crowd_level, confidence, source_id,
                        is_synthetic, is_estimated, payload_json
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (
                        run_id,
                        prediction.line_id,
                        target_start_utc,
                        prediction.horizon,
                        prediction.predicted_count,
                        prediction.crowd_level,
                        prediction.confidence,
                        prediction.source_id,
                        int(prediction.is_synthetic),
                        int(prediction.is_estimated),
                        json.dumps(item, ensure_ascii=False, separators=(",", ":")),
                    ),
                )
        return True

    def latest_for_line(self, line_id: str) -> dict | None:
        with closing(self._connect()) as connection:
            row = connection.execute(
                """
                SELECT runs.payload_json
                FROM ai_forecast_runs AS runs
                JOIN ai_forecast_predictions AS predictions
                  ON predictions.forecast_run_id = runs.forecast_run_id
                WHERE predictions.line_id = ?
                ORDER BY runs.generated_at_utc DESC, runs.forecast_run_id DESC
                LIMIT 1
                """,
                (line_id,),
            ).fetchone()
        if row is None:
            return None
        payload = json.loads(row["payload_json"])
        payload["predictions"] = [
            prediction
            for prediction in payload["predictions"]
            if prediction["line_id"] == line_id
        ]
        return payload

    def list_runs(self) -> list[dict]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT runs.forecast_run_id, runs.schema_version, runs.model_name,
                       runs.model_version, runs.training_time_utc,
                       runs.generated_at_utc, runs.metrics_json,
                       COUNT(predictions.line_id) AS predictions_count
                FROM ai_forecast_runs AS runs
                LEFT JOIN ai_forecast_predictions AS predictions
                  ON predictions.forecast_run_id = runs.forecast_run_id
                GROUP BY runs.forecast_run_id
                ORDER BY runs.generated_at_utc DESC, runs.forecast_run_id DESC
                """
            ).fetchall()
        return [
            {
                "forecast_run_id": row["forecast_run_id"],
                "schema_version": row["schema_version"],
                "model_name": row["model_name"],
                "model_version": row["model_version"],
                "training_time": row["training_time_utc"],
                "generated_at": row["generated_at_utc"],
                "metrics": json.loads(row["metrics_json"]),
                "predictions_count": row["predictions_count"],
            }
            for row in rows
        ]


def _validation_error_response(error: ValidationError) -> JSONResponse:
    details = []
    for item in error.errors():
        location = item["loc"]
        prediction_index = None
        field_parts = []
        if location and location[0] == "predictions":
            for part in location[1:]:
                if isinstance(part, int) and prediction_index is None:
                    prediction_index = part
                elif not isinstance(part, int):
                    field_parts.append(str(part))
            field = ".".join(field_parts) or "predictions"
        else:
            field = ".".join(str(part) for part in location) or "body"
        details.append(
            {
                "field": field,
                "prediction_index": prediction_index,
                "message": item["msg"],
            }
        )
    return JSONResponse(
        status_code=400,
        content={
            "error": "validation_error",
            "message": "Forecast export validation failed.",
            "errors": details,
        },
    )


router = APIRouter(tags=["ai-forecasts"])


def _crosswalk_ids_or_503(request: Request) -> set[str]:
    try:
        return request.app.state.forecast_store.line_ids()
    except CrosswalkError as error:
        raise HTTPException(
            status_code=503,
            detail={"error": "route_crosswalk_unavailable", "message": str(error)},
        ) from error


@router.post("/api/ai/forecast/batch")
@router.post("/api/forecasts/batch", include_in_schema=False)
async def ingest_forecast_batch(request: Request):
    raw_body = await request.body()
    try:
        payload = json.loads(raw_body)
    except (json.JSONDecodeError, UnicodeDecodeError) as error:
        return JSONResponse(
            status_code=400,
            content={
                "error": "invalid_json",
                "message": "Request body must be valid UTF-8 JSON.",
                "errors": [
                    {
                        "field": "body",
                        "prediction_index": None,
                        "message": str(error),
                    }
                ],
            },
        )
    if not isinstance(payload, dict):
        return JSONResponse(
            status_code=400,
            content={
                "error": "validation_error",
                "message": "Forecast export root must be a JSON object.",
                "errors": [
                    {
                        "field": "body",
                        "prediction_index": None,
                        "message": "Expected a JSON object.",
                    }
                ],
            },
        )
    try:
        forecast = ForecastModel.model_validate(payload)
    except ValidationError as error:
        return _validation_error_response(error)

    allowed_line_ids = _crosswalk_ids_or_503(request)
    for index, prediction in enumerate(forecast.predictions):
        if prediction.line_id not in allowed_line_ids:
            return JSONResponse(
                status_code=400,
                content={
                    "error": "invalid_line_id",
                    "message": "line_id must match crosswalk_routes.csv.",
                    "field": "line_id",
                    "prediction_index": index,
                },
            )

    try:
        created = request.app.state.forecast_store.save(forecast)
    except CrosswalkError as error:
        raise HTTPException(
            status_code=503,
            detail={"error": "route_crosswalk_unavailable", "message": str(error)},
        ) from error
    except DuplicateForecastRunError as error:
        return JSONResponse(
            status_code=409,
            content={
                "error": "forecast_run_id_conflict",
                "message": f"forecast_run_id {str(error)!r} already exists with different content.",
            },
        )
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error
    return {
        "status": "stored" if created else "already_stored",
        "forecast_run_id": str(forecast.forecast_run_id),
        "predictions_count": len(forecast.predictions),
    }


@router.get("/api/ai/forecast")
@router.get("/api/forecasts/latest", include_in_schema=False)
def latest_forecast(
    request: Request,
    line_id: Annotated[str, Query(min_length=1, max_length=120)],
):
    allowed_line_ids = _crosswalk_ids_or_503(request)
    if line_id not in allowed_line_ids:
        raise HTTPException(
            status_code=404,
            detail={
                "error": "invalid_line_id",
                "message": "line_id is not present in crosswalk_routes.csv.",
            },
        )
    forecast = request.app.state.forecast_store.latest_for_line(line_id)
    if forecast is None:
        raise HTTPException(
            status_code=404,
            detail={
                "error": "forecast_not_found",
                "message": f"No forecast is stored for line_id {line_id}.",
            },
        )
    return forecast


@router.get("/api/ai/forecast/runs")
@router.get("/api/forecasts/runs", include_in_schema=False)
def forecast_runs(request: Request):
    _crosswalk_ids_or_503(request)
    runs = request.app.state.forecast_store.list_runs()
    return {"count": len(runs), "runs": runs}
