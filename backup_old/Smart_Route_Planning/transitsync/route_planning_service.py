"""High-level facade for TransitSync's Smart Route Planning module."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple, Union

from transitsync.data_pipeline.gtfs_parser import Connection, GTFSParser
from transitsync.data_pipeline.schedule_manager import CalendarSummary, ScheduleManager, ServiceDateError
from transitsync.routing_engine.alternative_routes import JourneyEvaluator
from transitsync.routing_engine.schedule_router import CSARouter
from transitsync.routing_engine.transfer_manager import TransferManager
from transitsync.utils.geo_utils import (
    DEFAULT_WALKING_SPEED_MPS,
    estimate_walking_seconds,
    find_nearby_stops,
)
from transitsync.utils.time_utils import time_to_seconds


class LocationNotFoundError(LookupError):
    """Raised when a requested stop ID, station name, or coordinate has no nearby stops."""


@dataclass
class ServiceDayContext:
    """Cached GTFS schedule and routing graph for a specific operating date."""

    service_date: str
    is_historical_default: bool
    parser: GTFSParser
    connections: List[Connection]
    stops: Dict[str, dict]
    transfer_manager: TransferManager
    router: CSARouter
    evaluator: JourneyEvaluator


class RoutePlanningService:
    """
    Unified entry point connecting GTFS parsing, transfer networks, CSA routing,
    multi-criteria optimization, and backend/external module integrations.
    """

    def __init__(
        self,
        gtfs_dir: str | Path,
        default_min_transfer_sec: int = 180,
        max_transfer_walk_m: float = 650.0,
        walking_speed_mps: float = DEFAULT_WALKING_SPEED_MPS,
    ) -> None:
        self.gtfs_dir = Path(gtfs_dir)
        self.default_min_transfer_sec = int(default_min_transfer_sec)
        self.max_transfer_walk_m = float(max_transfer_walk_m)
        self.walking_speed_mps = float(walking_speed_mps)

        self._schedule_manager = ScheduleManager(self.gtfs_dir)
        self._cache: Dict[str, ServiceDayContext] = {}

    @property
    def calendar_summary(self) -> CalendarSummary:
        return self._schedule_manager.summary

    def get_default_service_date(self) -> str:
        return self._schedule_manager.get_default_historical_date()

    def get_context(self, service_date: Optional[str] = None) -> ServiceDayContext:
        """
        Return (and cache) parsed connections and router for ``service_date``.

        When ``service_date`` is omitted, loads the dataset's historical default
        date and flags ``is_historical_default=True``.
        """
        is_default = service_date is None
        resolved_date = (
            self.get_default_service_date() if is_default else service_date.strip()
        )

        # Always validate requested date explicitly before cache lookup
        self._schedule_manager.get_active_services(resolved_date, validate_range=True)

        if resolved_date not in self._cache:
            parser = GTFSParser(self.gtfs_dir, service_date=resolved_date)
            connections, stops = parser.parse()
            transfer_mgr = TransferManager(
                stops=stops,
                gtfs_dir=self.gtfs_dir,
                min_platform_transfer_sec=self.default_min_transfer_sec,
                max_walk_distance_m=self.max_transfer_walk_m,
                walking_speed_mps=self.walking_speed_mps,
                enable_inter_station_walks=True,
            )
            router = CSARouter(
                connections=connections,
                stops=stops,
                transfer_manager=transfer_mgr,
                min_transfer_time=self.default_min_transfer_sec,
            )
            evaluator = JourneyEvaluator(
                router=router,
                routes=parser.routes,
                fare_lookup=parser.get_fare,
            )
            self._cache[resolved_date] = ServiceDayContext(
                service_date=resolved_date,
                is_historical_default=is_default,
                parser=parser,
                connections=connections,
                stops=stops,
                transfer_manager=transfer_mgr,
                router=router,
                evaluator=evaluator,
            )
        ctx = self._cache[resolved_date]
        # Reflect whether *this* query relied on the omitted-date default
        if is_default != ctx.is_historical_default:
            return ServiceDayContext(
                service_date=ctx.service_date,
                is_historical_default=is_default,
                parser=ctx.parser,
                connections=ctx.connections,
                stops=ctx.stops,
                transfer_manager=ctx.transfer_manager,
                router=ctx.router,
                evaluator=ctx.evaluator,
            )
        return ctx

    def resolve_endpoint(
        self,
        ctx: ServiceDayContext,
        role: str,
        stop_id: Optional[str] = None,
        station_name: Optional[str] = None,
        lat: Optional[float] = None,
        lon: Optional[float] = None,
        max_walk_distance_m: float = 1200.0,
    ) -> Tuple[Dict[str, Tuple[int, float]], Dict[str, Any]]:
        """
        Resolve a stop ID, station name, or geographic coordinate into candidate
        ``{stop_id: (walk_sec, distance_m)}`` endpoints.
        """
        if stop_id is not None and stop_id.strip():
            sid = stop_id.strip()
            if sid not in ctx.stops:
                raise LocationNotFoundError(f"Unknown {role} stop_id: '{sid}'")
            return {sid: (0, 0.0)}, {
                "input_type": "stop_id",
                "stop_id": sid,
                "name": ctx.stops[sid]["name"],
            }

        if station_name is not None and station_name.strip():
            matched_ids = ctx.parser.resolve_stop_ids_by_name(station_name)
            if not matched_ids:
                raise LocationNotFoundError(f"Unknown {role} station name: '{station_name}'")
            return {sid: (0, 0.0) for sid in matched_ids}, {
                "input_type": "station_name",
                "station_name": ctx.stops[matched_ids[0]]["name"],
                "stop_ids": matched_ids,
            }

        if lat is not None and lon is not None:
            nearby = find_nearby_stops(
                lat=lat,
                lon=lon,
                stops=ctx.stops,
                max_distance_m=max_walk_distance_m,
                max_results=5,
            )
            if not nearby:
                raise LocationNotFoundError(
                    f"No transit stops found within {max_walk_distance_m}m of {role} coordinates ({lat}, {lon})."
                )
            endpoint_map: Dict[str, Tuple[int, float]] = {}
            for sid, dist_m in nearby:
                walk_sec = estimate_walking_seconds(
                    dist_m, walking_speed_mps=self.walking_speed_mps, min_seconds=0
                )
                endpoint_map[sid] = (walk_sec, round(dist_m, 1))
            return endpoint_map, {
                "input_type": "coordinates",
                "lat": float(lat),
                "lon": float(lon),
                "nearest_stop_id": nearby[0][0],
                "nearest_stop_name": ctx.stops[nearby[0][0]]["name"],
                "nearest_distance_m": round(nearby[0][1], 1),
            }

        raise ValueError(
            f"Missing {role} location. Provide {role}_id, {role}_name, or {role}_lat and {role}_lon."
        )

    def search_journeys(
        self,
        departure_time: Union[str, int],
        origin_id: Optional[str] = None,
        destination_id: Optional[str] = None,
        origin_name: Optional[str] = None,
        destination_name: Optional[str] = None,
        origin_lat: Optional[float] = None,
        origin_lon: Optional[float] = None,
        destination_lat: Optional[float] = None,
        destination_lon: Optional[float] = None,
        service_date: Optional[str] = None,
        preference: str = "fastest",
        max_alternatives: int = 3,
        min_transfer_time_sec: Optional[int] = None,
        max_walk_distance_m: float = 1200.0,
        allowed_modes: Optional[Set[str]] = None,
    ) -> Dict[str, Any]:
        """
        Execute an end-to-end journey search returning ranked alternatives and
        schedule provenance metadata.
        """
        start_sec = (
            departure_time
            if isinstance(departure_time, int)
            else time_to_seconds(departure_time)
        )
        ctx = self.get_context(service_date=service_date)

        origin_map, origin_meta = self.resolve_endpoint(
            ctx,
            role="origin",
            stop_id=origin_id,
            station_name=origin_name,
            lat=origin_lat,
            lon=origin_lon,
            max_walk_distance_m=max_walk_distance_m,
        )
        dest_map, dest_meta = self.resolve_endpoint(
            ctx,
            role="destination",
            stop_id=destination_id,
            station_name=destination_name,
            lat=destination_lat,
            lon=destination_lon,
            max_walk_distance_m=max_walk_distance_m,
        )

        # Single-stop exact match fast-path preserves clean 0-minute identity response
        if (
            origin_id
            and destination_id
            and origin_id.strip() == destination_id.strip()
        ):
            alternatives = ctx.evaluator.get_alternatives(
                origin=origin_id.strip(),
                destination=destination_id.strip(),
                start_time_sec=start_sec,
                preference=preference,
                max_alternatives=max_alternatives,
                min_transfer_time_sec=min_transfer_time_sec,
                allowed_modes=allowed_modes,
            )
        else:
            alternatives = ctx.evaluator.get_alternatives(
                origin=origin_map,
                destination=dest_map,
                start_time_sec=start_sec,
                preference=preference,
                max_alternatives=max_alternatives,
                min_transfer_time_sec=min_transfer_time_sec,
                allowed_modes=allowed_modes,
            )

        summary = self.calendar_summary
        schedule_source = (
            "historical_static_gtfs_default"
            if ctx.is_historical_default
            else "static_gtfs_schedule"
        )
        return {
            "alternatives": alternatives,
            "metadata": {
                "service_date": ctx.service_date,
                "is_historical_default": ctx.is_historical_default,
                "is_realtime": False,
                "schedule_source": schedule_source,
                "active_services": ctx.parser.active_services,
                "calendar_coverage": {
                    "start_date": summary.start_date,
                    "end_date": summary.end_date,
                    "feed_version": summary.feed_version,
                    "publisher_name": summary.publisher_name,
                },
                "origin": origin_meta,
                "destination": dest_meta,
                "preference": preference,
            },
        }

    def list_stations(self, service_date: Optional[str] = None) -> List[Dict[str, Any]]:
        """Return unique stations with their platform stop_ids and coordinates."""
        ctx = self.get_context(service_date=service_date)
        stations: List[Dict[str, Any]] = []
        for name_key, stop_ids in sorted(ctx.parser.station_to_stop_ids.items()):
            first = ctx.stops[stop_ids[0]]
            stations.append(
                {
                    "station_name": first["name"],
                    "stop_ids": stop_ids,
                    "lat": first["lat"],
                    "lon": first["lon"],
                }
            )
        return stations
