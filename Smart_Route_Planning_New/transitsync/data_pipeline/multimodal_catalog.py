"""Unified multi-modal transit catalog combining Metro, Rail, Monorail, and BRT."""

from __future__ import annotations

import logging
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import pandas as pd

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.data_pipeline.providers.base import ModeDataset, TransitDataProvider
from transitsync.models.transit_models import (
    DataSource,
    OperationalStatus,
    Route,
    Schedule,
    Station,
    Transfer,
)
from transitsync.routing_engine.transfer_manager import TransferEdge, TransferManager
from transitsync.utils.geo_utils import DEFAULT_WALKING_SPEED_MPS, estimate_walking_seconds, haversine_distance_m

logger = logging.getLogger(__name__)


@dataclass
class MultiModalCatalog:
    """Merged multi-modal transit graph, station index, and provenance registry."""

    service_date: str
    stations: Dict[str, Station] = field(default_factory=dict)
    routable_stops: Dict[str, dict] = field(default_factory=dict)
    all_stops: Dict[str, dict] = field(default_factory=dict)
    routes: Dict[str, dict] = field(default_factory=dict)
    connections: List[Connection] = field(default_factory=list)
    data_sources: Dict[str, DataSource] = field(default_factory=dict)
    schedules: Dict[str, Schedule] = field(default_factory=dict)
    explicit_transfers: List[Transfer] = field(default_factory=list)
    station_to_stop_ids: Dict[str, List[str]] = field(default_factory=dict)
    station_to_all_stop_ids: Dict[str, List[str]] = field(default_factory=dict)
    fare_lookups: List[Any] = field(default_factory=list)
    mode_stats: Dict[str, Dict[str, Any]] = field(default_factory=dict)

    def resolve_stop_ids_by_name(
        self,
        station_name: str,
        include_non_routable: bool = False,
        allowed_modes: Optional[set[str]] = None,
    ) -> List[str]:
        """Resolve an English or Arabic station name to matching stop_ids."""
        if not isinstance(station_name, str) or not station_name.strip():
            return []
        key = station_name.strip().lower()
        index = self.station_to_all_stop_ids if include_non_routable else self.station_to_stop_ids

        def filter_ids(ids: List[str]) -> List[str]:
            if allowed_modes is None:
                return list(ids)
            return [sid for sid in ids if self.stations.get(sid) and self.stations[sid].mode in allowed_modes]

        if key in index:
            exact_hits = filter_ids(index[key])
            if exact_hits:
                return exact_hits

        partial = [
            (name, filter_ids(ids))
            for name, ids in index.items()
            if key in name
        ]
        partial = [(name, ids) for name, ids in partial if ids]
        if len(partial) == 1:
            return partial[0][1]
        if len(partial) > 1:
            # Prefer shortest/exact-ish name match if one clearly dominates
            ranked = sorted(partial, key=lambda item: (len(item[0]), item[0]))
            if ranked[0][0].startswith(key) and not ranked[1][0].startswith(key):
                return ranked[0][1]
        return []


