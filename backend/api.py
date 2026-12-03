"""Persistent APIs for verified transit data and user-submitted observations.

Delay forecasts are rule-based estimates from recent reports on distinct trips,
not an LSTM model.
"""

from __future__ import annotations

import asyncio
import hmac
import json
import os
import sqlite3
import uuid
from contextlib import closing
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Annotated, Any, Literal
from urllib.parse import urlparse
from zoneinfo import ZoneInfo

from fastapi import (
    APIRouter,
    Depends,
    Header,
    HTTPException,
    Query,
    Request,
    Response,
    WebSocket,
    WebSocketDisconnect,
)
from fastapi.responses import JSONResponse
from pydantic import AwareDatetime, BaseModel, ConfigDict, Field, model_validator


MODEL_IDENTITY = "AI تجريبي - Simulated"
PREDICTION_WINDOW = timedelta(days=7)
MIN_DELAYED_TRIPS = 3
CAIRO_TIMEZONE = ZoneInfo("Africa/Cairo")
AdminToken = Annotated[str | None, Header(alias="Authorization")]


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


def _iso(value: datetime) -> str:
    return value.astimezone(timezone.utc).isoformat()


def _parse_utc(value: str) -> datetime:
    return datetime.fromisoformat(value).astimezone(timezone.utc)


def _cairo_clock(value: str) -> str:
    return _parse_utc(value).astimezone(CAIRO_TIMEZONE).strftime("%H:%M")


def _day_type(value: datetime) -> str:
    return (
        "weekend"
        if value.astimezone(CAIRO_TIMEZONE).weekday() in (4, 5)
        else "weekday"
    )


def _valid_http_url(value: str | None) -> bool:
    if not value:
        return False
    parsed = urlparse(value)
    return parsed.scheme in {"http", "https"} and bool(parsed.netloc)


class StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid")


