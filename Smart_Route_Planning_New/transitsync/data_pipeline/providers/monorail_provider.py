"""Cairo Monorail (East Nile & West Nile) data provider with operational status gating."""

from __future__ import annotations

import json
import logging
import math
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Tuple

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
from transitsync.utils.geo_utils import haversine_distance_m, validate_coordinates
from transitsync.utils.time_utils import seconds_to_time, time_to_seconds

logger = logging.getLogger(__name__)


class MonorailProvider(TransitDataProvider):
    """
    Loads East Nile and West Nile Monorail lines from ``data/monorail/``.

    Strictly enforces ``operational_status`` so lines or stations in
    ``testing`` or ``planned`` state (such as West Nile Monorail as of late 2026)
    are exposed in metadata/inventory without ever producing routable passenger
    connections.
    """

    def __init__(self, monorail_dir: str | Path) -> None:
        self.monorail_dir = Path(monorail_dir)

    @property
    def mode(self) -> str:
        return TransportMode.MONORAIL.value

    def _load_sources(self) -> List[DataSource]:
        sources_path = self.monorail_dir / "sources.json"
        if not sources_path.exists():
            return []
        raw = json.loads(sources_path.read_text(encoding="utf-8"))
        return [
            DataSource(
                source_id=item["source_id"],
                name=item["name"],
                publisher=item["publisher"],
                url=item["url"],
                retrieval_date=item["retrieval_date"],
                license=item["license"],
                verification_level=VerificationLevel(item["verification_level"]),
                is_estimated=bool(item.get("is_estimated", True)),
                is_synthetic=bool(item.get("is_synthetic", False)),
                notes=item.get("notes", ""),
            )
            for item in raw.get("sources", [])
        ]

    def load(self, service_date: str) -> ModeDataset:
        data_sources = self._load_sources()
        default_source_id = data_sources[0].source_id if data_sources else "nat_monorail"
        schedule_source_obj = next(
            (ds for ds in data_sources if ds.is_estimated or "service_model" in ds.source_id),
            data_sources[0] if data_sources else None,
        )
        schedule_source_id = schedule_source_obj.source_id if schedule_source_obj else default_source_id
        schedule_is_synthetic = bool(schedule_source_obj.is_synthetic) if schedule_source_obj else False

        lines_path = self.monorail_dir / "lines.csv"
        stations_path = self.monorail_dir / "stations.csv"
        windows_path = self.monorail_dir / "service_windows.csv"
        if not lines_path.exists() or not stations_path.exists() or not windows_path.exists():
            logger.warning("Incomplete Monorail dataset in %s; returning empty dataset.", self.monorail_dir)
            return ModeDataset(mode=self.mode, data_sources=data_sources)

        target_dt = datetime.strptime(service_date.strip(), "%Y-%m-%d").date()
        weekday_idx = target_dt.weekday()

        routes: Dict[str, Route] = {}
        line_meta: Dict[str, dict] = {}
        lines_df = pd.read_csv(lines_path, dtype=str, keep_default_na=False)
        for row in lines_df.itertuples(index=False):
            route_id = row.route_id.strip()
            status = OperationalStatus(row.operational_status.strip().lower())
            routes[route_id] = Route(
                route_id=route_id,
                short_name=row.short_name.strip(),
                long_name=row.long_name.strip(),
                mode=self.mode,
                route_type=12,
                agency_id="NAT",
                desc=(getattr(row, "description", "") or "").strip(),
                operational_status=status,
                data_source_id=default_source_id,
            )
            line_meta[route_id] = {
                "end_to_end_minutes": float(row.end_to_end_minutes),
                "dwell_seconds": int(getattr(row, "dwell_seconds", "25") or "25"),
                "status": status,
            }

        stations: Dict[str, Station] = {}
        ordered_by_line: Dict[str, List[Tuple[int, Station]]] = {}
        stations_df = pd.read_csv(stations_path, dtype=str, keep_default_na=False)
        for row in stations_df.itertuples(index=False):
            stop_id = row.stop_id.strip()
            route_id = row.route_id.strip()
            try:
                lat, lon = validate_coordinates(row.stop_lat, row.stop_lon)
            except ValueError:
                logger.warning("Skipping Monorail station %s due to invalid coordinates", stop_id)
                continue
            status = OperationalStatus(row.operational_status.strip().lower())
            seq = int(row.stop_sequence)
            st = Station(
                stop_id=stop_id,
                name=row.stop_name.strip(),
                name_ar=(getattr(row, "stop_name_ar", "") or "").strip(),
                mode=self.mode,
                lat=lat,
                lon=lon,
                zone_id=route_id,
                operational_status=status,
                data_source_id=(getattr(row, "data_source_id", "") or default_source_id).strip(),
                line_ids=(route_id,),
                metadata={
                    "osm_id": getattr(row, "osm_id", "") or None,
                    "stop_sequence": seq,
                    "coord_precision": getattr(row, "coord_precision", "osm_verified") or "osm_verified",
                },
            )
            stations[stop_id] = st
            ordered_by_line.setdefault(route_id, []).append((seq, st))

        windows_df = pd.read_csv(windows_path, dtype=str, keep_default_na=False)
        connections: List[Connection] = []

        for route_id, seq_list in ordered_by_line.items():
            route_obj = routes.get(route_id)
            meta = line_meta.get(route_id)
            if route_obj is None or meta is None or not route_obj.operational_status.is_routable:
                continue

            routable_stops = [
                st for _, st in sorted(seq_list, key=lambda item: item[0])
                if st.operational_status.is_routable
            ]
            if len(routable_stops) < 2:
                continue

            # Derive proportional segment travel seconds constrained to published total runtime
            seg_dists = [
                max(
                    300.0,
                    haversine_distance_m(
                        routable_stops[i].lat,
                        routable_stops[i].lon,
                        routable_stops[i + 1].lat,
                        routable_stops[i + 1].lon,
                    ),
                )
                for i in range(len(routable_stops) - 1)
            ]
            total_dist = sum(seg_dists)
            dwell_sec = meta["dwell_seconds"]
            total_dwell_sec = dwell_sec * max(0, len(routable_stops) - 2)
            total_run_sec = max(
                len(seg_dists) * 60,
                int(round(meta["end_to_end_minutes"] * 60.0)) - total_dwell_sec,
            )
            seg_runtimes = [
                max(60, int(round(total_run_sec * (d / total_dist)))) for d in seg_dists
            ]

            line_windows = windows_df[windows_df["route_id"] == route_id]
            for direction_id, headsign, ordered_stops, runtimes in [
                ("0", routable_stops[-1].name, routable_stops, seg_runtimes),
                ("1", routable_stops[0].name, list(reversed(routable_stops)), list(reversed(seg_runtimes))),
            ]:
                # Build template stop timeline anchored at t=0
                template: List[Tuple[str, int, int, int]] = []
                t_cursor = 0
                for idx, st in enumerate(ordered_stops):
                    if idx == 0:
                        template.append((st.stop_id, 0, 0, idx + 1))
                    else:
                        arr_t = t_cursor + runtimes[idx - 1]
                        dep_t = arr_t if idx == len(ordered_stops) - 1 else arr_t + dwell_sec
                        template.append((st.stop_id, arr_t, dep_t, idx + 1))
                        t_cursor = dep_t

                active_windows = []
                for win in line_windows.itertuples(index=False):
                    days_mask = (getattr(win, "service_days", "") or "1111111").strip()
                    if len(days_mask) == 7 and days_mask[weekday_idx] != "1":
                        continue
                    win_dir = (getattr(win, "direction_id", "") or "").strip()
                    if win_dir and win_dir != direction_id:
                        continue
                    start_sec = time_to_seconds(win.start_time)
                    end_sec = time_to_seconds(win.end_time)
                    headway_sec = int(win.headway_secs)
                    if headway_sec <= 0 or end_sec <= start_sec:
                        continue
                    active_windows.append((start_sec, end_sec, headway_sec))

                dep_times_seen: Dict[int, int] = {}
                if active_windows:
                    max_end_sec = max(w[1] for w in active_windows)
                    for start_sec, end_sec, headway_sec in active_windows:
                        for dep_sec in range(start_sec, end_sec, headway_sec):
                            dep_times_seen.setdefault(dep_sec, headway_sec)
                        # Include the final closing departure of the operating day
                        if end_sec == max_end_sec:
                            dep_times_seen.setdefault(end_sec, headway_sec)

                for first_dep, headway_sec in sorted(dep_times_seen.items()):
                    trip_id = f"{route_id}_D{direction_id}@{seconds_to_time(first_dep)}"
                    for idx in range(len(template) - 1):
                        dep_stop, _, rel_dep, dep_seq = template[idx]
                        arr_stop, rel_arr, _, arr_seq = template[idx + 1]
                        connections.append(
                            Connection(
                                dep_stop=dep_stop,
                                arr_stop=arr_stop,
                                dep_time=first_dep + rel_dep,
                                arr_time=first_dep + rel_arr,
                                trip_id=trip_id,
                                route_id=route_id,
                                mode=self.mode,
                                base_trip_id=f"{route_id}_D{direction_id}",
                                headway_secs=headway_sec,
                                dep_seq=dep_seq,
                                arr_seq=arr_seq,
                                headsign=headsign,
                                schedule_source="published_service_span_estimated_headway",
                                data_source_id=schedule_source_id,
                                is_estimated=True,
                                is_synthetic=schedule_is_synthetic,
                                operational_status=OperationalStatus.OPERATIONAL.value,
                                service_label=route_obj.short_name,
                            )
                        )

        connections.sort(key=lambda c: (c.dep_time, c.arr_time, c.trip_id))
        schedule = Schedule(
            schedule_id=f"monorail:{service_date}",
            mode=self.mode,
            service_date=service_date,
            is_estimated=True,
            is_synthetic=schedule_is_synthetic,
            schedule_source="published_service_span_estimated_headway",
            notes=(
                "East Nile Monorail (22 stations) operational with modeled segment runtimes/headways; "
                "West Nile Monorail (13 stations) marked 'testing' and excluded from passenger routing."
            ),
        )

        return ModeDataset(
            mode=self.mode,
            data_sources=data_sources,
            stations=stations,
            routes=routes,
            connections=connections,
            schedule=schedule,
        )