class MultiModalCatalogBuilder:
    """
    Aggregates independent ``TransitDataProvider`` outputs and verified physical
    interchange definitions into a single unified ``MultiModalCatalog``.
    """

    def __init__(
        self,
        providers: Sequence[TransitDataProvider],
        interchanges_path: Optional[str | Path] = None,
        walking_speed_mps: float = DEFAULT_WALKING_SPEED_MPS,
    ) -> None:
        self.providers = list(providers)
        self.interchanges_path = Path(interchanges_path) if interchanges_path else None
        self.walking_speed_mps = float(walking_speed_mps)

    def build(self, service_date: str) -> MultiModalCatalog:
        catalog = MultiModalCatalog(service_date=service_date)
        routable_name_map: Dict[str, List[str]] = defaultdict(list)
        all_name_map: Dict[str, List[str]] = defaultdict(list)

        for provider in self.providers:
            dataset: ModeDataset = provider.load(service_date)
            for ds in dataset.data_sources:
                catalog.data_sources[ds.source_id] = ds
            if dataset.schedule is not None:
                catalog.schedules[dataset.mode] = dataset.schedule
            for rid, route in dataset.routes.items():
                catalog.routes[rid] = route.to_route_dict()

            routable_station_count = 0
            total_station_count = 0
            for stop_id, st in dataset.stations.items():
                if stop_id in catalog.stations:
                    logger.warning("Duplicate stop_id %s encountered; skipping duplicate.", stop_id)
                    continue
                total_station_count += 1
                catalog.stations[stop_id] = st
                stop_dict = st.to_stop_dict()
                catalog.all_stops[stop_id] = stop_dict

                keys = {st.name.strip().lower()}
                if st.name_ar.strip():
                    keys.add(st.name_ar.strip().lower())
                for k in keys:
                    if stop_id not in all_name_map[k]:
                        all_name_map[k].append(stop_id)

                if st.operational_status.is_routable:
                    routable_station_count += 1
                    catalog.routable_stops[stop_id] = stop_dict
                    for k in keys:
                        if stop_id not in routable_name_map[k]:
                            routable_name_map[k].append(stop_id)

            catalog.connections.extend(dataset.connections)
            catalog.explicit_transfers.extend(dataset.transfers)

            if hasattr(provider, "get_parser"):
                try:
                    parser = provider.get_parser(service_date)
                    catalog.fare_lookups.append(parser.get_fare)
                except Exception:
                    pass

            catalog.mode_stats[dataset.mode] = {
                "total_stations": total_station_count,
                "routable_stations": routable_station_count,
                "routes": len(dataset.routes),
                "connections": len(dataset.connections),
                "is_estimated": bool(dataset.schedule.is_estimated) if dataset.schedule else False,
                "is_synthetic": bool(dataset.schedule.is_synthetic) if dataset.schedule else False,
                "schedule_source": dataset.schedule.schedule_source if dataset.schedule else None,
            }

        catalog.station_to_stop_ids = dict(routable_name_map)
        catalog.station_to_all_stop_ids = dict(all_name_map)

        # Load curated verified physical interchanges across modes
        if self.interchanges_path is not None and self.interchanges_path.exists():
            catalog.explicit_transfers.extend(
                self._load_interchanges(self.interchanges_path, catalog.stations)
            )

        catalog.connections.sort(key=lambda c: (c.dep_time, c.arr_time, c.trip_id))
        return catalog

    def _load_interchanges(
        self,
        path: Path,
        stations: Dict[str, Station],
    ) -> List[Transfer]:
        df = pd.read_csv(path, dtype=str, keep_default_na=False)
        transfers: List[Transfer] = []
        for row in df.itertuples(index=False):
            from_id = row.from_stop_id.strip()
            to_id = row.to_stop_id.strip()
            verified = str(getattr(row, "verified", "1")).strip().lower() in ("1", "true", "yes")
            if not verified:
                continue
            st_a = stations.get(from_id)
            st_b = stations.get(to_id)
            if st_a is None or st_b is None:
                continue
            if not (st_a.operational_status.is_routable and st_b.operational_status.is_routable):
                continue

            dist_m = 0.0
            if (
                st_a.lat is not None
                and st_a.lon is not None
                and st_b.lat is not None
                and st_b.lon is not None
            ):
                dist_m = round(haversine_distance_m(st_a.lat, st_a.lon, st_b.lat, st_b.lon), 1)

            min_xfer_raw = (getattr(row, "min_transfer_time_sec", "") or "").strip()
            min_xfer_sec = int(min_xfer_raw) if min_xfer_raw else 240
            walk_sec = estimate_walking_seconds(
                dist_m,
                walking_speed_mps=self.walking_speed_mps,
                min_seconds=min_xfer_sec,
            )
            dur_raw = (getattr(row, "duration_sec", "") or "").strip()
            duration_sec = max(min_xfer_sec, int(dur_raw)) if dur_raw else max(min_xfer_sec, walk_sec)

            bidirectional = str(getattr(row, "bidirectional", "1")).strip().lower() in ("1", "true", "yes")
            notes = (getattr(row, "notes", "") or "").strip()
            t_type = (getattr(row, "transfer_type", "") or "intermodal_transfer").strip()

            transfers.append(
                Transfer(
                    from_stop_id=from_id,
                    to_stop_id=to_id,
                    duration_sec=duration_sec,
                    distance_m=dist_m,
                    transfer_type=t_type,
                    min_transfer_time_sec=min_xfer_sec,
                    from_mode=st_a.mode,
                    to_mode=st_b.mode,
                    verified=True,
                    notes=notes,
                )
            )
            if bidirectional:
                transfers.append(
                    Transfer(
                        from_stop_id=to_id,
                        to_stop_id=from_id,
                        duration_sec=duration_sec,
                        distance_m=dist_m,
                        transfer_type=t_type,
                        min_transfer_time_sec=min_xfer_sec,
                        from_mode=st_b.mode,
                        to_mode=st_a.mode,
                        verified=True,
                        notes=notes,
                    )
                )
        return transfers

    @staticmethod
    def build_transfer_manager(
        catalog: MultiModalCatalog,
        min_platform_transfer_sec: int = 180,
        max_metro_walk_distance_m: float = 650.0,
        walking_speed_mps: float = DEFAULT_WALKING_SPEED_MPS,
    ) -> TransferManager:
        """
        Build a ``TransferManager`` that preserves Metro intra-modal platform/walk
        transfers and injects only verified physical inter-modal transfers.
        """
        # Restrict automatic Haversine street-walking to Metro stops (preserving exact Metro behavior)
        metro_stops = {
            sid: info
            for sid, info in catalog.routable_stops.items()
            if info.get("mode") == "Metro"
        }
        metro_tm = TransferManager(
            stops=metro_stops,
            min_platform_transfer_sec=min_platform_transfer_sec,
            max_walk_distance_m=max_metro_walk_distance_m,
            walking_speed_mps=walking_speed_mps,
            enable_inter_station_walks=True,
        )

        # Combine into full TransferManager over all routable stops (auto-walk disabled globally)
        full_tm = TransferManager(
            stops=catalog.routable_stops,
            min_platform_transfer_sec=min_platform_transfer_sec,
            max_walk_distance_m=0.0,
            walking_speed_mps=walking_speed_mps,
            enable_inter_station_walks=False,
        )

        for sid in metro_stops:
            for edge in metro_tm.get_transfers_from(sid):
                full_tm.add_edge(edge)

        for xfer in catalog.explicit_transfers:
            full_tm.add_edge(
                TransferEdge(
                    from_stop=xfer.from_stop_id,
                    to_stop=xfer.to_stop_id,
                    duration_sec=xfer.duration_sec,
                    distance_m=xfer.distance_m,
                    transfer_type=xfer.transfer_type,
                    min_transfer_time_sec=xfer.min_transfer_time_sec,
                )
            )

        return full_tm
