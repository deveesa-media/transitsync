"""Egyptian National Railways (ENR) data provider."""

from __future__ import annotations

import json
import logging
from collections import defaultdict
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional

import pandas as pd

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.data_pipeline.providers.base import ModeDataset, TransitDataProvider
from transitsync.models.transit_models import (
    DataSource,
    OperationalStatus,
    Route,
    Schedule,
    Station,
    TransportMode,
    VerificationLevel,
)
from transitsync.utils.geo_utils import validate_coordinates
from transitsync.utils.time_utils import time_to_seconds

logger = logging.getLogger(__name__)


class ENRProvider(TransitDataProvider):
    """
    Loads verified Egyptian National Railways (ENR) stations, routes, and
    published intercity/regional train schedules from ``data/rail/``.
    """

    def __init__(self, rail_dir: str | Path) -> None:
        self.rail_dir = Path(rail_dir)

    @property
    def mode(self) -> str:
        return TransportMode.RAIL.value

    def _load_sources(self) -> List[DataSource]:
        sources_path = self.rail_dir / "sources.json"
        if not sources_path.exists():
            return []
        raw = json.loads(sources_path.read_text(encoding="utf-8"))
        out: List[DataSource] = []
        for item in raw.get("sources", []):
            out.append(
                DataSource(
                    source_id=item["source_id"],
                    name=item["name"],
                    publisher=item["publisher"],
                    url=item["url"],
                    retrieval_date=item["retrieval_date"],
                    license=item["license"],
                    verification_level=VerificationLevel(item["verification_level"]),
                    is_estimated=bool(item.get("is_estimated", False)),
                    is_synthetic=bool(item.get("is_synthetic", False)),
                    notes=item.get("notes", ""),
                )
            )
        return out

    def load(self, service_date: str) -> ModeDataset:
        data_sources = self._load_sources()
        default_source_id = data_sources[0].source_id if data_sources else "enr_published"
        schedule_source_obj = next(
            (ds for ds in data_sources if "timetable" in ds.source_id),
            data_sources[0] if data_sources else None,
        )
        schedule_is_synthetic = bool(schedule_source_obj.is_synthetic) if schedule_source_obj else False

        stations_path = self.rail_dir / "stations.csv"
        routes_path = self.rail_dir / "routes.csv"
        schedules_path = self.rail_dir / "schedules.csv"
        if not stations_path.exists() or not routes_path.exists() or not schedules_path.exists():
            logger.warning("Incomplete ENR dataset in %s; returning empty Rail dataset.", self.rail_dir)
            return ModeDataset(mode=self.mode, data_sources=data_sources)

        target_dt = datetime.strptime(service_date.strip(), "%Y-%m-%d").date()
        weekday_idx = target_dt.weekday()  # Mon=0 .. Sun=6

        stations: Dict[str, Station] = {}
        stations_df = pd.read_csv(stations_path, dtype=str, keep_default_na=False)
        for row in stations_df.itertuples(index=False):
            stop_id = row.stop_id.strip()
            name = (row.stop_name or stop_id).strip()
            if not stop_id or not name:
                continue
            try:
                lat, lon = validate_coordinates(row.stop_lat, row.stop_lon)
            except ValueError:
                logger.warning("Skipping ENR station %s due to invalid coordinates", stop_id)
                continue
            status = OperationalStatus(
                (getattr(row, "operational_status", "") or "operational").strip().lower()
            )
            stations[stop_id] = Station(
                stop_id=stop_id,
                name=name,
                name_ar=(getattr(row, "stop_name_ar", "") or "").strip(),
                mode=self.mode,
                lat=lat,
                lon=lon,
                zone_id=(getattr(row, "governorate", "") or "").strip(),
                operational_status=status,
                data_source_id=(getattr(row, "data_source_id", "") or default_source_id).strip(),
                metadata={
                    "osm_id": getattr(row, "osm_id", "") or None,
                    "station_type": getattr(row, "station_type", "") or "mainline",
                },
            )

        routes: Dict[str, Route] = {}
        routes_df = pd.read_csv(routes_path, dtype=str, keep_default_na=False)
        for row in routes_df.itertuples(index=False):
            route_id = row.route_id.strip()
            status = OperationalStatus(
                (getattr(row, "operational_status", "") or "operational").strip().lower()
            )
            routes[route_id] = Route(
                route_id=route_id,
                short_name=(row.route_short_name or route_id).strip(),
                long_name=(row.route_long_name or route_id).strip(),
                mode=self.mode,
                route_type=2,
                agency_id="ENR",
                desc=(getattr(row, "route_desc", "") or "").strip(),
                operational_status=status,
                data_source_id=(getattr(row, "data_source_id", "") or default_source_id).strip(),
            )

        sched_df = pd.read_csv(schedules_path, dtype=str, keep_default_na=False)
        sched_df["stop_sequence"] = pd.to_numeric(sched_df["stop_sequence"], errors="coerce")
        sched_df = sched_df.dropna(subset=["stop_sequence"]).sort_values(
            ["trip_id", "stop_sequence"]
        )

        connections: List[Connection] = []
        for trip_id, group in sched_df.groupby("trip_id", sort=False):
            first_row = group.iloc[0]
            route_id = first_row["route_id"].strip()
            route_obj = routes.get(route_id)
            if route_obj is None or not route_obj.operational_status.is_routable:
                continue

            days_mask = (first_row.get("service_days") or "1111111").strip()
            if len(days_mask) == 7 and days_mask[weekday_idx] != "1":
                continue

            headsign = (first_row.get("headsign") or "").strip() or None
            train_class = (first_row.get("train_class") or "").strip()
            train_num = (first_row.get("train_number") or "").strip()
            service_label = f"ENR {train_num} ({train_class})".strip() if train_num else train_class or None

            stop_calls = []
            for row in group.itertuples(index=False):
                sid = row.stop_id.strip()
                st = stations.get(sid)
                if st is None or not st.operational_status.is_routable:
                    continue
                try:
                    arr_sec = time_to_seconds(row.arrival_time)
                    dep_sec = time_to_seconds(row.departure_time)
                except ValueError:
                    logger.warning("Skipping invalid ENR stop_time in trip %s (%s)", trip_id, sid)
                    continue
                is_est = str(getattr(row, "is_estimated", "0")).strip().lower() in ("1", "true", "yes")
                stop_calls.append((sid, arr_sec, dep_sec, int(row.stop_sequence), is_est))

            if len(stop_calls) < 2:
                continue

            for idx in range(len(stop_calls) - 1):
                dep_stop, _, dep_t, dep_seq, dep_est = stop_calls[idx]
                arr_stop, arr_t, _, arr_seq, arr_est = stop_calls[idx + 1]
                if arr_t < dep_t:
                    logger.warning(
                        "Skipping invalid ENR timetable chronology in %s: %s (%s) -> %s (%s)",
                        trip_id,
                        dep_stop,
                        dep_t,
                        arr_stop,
                        arr_t,
                    )
                    continue
                connections.append(
                    Connection(
                        dep_stop=dep_stop,
                        arr_stop=arr_stop,
                        dep_time=dep_t,
                        arr_time=arr_t,
                        trip_id=str(trip_id),
                        route_id=route_id,
                        mode=self.mode,
                        base_trip_id=str(trip_id),
                        dep_seq=dep_seq,
                        arr_seq=arr_seq,
                        headsign=headsign,
                        schedule_source=(
                            "published_timetable_with_estimated_stop"
                            if (dep_est or arr_est)
                            else "published_timetable"
                        ),
                        data_source_id=route_obj.data_source_id or default_source_id,
                        is_estimated=bool(dep_est or arr_est),
                        is_synthetic=schedule_is_synthetic,
                        operational_status=OperationalStatus.OPERATIONAL.value,
                        service_label=service_label,
                    )
                )

        connections.sort(key=lambda c: (c.dep_time, c.arr_time, c.trip_id))
        schedule = Schedule(
            schedule_id=f"enr:{service_date}",
            mode=self.mode,
            service_date=service_date,
            is_estimated=False,
            is_synthetic=schedule_is_synthetic,
            schedule_source="published_timetable",
            notes="Published ENR mainline departures on core corridors; not an exhaustive national GTFS feed.",
        )

        return ModeDataset(
            mode=self.mode,
            data_sources=data_sources,
            stations=stations,
            routes=routes,
            connections=connections,
            schedule=schedule,
        )
