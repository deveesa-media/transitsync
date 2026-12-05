"""GTFS provider adapter wrapping the preserved Cairo Metro GTFSParser."""

from __future__ import annotations

import json
from datetime import datetime, timedelta
from pathlib import Path
from typing import Dict, Optional

from transitsync.data_pipeline.gtfs_parser import GTFSParser
from transitsync.data_pipeline.providers.base import ModeDataset, TransitDataProvider
from transitsync.data_pipeline.schedule_manager import ScheduleManager, ServiceDateError
from transitsync.models.transit_models import (
    DataSource,
    OperationalStatus,
    Route,
    Schedule,
    Station,
    TransportMode,
    VerificationLevel,
)


class GTFSProvider(TransitDataProvider):
    """
    Wraps the existing ``GTFSParser`` so Cairo Metro (or any standard GTFS feed)
    plugs cleanly into the unified multi-modal catalog without altering the
    original Metro parsing or calendar-validation behavior.
    """

    def __init__(
        self,
        gtfs_dir: str | Path,
        source_id: str = "cairo_metro_gtfs",
        align_out_of_range_dates: bool = True,
    ) -> None:
        self.gtfs_dir = Path(gtfs_dir)
        self.source_id = source_id
        self.align_out_of_range_dates = align_out_of_range_dates
        self._schedule_manager = ScheduleManager(self.gtfs_dir)
        self._parsers_by_date: Dict[str, GTFSParser] = {}

    @property
    def mode(self) -> str:
        return TransportMode.METRO.value

    def _resolve_effective_date(self, requested_date: str) -> tuple[str, bool]:
        """
        Return ``(effective_gtfs_date, is_template_aligned)``.

        When ``requested_date`` lies within the GTFS calendar coverage, returns it
        verbatim. When ``align_out_of_range_dates=True`` and the date falls outside
        the historical Metro feed range, maps the requested weekday (Friday/Saturday
        weekend vs Sun-Thu weekday) onto the latest matching service day in the
        feed and marks the schedule explicitly as historical template alignment.
        """
        try:
            self._schedule_manager.get_active_services(requested_date, validate_range=True)
            return requested_date, False
        except ServiceDateError:
            if not self.align_out_of_range_dates:
                raise

        target_dt = datetime.strptime(requested_date.strip(), "%Y-%m-%d").date()
        target_weekday = target_dt.weekday()
        target_doy = target_dt.timetuple().tm_yday
        end_dt = datetime.strptime(self._schedule_manager.summary.end_date, "%Y-%m-%d").date()
        start_dt = datetime.strptime(self._schedule_manager.summary.start_date, "%Y-%m-%d").date()

        candidates = []
        cursor = end_dt
        while cursor >= start_dt:
            if cursor.weekday() == target_weekday:
                iso = cursor.isoformat()
                if self._schedule_manager.get_active_services(iso, validate_range=False):
                    doy = cursor.timetuple().tm_yday
                    raw_diff = abs(doy - target_doy)
                    cyclic_diff = min(raw_diff, 366 - raw_diff)
                    candidates.append((cyclic_diff, -cursor.toordinal(), iso))
            cursor -= timedelta(days=1)

        if candidates:
            candidates.sort()
            return candidates[0][2], True

        return self._schedule_manager.get_default_historical_date(), True

    def get_parser(self, service_date: str) -> GTFSParser:
        effective_date, _ = self._resolve_effective_date(service_date)
        if effective_date not in self._parsers_by_date:
            parser = GTFSParser(self.gtfs_dir, service_date=effective_date)
            parser.parse()
            self._parsers_by_date[effective_date] = parser
        return self._parsers_by_date[effective_date]

    def _load_source_flags(self) -> Dict[str, object]:
        sources_path = self.gtfs_dir / "sources.json"
        if sources_path.exists():
            raw = json.loads(sources_path.read_text(encoding="utf-8"))
            for item in raw.get("sources", []):
                if item.get("source_id") == self.source_id or len(raw.get("sources", [])) == 1:
                    return item
        return {}

    def load(self, service_date: str) -> ModeDataset:
        effective_date, aligned = self._resolve_effective_date(service_date)
        parser = self.get_parser(service_date)
        summary = self._schedule_manager.summary
        source_meta = self._load_source_flags()
        is_synthetic = bool(source_meta.get("is_synthetic", False))

        data_source = DataSource(
            source_id=str(source_meta.get("source_id") or self.source_id),
            name=str(source_meta.get("name") or "Cairo Metro GTFS Schedule Feed (Lines 1 & 2)"),
            publisher=str(source_meta.get("publisher") or summary.publisher_name or "Transport for Cairo / NAT"),
            url=str(source_meta.get("url") or "https://cairometro.gov.eg/"),
            retrieval_date=str(source_meta.get("retrieval_date") or "2025-10-27"),
            license=str(source_meta.get("license") or "Open Transit Feed (Transport for Cairo)"),
            verification_level=VerificationLevel(
                str(source_meta.get("verification_level") or VerificationLevel.OFFICIAL_GTFS.value)
            ),
            is_estimated=aligned or bool(source_meta.get("is_estimated", False)),
            is_synthetic=is_synthetic,
            notes=(
                f"Historical GTFS calendar {summary.start_date}..{summary.end_date}; "
                + (
                    f"aligned {service_date} weekday pattern to {effective_date}."
                    if aligned
                    else f"exact calendar match for {effective_date}."
                )
            ),
        )

        stations: Dict[str, Station] = {}
        for stop_id, info in parser.stops.items():
            stations[stop_id] = Station(
                stop_id=stop_id,
                name=info["name"],
                mode=self.mode,
                lat=info.get("lat"),
                lon=info.get("lon"),
                zone_id=info.get("zone_id", ""),
                parent_station=info.get("parent_station", ""),
                operational_status=OperationalStatus.OPERATIONAL,
                data_source_id=self.source_id,
            )

        routes: Dict[str, Route] = {}
        for route_id, r_info in parser.routes.items():
            routes[route_id] = Route(
                route_id=route_id,
                short_name=r_info["short_name"],
                long_name=r_info["long_name"],
                mode=r_info["mode"],
                route_type=int(r_info["route_type"]),
                desc=r_info.get("desc", ""),
                operational_status=OperationalStatus.OPERATIONAL,
                data_source_id=self.source_id,
            )

        # Tag connections with provenance without mutating cached parser list
        tagged_connections = []
        for conn in parser.connections:
            conn_copy = type(conn)(
                dep_stop=conn.dep_stop,
                arr_stop=conn.arr_stop,
                dep_time=conn.dep_time,
                arr_time=conn.arr_time,
                trip_id=conn.trip_id,
                route_id=conn.route_id,
                mode=conn.mode,
                base_trip_id=conn.base_trip_id,
                headway_secs=conn.headway_secs,
                dep_seq=conn.dep_seq,
                arr_seq=conn.arr_seq,
                headsign=conn.headsign,
                schedule_source=(
                    f"{conn.schedule_source}_historical_aligned"
                    if aligned
                    else conn.schedule_source
                ),
                data_source_id=data_source.source_id,
                is_estimated=aligned,
                is_synthetic=is_synthetic,
                operational_status=OperationalStatus.OPERATIONAL.value,
            )
            tagged_connections.append(conn_copy)

        schedule = Schedule(
            schedule_id=f"{data_source.source_id}:{effective_date}",
            mode=self.mode,
            service_date=service_date,
            calendar_start=summary.start_date,
            calendar_end=summary.end_date,
            is_estimated=aligned,
            is_synthetic=is_synthetic,
            schedule_source=(
                "historical_gtfs_weekday_aligned" if aligned else "static_gtfs_schedule"
            ),
            notes=data_source.notes,
        )

        return ModeDataset(
            mode=self.mode,
            data_sources=[data_source],
            stations=stations,
            routes=routes,
            connections=tagged_connections,
            schedule=schedule,
        )
