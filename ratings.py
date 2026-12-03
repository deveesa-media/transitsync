"""Durable API for passenger trip ratings."""

from __future__ import annotations

import json
import logging
import sqlite3
from contextlib import closing
from datetime import timezone
from pathlib import Path
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Request
from pydantic import AwareDatetime, BaseModel, ConfigDict, Field

from backend.api import require_admin


class RatingPayload(BaseModel):
    model_config = ConfigDict(extra="forbid")

    ratingId: Annotated[str, Field(min_length=1, max_length=160)]
    tripId: Annotated[str, Field(min_length=1, max_length=200)]
    tripName: Annotated[str, Field(min_length=1, max_length=300)]
    rating: Annotated[int, Field(ge=1, le=5)]
    notes: Annotated[str, Field(max_length=280)] | None = None
    stationId: Annotated[str, Field(min_length=1, max_length=160)] | None = None
    issue: Annotated[str, Field(min_length=1, max_length=80)] | None = None
    userId: Annotated[str, Field(min_length=1, max_length=160)]
    createdAt: AwareDatetime

    def as_record(self) -> dict[str, object]:
        record = self.model_dump(mode="json")
        record["createdAt"] = self.createdAt.astimezone(timezone.utc).isoformat()
        return record


class RatingStore:
    def __init__(self, database_path: str | Path):
        self.database_path = Path(database_path)

    def _connect(self) -> sqlite3.Connection:
        self.database_path.parent.mkdir(parents=True, exist_ok=True)
        connection = sqlite3.connect(self.database_path, timeout=10)
        connection.row_factory = sqlite3.Row
        connection.execute(
            """
            CREATE TABLE IF NOT EXISTS ratings (
                rating_id TEXT PRIMARY KEY,
                trip_id TEXT NOT NULL,
                trip_name TEXT NOT NULL,
                rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
                notes TEXT,
                user_id TEXT NOT NULL,
                created_at_utc TEXT NOT NULL,
                payload_json TEXT NOT NULL
            )
            """
        )
        connection.execute(
            "CREATE INDEX IF NOT EXISTS ratings_created_at "
            "ON ratings(created_at_utc DESC)"
        )
        return connection

    def save(self, payload: RatingPayload) -> bool:
        record = payload.as_record()
        serialized = json.dumps(record, ensure_ascii=False, separators=(",", ":"))
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO ratings (
                    rating_id, trip_id, trip_name, rating, notes, user_id,
                    created_at_utc, payload_json
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    payload.ratingId,
                    payload.tripId,
                    payload.tripName,
                    payload.rating,
                    payload.notes,
                    payload.userId,
                    record["createdAt"],
                    serialized,
                ),
            )
            if cursor.rowcount:
                return True
            existing = connection.execute(
                "SELECT payload_json FROM ratings WHERE rating_id = ?",
                (payload.ratingId,),
            ).fetchone()
            if existing is not None and existing["payload_json"] == serialized:
                return False
            raise ValueError(f"Rating ID {payload.ratingId!r} has conflicting data.")

    def list_all(self) -> list[dict[str, object]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT payload_json FROM ratings "
                "ORDER BY created_at_utc DESC, rating_id DESC"
            ).fetchall()
        return [json.loads(row["payload_json"]) for row in rows]

    def station_summaries(self) -> dict[str, dict[str, object]]:
        grouped: dict[str, list[dict[str, object]]] = {}
        for rating in self.list_all():
            station_id = rating.get("stationId")
            if isinstance(station_id, str) and station_id.strip():
                grouped.setdefault(station_id, []).append(rating)

        summaries = {}
        for station_id, ratings in grouped.items():
            values = [int(item["rating"]) for item in ratings]
            average = sum(values) / len(values)
            latest = ratings[0]
            summaries[station_id] = {
                "rating_count": len(values),
                "average_rating": round(average, 2),
                "latest_rating": int(latest["rating"]),
                "latest_issue": latest.get("issue"),
                "updated_at": latest["createdAt"],
                "status": (
                    "bad"
                    if int(latest["rating"]) <= 2 or average <= 2
                    else "warning" if average < 4 else "good"
                ),
            }
        return summaries


router = APIRouter(prefix="/api/ratings", tags=["ratings"])


@router.post("", status_code=200)
async def create_rating(payload: RatingPayload, request: Request):
    store: RatingStore = request.app.state.rating_store
    try:
        inserted = store.save(payload)
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
    if inserted:
        backend_store = getattr(request.app.state, "backend_store", None)
        event_hub = getattr(request.app.state, "admin_event_hub", None)
        if backend_store is not None and event_hub is not None:
            try:
                event = backend_store.add_event(
                    "rating.created", "rating", payload.ratingId
                )
                await event_hub.publish(event)
            except Exception:
                logging.exception("Could not emit persisted admin event for rating creation")
    return {
        "status": "stored" if inserted else "already_stored",
        "rating": payload.as_record(),
    }


@router.get("", dependencies=[Depends(require_admin)])
def list_ratings(request: Request):
    store: RatingStore = request.app.state.rating_store
    ratings = store.list_all()
    return {"count": len(ratings), "ratings": ratings}


@router.get("/stations")
def list_station_rating_summaries(request: Request):
    summaries = request.app.state.rating_store.station_summaries()
    return {"count": len(summaries), "stations": summaries}
