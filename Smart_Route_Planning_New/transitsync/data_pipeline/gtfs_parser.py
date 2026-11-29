"""GTFS dataset parser with calendar validation and frequency trip expansion."""

from __future__ import annotations

import json
import logging
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import pandas as pd

from transitsync.data_pipeline.schedule_manager import CalendarSummary, ScheduleManager, ServiceDateError
from transitsync.utils.time_utils import time_to_seconds

logger = logging.getLogger(__name__)


@dataclass
class Connection:
    """Single scheduled transit leg between two consecutive stops of a trip."""

    dep_stop: str
    arr_stop: str
    dep_time: int
    arr_time: int
    trip_id: str
    route_id: str
    mode: str
    base_trip_id: Optional[str] = None
    headway_secs: Optional[int] = None
    dep_seq: Optional[int] = None
    arr_seq: Optional[int] = None
    headsign: Optional[str] = None
    schedule_source: str = "scheduled"
    data_source_id: Optional[str] = None
    is_estimated: bool = False
    is_synthetic: bool = False
    operational_status: str = "operational"
    service_label: Optional[str] = None

    def __post_init__(self) -> None:
        self.dep_stop = str(self.dep_stop)
        self.arr_stop = str(self.arr_stop)
        self.dep_time = int(self.dep_time)
        self.arr_time = int(self.arr_time)
        self.trip_id = str(self.trip_id)
        self.route_id = str(self.route_id)
        if self.base_trip_id is None:
            self.base_trip_id = self.trip_id