class SchedulePayload(StrictModel):
    from_code: Annotated[str, Field(min_length=1, max_length=120)]
    to_code: Annotated[str, Field(min_length=1, max_length=120)]
    departure_at: AwareDatetime
    arrival_at: AwareDatetime
    transport_type: Literal["train", "metro", "brt", "bus", "microbus"] | None = None
    line: Annotated[str, Field(min_length=1, max_length=120)] | None = None
    service_days: list[
        Literal["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
    ] = Field(default_factory=list)
    verified: bool = False
    source_url: Annotated[str, Field(min_length=1, max_length=2048)] | None = None

    @model_validator(mode="after")
    def validate_schedule(self):
        if self.from_code == self.to_code:
            raise ValueError("from_code and to_code must differ")
        if self.arrival_at <= self.departure_at:
            raise ValueError("arrival_at must be later than departure_at")
        if self.verified and not _valid_http_url(self.source_url):
            raise ValueError("verified schedules require an HTTP(S) source_url")
        return self


class FarePayload(StrictModel):
    from_code: Annotated[str, Field(min_length=1, max_length=120)]
    to_code: Annotated[str, Field(min_length=1, max_length=120)]
    amount: Annotated[float, Field(ge=0, allow_inf_nan=False)]
    currency: Annotated[str, Field(min_length=3, max_length=3)]
    transport_type: Literal["train", "metro", "brt", "bus", "microbus"] | None = None
    verified: bool = False
    source_url: Annotated[str, Field(min_length=1, max_length=2048)] | None = None

    @model_validator(mode="after")
    def validate_fare_source(self):
        if self.verified and not _valid_http_url(self.source_url):
            raise ValueError("verified fares require an HTTP(S) source_url")
        return self


class CairoFarePayload(StrictModel):
    mode: Annotated[str, Field(min_length=1, max_length=80)]
    min_stations: Annotated[int, Field(ge=1)]
    max_stations: Annotated[int, Field(ge=1)]
    price_egp: Annotated[float, Field(ge=0, allow_inf_nan=False)]
    source: Annotated[str, Field(min_length=1, max_length=300)]

    @model_validator(mode="after")
    def validate_station_range(self):
        if self.max_stations < self.min_stations:
            raise ValueError("max_stations must be at least min_stations")
        if not self.mode.strip() or not self.source.strip():
            raise ValueError("mode and source must not be blank")
        return self


class CairoSchedulePayload(StrictModel):
    mode: Annotated[str, Field(min_length=1, max_length=80)]
    line: Annotated[str, Field(min_length=1, max_length=120)]
    first_trip: Annotated[str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d$")]
    last_trip: Annotated[str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d$")]
    frequency_peak_min: Annotated[int, Field(ge=1)]
    frequency_offpeak_min: Annotated[int, Field(ge=1)]
    notes: Annotated[str, Field(max_length=500)]

    @model_validator(mode="after")
    def validate_schedule_times(self):
        if not self.mode.strip() or not self.line.strip():
            raise ValueError("mode and line must not be blank")
        return self


class TrainStopPayload(StrictModel):
    station_name: Annotated[str, Field(min_length=1, max_length=160)]
    station_order: Annotated[int, Field(ge=1)]
    arrival_time: (
        Annotated[str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d$")] | None
    ) = None
    departure_time: (
        Annotated[str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d$")] | None
    ) = None

    @model_validator(mode="after")
    def validate_station_name(self):
        if not self.station_name.strip():
            raise ValueError("station_name must not be blank")
        return self


class TrainRoutePayload(StrictModel):
    transport_type: Literal["Train"]
    train_number: Annotated[str, Field(min_length=1, max_length=80)]
    from_station: Annotated[str, Field(min_length=1, max_length=160)]
    to_station: Annotated[str, Field(min_length=1, max_length=160)]
    fare_class: Literal["VIP", "Regular"]
    price_first_egp: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    price_second_egp: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    price_min_egp: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    price_max_egp: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    booking_link: Annotated[str, Field(max_length=2048)] | None = None
    source_url: Annotated[str, Field(max_length=2048)] | None = None
    stops: Annotated[list[TrainStopPayload], Field(min_length=2)]

    @model_validator(mode="after")
    def validate_train_route(self):
        if not all(
            value.strip()
            for value in (self.train_number, self.from_station, self.to_station)
        ):
            raise ValueError("train number and endpoints must not be blank")

        orders = [stop.station_order for stop in self.stops]
        if orders != list(range(1, len(self.stops) + 1)):
            raise ValueError("stops must be ordered consecutively from 1")
        if (
            self.stops[0].station_name != self.from_station
            or self.stops[-1].station_name != self.to_station
        ):
            raise ValueError("first and last stops must match the route endpoints")

        if self.fare_class == "VIP":
            if (
                self.price_first_egp is None
                or self.price_second_egp is None
                or self.price_min_egp is not None
                or self.price_max_egp is not None
            ):
                raise ValueError("VIP routes require first and second class fares")
        elif (
            self.price_min_egp is None
            or self.price_max_egp is None
            or self.price_first_egp is not None
            or self.price_second_egp is not None
        ):
            raise ValueError("regular routes require minimum and maximum fares")

        for field in ("booking_link", "source_url"):
            value = getattr(self, field)
            if value and not _valid_http_url(value):
                raise ValueError(f"{field} must be an HTTP(S) URL")
        return self


class EmissionFactorPayload(StrictModel):
    mode: Annotated[str, Field(min_length=1, max_length=80)]
    kg_co2e_per_km: Annotated[float, Field(gt=0, allow_inf_nan=False)]
    verified: bool = False
    source_url: Annotated[str, Field(min_length=1, max_length=2048)] | None = None

    @model_validator(mode="after")
    def validate_factor_source(self):
        if self.verified and not _valid_http_url(self.source_url):
            raise ValueError("verified factors require an HTTP(S) source_url")
        return self


class AIReportPayload(StrictModel):
    schedule_id: Annotated[str, Field(min_length=1, max_length=80)]
    report_type: Literal["arrival", "delay"] = "arrival"
    actual_arrival_at: AwareDatetime | None = None
    delay_minutes: Annotated[int, Field(ge=1, le=1440)] | None = None
    note: Annotated[str, Field(max_length=280)] | None = None

    @model_validator(mode="after")
    def validate_report(self):
        if self.report_type == "arrival":
            if self.actual_arrival_at is None or self.delay_minutes is not None:
                raise ValueError(
                    "arrival reports require actual_arrival_at only"
                )
        elif self.delay_minutes is None or self.actual_arrival_at is not None:
            raise ValueError("delay reports require delay_minutes only")
        return self


class CrowdReportPayload(StrictModel):
    station_code: Annotated[str, Field(min_length=1, max_length=120)]
    crowd_level: Literal["low", "medium", "high"]


class StationLineSchedulePayload(StrictModel):
    line: Annotated[str, Field(min_length=1, max_length=80)]
    station_order: Annotated[int, Field(ge=1)]
    arrival_time: Annotated[
        str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$")
    ]
    departure_time: Annotated[
        str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$")
    ]
    train_number: Annotated[str, Field(min_length=1, max_length=120)]

    @model_validator(mode="after")
    def validate_line(self):
        if not self.line.strip() or not self.train_number.strip():
            raise ValueError("line and train_number must not be blank")
        return self


class StationPayload(StrictModel):
    arabic_name: Annotated[str, Field(min_length=1, max_length=200)]
    english_name: Annotated[str, Field(min_length=1, max_length=200)]
    city: Annotated[str, Field(min_length=1, max_length=120)]
    governorate: Annotated[str, Field(min_length=1, max_length=120)]
    modes: Annotated[
        list[Annotated[str, Field(min_length=1, max_length=80)]],
        Field(min_length=1),
    ]
    is_active: bool = True
    line: Annotated[str, Field(max_length=240)] | None = None
    is_transfer: bool = False
    station_order: Annotated[int, Field(ge=1)] | None = None
    arrival_time: Annotated[
        str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$")
    ] | None = None
    departure_time: Annotated[
        str, Field(pattern=r"^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$")
    ] | None = None
    line_schedules: list[StationLineSchedulePayload] = Field(default_factory=list)

    @model_validator(mode="after")
    def validate_station_names(self):
        for field in ("arabic_name", "english_name", "city", "governorate"):
            if not getattr(self, field).strip():
                raise ValueError(f"{field} must not be blank")
        if any(not mode.strip() for mode in self.modes):
            raise ValueError("modes must not contain blank values")
        if self.line is not None and not self.line.strip():
            raise ValueError("line must not be blank when provided")
        schedule_lines = [item.line.casefold() for item in self.line_schedules]
        if len(schedule_lines) != len(set(schedule_lines)):
            raise ValueError("line_schedules must contain one entry per line")
        return self


class StationMetadataPayload(StrictModel):
    line: Annotated[str, Field(min_length=1, max_length=240)]
    is_transfer: bool

    @model_validator(mode="after")
    def validate_line(self):
        if not self.line.strip():
            raise ValueError("line must not be blank")
        return self


class StationMetadataAssignment(StrictModel):
    station_id: Annotated[str, Field(min_length=1, max_length=80)]
    line: Annotated[str, Field(min_length=1, max_length=240)]
    is_transfer: bool


class StationMetadataBatchPayload(StrictModel):
    items: Annotated[
        list[StationMetadataAssignment], Field(min_length=1, max_length=1000)
    ]


class CarbonJourneyPayload(StrictModel):
    journey_id: Annotated[str, Field(min_length=1, max_length=240)] | None = None
    trip_id: Annotated[str, Field(min_length=1, max_length=200)] | None = None
    user_id: Annotated[str, Field(min_length=1, max_length=160)] | None = None
    from_code: Annotated[str, Field(min_length=1, max_length=120)]
    to_code: Annotated[str, Field(min_length=1, max_length=120)]
    mode: Annotated[str, Field(min_length=1, max_length=80)]
    distance_km: Annotated[float, Field(gt=0, allow_inf_nan=False)]
    distance_source_url: Annotated[str, Field(min_length=1, max_length=2048)] | None = None
    money_saved: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    money_source: Annotated[str, Field(min_length=1, max_length=2048)] | None = None
    time_saved_minutes: Annotated[float, Field(ge=0, allow_inf_nan=False)] | None = None
    time_source: Annotated[str, Field(min_length=1, max_length=2048)] | None = None

    @model_validator(mode="after")
    def validate_savings_sources(self):
        if self.money_saved is not None and not _valid_http_url(self.money_source):
            raise ValueError(
                "money_source must be an HTTP(S) URL when money_saved is provided"
            )
        if self.time_saved_minutes is not None and not _valid_http_url(
            self.time_source
        ):
            raise ValueError(
                "time_source must be an HTTP(S) URL when time_saved_minutes is provided"
            )
        return self


class AdminEventHub:
    """In-process fan-out for events only after they have been committed."""

    def __init__(self) -> None:
        self._subscribers: set[asyncio.Queue[dict[str, Any]]] = set()

    def subscribe(self) -> asyncio.Queue[dict[str, Any]]:
        queue: asyncio.Queue[dict[str, Any]] = asyncio.Queue()
        self._subscribers.add(queue)
        return queue

    def unsubscribe(self, queue: asyncio.Queue[dict[str, Any]]) -> None:
        self._subscribers.discard(queue)

    async def publish(self, event: dict[str, Any]) -> None:
        for queue in tuple(self._subscribers):
            queue.put_nowait(event)


class BackendStore:
    """SQLite persistence; every operation uses a short-lived connection."""

    def __init__(self, database_path: str | Path):
        self.database_path = Path(database_path)

    def _connect(self) -> sqlite3.Connection:
        self.database_path.parent.mkdir(parents=True, exist_ok=True)
        connection = sqlite3.connect(self.database_path, timeout=10)
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys = ON")
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS schedules (
                id TEXT PRIMARY KEY,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                departure_at TEXT NOT NULL,
                arrival_at TEXT NOT NULL,
                transport_type TEXT,
                line TEXT,
                service_days_json TEXT NOT NULL DEFAULT '[]',
                verified INTEGER NOT NULL,
                source_url TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                payload_json TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS schedules_next
                ON schedules(from_code, to_code, departure_at, verified);
            CREATE TABLE IF NOT EXISTS stations (
                id TEXT PRIMARY KEY,
                arabic_name TEXT NOT NULL,
                english_name TEXT NOT NULL,
                city TEXT NOT NULL,
                governorate TEXT NOT NULL,
                modes_json TEXT NOT NULL,
                is_active INTEGER NOT NULL,
                identity_key TEXT NOT NULL UNIQUE,
                line TEXT,
                is_transfer INTEGER NOT NULL DEFAULT 0,
                station_order INTEGER,
                arrival_time TEXT,
                departure_time TEXT,
                line_schedules_json TEXT NOT NULL DEFAULT '[]',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS cairo_fares (
                id TEXT PRIMARY KEY,
                mode TEXT NOT NULL,
                min_stations INTEGER NOT NULL,
                max_stations INTEGER NOT NULL,
                price_egp REAL NOT NULL,
                source TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                UNIQUE(mode, min_stations, max_stations)
            );
            CREATE TABLE IF NOT EXISTS cairo_schedules (
                id TEXT PRIMARY KEY,
                mode TEXT NOT NULL,
                line TEXT NOT NULL,
                first_trip TEXT NOT NULL,
                last_trip TEXT NOT NULL,
                frequency_peak_min INTEGER NOT NULL,
                frequency_offpeak_min INTEGER NOT NULL,
                notes TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                UNIQUE(mode, line)
            );
            CREATE TABLE IF NOT EXISTS train_routes (
                id TEXT PRIMARY KEY,
                train_number TEXT NOT NULL,
                from_station TEXT NOT NULL,
                to_station TEXT NOT NULL,
                identity_key TEXT NOT NULL UNIQUE,
                payload_json TEXT NOT NULL,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS train_routes_number
                ON train_routes(train_number, from_station, to_station);
            CREATE TABLE IF NOT EXISTS fare_prices (
                id TEXT PRIMARY KEY,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                amount REAL NOT NULL,
                currency TEXT NOT NULL,
                transport_type TEXT,
                verified INTEGER NOT NULL DEFAULT 0,
                source_url TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                payload_json TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS ai_user_reports (
                id TEXT PRIMARY KEY,
                schedule_id TEXT NOT NULL,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                scheduled_arrival_at TEXT NOT NULL,
                actual_arrival_at TEXT NOT NULL,
                delay_seconds INTEGER NOT NULL,
                reported_at TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS ai_reports_recent
                ON ai_user_reports(from_code, to_code, reported_at DESC);
            CREATE TABLE IF NOT EXISTS ai_reports (
                id TEXT PRIMARY KEY,
                schedule_id TEXT NOT NULL,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                report_type TEXT NOT NULL CHECK (report_type IN ('arrival', 'delay')),
                scheduled_arrival_at TEXT NOT NULL,
                actual_arrival_at TEXT,
                delay_seconds INTEGER NOT NULL,
                note TEXT,
                reported_at TEXT NOT NULL,
                day_type TEXT NOT NULL DEFAULT 'weekday'
            );
            CREATE INDEX IF NOT EXISTS ai_reports_recent_v2
                ON ai_reports(from_code, to_code, reported_at DESC);
            CREATE TABLE IF NOT EXISTS predictions (
                schedule_id TEXT PRIMARY KEY,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                scheduled_departure_at TEXT NOT NULL,
                predicted_departure_at TEXT NOT NULL,
                scheduled_arrival_at TEXT NOT NULL,
                predicted_arrival_at TEXT NOT NULL,
                expected_delay_minutes INTEGER NOT NULL,
                day_type TEXT NOT NULL DEFAULT 'weekday',
                crowd_level TEXT CHECK (
                    crowd_level IS NULL OR crowd_level IN ('low', 'medium', 'high')
                ),
                confidence_percent INTEGER NOT NULL CHECK (
                    confidence_percent BETWEEN 0 AND 100
                ),
                based_on_report_count INTEGER NOT NULL CHECK (
                    based_on_report_count >= 3
                ),
                label TEXT NOT NULL,
                generated_at TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS predictions_route_generated
                ON predictions(from_code, to_code, generated_at DESC);
            CREATE TABLE IF NOT EXISTS station_crowd_reports (
                id TEXT PRIMARY KEY,
                station_code TEXT NOT NULL,
                crowd_level TEXT NOT NULL,
                reported_at TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS crowd_reports_recent
                ON station_crowd_reports(station_code, reported_at DESC);
            CREATE TABLE IF NOT EXISTS emission_factors (
                id TEXT PRIMARY KEY,
                mode TEXT NOT NULL,
                kg_co2e_per_km REAL NOT NULL,
                verified INTEGER NOT NULL,
                source_url TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                payload_json TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS emission_factors_mode
                ON emission_factors(mode, verified, updated_at DESC);
            CREATE TABLE IF NOT EXISTS carbon_records (
                id TEXT PRIMARY KEY,
                trip_id TEXT,
                user_id TEXT,
                from_code TEXT NOT NULL,
                to_code TEXT NOT NULL,
                mode TEXT NOT NULL,
                distance_km REAL NOT NULL,
                distance_source_url TEXT,
                emission_kg_co2e REAL,
                factor_id TEXT,
                factor_kg_co2e_per_km REAL,
                factor_source_url TEXT,
                co2_saved_kg REAL,
                money_saved REAL,
                money_source TEXT,
                time_saved_minutes REAL,
                time_source TEXT,
                created_at TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS admin_events (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                event_type TEXT NOT NULL,
                resource TEXT NOT NULL,
                resource_id TEXT,
                occurred_at TEXT NOT NULL
            );
            """
        )
        connection.execute(
            """
            INSERT OR IGNORE INTO ai_reports (
                id, schedule_id, from_code, to_code, report_type,
                scheduled_arrival_at, actual_arrival_at, delay_seconds,
                note, reported_at
            )
            SELECT id, schedule_id, from_code, to_code, 'arrival',
                   scheduled_arrival_at, actual_arrival_at, delay_seconds,
                   NULL, reported_at
            FROM ai_user_reports
            """
        )
        migrations = {
            "stations": {
                "line": "TEXT",
                "is_transfer": "INTEGER NOT NULL DEFAULT 0",
                "station_order": "INTEGER",
                "arrival_time": "TEXT",
                "departure_time": "TEXT",
                "line_schedules_json": "TEXT NOT NULL DEFAULT '[]'",
            },
            "schedules": {
                "transport_type": "TEXT",
                "line": "TEXT",
                "service_days_json": "TEXT NOT NULL DEFAULT '[]'",
            },
            "fare_prices": {
                "transport_type": "TEXT",
                "verified": "INTEGER NOT NULL DEFAULT 0",
            },
            "carbon_records": {
                "distance_source_url": "TEXT",
                "trip_id": "TEXT",
                "user_id": "TEXT",
                "co2_saved_kg": "REAL",
            },
            "ai_reports": {"day_type": "TEXT"},
            "predictions": {
                "day_type": "TEXT NOT NULL DEFAULT 'weekday'",
            },
        }
        for table, columns in migrations.items():
            existing = {
                row["name"]
                for row in connection.execute(f"PRAGMA table_info({table})")
            }
            for name, definition in columns.items():
                if name not in existing:
                    connection.execute(
                        f"ALTER TABLE {table} ADD COLUMN {name} {definition}"
                    )
        for row in connection.execute(
            """
            SELECT reports.id,
                   COALESCE(schedules.departure_at, reports.scheduled_arrival_at)
                       AS service_time,
                   reports.day_type
            FROM ai_reports AS reports
            LEFT JOIN schedules ON schedules.id = reports.schedule_id
            """
        ):
            day_type = _day_type(_parse_utc(row["service_time"]))
            if row["day_type"] != day_type:
                connection.execute(
                    "UPDATE ai_reports SET day_type = ? WHERE id = ?",
                    (day_type, row["id"]),
                )
        connection.execute(
            "UPDATE carbon_records SET co2_saved_kg = distance_km * 0.12 "
            "WHERE co2_saved_kg IS NULL"
        )
        connection.commit()
        return connection

    @staticmethod
    def _json(payload: BaseModel | dict[str, Any]) -> str:
        body = payload.model_dump(mode="json") if isinstance(payload, BaseModel) else payload
        return json.dumps(body, ensure_ascii=False, separators=(",", ":"))

    def create_record(
        self,
        table: Literal["schedules", "fare_prices", "emission_factors"],
        payload: BaseModel,
    ) -> dict[str, Any]:
        record_id = str(uuid.uuid4())
        now = _iso(_utc_now())
        body = payload.model_dump(mode="json")
        values = self._database_values(table, body)
        values.update(id=record_id, created_at=now, updated_at=now)
        columns = list(values)
        with closing(self._connect()) as connection, connection:
            connection.execute(
                f"INSERT INTO {table} ({','.join(columns)},payload_json) "
                f"VALUES ({','.join('?' for _ in range(len(columns) + 1))})",
                [*values.values(), self._json(body)],
            )
        return values

    def list_records(
        self, table: Literal["schedules", "fare_prices", "emission_factors"]
    ) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                f"SELECT * FROM {table} ORDER BY created_at DESC, id DESC"
            ).fetchall()
        return [self._record_row(table, row) for row in rows]

    def create_cairo_fare(
        self, payload: CairoFarePayload
    ) -> tuple[dict[str, Any], bool]:
        body = payload.model_dump(mode="json")
        now = _iso(_utc_now())
        fare_id = str(uuid.uuid4())
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO cairo_fares (
                    id,mode,min_stations,max_stations,price_egp,source,updated_at
                ) VALUES (?,?,?,?,?,?,?)
                """,
                (
                    fare_id,
                    body["mode"],
                    body["min_stations"],
                    body["max_stations"],
                    body["price_egp"],
                    body["source"],
                    now,
                ),
            )
            row = connection.execute(
                """
                SELECT * FROM cairo_fares
                WHERE mode = ? AND min_stations = ? AND max_stations = ?
                """,
                (body["mode"], body["min_stations"], body["max_stations"]),
            ).fetchone()
        if row is None:
            raise RuntimeError("Fare insert did not produce a persisted record.")
        created = cursor.rowcount == 1
        return {**dict(row), "duplicate": not created}, created

    def list_cairo_fares(self, mode: str | None = None) -> list[dict[str, Any]]:
        query = "SELECT * FROM cairo_fares"
        parameters: tuple[str, ...] = ()
        if mode is not None:
            query += " WHERE lower(mode) = lower(?)"
            parameters = (mode,)
        query += " ORDER BY mode, min_stations, max_stations"
        with closing(self._connect()) as connection:
            rows = connection.execute(query, parameters).fetchall()
        return [dict(row) for row in rows]

    def get_cairo_fare(self, fare_id: str) -> dict[str, Any] | None:
        with closing(self._connect()) as connection:
            row = connection.execute(
                "SELECT * FROM cairo_fares WHERE id = ?", (fare_id,)
            ).fetchone()
        return dict(row) if row is not None else None

    def update_cairo_fare(
        self, fare_id: str, payload: CairoFarePayload
    ) -> dict[str, Any] | None:
        body = payload.model_dump(mode="json")
        now = _iso(_utc_now())
        with closing(self._connect()) as connection, connection:
            existing = connection.execute(
                "SELECT id FROM cairo_fares WHERE id = ?", (fare_id,)
            ).fetchone()
            if existing is None:
                return None
            duplicate = connection.execute(
                """
                SELECT id FROM cairo_fares
                WHERE mode = ? AND min_stations = ? AND max_stations = ? AND id != ?
                """,
                (
                    body["mode"],
                    body["min_stations"],
                    body["max_stations"],
                    fare_id,
                ),
            ).fetchone()
            if duplicate is not None:
                raise ValueError("A fare already exists for this mode and range.")
            connection.execute(
                """
                UPDATE cairo_fares SET mode = ?, min_stations = ?,
                    max_stations = ?, price_egp = ?, source = ?, updated_at = ?
                WHERE id = ?
                """,
                (
                    body["mode"],
                    body["min_stations"],
                    body["max_stations"],
                    body["price_egp"],
                    body["source"],
                    now,
                    fare_id,
                ),
            )
            row = connection.execute(
                "SELECT * FROM cairo_fares WHERE id = ?", (fare_id,)
            ).fetchone()
        return dict(row) if row is not None else None

    def delete_cairo_fare(self, fare_id: str) -> bool:
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                "DELETE FROM cairo_fares WHERE id = ?", (fare_id,)
            )
        return bool(cursor.rowcount)

    def calculate_cairo_fare(self, mode: str, stations: int) -> dict[str, Any] | None:
        with closing(self._connect()) as connection:
            row = connection.execute(
                """
                SELECT * FROM cairo_fares
                WHERE lower(mode) = lower(?)
                  AND min_stations <= ? AND max_stations >= ?
                ORDER BY min_stations
                LIMIT 1
                """,
                (mode, stations, stations),
            ).fetchone()
        return dict(row) if row is not None else None

    def create_cairo_schedule(
        self, payload: CairoSchedulePayload
    ) -> tuple[dict[str, Any], bool]:
        body = payload.model_dump(mode="json")
        now = _iso(_utc_now())
        schedule_id = str(uuid.uuid4())
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO cairo_schedules (
                    id,mode,line,first_trip,last_trip,frequency_peak_min,
                    frequency_offpeak_min,notes,updated_at
                ) VALUES (?,?,?,?,?,?,?,?,?)
                """,
                (
                    schedule_id,
                    body["mode"],
                    body["line"],
                    body["first_trip"],
                    body["last_trip"],
                    body["frequency_peak_min"],
                    body["frequency_offpeak_min"],
                    body["notes"],
                    now,
                ),
            )
            row = connection.execute(
                "SELECT * FROM cairo_schedules WHERE mode = ? AND line = ?",
                (body["mode"], body["line"]),
            ).fetchone()
        if row is None:
            raise RuntimeError("Schedule insert did not produce a persisted record.")
        created = cursor.rowcount == 1
        return {**dict(row), "duplicate": not created}, created

    def get_cairo_schedule(self, schedule_id: str) -> dict[str, Any] | None:
        with closing(self._connect()) as connection:
            row = connection.execute(
                "SELECT * FROM cairo_schedules WHERE id = ?", (schedule_id,)
            ).fetchone()
        return dict(row) if row is not None else None

    def update_cairo_schedule(
        self, schedule_id: str, payload: CairoSchedulePayload
    ) -> dict[str, Any] | None:
        body = payload.model_dump(mode="json")
        now = _iso(_utc_now())
        with closing(self._connect()) as connection, connection:
            existing = connection.execute(
                "SELECT id FROM cairo_schedules WHERE id = ?", (schedule_id,)
            ).fetchone()
            if existing is None:
                return None
            duplicate = connection.execute(
                """
                SELECT id FROM cairo_schedules
                WHERE mode = ? AND line = ? AND id != ?
                """,
                (body["mode"], body["line"], schedule_id),
            ).fetchone()
            if duplicate is not None:
                raise ValueError("A schedule already exists for this mode and line.")
            connection.execute(
                """
                UPDATE cairo_schedules SET mode = ?, line = ?, first_trip = ?,
                    last_trip = ?, frequency_peak_min = ?,
                    frequency_offpeak_min = ?, notes = ?, updated_at = ?
                WHERE id = ?
                """,
                (
                    body["mode"],
                    body["line"],
                    body["first_trip"],
                    body["last_trip"],
                    body["frequency_peak_min"],
                    body["frequency_offpeak_min"],
                    body["notes"],
                    now,
                    schedule_id,
                ),
            )
            row = connection.execute(
                "SELECT * FROM cairo_schedules WHERE id = ?", (schedule_id,)
            ).fetchone()
        return dict(row) if row is not None else None

    def delete_cairo_schedule(self, schedule_id: str) -> bool:
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                "DELETE FROM cairo_schedules WHERE id = ?", (schedule_id,)
            )
        return bool(cursor.rowcount)

    def list_cairo_schedules(
        self, mode: str | None = None, line: str | None = None
    ) -> list[dict[str, Any]]:
        filters = []
        parameters: list[str] = []
        if mode is not None:
            filters.append("lower(mode) = lower(?)")
            parameters.append(mode)
        if line is not None:
            filters.append("lower(line) = lower(?)")
            parameters.append(line)
        query = "SELECT * FROM cairo_schedules"
        if filters:
            query += " WHERE " + " AND ".join(filters)
        query += " ORDER BY mode, line"
        with closing(self._connect()) as connection:
            rows = connection.execute(query, parameters).fetchall()
        return [dict(row) for row in rows]

    @staticmethod
    def _train_route_identity(body: dict[str, Any]) -> str:
        identity = [
            body[key].strip().casefold()
            for key in ("train_number", "from_station", "to_station")
        ]
        return json.dumps(identity, ensure_ascii=False, separators=(",", ":"))

    @staticmethod
    def _train_route_row(row: sqlite3.Row) -> dict[str, Any]:
        route = json.loads(row["payload_json"])
        route.update(
            id=row["id"],
            created_at=row["created_at"],
            updated_at=row["updated_at"],
        )
        return route

    def create_train_route(
        self, payload: TrainRoutePayload
    ) -> tuple[dict[str, Any], bool]:
        body = payload.model_dump(mode="json")
        identity_key = self._train_route_identity(body)
        now = _iso(_utc_now())
        route_id = str(uuid.uuid4())
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO train_routes (
                    id,train_number,from_station,to_station,identity_key,
                    payload_json,created_at,updated_at
                ) VALUES (?,?,?,?,?,?,?,?)
                """,
                (
                    route_id,
                    body["train_number"],
                    body["from_station"],
                    body["to_station"],
                    identity_key,
                    self._json(body),
                    now,
                    now,
                ),
            )
            row = connection.execute(
                "SELECT * FROM train_routes WHERE identity_key = ?",
                (identity_key,),
            ).fetchone()
        if row is None:
            raise RuntimeError("Train route insert did not produce a persisted record.")
        created = cursor.rowcount == 1
        return {**self._train_route_row(row), "duplicate": not created}, created

    def list_train_routes(self) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT * FROM train_routes
                ORDER BY train_number, from_station, to_station
                """
            ).fetchall()
        return [self._train_route_row(row) for row in rows]

    @staticmethod
    def _station_identity(body: dict[str, Any]) -> str:
        identity = [
            body[key].strip().casefold()
            for key in ("arabic_name", "english_name", "city", "governorate")
        ]
        return json.dumps(identity, ensure_ascii=False, separators=(",", ":"))

    @staticmethod
    def _station_row(row: sqlite3.Row) -> dict[str, Any]:
        station = dict(row)
        station["modes"] = json.loads(station.pop("modes_json"))
        station["line_schedules"] = json.loads(
            station.pop("line_schedules_json")
        )
        station["is_active"] = bool(station["is_active"])
        station["is_transfer"] = bool(station["is_transfer"])
        station.pop("identity_key")
        return station

    def create_station(self, payload: StationPayload) -> tuple[dict[str, Any], bool]:
        body = payload.model_dump(mode="json")
        identity_key = self._station_identity(body)
        now = _iso(_utc_now())
        station_id = str(uuid.uuid4())
        with closing(self._connect()) as connection, connection:
            row = connection.execute(
                "SELECT * FROM stations WHERE identity_key = ?", (identity_key,)
            ).fetchone()
            if row is not None:
                return {**self._station_row(row), "duplicate": True}, False
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO stations (
                    id,arabic_name,english_name,city,governorate,modes_json,
                    is_active,identity_key,line,is_transfer,station_order,
                    arrival_time,departure_time,line_schedules_json,
                    created_at,updated_at
                ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """,
                (
                    station_id,
                    body["arabic_name"],
                    body["english_name"],
                    body["city"],
                    body["governorate"],
                    json.dumps(body["modes"], ensure_ascii=False),
                    int(body["is_active"]),
                    identity_key,
                    body["line"],
                    int(body["is_transfer"]),
                    body["station_order"],
                    body["arrival_time"],
                    body["departure_time"],
                    json.dumps(
                        body["line_schedules"], ensure_ascii=False
                    ),
                    now,
                    now,
                ),
            )
            row = connection.execute(
                "SELECT * FROM stations WHERE identity_key = ?", (identity_key,)
            ).fetchone()
        if row is None:
            raise RuntimeError("Station insert did not produce a persisted record.")
        created = cursor.rowcount == 1
        return {**self._station_row(row), "duplicate": not created}, created

    def update_station_metadata(
        self, station_id: str, payload: StationMetadataPayload
    ) -> dict[str, Any] | None:
        now = _iso(_utc_now())
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                UPDATE stations SET line = ?, is_transfer = ?, updated_at = ?
                WHERE id = ?
                """,
                (payload.line, int(payload.is_transfer), now, station_id),
            )
            if not cursor.rowcount:
                return None
            row = connection.execute(
                "SELECT * FROM stations WHERE id = ?", (station_id,)
            ).fetchone()
        return self._station_row(row) if row is not None else None

    def update_station(
        self, station_id: str, payload: StationPayload
    ) -> dict[str, Any] | None:
        body = payload.model_dump(mode="json")
        identity_key = self._station_identity(body)
        now = _iso(_utc_now())
        with closing(self._connect()) as connection, connection:
            existing = connection.execute(
                "SELECT id FROM stations WHERE id = ?", (station_id,)
            ).fetchone()
            if existing is None:
                return None
            duplicate = connection.execute(
                "SELECT id FROM stations WHERE identity_key = ? AND id != ?",
                (identity_key, station_id),
            ).fetchone()
            if duplicate is not None:
                raise ValueError("A station with the same identity already exists.")
            connection.execute(
                """
                UPDATE stations SET
                    arabic_name = ?, english_name = ?, city = ?, governorate = ?,
                    modes_json = ?, is_active = ?, identity_key = ?, line = ?,
                    is_transfer = ?, station_order = ?, arrival_time = ?,
                    departure_time = ?, line_schedules_json = ?, updated_at = ?
                WHERE id = ?
                """,
                (
                    body["arabic_name"],
                    body["english_name"],
                    body["city"],
                    body["governorate"],
                    json.dumps(body["modes"], ensure_ascii=False),
                    int(body["is_active"]),
                    identity_key,
                    body["line"],
                    int(body["is_transfer"]),
                    body["station_order"],
                    body["arrival_time"],
                    body["departure_time"],
                    json.dumps(
                        body["line_schedules"], ensure_ascii=False
                    ),
                    now,
                    station_id,
                ),
            )
            row = connection.execute(
                "SELECT * FROM stations WHERE id = ?", (station_id,)
            ).fetchone()
        return self._station_row(row) if row is not None else None

    def update_station_metadata_batch(
        self, payload: StationMetadataBatchPayload
    ) -> list[dict[str, Any]]:
        updates = [
            (
                item.line,
                int(item.is_transfer),
                _iso(_utc_now()),
                item.station_id,
            )
            for item in payload.items
        ]
        station_ids = [item.station_id for item in payload.items]
        with closing(self._connect()) as connection, connection:
            placeholders = ",".join("?" for _ in station_ids)
            rows = connection.execute(
                f"SELECT id FROM stations WHERE id IN ({placeholders})",
                station_ids,
            ).fetchall()
            found = {row["id"] for row in rows}
            missing = sorted(set(station_ids) - found)
            if missing:
                raise ValueError(f"Unknown station IDs: {', '.join(missing)}")
            connection.executemany(
                """
                UPDATE stations SET line = ?, is_transfer = ?, updated_at = ?
                WHERE id = ?
                """,
                updates,
            )
            result_rows = connection.execute(
                f"SELECT * FROM stations WHERE id IN ({placeholders})",
                station_ids,
            ).fetchall()
        return [self._station_row(row) for row in result_rows]

    def list_stations(self) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT * FROM stations ORDER BY created_at, id"
            ).fetchall()
        return [self._station_row(row) for row in rows]

    @staticmethod
    def _record_row(table: str, row: sqlite3.Row) -> dict[str, Any]:
        data = json.loads(row["payload_json"])
        data.update(
            id=row["id"],
            created_at=row["created_at"],
            updated_at=row["updated_at"],
        )
        if table == "schedules":
            data["verified"] = bool(row["verified"])
            data["service_days"] = json.loads(row["service_days_json"])
            data["departure_at"] = row["departure_at"]
            data["arrival_at"] = row["arrival_at"]
        elif table == "emission_factors":
            data["verified"] = bool(row["verified"])
        elif table == "fare_prices":
            data["verified"] = bool(row["verified"])
        return data

    @staticmethod
    def _database_values(
        table: Literal["schedules", "fare_prices", "emission_factors"],
        body: dict[str, Any],
    ) -> dict[str, Any]:
        values = dict(body)
        if table == "schedules":
            values["departure_at"] = _iso(_parse_utc(values["departure_at"]))
            values["arrival_at"] = _iso(_parse_utc(values["arrival_at"]))
            values["service_days_json"] = json.dumps(
                values.pop("service_days", []), separators=(",", ":")
            )
        return values

    def get_record(
        self,
        table: Literal["schedules", "fare_prices", "emission_factors"],
        record_id: str,
    ) -> dict[str, Any] | None:
        with closing(self._connect()) as connection:
            row = connection.execute(
                f"SELECT * FROM {table} WHERE id = ?", (record_id,)
            ).fetchone()
        return self._record_row(table, row) if row else None

    def update_record(
        self,
        table: Literal["schedules", "fare_prices", "emission_factors"],
        record_id: str,
        payload: BaseModel,
    ) -> dict[str, Any] | None:
        existing = self.get_record(table, record_id)
        if existing is None:
            return None
        body = payload.model_dump(mode="json")
        now = _iso(_utc_now())
        values = self._database_values(table, body)
        values["updated_at"] = now
        assignments = ",".join(f"{key} = ?" for key in values)
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                f"UPDATE {table} SET {assignments}, payload_json = ? WHERE id = ?",
                [*values.values(), self._json(body), record_id],
            )
            if not cursor.rowcount:
                return None
        return {
            **body,
            "id": record_id,
            "created_at": existing["created_at"],
            "updated_at": now,
        }

    def delete_record(
        self,
        table: Literal["schedules", "fare_prices", "emission_factors"],
        record_id: str,
    ) -> bool:
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(f"DELETE FROM {table} WHERE id = ?", (record_id,))
        return bool(cursor.rowcount)

    def next_schedules(
        self, from_code: str, to_code: str, now: datetime, limit: int
    ) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT * FROM schedules
                WHERE from_code = ? AND to_code = ? AND verified = 1
                  AND source_url IS NOT NULL AND departure_at >= ?
                ORDER BY departure_at ASC
                """,
                (from_code, to_code, _iso(now)),
            ).fetchall()
        weekday = (
            "mon",
            "tue",
            "wed",
            "thu",
            "fri",
            "sat",
            "sun",
        )[now.astimezone(CAIRO_TIMEZONE).weekday()]
        schedules = [self._record_row("schedules", row) for row in rows]
        return [
            schedule
            for schedule in schedules
            if not schedule["service_days"]
            or weekday in schedule["service_days"]
        ][:limit]

    def verified_fares(self, from_code: str, to_code: str) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT * FROM fare_prices
                WHERE from_code = ? AND to_code = ? AND verified = 1
                  AND source_url IS NOT NULL
                ORDER BY updated_at DESC
                """,
                (from_code, to_code),
            ).fetchall()
        return [self._record_row("fare_prices", row) for row in rows]

    def create_ai_report(
        self,
        schedule: dict[str, Any],
        report_type: Literal["arrival", "delay"],
        actual_arrival_at: datetime | None,
        delay_minutes: int | None,
        note: str | None,
    ) -> dict[str, Any]:
        scheduled = _parse_utc(schedule["arrival_at"])
        actual = (
            actual_arrival_at.astimezone(timezone.utc)
            if actual_arrival_at is not None
            else None
        )
        delay_seconds = (
            int((actual - scheduled).total_seconds())
            if report_type == "arrival"
            else int(delay_minutes or 0) * 60
        )
        report = {
            "id": str(uuid.uuid4()),
            "schedule_id": schedule["id"],
            "from_code": schedule["from_code"],
            "to_code": schedule["to_code"],
            "report_type": report_type,
            "scheduled_arrival_at": _iso(scheduled),
            "actual_arrival_at": _iso(actual) if actual is not None else None,
            "delay_seconds": delay_seconds,
            "delay_minutes": max(0, round(delay_seconds / 60)),
            "day_type": _day_type(_parse_utc(schedule["departure_at"])),
            "note": note.strip() if note and note.strip() else None,
            "reported_at": _iso(_utc_now()),
        }
        with closing(self._connect()) as connection, connection:
            connection.execute(
                """
                INSERT INTO ai_reports (
                    id,schedule_id,from_code,to_code,report_type,
                    scheduled_arrival_at,actual_arrival_at,delay_seconds,
                    note,reported_at,day_type
                ) VALUES (?,?,?,?,?,?,?,?,?,?,?)
                """,
                (
                    report["id"],
                    report["schedule_id"],
                    report["from_code"],
                    report["to_code"],
                    report["report_type"],
                    report["scheduled_arrival_at"],
                    report["actual_arrival_at"],
                    report["delay_seconds"],
                    report["note"],
                    report["reported_at"],
                    report["day_type"],
                ),
            )
        return report

    def recent_delays(
        self, from_code: str, to_code: str, since: datetime, day_type: str
    ) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT schedule_id, delay_seconds FROM ai_reports
                WHERE from_code = ? AND to_code = ? AND reported_at >= ?
                  AND day_type = ?
                ORDER BY reported_at DESC
                """,
                (from_code, to_code, _iso(since), day_type),
            ).fetchall()
        latest_by_schedule: dict[str, dict[str, Any]] = {}
        for row in rows:
            latest_by_schedule.setdefault(
                row["schedule_id"],
                {
                    "schedule_id": row["schedule_id"],
                    "delay_seconds": int(row["delay_seconds"]),
                },
            )
        return list(latest_by_schedule.values())

    def list_ai_reports(self, limit: int) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT * FROM ai_reports ORDER BY reported_at DESC LIMIT ?",
                (limit,),
            ).fetchall()
        return [
            {
                **dict(row),
                "delay_minutes": max(0, round(int(row["delay_seconds"]) / 60)),
            }
            for row in rows
        ]

    def save_prediction(self, prediction: dict[str, Any]) -> None:
        with closing(self._connect()) as connection, connection:
            connection.execute(
                """
                INSERT INTO predictions (
                    schedule_id, from_code, to_code, scheduled_departure_at,
                    predicted_departure_at, scheduled_arrival_at,
                    predicted_arrival_at, expected_delay_minutes, day_type, crowd_level,
                    confidence_percent, based_on_report_count, label, generated_at
                ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                ON CONFLICT(schedule_id) DO UPDATE SET
                    from_code=excluded.from_code,
                    to_code=excluded.to_code,
                    scheduled_departure_at=excluded.scheduled_departure_at,
                    predicted_departure_at=excluded.predicted_departure_at,
                    scheduled_arrival_at=excluded.scheduled_arrival_at,
                    predicted_arrival_at=excluded.predicted_arrival_at,
                    expected_delay_minutes=excluded.expected_delay_minutes,
                    day_type=excluded.day_type,
                    crowd_level=excluded.crowd_level,
                    confidence_percent=excluded.confidence_percent,
                    based_on_report_count=excluded.based_on_report_count,
                    label=excluded.label,
                    generated_at=excluded.generated_at
                """,
                (
                    prediction["schedule_id"],
                    prediction["from_code"],
                    prediction["to_code"],
                    prediction["scheduled_departure_at"],
                    prediction["predicted_departure_at"],
                    prediction["scheduled_arrival_at"],
                    prediction["predicted_arrival_at"],
                    prediction["expected_delay_minutes"],
                    prediction["day_type"],
                    prediction["crowd_level"],
                    prediction["confidence_percent"],
                    prediction["based_on_report_count"],
                    prediction["label"],
                    prediction["generated_at"],
                ),
            )

    def list_predictions(self, limit: int) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT * FROM predictions ORDER BY generated_at DESC LIMIT ?",
                (limit,),
            ).fetchall()
        return [dict(row) for row in rows]

    def add_crowd_report(self, station_code: str, crowd_level: str) -> dict[str, Any]:
        report = {
            "id": str(uuid.uuid4()),
            "station_code": station_code,
            "crowd_level": crowd_level,
            "reported_at": _iso(_utc_now()),
        }
        with closing(self._connect()) as connection, connection:
            connection.execute(
                "INSERT INTO station_crowd_reports VALUES (?,?,?,?)",
                tuple(report.values()),
            )
        return report

    def crowd_summary(
        self, station_code: str, since: datetime
    ) -> dict[str, Any]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT crowd_level, COUNT(*) AS count
                FROM station_crowd_reports
                WHERE station_code = ? AND reported_at >= ?
                GROUP BY crowd_level
                """,
                (station_code, _iso(since)),
            ).fetchall()
        counts = {row["crowd_level"]: row["count"] for row in rows}
        total = sum(counts.values())
        if not total:
            return {
                "station_code": station_code,
                "status": None,
                "report_count": 0,
                "reports_by_level": {},
            }
        maximum = max(counts.values())
        # A tie is reported as unknown rather than arbitrarily selecting a level.
        modes = [level for level, count in counts.items() if count == maximum]
        status = modes[0] if len(modes) == 1 else None
        return {
            "station_code": station_code,
            "status": status,
            "report_count": total,
            "reports_by_level": counts,
        }

    def list_crowd_reports(self, limit: int) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT * FROM station_crowd_reports ORDER BY reported_at DESC LIMIT ?",
                (limit,),
            ).fetchall()
        return [dict(row) for row in rows]

    def add_carbon_record(self, payload: CarbonJourneyPayload) -> dict[str, Any]:
        body = payload.model_dump(mode="json")
        with closing(self._connect()) as connection:
            factor = connection.execute(
                """
                SELECT id, kg_co2e_per_km, source_url FROM emission_factors
                WHERE mode = ? AND verified = 1 AND source_url IS NOT NULL
                ORDER BY updated_at DESC LIMIT 1
                """,
                (payload.mode,),
            ).fetchone()
        factor_id = factor["id"] if factor else None
        emission = (
            payload.distance_km * float(factor["kg_co2e_per_km"])
            if factor and _valid_http_url(payload.distance_source_url)
            else None
        )
        record = {
            "id": payload.journey_id or str(uuid.uuid4()),
            **body,
            "emission_kg_co2e": emission,
            "co2_saved_kg": payload.distance_km * 0.12,
            "factor_id": factor_id,
            "factor_kg_co2e_per_km": (
                float(factor["kg_co2e_per_km"]) if factor else None
            ),
            "factor_source_url": factor["source_url"] if factor else None,
            "created_at": _iso(_utc_now()),
        }
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT OR IGNORE INTO carbon_records (
                    id,trip_id,user_id,from_code,to_code,mode,distance_km,
                    distance_source_url,emission_kg_co2e,co2_saved_kg,
                    factor_id,factor_kg_co2e_per_km,factor_source_url,
                    money_saved,money_source,time_saved_minutes,time_source,created_at
                ) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """,
                (
                    record["id"], record["trip_id"], record["user_id"],
                    record["from_code"], record["to_code"], record["mode"],
                    record["distance_km"], record["distance_source_url"],
                    emission, record["co2_saved_kg"], factor_id,
                    record["factor_kg_co2e_per_km"], record["factor_source_url"],
                    record["money_saved"], record["money_source"],
                    record["time_saved_minutes"], record["time_source"],
                    record["created_at"],
                ),
            )
            if cursor.rowcount == 0:
                existing = connection.execute(
                    "SELECT trip_id,user_id,from_code,to_code,mode,distance_km "
                    "FROM carbon_records WHERE id = ?",
                    (record["id"],),
                ).fetchone()
                if existing is None or any(
                    existing[field] != record[field]
                    for field in (
                        "trip_id",
                        "user_id",
                        "from_code",
                        "to_code",
                        "mode",
                        "distance_km",
                    )
                ):
                    raise ValueError(
                        f"Journey ID {record['id']!r} has conflicting data."
                    )
                record["status"] = "already_stored"
            else:
                record["status"] = "stored"
        return record

    def list_carbon_records(self, limit: int) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                "SELECT * FROM carbon_records ORDER BY created_at DESC LIMIT ?",
                (limit,),
            ).fetchall()
        return [dict(row) for row in rows]

    def carbon_summary(self, user_id: str | None = None) -> dict[str, Any]:
        where = " WHERE user_id = ?" if user_id is not None else ""
        with closing(self._connect()) as connection:
            row = connection.execute(
                f"""
                SELECT COUNT(*) AS journey_count,
                       SUM(CASE WHEN emission_kg_co2e IS NULL THEN 1 ELSE 0 END)
                           AS missing_emissions,
                       SUM(emission_kg_co2e) AS total_emission,
                       SUM(CASE WHEN money_saved IS NULL THEN 1 ELSE 0 END)
                           AS missing_money,
                       SUM(money_saved) AS total_money,
                       SUM(CASE WHEN time_saved_minutes IS NULL THEN 1 ELSE 0 END)
                           AS missing_time,
                       SUM(time_saved_minutes) AS total_time,
                       SUM(co2_saved_kg) AS total_co2_saved,
                       SUM(distance_km) AS total_distance
                FROM carbon_records
                {where}
                """,
                (user_id,) if user_id is not None else (),
            ).fetchone()
            trip_rows = (
                connection.execute(
                    "SELECT trip_id FROM carbon_records "
                    "WHERE user_id = ? AND trip_id IS NOT NULL",
                    (user_id,),
                ).fetchall()
                if user_id is not None
                else []
            )
        trip_ids = sorted({row["trip_id"] for row in trip_rows})
        if not row["journey_count"]:
            return {
                "journey_count": 0,
                "co2_savings_status": "unavailable",
                "total_co2_saved_kg": None,
                "total_distance_km": None,
                "trip_ids": trip_ids,
                "emissions_status": "unavailable",
                "total_emission_kg_co2e": None,
                "money_savings_status": "unavailable",
                "total_money_saved": None,
                "time_savings_status": "unavailable",
                "total_time_saved_minutes": None,
            }
        all_emissions_known = row["missing_emissions"] == 0
        all_money_known = row["missing_money"] == 0
        all_time_known = row["missing_time"] == 0
        return {
            "journey_count": row["journey_count"],
            "total_co2_saved_kg": row["total_co2_saved"],
            "total_distance_km": row["total_distance"],
            "trip_ids": trip_ids,
            "co2_savings_status": "available",
            "emissions_status": "available" if all_emissions_known else "unavailable",
            "total_emission_kg_co2e": row["total_emission"] if all_emissions_known else None,
            "money_savings_status": "available" if all_money_known else "unavailable",
            "total_money_saved": row["total_money"] if all_money_known else None,
            "time_savings_status": "available" if all_time_known else "unavailable",
            "total_time_saved_minutes": row["total_time"] if all_time_known else None,
        }

    def add_event(self, event_type: str, resource: str, resource_id: str | None):
        occurred_at = _iso(_utc_now())
        with closing(self._connect()) as connection, connection:
            cursor = connection.execute(
                """
                INSERT INTO admin_events(event_type,resource,resource_id,occurred_at)
                VALUES (?,?,?,?)
                """,
                (event_type, resource, resource_id, occurred_at),
            )
            event_id = cursor.lastrowid
        return {
            "id": event_id,
            "event_type": event_type,
            "resource": resource,
            "resource_id": resource_id,
            "occurred_at": occurred_at,
        }

    def list_events(self, limit: int, after_id: int = 0) -> list[dict[str, Any]]:
        with closing(self._connect()) as connection:
            rows = connection.execute(
                """
                SELECT id,event_type,resource,resource_id,occurred_at
                FROM admin_events WHERE id > ? ORDER BY id DESC LIMIT ?
                """,
                (after_id, limit),
            ).fetchall()
        return [dict(row) for row in rows]


def attach_backend(app, database_path: str | Path) -> None:
    app.state.backend_store = BackendStore(database_path)
    app.state.admin_event_hub = AdminEventHub()


def _store(request: Request) -> BackendStore:
    return request.app.state.backend_store


def _raise_if_not_found(record: dict[str, Any] | None, kind: str):
    if record is None:
        raise HTTPException(status_code=404, detail=f"{kind}_not_found")
    return record


def require_admin(authorization: AdminToken = None) -> None:
    configured = os.environ.get("TRANSITSYNC_ADMIN_TOKEN")
    if not configured:
        raise HTTPException(status_code=503, detail="admin_auth_not_configured")
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="admin_auth_required")
    supplied = authorization[7:]
    if not hmac.compare_digest(configured.encode("utf-8"), supplied.encode("utf-8")):
        raise HTTPException(status_code=401, detail="invalid_admin_token")


router = APIRouter()


async def _emit(request: Request, event_type: str, resource: str, record_id: str | None):
    # Event payloads intentionally contain metadata only, never report notes or user IDs.
    event = _store(request).add_event(event_type, resource, record_id)
    await request.app.state.admin_event_hub.publish(event)


@router.get("/api/trips/next")
def next_verified_trips(
    request: Request,
    from_code: Annotated[str, Query(alias="from", min_length=1)],
    to_code: Annotated[str, Query(alias="to", min_length=1)],
    limit: Annotated[int, Query(ge=1, le=50)] = 10,
    at: Annotated[AwareDatetime | None, Query()] = None,
):
    schedules = _store(request).next_schedules(
        from_code,
        to_code,
        at.astimezone(timezone.utc) if at is not None else _utc_now(),
        limit,
    )
    response: dict[str, Any] = {
        "status": "available" if schedules else "unavailable",
        "schedules": schedules,
    }
    if not schedules:
        return response

    next_train = {
        **schedules[0],
        "departure_time": _cairo_clock(schedules[0]["departure_at"]),
        "arrival_time": _cairo_clock(schedules[0]["arrival_at"]),
    }
    prediction_result = _prediction(
        request,
        from_code,
        to_code,
        at,
        target_schedule=schedules[0],
    )
    ai_prediction = prediction_result["prediction"]
    next_train["ai_prediction"] = ai_prediction
    response.update(
        next_train=next_train,
        ai_prediction=ai_prediction,
        prediction_status=prediction_result["status"],
    )
    return response


def passenger_trip_options(
    store: BackendStore,
    from_code: str,
    to_code: str,
    at: datetime | None = None,
    limit: int = 50,
) -> list[dict[str, str | int]]:
    lookup_at = at.astimezone(timezone.utc) if at is not None else _utc_now()
    schedules = store.next_schedules(from_code, to_code, lookup_at, limit)
    trips = []
    for schedule in schedules:
        departure = _parse_utc(schedule["departure_at"])
        arrival = _parse_utc(schedule["arrival_at"])
        duration_seconds = int((arrival - departure).total_seconds())
        trips.append(
            {
                "from_code": from_code,
                "from_name_ar": from_code,
                "to_code": to_code,
                "to_name_ar": to_code,
                "line": schedule.get("line")
                or schedule.get("transport_type")
                or "train",
                "duration_min": (duration_seconds + 30) // 60,
                "transfers": 0,
                "departure_time": _cairo_clock(schedule["departure_at"]),
                "arrival_time": _cairo_clock(schedule["arrival_at"]),
            }
        )
    return trips


@router.get("/trips")
def passenger_trips(
    request: Request,
    from_code: Annotated[str, Query(min_length=1)],
    to_code: Annotated[str, Query(min_length=1)],
    limit: Annotated[int, Query(ge=1, le=50)] = 50,
    at: Annotated[AwareDatetime | None, Query()] = None,
):
    return passenger_trip_options(
        _store(request), from_code, to_code, at=at, limit=limit
    )


@router.get("/api/trips/compare")
def compare_verified_trip_options(
    request: Request,
    from_code: Annotated[str, Query(alias="from", min_length=1)],
    to_code: Annotated[str, Query(alias="to", min_length=1)],
    at: Annotated[AwareDatetime | None, Query()] = None,
):
    comparison_time = at.astimezone(timezone.utc) if at is not None else _utc_now()
    store = _store(request)
    schedules = store.next_schedules(from_code, to_code, comparison_time, 50)
    fares = store.verified_fares(from_code, to_code)
    crowd = store.crowd_summary(from_code, _utc_now() - PREDICTION_WINDOW)
    options = []
    for schedule in schedules:
        mode = schedule.get("transport_type")
        matching_fares = [
            fare for fare in fares
            if mode is not None and fare.get("transport_type") == mode
        ]
        options.append(
            {
                "schedule": schedule,
                "fare": matching_fares[0] if matching_fares else None,
                "crowd": crowd,
            }
        )
    modes = []
    for mode in ("train", "microbus", "bus"):
        matching_schedule = next(
            (schedule for schedule in schedules if schedule.get("transport_type") == mode),
            None,
        )
        matching_fare = next(
            (fare for fare in fares if fare.get("transport_type") == mode),
            None,
        )
        modes.append(
            {
                "transport_type": mode,
                "schedule": matching_schedule,
                "fare": matching_fare,
                "crowd": crowd,
            }
        )
    recommendable = [
        mode for mode in modes
        if mode["schedule"] is not None and mode["fare"] is not None
    ]
    recommendation = (
        min(recommendable, key=lambda mode: mode["fare"]["amount"])
        if recommendable
        else None
    )
    return {
        "status": "available" if options else "unavailable",
        "options": options,
        "modes": modes,
        "recommendation": (
            {
                "transport_type": recommendation["transport_type"],
                "fare": recommendation["fare"],
                "reason": "lowest_verified_fare_with_verified_schedule",
            }
            if recommendation is not None
            else None
        ),
        "recommendation_status": (
            "available"
            if recommendation is not None
            else "unavailable_until_verified_fares_and_schedules_exist"
        ),
    }


@router.post("/api/ai/report", status_code=201)
async def submit_ai_report(payload: AIReportPayload, request: Request):
    schedule = _store(request).get_record("schedules", payload.schedule_id)
    if schedule is None or not schedule["verified"] or not _valid_http_url(schedule["source_url"]):
        raise HTTPException(status_code=404, detail="verified_schedule_not_found")
    if payload.report_type == "arrival":
        actual_arrival_at = payload.actual_arrival_at
        if actual_arrival_at is None:
            raise HTTPException(status_code=422, detail="actual_arrival_required")
        if actual_arrival_at > _utc_now():
            raise HTTPException(status_code=422, detail="actual_arrival_cannot_be_in_the_future")
        if actual_arrival_at <= _parse_utc(schedule["departure_at"]):
            raise HTTPException(status_code=422, detail="actual_arrival_must_follow_departure")

    report = _store(request).create_ai_report(
        schedule,
        payload.report_type,
        payload.actual_arrival_at,
        payload.delay_minutes,
        payload.note,
    )
    prediction_result = _prediction(
        request,
        schedule["from_code"],
        schedule["to_code"],
    )
    await _emit(request, "report.created", "ai_report", report["id"])
    return {"status": "stored", "report": report, **prediction_result}


def _prediction(
    request: Request,
    from_code: str,
    to_code: str,
    at: datetime | None = None,
    *,
    target_schedule: dict[str, Any] | None = None,
):
    now = _utc_now()
    store = _store(request)
    schedules = (
        [target_schedule]
        if target_schedule is not None
        else store.next_schedules(
            from_code,
            to_code,
            at.astimezone(timezone.utc) if at is not None else now,
            1,
        )
    )
    result: dict[str, Any] = {
        "model": MODEL_IDENTITY,
        "model_type": "rule_based_not_lstm",
        "status": "unavailable",
        "prediction": None,
    }
    if not schedules:
        result["reason"] = "no_matching_verified_schedule"
    else:
        target = schedules[0]
        scheduled_departure = _parse_utc(target["departure_at"])
        scheduled_arrival = _parse_utc(target["arrival_at"])
        target_day_type = _day_type(scheduled_departure)
        delay_reports = store.recent_delays(
            from_code,
            to_code,
            now - PREDICTION_WINDOW,
            target_day_type,
        )
        delays = [
            report["delay_seconds"]
            for report in delay_reports
            if report["delay_seconds"] > 0
        ]
        if len(delays) < MIN_DELAYED_TRIPS:
            result["reason"] = "requires_three_distinct_delayed_trips_for_day_type"
        else:
            mean_delay_seconds = round(sum(delays) / len(delays))
            expected_delay_minutes = max(1, round(mean_delay_seconds / 60))
            predicted_departure = scheduled_departure + timedelta(
                seconds=mean_delay_seconds
            )
            predicted_arrival = scheduled_arrival + timedelta(
                seconds=mean_delay_seconds
            )
            crowd = store.crowd_summary(
                from_code,
                now - PREDICTION_WINDOW,
            )
            crowd_level = crowd["status"]
            crowd_labels = {
                "low": "فاضي",
                "medium": "متوسط",
                "high": "زحمة",
            }
            prediction = {
                "schedule_id": target["id"],
                "from_code": from_code,
                "to_code": to_code,
                "day_type": target_day_type,
                "scheduled_departure_at": _iso(scheduled_departure),
                "scheduled_departure_time": _cairo_clock(target["departure_at"]),
                "predicted_departure_at": _iso(predicted_departure),
                "predicted_departure_time": _cairo_clock(
                    _iso(predicted_departure)
                ),
                "scheduled_arrival_at": _iso(scheduled_arrival),
                "predicted_arrival_at": _iso(predicted_arrival),
                "delay_seconds": mean_delay_seconds,
                "expected_delay_minutes": expected_delay_minutes,
                "delay_minutes": expected_delay_minutes,
                "crowd_level": crowd_level,
                "crowd_label": crowd_labels.get(crowd_level),
                "crowd_report_count": crowd["report_count"],
                "confidence_percent": min(
                    95, 55 + 10 * min(len(delays), 4)
                ),
                "based_on_report_count": len(delays),
                "label": "[AI] متوقع",
                "generated_at": _iso(now),
            }
            store.save_prediction(prediction)
            result["status"] = "available"
            result["prediction"] = prediction
    return result


@router.get("/api/ai/prediction")
def get_ai_prediction(
    request: Request,
    from_code: Annotated[str, Query(alias="from", min_length=1)],
    to_code: Annotated[str, Query(alias="to", min_length=1)],
    at: Annotated[AwareDatetime | None, Query()] = None,
):
    """Estimate delay from three or more distinct delayed trips in seven days.

    This is a rule-based estimate, not an LSTM. It returns a null prediction
    until a verified sourced future schedule and three delayed trips exist.
    """
    return _prediction(request, from_code, to_code, at)


@router.get("/api/admin/ai/reports", dependencies=[Depends(require_admin)])
def list_ai_reports(request: Request, limit: Annotated[int, Query(ge=1, le=500)] = 100):
    return {"reports": _store(request).list_ai_reports(limit)}


@router.get("/api/admin/ai/predictions", dependencies=[Depends(require_admin)])
def list_ai_predictions(
    request: Request,
    limit: Annotated[int, Query(ge=1, le=500)] = 100,
):
    return {"predictions": _store(request).list_predictions(limit)}


@router.post("/api/crowd/report", status_code=201)
async def submit_crowd_report(payload: CrowdReportPayload, request: Request):
    report = _store(request).add_crowd_report(payload.station_code, payload.crowd_level)
    await _emit(request, "report.created", "station_crowd_report", report["id"])
    return {"status": "stored", "report": report}


@router.get("/api/crowd/{station_code}")
def get_crowd_summary(
    request: Request,
    station_code: str,
    days: Annotated[int, Query(ge=1, le=31)] = 7,
):
    since = _utc_now() - timedelta(days=days)
    return _store(request).crowd_summary(station_code, since)


@router.get("/api/admin/crowd/reports", dependencies=[Depends(require_admin)])
def list_crowd_reports(request: Request, limit: Annotated[int, Query(ge=1, le=500)] = 100):
    return {"reports": _store(request).list_crowd_reports(limit)}


@router.post("/api/carbon/journeys", status_code=201)
async def create_carbon_journey(payload: CarbonJourneyPayload, request: Request):
    try:
        record = _store(request).add_carbon_record(payload)
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
    if record["status"] == "stored":
        await _emit(request, "journey.created", "carbon_record", record["id"])
    return {"status": record["status"], "journey": record}


@router.get("/api/carbon/summary")
def get_carbon_summary(
    request: Request,
    user_id: Annotated[str | None, Query(min_length=1, max_length=160)] = None,
):
    return _store(request).carbon_summary(user_id)


@router.get("/api/admin/carbon/journeys", dependencies=[Depends(require_admin)])
def list_carbon_journeys(request: Request, limit: Annotated[int, Query(ge=1, le=500)] = 100):
    return {"journeys": _store(request).list_carbon_records(limit)}


@router.get("/api/admin/stations", dependencies=[Depends(require_admin)])
def list_admin_stations(request: Request):
    return {"items": _store(request).list_stations()}


@router.post(
    "/api/admin/stations",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def create_admin_station(payload: StationPayload, request: Request):
    station, created = _store(request).create_station(payload)
    if created:
        await _emit(request, "station.created", "stations", station["id"])
    return JSONResponse(
        status_code=201 if created else 200,
        content=station,
    )


@router.patch(
    "/api/admin/stations/metadata",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def update_admin_station_metadata_batch(
    payload: StationMetadataBatchPayload, request: Request
):
    try:
        stations = _store(request).update_station_metadata_batch(payload)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error)) from error
    await _emit(request, "station.metadata_updated", "stations", None)
    return {"items": stations}


@router.patch(
    "/api/admin/stations/{station_id}",
    dependencies=[Depends(require_admin)],
)
async def update_admin_station(
    station_id: str, payload: StationMetadataPayload, request: Request
):
    station = _store(request).update_station_metadata(station_id, payload)
    if station is None:
        raise HTTPException(status_code=404, detail="station_not_found")
    await _emit(request, "station.updated", "stations", station_id)
    return station


@router.put(
    "/api/admin/stations/{station_id}",
    dependencies=[Depends(require_admin)],
)
async def replace_admin_station(
    station_id: str, payload: StationPayload, request: Request
):
    try:
        station = _store(request).update_station(station_id, payload)
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
    if station is None:
        raise HTTPException(status_code=404, detail="station_not_found")
    await _emit(request, "station.updated", "stations", station_id)
    return station


@router.get("/api/stations/transfers")
def list_station_transfers(request: Request):
    stations = _store(request).list_stations()
    return {"items": [station for station in stations if station["is_transfer"]]}


@router.get("/api/fares")
def list_cairo_fares(
    request: Request,
    mode: Annotated[str | None, Query(min_length=1, max_length=80)] = None,
):
    return {"items": _store(request).list_cairo_fares(mode)}


@router.get("/api/fares/calculate")
def calculate_cairo_fare(
    request: Request,
    mode: Annotated[str, Query(min_length=1, max_length=80)],
    stations: Annotated[int, Query(ge=1)],
):
    fare = _store(request).calculate_cairo_fare(mode, stations)
    if fare is None:
        raise HTTPException(status_code=404, detail="fare_not_found")
    return {
        "mode": fare["mode"],
        "stations": stations,
        "price_egp": fare["price_egp"],
        "fare": fare,
    }


@router.get("/api/schedules")
def list_cairo_schedules(
    request: Request,
    mode: Annotated[str | None, Query(min_length=1, max_length=80)] = None,
    line: Annotated[str | None, Query(min_length=1, max_length=120)] = None,
):
    return {"items": _store(request).list_cairo_schedules(mode, line)}


@router.get("/api/trains")
def list_train_routes(request: Request):
    return {"items": _store(request).list_train_routes()}


@router.post(
    "/api/admin/trains",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def create_admin_train_route(payload: TrainRoutePayload, request: Request):
    route, created = _store(request).create_train_route(payload)
    if created:
        await _emit(request, "train_route.created", "train_routes", route["id"])
    return JSONResponse(
        status_code=201 if created else 200,
        content=route,
    )


def _admin_crud(
    path: str,
    resource: Literal["schedules", "fare_prices", "emission_factors"],
    payload_type: type[BaseModel],
    event_name: str,
    register_create: bool = True,
    register_item_get: bool = True,
    register_update: bool = True,
    register_delete: bool = True,
):
    def list_items(request: Request):
        return {"items": _store(request).list_records(resource)}

    async def create_item(payload: payload_type, request: Request):
        record = _store(request).create_record(resource, payload)
        await _emit(request, f"{event_name}.created", resource, record["id"])
        return record

    def get_item(record_id: str, request: Request):
        return _raise_if_not_found(_store(request).get_record(resource, record_id), resource)

    async def update_item(record_id: str, payload: payload_type, request: Request):
        record = _store(request).update_record(resource, record_id, payload)
        _raise_if_not_found(record, resource)
        await _emit(request, f"{event_name}.updated", resource, record_id)
        return record

    async def delete_item(record_id: str, request: Request):
        if not _store(request).delete_record(resource, record_id):
            raise HTTPException(status_code=404, detail=f"{resource}_not_found")
        await _emit(request, f"{event_name}.deleted", resource, record_id)

    # With postponed annotations, a function-local payload_type would otherwise
    # be treated as an unresolved query parameter by FastAPI.
    create_item.__annotations__["payload"] = payload_type
    update_item.__annotations__["payload"] = payload_type
    router.add_api_route(
        path, list_items, methods=["GET"], dependencies=[Depends(require_admin)],
        name=f"list_{resource}",
    )
    if register_create:
        router.add_api_route(
            path, create_item, methods=["POST"], status_code=201,
            dependencies=[Depends(require_admin)], name=f"create_{resource}",
        )
    if register_item_get:
        router.add_api_route(
            f"{path}/{{record_id}}", get_item, methods=["GET"],
            dependencies=[Depends(require_admin)], name=f"get_{resource}",
        )
    if register_update:
        router.add_api_route(
            f"{path}/{{record_id}}", update_item, methods=["PUT"],
            dependencies=[Depends(require_admin)], name=f"update_{resource}",
        )
    if register_delete:
        router.add_api_route(
            f"{path}/{{record_id}}", delete_item, methods=["DELETE"],
            status_code=204, dependencies=[Depends(require_admin)],
            name=f"delete_{resource}",
        )


@router.post(
    "/api/admin/fares",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def create_admin_fare(
    payload: FarePayload | CairoFarePayload, request: Request
):
    if isinstance(payload, FarePayload):
        record = _store(request).create_record("fare_prices", payload)
        await _emit(request, "fare.created", "fare_prices", record["id"])
        return JSONResponse(status_code=201, content=record)
    record, created = _store(request).create_cairo_fare(payload)
    if created:
        await _emit(request, "fare.created", "cairo_fares", record["id"])
    return JSONResponse(status_code=201 if created else 200, content=record)


@router.post(
    "/api/admin/schedules",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def create_admin_schedule(
    payload: SchedulePayload | CairoSchedulePayload, request: Request
):
    if isinstance(payload, SchedulePayload):
        record = _store(request).create_record("schedules", payload)
        await _emit(request, "schedule.created", "schedules", record["id"])
        return JSONResponse(status_code=201, content=record)
    record, created = _store(request).create_cairo_schedule(payload)
    if created:
        await _emit(request, "schedule.created", "cairo_schedules", record["id"])
    return JSONResponse(status_code=201 if created else 200, content=record)


@router.get(
    "/api/admin/fares/{record_id}",
    dependencies=[Depends(require_admin)],
)
def get_admin_fare(record_id: str, request: Request):
    store = _store(request)
    record = store.get_cairo_fare(record_id) or store.get_record(
        "fare_prices", record_id
    )
    return _raise_if_not_found(record, "fare")


@router.put(
    "/api/admin/fares/{record_id}",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def update_admin_fare(
    record_id: str, payload: FarePayload | CairoFarePayload, request: Request
):
    store = _store(request)
    try:
        if store.get_cairo_fare(record_id) is not None:
            if not isinstance(payload, CairoFarePayload):
                raise HTTPException(
                    status_code=422, detail="A fare-band payload is required."
                )
            record = store.update_cairo_fare(record_id, payload)
            resource = "cairo_fares"
        else:
            if not isinstance(payload, FarePayload):
                raise HTTPException(
                    status_code=422, detail="A route-fare payload is required."
                )
            record = store.update_record("fare_prices", record_id, payload)
            resource = "fare_prices"
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
    _raise_if_not_found(record, "fare")
    await _emit(request, "fare.updated", resource, record_id)
    return record


@router.delete(
    "/api/admin/fares/{record_id}",
    status_code=204,
    dependencies=[Depends(require_admin)],
)
async def delete_admin_fare(record_id: str, request: Request):
    store = _store(request)
    if store.delete_cairo_fare(record_id):
        resource = "cairo_fares"
    elif store.delete_record("fare_prices", record_id):
        resource = "fare_prices"
    else:
        raise HTTPException(status_code=404, detail="fare_not_found")
    await _emit(request, "fare.deleted", resource, record_id)
    return Response(status_code=204)


@router.get(
    "/api/admin/schedules/{record_id}",
    dependencies=[Depends(require_admin)],
)
def get_admin_schedule(record_id: str, request: Request):
    store = _store(request)
    record = store.get_cairo_schedule(record_id) or store.get_record(
        "schedules", record_id
    )
    return _raise_if_not_found(record, "schedule")


@router.put(
    "/api/admin/schedules/{record_id}",
    dependencies=[Depends(require_admin)],
    response_model=None,
)
async def update_admin_schedule(
    record_id: str,
    payload: SchedulePayload | CairoSchedulePayload,
    request: Request,
):
    store = _store(request)
    try:
        if store.get_cairo_schedule(record_id) is not None:
            if not isinstance(payload, CairoSchedulePayload):
                raise HTTPException(
                    status_code=422, detail="An operating-schedule payload is required."
                )
            record = store.update_cairo_schedule(record_id, payload)
            resource = "cairo_schedules"
        else:
            if not isinstance(payload, SchedulePayload):
                raise HTTPException(
                    status_code=422, detail="A trip-schedule payload is required."
                )
            record = store.update_record("schedules", record_id, payload)
            resource = "schedules"
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
    _raise_if_not_found(record, "schedule")
    await _emit(request, "schedule.updated", resource, record_id)
    return record


@router.delete(
    "/api/admin/schedules/{record_id}",
    status_code=204,
    dependencies=[Depends(require_admin)],
)
async def delete_admin_schedule(record_id: str, request: Request):
    store = _store(request)
    if store.delete_cairo_schedule(record_id):
        resource = "cairo_schedules"
    elif store.delete_record("schedules", record_id):
        resource = "schedules"
    else:
        raise HTTPException(status_code=404, detail="schedule_not_found")
    await _emit(request, "schedule.deleted", resource, record_id)
    return Response(status_code=204)


_admin_crud(
    "/api/admin/schedules", "schedules", SchedulePayload, "schedule",
    register_create=False,
    register_item_get=False,
    register_update=False,
    register_delete=False,
)
_admin_crud(
    "/api/admin/fares", "fare_prices", FarePayload, "fare",
    register_create=False,
    register_item_get=False,
    register_update=False,
    register_delete=False,
)
_admin_crud(
    "/api/admin/emission-factors",
    "emission_factors",
    EmissionFactorPayload,
    "emission_factor",
)


@router.get("/api/admin/events", dependencies=[Depends(require_admin)])
def get_admin_events(
    request: Request,
    limit: Annotated[int, Query(ge=1, le=500)] = 100,
    after_id: Annotated[int, Query(ge=0)] = 0,
):
    return {"events": _store(request).list_events(limit, after_id)}


@router.websocket("/api/admin/events/ws")
async def admin_events_websocket(websocket: WebSocket):
    configured = os.environ.get("TRANSITSYNC_ADMIN_TOKEN")
    authorization = websocket.headers.get("authorization", "")
    supplied = authorization[7:] if authorization.startswith("Bearer ") else ""
    protocols = websocket.scope.get("subprotocols", [])
    selected_protocol = None
    if len(protocols) == 2 and protocols[0] == "transitsync-admin":
        protocol_token = protocols[1]
        if not supplied:
            supplied = protocol_token
        if configured and hmac.compare_digest(
            configured.encode("utf-8"), protocol_token.encode("utf-8")
        ):
            selected_protocol = "transitsync-admin"
    if (
        not configured
        or not supplied
        or not hmac.compare_digest(configured.encode("utf-8"), supplied.encode("utf-8"))
    ):
        await websocket.close(code=4401)
        return
    await websocket.accept(subprotocol=selected_protocol)
    hub: AdminEventHub = websocket.app.state.admin_event_hub
    queue = hub.subscribe()
    try:
        while True:
            event = await queue.get()
            await websocket.send_json(event)
    except WebSocketDisconnect:
        pass
    finally:
        hub.unsubscribe(queue)


@router.websocket("/api/schedules/events/ws")
async def passenger_schedule_events_websocket(websocket: WebSocket):
    await websocket.accept()
    hub: AdminEventHub = websocket.app.state.admin_event_hub
    queue = hub.subscribe()
    try:
        while True:
            receive_task = asyncio.create_task(websocket.receive())
            event_task = asyncio.create_task(queue.get())
            done, pending = await asyncio.wait(
                (receive_task, event_task),
                return_when=asyncio.FIRST_COMPLETED,
            )
            for task in pending:
                task.cancel()
            if pending:
                await asyncio.gather(*pending, return_exceptions=True)
            if receive_task in done:
                message = receive_task.result()
                if message["type"] == "websocket.disconnect":
                    break
            if event_task in done and event_task.result()["resource"] == "schedules":
                await websocket.send_json({"type": "schedule_changed"})
    except WebSocketDisconnect:
        pass
    finally:
        hub.unsubscribe(queue)
