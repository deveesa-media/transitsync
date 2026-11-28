"""Transfer and walking-footpath management across stations and nearby stops."""

from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import pandas as pd

from transitsync.utils.geo_utils import (
    DEFAULT_WALKING_SPEED_MPS,
    estimate_walking_seconds,
    haversine_distance_m,
)


@dataclass(frozen=True)
class TransferEdge:
    """Directed walking or platform transfer between two stop IDs."""

    from_stop: str
    to_stop: str
    duration_sec: int
    distance_m: float
    transfer_type: str  # "platform", "walk", or "gtfs_transfer"
    min_transfer_time_sec: int = 180


class TransferManager:
    """
    Builds and queries feasible transfer and walking connections between GTFS stops.

    Combines:
    1. Explicit ``transfers.txt`` rules when present in the GTFS feed.
    2. Intra-station platform transfers for stops sharing a ``parent_station`` or
       normalized ``stop_name`` (critical when feeds split platforms by direction).
    3. Walkable inter-station footpaths within ``max_walk_distance_m``.
    """

    def __init__(
        self,
        stops: Dict[str, dict],
        gtfs_dir: Optional[str | Path] = None,
        min_platform_transfer_sec: int = 180,
        max_walk_distance_m: float = 650.0,
        walking_speed_mps: float = DEFAULT_WALKING_SPEED_MPS,
        enable_inter_station_walks: bool = True,
    ) -> None:
        self.stops = stops
        self.gtfs_dir = Path(gtfs_dir) if gtfs_dir else None
        self.min_platform_transfer_sec = int(min_platform_transfer_sec)
        self.max_walk_distance_m = float(max_walk_distance_m)
        self.walking_speed_mps = float(walking_speed_mps)
        self.enable_inter_station_walks = enable_inter_station_walks

        self._adj: Dict[str, List[TransferEdge]] = defaultdict(list)
        self._edge_lookup: Dict[Tuple[str, str], TransferEdge] = {}
        self._build_transfers()

    def _add_edge(self, edge: TransferEdge) -> None:
        key = (edge.from_stop, edge.to_stop)
        existing = self._edge_lookup.get(key)
        if existing is None or edge.duration_sec < existing.duration_sec:
            self._edge_lookup[key] = edge

    def add_edge(self, edge: TransferEdge) -> None:
        """Publicly register (or tighten) a transfer edge and update adjacency."""
        self._add_edge(edge)
        edges = [
            e for (src, _), e in self._edge_lookup.items() if src == edge.from_stop
        ]
        edges.sort(key=lambda e: (e.duration_sec, e.to_stop))
        self._adj[edge.from_stop] = edges

    def _build_transfers(self) -> None:
        # 1. Explicit GTFS transfers.txt if provided
        if self.gtfs_dir is not None:
            transfers_path = self.gtfs_dir / "transfers.txt"
            if transfers_path.exists():
                df = pd.read_csv(transfers_path, dtype=str, keep_default_na=False)
                for row in df.itertuples(index=False):
                    from_stop = row.from_stop_id
                    to_stop = row.to_stop_id
                    if from_stop not in self.stops or to_stop not in self.stops or from_stop == to_stop:
                        continue
                    t_type = str(getattr(row, "transfer_type", "0") or "0")
                    if t_type == "3":  # Transfers not possible
                        continue
                    min_sec_raw = getattr(row, "min_transfer_time", "")
                    min_sec = int(min_sec_raw) if min_sec_raw else self.min_platform_transfer_sec
                    dist = self._stop_distance_m(from_stop, to_stop)
                    self._add_edge(
                        TransferEdge(
                            from_stop=from_stop,
                            to_stop=to_stop,
                            duration_sec=min_sec,
                            distance_m=dist,
                            transfer_type="gtfs_transfer",
                            min_transfer_time_sec=min_sec,
                        )
                    )

        # 2. Intra-station platform transfers (shared parent_station or normalized stop_name)
        groups: Dict[str, List[str]] = defaultdict(list)
        for stop_id, info in self.stops.items():
            parent = (info.get("parent_station") or "").strip()
            if parent:
                groups[f"parent:{parent}"].append(stop_id)
            name_key = (info.get("name") or "").strip().lower()
            if name_key:
                groups[f"name:{name_key}"].append(stop_id)

        for stop_ids in groups.values():
            if len(stop_ids) < 2:
                continue
            for i, stop_a in enumerate(stop_ids):
                for stop_b in stop_ids[i + 1 :]:
                    dist = self._stop_distance_m(stop_a, stop_b)
                    walk_sec = estimate_walking_seconds(
                        dist,
                        walking_speed_mps=self.walking_speed_mps,
                        min_seconds=60,
                    )
                    duration = max(self.min_platform_transfer_sec, walk_sec)
                    self._add_edge(
                        TransferEdge(
                            from_stop=stop_a,
                            to_stop=stop_b,
                            duration_sec=duration,
                            distance_m=dist,
                            transfer_type="platform",
                            min_transfer_time_sec=duration,
                        )
                    )
                    self._add_edge(
                        TransferEdge(
                            from_stop=stop_b,
                            to_stop=stop_a,
                            duration_sec=duration,
                            distance_m=dist,
                            transfer_type="platform",
                            min_transfer_time_sec=duration,
                        )
                    )

        # 3. Walkable inter-station footpaths
        if self.enable_inter_station_walks and self.max_walk_distance_m > 0:
            geo_stops = [
                (sid, info["lat"], info["lon"])
                for sid, info in self.stops.items()
                if info.get("lat") is not None and info.get("lon") is not None
            ]
            for i, (sid_a, lat_a, lon_a) in enumerate(geo_stops):
                name_a = (self.stops[sid_a].get("name") or "").strip().lower()
                for sid_b, lat_b, lon_b in geo_stops[i + 1 :]:
                    name_b = (self.stops[sid_b].get("name") or "").strip().lower()
                    if name_a and name_a == name_b:
                        continue  # Already handled as intra-station platform transfer
                    dist = haversine_distance_m(lat_a, lon_a, lat_b, lon_b)
                    if dist <= self.max_walk_distance_m:
                        # Include modest station entry/exit overhead on top of street walk
                        walk_sec = estimate_walking_seconds(
                            dist,
                            walking_speed_mps=self.walking_speed_mps,
                            min_seconds=self.min_platform_transfer_sec,
                        )
                        self._add_edge(
                            TransferEdge(
                                from_stop=sid_a,
                                to_stop=sid_b,
                                duration_sec=walk_sec,
                                distance_m=round(dist, 1),
                                transfer_type="walk",
                                min_transfer_time_sec=walk_sec,
                            )
                        )
                        self._add_edge(
                            TransferEdge(
                                from_stop=sid_b,
                                to_stop=sid_a,
                                duration_sec=walk_sec,
                                distance_m=round(dist, 1),
                                transfer_type="walk",
                                min_transfer_time_sec=walk_sec,
                            )
                        )

        self._adj.clear()
        for edge in self._edge_lookup.values():
            self._adj[edge.from_stop].append(edge)
        for edges in self._adj.values():
            edges.sort(key=lambda e: (e.duration_sec, e.to_stop))

    def _stop_distance_m(self, stop_a: str, stop_b: str) -> float:
        info_a = self.stops.get(stop_a, {})
        info_b = self.stops.get(stop_b, {})
        if (
            info_a.get("lat") is not None
            and info_a.get("lon") is not None
            and info_b.get("lat") is not None
            and info_b.get("lon") is not None
        ):
            return round(
                haversine_distance_m(info_a["lat"], info_a["lon"], info_b["lat"], info_b["lon"]),
                1,
            )
        return 0.0

    def get_transfers_from(self, stop_id: str) -> List[TransferEdge]:
        return self._adj.get(stop_id, [])

    def get_transfer_edge(self, from_stop: str, to_stop: str) -> Optional[TransferEdge]:
        return self._edge_lookup.get((from_stop, to_stop))

    def total_edges(self) -> int:
        return len(self._edge_lookup)