class GTFSParser:
    """
    Loads and validates a GTFS feed, resolves operating services for a target
    date, and builds chronologically sorted ``Connection`` objects.
    """

    REQUIRED_FILES = [
        "routes.txt",
        "stops.txt",
        "trips.txt",
        "stop_times.txt",
        "calendar.txt",
    ]

    MODE_MAP = {
        0: "Tram",
        1: "Metro",
        2: "Rail",
        3: "Bus",
        4: "Ferry",
        5: "Cable Tram",
        6: "Aerial Lift",
        7: "Funicular",
        11: "Trolleybus",
        12: "Monorail",
    }

    def __init__(
        self,
        gtfs_dir: str | Path,
        service_date: Optional[str] = None,
        expand_frequencies: bool = True,
    ) -> None:
        self.gtfs_dir = Path(gtfs_dir)
        self.expand_frequencies = expand_frequencies

        self.stops: Dict[str, dict] = {}
        self.routes: Dict[str, dict] = {}
        self.trips: Dict[str, dict] = {}
        self.connections: List[Connection] = []
        self.station_to_stop_ids: Dict[str, List[str]] = {}
        self.fare_attributes: Dict[str, dict] = {}
        self.fare_rules: Dict[Tuple[str, str], str] = {}
        self._source_meta = self._load_source_meta()

        self.schedule_manager: Optional[ScheduleManager] = None
        self.calendar_summary: Optional[CalendarSummary] = None
        self.active_services: List[str] = []
        self.is_historical_default: bool = False

        if service_date is None:
            self._check_files()
            self.schedule_manager = ScheduleManager(self.gtfs_dir)
            self.calendar_summary = self.schedule_manager.summary
            self.service_date = self.schedule_manager.get_default_historical_date()
            self.is_historical_default = True
        else:
            self.service_date = service_date

    def _load_source_meta(self) -> Dict[str, object]:
        sources_path = self.gtfs_dir / "sources.json"
        if sources_path.exists():
            raw = json.loads(sources_path.read_text(encoding="utf-8"))
            sources = raw.get("sources", [])
            if sources:
                return sources[0]
        return {}

    def _check_files(self) -> None:
        """Verify that required GTFS files exist."""
        for filename in self.REQUIRED_FILES:
            file_path = self.gtfs_dir / filename
            if not file_path.exists():
                raise FileNotFoundError(f"Required GTFS file not found: {file_path}")

    def _ensure_schedule_manager(self) -> ScheduleManager:
        if self.schedule_manager is None:
            self.schedule_manager = ScheduleManager(self.gtfs_dir)
            self.calendar_summary = self.schedule_manager.summary
        return self.schedule_manager

    def _get_active_services(self) -> List[str]:
        """Return active ``service_id``s for ``self.service_date``."""
        manager = self._ensure_schedule_manager()
        return manager.get_active_services(self.service_date, validate_range=True)

    def _load_fares(self) -> None:
        """Load optional GTFS fare_attributes.txt and fare_rules.txt."""
        self.fare_attributes = {}
        self.fare_rules = {}

        attr_path = self.gtfs_dir / "fare_attributes.txt"
        rules_path = self.gtfs_dir / "fare_rules.txt"
        if attr_path.exists():
            attr_df = pd.read_csv(attr_path, dtype=str, keep_default_na=False)
            for row in attr_df.itertuples(index=False):
                self.fare_attributes[row.fare_id] = {
                    "fare_id": row.fare_id,
                    "price": float(row.price) if row.price else None,
                    "currency": getattr(row, "currency_type", "") or "EGP",
                }
        if rules_path.exists():
            rules_df = pd.read_csv(rules_path, dtype=str, keep_default_na=False)
            if {"fare_id", "origin_id", "destination_id"}.issubset(rules_df.columns):
                for row in rules_df.itertuples(index=False):
                    if row.origin_id and row.destination_id:
                        self.fare_rules[(row.origin_id, row.destination_id)] = row.fare_id

    def get_fare(self, origin_stop_id: str, destination_stop_id: str) -> Optional[dict]:
        """Look up fare info by zone_id (or stop_id fallback) if available in GTFS."""
        if not self.fare_rules or not self.fare_attributes:
            return None
        orig_zone = self.stops.get(origin_stop_id, {}).get("zone_id") or origin_stop_id
        dest_zone = self.stops.get(destination_stop_id, {}).get("zone_id") or destination_stop_id
        fare_id = self.fare_rules.get((orig_zone, dest_zone)) or self.fare_rules.get(
            (origin_stop_id, destination_stop_id)
        )
        if not fare_id:
            return None
        return self.fare_attributes.get(fare_id)

    def resolve_stop_ids_by_name(self, station_name: str) -> List[str]:
        """Resolve a station name (case-insensitive) to all matching GTFS stop_ids."""
        if not isinstance(station_name, str) or not station_name.strip():
            return []
        key = station_name.strip().lower()
        if key in self.station_to_stop_ids:
            return list(self.station_to_stop_ids[key])

        # Fallback: substring match only when unambiguous
        partial_matches = [
            ids for name, ids in self.station_to_stop_ids.items() if key in name
        ]
        if len(partial_matches) == 1:
            return list(partial_matches[0])
        return []

    def parse(self) -> Tuple[List[Connection], Dict[str, dict]]:
        """
        Load GTFS data and generate sorted ``Connection``s for ``self.service_date``.
        """
        self.stops = {}
        self.routes = {}
        self.trips = {}
        self.connections = []
        self.station_to_stop_ids = {}

        self._check_files()
        schedule_mgr = self._ensure_schedule_manager()

        logger.info("Loading GTFS files from %s for %s", self.gtfs_dir, self.service_date)

        # 1. Load Routes
        routes_df = pd.read_csv(
            self.gtfs_dir / "routes.txt", dtype=str, keep_default_na=False
        )
        route_mode: Dict[str, str] = {}
        for row in routes_df.itertuples(index=False):
            route_type = int(row.route_type)
            mode = self.MODE_MAP.get(route_type, "Unknown")
            route_mode[row.route_id] = mode
            self.routes[row.route_id] = {
                "route_id": row.route_id,
                "short_name": getattr(row, "route_short_name", "") or row.route_id,
                "long_name": getattr(row, "route_long_name", "") or row.route_id,
                "desc": getattr(row, "route_desc", "") or "",
                "route_type": route_type,
                "mode": mode,
            }

        # 2. Load Stops
        stops_df = pd.read_csv(
            self.gtfs_dir / "stops.txt", dtype=str, keep_default_na=False
        )
        station_map: Dict[str, List[str]] = defaultdict(list)
        for row in stops_df.itertuples(index=False):
            lat = float(row.stop_lat) if row.stop_lat else None
            lon = float(row.stop_lon) if row.stop_lon else None
            name = (row.stop_name or row.stop_id).strip()
            zone_id = getattr(row, "zone_id", "") or ""
            parent_station = getattr(row, "parent_station", "") or ""

            self.stops[row.stop_id] = {
                "name": name,
                "lat": lat,
                "lon": lon,
                "zone_id": zone_id,
                "parent_station": parent_station,
            }
            station_map[name.lower()].append(row.stop_id)
        self.station_to_stop_ids = dict(station_map)

        # 3. Load Trips and filter by active services
        trips_df = pd.read_csv(
            self.gtfs_dir / "trips.txt", dtype=str, keep_default_na=False
        )
        self.active_services = self._get_active_services()
        active_trips_df = trips_df[trips_df["service_id"].isin(self.active_services)]

        trip_route: Dict[str, str] = {}
        for row in active_trips_df.itertuples(index=False):
            trip_route[row.trip_id] = row.route_id
            self.trips[row.trip_id] = {
                "trip_id": row.trip_id,
                "route_id": row.route_id,
                "service_id": row.service_id,
                "headsign": getattr(row, "trip_headsign", "") or "",
                "direction_id": getattr(row, "direction_id", "") or "",
            }

        # 4. Load Stop Times for active trips
        stop_times_df = pd.read_csv(
            self.gtfs_dir / "stop_times.txt", dtype=str, keep_default_na=False
        )
        stop_times_df = stop_times_df[stop_times_df["trip_id"].isin(trip_route)].copy()
        stop_times_df["stop_sequence"] = pd.to_numeric(
            stop_times_df["stop_sequence"], errors="raise"
        )
        stop_times_df = stop_times_df.sort_values(["trip_id", "stop_sequence"])

        # 5. Build Connections (expanding frequencies.txt when present)
        for trip_id, trip_stops in stop_times_df.groupby("trip_id", sort=False):
            route_id = trip_route.get(trip_id)
            if route_id is None:
                continue

            mode = route_mode.get(route_id, "Unknown")
            headsign = self.trips.get(trip_id, {}).get("headsign") or None

            template_rows: List[Tuple[str, int, int, int]] = []
            for row in trip_stops.itertuples(index=False):
                try:
                    arr_sec = time_to_seconds(row.arrival_time)
                    dep_sec = time_to_seconds(row.departure_time)
                except ValueError:
                    logger.warning("Skipping invalid stop_time in trip %s", trip_id)
                    continue
                template_rows.append(
                    (row.stop_id, arr_sec, dep_sec, int(row.stop_sequence))
                )

            if len(template_rows) < 2:
                continue

            freq_departures = (
                schedule_mgr.get_frequency_departures(trip_id)
                if self.expand_frequencies
                else []
            )

            if freq_departures:
                # Anchor frequency start_time to first stop's arrival/departure
                anchor_sec = template_rows[0][1]
                for freq_start_sec, headway_sec in freq_departures:
                    offset = freq_start_sec - anchor_sec
                    instance_trip_id = schedule_mgr.format_instance_trip_id(
                        trip_id, freq_start_sec
                    )
                    self._append_trip_connections(
                        template_rows=template_rows,
                        offset=offset,
                        instance_trip_id=instance_trip_id,
                        base_trip_id=trip_id,
                        route_id=route_id,
                        mode=mode,
                        headway_secs=headway_sec,
                        headsign=headsign,
                        schedule_source="static_gtfs_frequency",
                    )
            else:
                self._append_trip_connections(
                    template_rows=template_rows,
                    offset=0,
                    instance_trip_id=trip_id,
                    base_trip_id=trip_id,
                    route_id=route_id,
                    mode=mode,
                    headway_secs=None,
                    headsign=headsign,
                    schedule_source="static_gtfs_timetable",
                )

        # 6. Load optional fares
        self._load_fares()

        # 7. Sort connections chronologically by departure time
        self.connections.sort(key=lambda c: (c.dep_time, c.arr_time, c.trip_id))

        logger.info(
            "GTFS processing completed: %d stops, %d connections",
            len(self.stops),
            len(self.connections),
        )
        return self.connections, self.stops

    def _append_trip_connections(
        self,
        template_rows: List[Tuple[str, int, int, int]],
        offset: int,
        instance_trip_id: str,
        base_trip_id: str,
        route_id: str,
        mode: str,
        headway_secs: Optional[int],
        headsign: Optional[str],
        schedule_source: str,
    ) -> None:
        for i in range(len(template_rows) - 1):
            dep_stop, _, raw_dep, dep_seq = template_rows[i]
            arr_stop, raw_arr, _, arr_seq = template_rows[i + 1]
            dep_time = raw_dep + offset
            arr_time = raw_arr + offset
            if arr_time < dep_time:
                logger.warning(
                    "Skipping invalid time order in trip %s (%s -> %s)",
                    instance_trip_id,
                    dep_stop,
                    arr_stop,
                )
                continue

            self.connections.append(
                Connection(
                    dep_stop=dep_stop,
                    arr_stop=arr_stop,
                    dep_time=dep_time,
                    arr_time=arr_time,
                    trip_id=instance_trip_id,
                    route_id=route_id,
                    mode=mode,
                    base_trip_id=base_trip_id,
                    headway_secs=headway_secs,
                    dep_seq=dep_seq,
                    arr_seq=arr_seq,
                    headsign=headsign,
                    schedule_source=schedule_source,
                    data_source_id=self._source_meta.get("source_id"),
                    is_estimated=bool(self._source_meta.get("is_estimated", False)),
                    is_synthetic=bool(self._source_meta.get("is_synthetic", False)),
                )
            )
