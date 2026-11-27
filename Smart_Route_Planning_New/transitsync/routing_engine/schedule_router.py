"""Schedule-based Connection Scan Algorithm (CSA) transit router."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Dict, List, Optional, Set, Tuple, Union

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.routing_engine.transfer_manager import TransferEdge, TransferManager

INF = 10**12


@dataclass(frozen=True)
class PathNode:
    """Immutable backward-linked journey node for exact CSA path reconstruction."""

    prev: Optional[PathNode]
    kind: str  # "access" | "ride" | "transfer_walk" | "egress"
    payload: Any


class JourneySegment:
    """Backward-compatible wrapper around a scheduled transit ``Connection``."""

    def __init__(self, connection: Connection) -> None:
        self.connection = connection


@dataclass
class JourneyPlan:
    """Complete chronological journey returned by ``CSARouter.find_journey_plan``."""

    steps: List[Tuple[str, Any]]
    connections: List[Connection]
    query_time_sec: int
    departure_time_sec: int
    arrival_time_sec: int


class CSARouter:
    """
    Time-dependent public transit router based on the Connection Scan Algorithm (CSA).

    Supports:
    - Exact schedule-based departures and midnight-crossing GTFS times (24:00+).
    - Enforced minimum transfer buffers between trips.
    - Intra-station platform transfers and inter-station walking footpaths.
    - Multi-stop origin/destination sets (for station names and walking radius).
    - Selective exclusions (trips, base trips, routes, transfer stops) for alternative search.
    """

    def __init__(
        self,
        connections: List[Connection],
        stops: Dict[str, dict],
        transfer_manager: Optional[TransferManager] = None,
        min_transfer_time: int = 180,
    ) -> None:
        # Ensure chronological order even if caller passes unsorted connections
        self.connections = sorted(connections, key=lambda c: (c.dep_time, c.arr_time))
        self.stops = stops
        self.MIN_TRANSFER_TIME = int(min_transfer_time)
        self.transfer_manager = transfer_manager or TransferManager(
            stops=stops,
            min_platform_transfer_sec=self.MIN_TRANSFER_TIME,
            enable_inter_station_walks=True,
        )

    def find_fastest_journey(
        self,
        origin: str,
        destination: str,
        start_time_sec: int,
    ) -> Optional[List[Connection]]:
        """
        Backward-compatible API returning the ordered list of transit ``Connection``s
        for the earliest-arriving journey from ``origin`` to ``destination``.
        """
        if origin not in self.stops or destination not in self.stops:
            return None
        if origin == destination:
            return []

        plan = self.find_journey_plan(
            origins={origin: 0},
            destinations={destination: 0},
            start_time_sec=start_time_sec,
        )
        if plan is None:
            return None
        return plan.connections

    def find_journey_plan(
        self,
        origins: Union[str, Dict[str, Union[int, Tuple[int, float]]]],
        destinations: Union[str, Dict[str, Union[int, Tuple[int, float]]]],
        start_time_sec: int,
        min_transfer_time: Optional[int] = None,
        min_board_time_sec: Optional[int] = None,
        blocked_trips: Optional[Set[str]] = None,
        blocked_base_trips: Optional[Set[str]] = None,
        blocked_routes: Optional[Set[str]] = None,
        blocked_transfer_stations: Optional[Set[str]] = None,
        allowed_modes: Optional[Set[str]] = None,
    ) -> Optional[JourneyPlan]:
        """
        Run CSA from one or more origin stops (with access walking seconds or
        ``(walk_sec, distance_m)``) to one or more destination stops.
        """
        raw_origins = {origins: 0} if isinstance(origins, str) else dict(origins)
        raw_dests = {destinations: 0} if isinstance(destinations, str) else dict(destinations)

        origin_map: Dict[str, Tuple[int, Optional[float]]] = {}
        for sid, val in raw_origins.items():
            origin_map[sid] = (int(val[0]), float(val[1])) if isinstance(val, tuple) else (int(val), None)

        dest_map: Dict[str, Tuple[int, Optional[float]]] = {}
        for sid, val in raw_dests.items():
            dest_map[sid] = (int(val[0]), float(val[1])) if isinstance(val, tuple) else (int(val), None)

        if not origin_map or not dest_map:
            return None
        for sid in origin_map:
            if sid not in self.stops:
                raise ValueError(f"Unknown origin stop_id: {sid}")
        for sid in dest_map:
            if sid not in self.stops:
                raise ValueError(f"Unknown destination stop_id: {sid}")
        if start_time_sec < 0:
            raise ValueError(f"start_time_sec must be non-negative, got {start_time_sec}")

        if allowed_modes is not None and len(allowed_modes) == 0:
            return None

        transfer_buffer = (
            self.MIN_TRANSFER_TIME if min_transfer_time is None else int(min_transfer_time)
        )
        effective_min_board = int(min_board_time_sec) if min_board_time_sec is not None else int(start_time_sec)
        blocked_trips = blocked_trips or set()
        blocked_base_trips = blocked_base_trips or set()
        blocked_routes = blocked_routes or set()
        blocked_transfer_stations = {s.strip().lower() for s in (blocked_transfer_stations or set())}

        earliest_arrival: Dict[str, int] = {}
        best_node: Dict[str, PathNode] = {}
        earliest_boardable: Dict[str, int] = {}
        boardable_node: Dict[str, PathNode] = {}

        # Initialize origins and allow initial platform/walking access without transit transfer penalty
        for stop_id, (access_walk_sec, access_dist_m) in origin_map.items():
            arr_t = int(start_time_sec) + int(access_walk_sec)
            board_t = max(arr_t, effective_min_board)
            payload = {
                "stop_id": stop_id,
                "walk_sec": int(access_walk_sec),
                "start_time_sec": int(start_time_sec),
                "arrival_time_sec": arr_t,
            }
            if access_dist_m is not None:
                payload["distance_m"] = round(access_dist_m, 1)
            node = PathNode(
                prev=None,
                kind="access",
                payload=payload,
            )
            if arr_t < earliest_arrival.get(stop_id, INF):
                earliest_arrival[stop_id] = arr_t
                best_node[stop_id] = node
            if board_t < earliest_boardable.get(stop_id, INF):
                earliest_boardable[stop_id] = board_t
                boardable_node[stop_id] = node

        # Relax initial walking/platform edges from origins (before boarding any vehicle)
        for stop_id in list(origin_map.keys()):
            base_arr = earliest_arrival[stop_id]
            base_node = best_node[stop_id]
            for edge in self.transfer_manager.get_transfers_from(stop_id):
                walk_arr = base_arr + edge.duration_sec
                walk_board = max(walk_arr, effective_min_board)
                walk_node = PathNode(
                    prev=base_node,
                    kind="transfer_walk",
                    payload={
                        "edge": edge,
                        "dep_time": base_arr,
                        "arr_time": walk_arr,
                        "is_transfer": False,
                    },
                )
                if walk_arr < earliest_arrival.get(edge.to_stop, INF):
                    earliest_arrival[edge.to_stop] = walk_arr
                    best_node[edge.to_stop] = walk_node
                if walk_board < earliest_boardable.get(edge.to_stop, INF):
                    earliest_boardable[edge.to_stop] = walk_board
                    boardable_node[edge.to_stop] = walk_node

        # Track seated trip chain independently per trip_id to avoid path corruption
        active_trip_node: Dict[str, PathNode] = {}
        best_dest_total_arrival = INF

        # Pre-check direct walk between origin and destination
        for dest_id, (egress_sec, _) in dest_map.items():
            if dest_id in earliest_arrival:
                best_dest_total_arrival = min(
                    best_dest_total_arrival, earliest_arrival[dest_id] + int(egress_sec)
                )

        # Main chronological Connection Scan
        for conn in self.connections:
            if conn.dep_time < start_time_sec:
                continue
            if conn.dep_time > best_dest_total_arrival:
                break

            if conn.trip_id in blocked_trips:
                continue
            if conn.base_trip_id and conn.base_trip_id in blocked_base_trips:
                continue
            if conn.route_id in blocked_routes:
                continue
            if allowed_modes is not None and conn.mode not in allowed_modes:
                continue

            entry_node: Optional[PathNode] = None

            # Option A: Already seated on this trip instance
            if conn.trip_id in active_trip_node:
                entry_node = active_trip_node[conn.trip_id]
            # Option B: Board a trip at conn.dep_stop (requires station transfer readiness)
            elif earliest_boardable.get(conn.dep_stop, INF) <= conn.dep_time:
                cand_node = boardable_node[conn.dep_stop]
                if blocked_transfer_stations and cand_node.kind in ("ride", "transfer_walk"):
                    station_name = (
                        self.stops.get(conn.dep_stop, {}).get("name") or conn.dep_stop
                    ).strip().lower()
                    if station_name in blocked_transfer_stations:
                        cand_node = None
                entry_node = cand_node

            if entry_node is None:
                continue

            new_node = PathNode(prev=entry_node, kind="ride", payload=conn)
            active_trip_node[conn.trip_id] = new_node

            if conn.arr_time < earliest_arrival.get(conn.arr_stop, INF):
                earliest_arrival[conn.arr_stop] = conn.arr_time
                best_node[conn.arr_stop] = new_node

                if conn.arr_stop in dest_map:
                    total_arr = conn.arr_time + int(dest_map[conn.arr_stop][0])
                    if total_arr < best_dest_total_arrival:
                        best_dest_total_arrival = total_arr

                # Ready time to transfer onto another trip at the same stop
                ready_time = conn.arr_time + transfer_buffer
                if ready_time < earliest_boardable.get(conn.arr_stop, INF):
                    earliest_boardable[conn.arr_stop] = ready_time
                    boardable_node[conn.arr_stop] = new_node

                # Relax outgoing platform transfers and walking footpaths
                for edge in self.transfer_manager.get_transfers_from(conn.arr_stop):
                    if blocked_transfer_stations:
                        from_name = (
                            self.stops.get(conn.arr_stop, {}).get("name") or conn.arr_stop
                        ).strip().lower()
                        to_name = (
                            self.stops.get(edge.to_stop, {}).get("name") or edge.to_stop
                        ).strip().lower()
                        if from_name in blocked_transfer_stations or to_name in blocked_transfer_stations:
                            continue

                    walk_arr = conn.arr_time + edge.duration_sec
                    walk_ready = max(
                        walk_arr,
                        conn.arr_time + max(edge.min_transfer_time_sec, transfer_buffer),
                    )
                    walk_node = PathNode(
                        prev=new_node,
                        kind="transfer_walk",
                        payload={
                            "edge": edge,
                            "dep_time": conn.arr_time,
                            "arr_time": walk_arr,
                            "is_transfer": True,
                        },
                    )
                    if walk_arr < earliest_arrival.get(edge.to_stop, INF):
                        earliest_arrival[edge.to_stop] = walk_arr
                        best_node[edge.to_stop] = walk_node
                        if edge.to_stop in dest_map:
                            total_arr = walk_arr + int(dest_map[edge.to_stop][0])
                            if total_arr < best_dest_total_arrival:
                                best_dest_total_arrival = total_arr

                    if walk_ready < earliest_boardable.get(edge.to_stop, INF):
                        earliest_boardable[edge.to_stop] = walk_ready
                        boardable_node[edge.to_stop] = walk_node

        # Choose destination stop yielding earliest total arrival (including egress walk)
        chosen_dest: Optional[str] = None
        chosen_total_arr = INF
        for dest_id, (egress_sec, _) in dest_map.items():
            if dest_id not in best_node:
                continue
            total_arr = earliest_arrival[dest_id] + int(egress_sec)
            if total_arr < chosen_total_arr:
                chosen_total_arr = total_arr
                chosen_dest = dest_id

        if chosen_dest is None:
            return None

        final_node = best_node[chosen_dest]
        egress_sec, egress_dist_m = dest_map[chosen_dest]
        if egress_sec > 0:
            stop_arr = earliest_arrival[chosen_dest]
            egress_payload = {
                "stop_id": chosen_dest,
                "walk_sec": int(egress_sec),
                "dep_time": stop_arr,
                "arrival_time_sec": stop_arr + int(egress_sec),
            }
            if egress_dist_m is not None:
                egress_payload["distance_m"] = round(egress_dist_m, 1)
            final_node = PathNode(
                prev=final_node,
                kind="egress",
                payload=egress_payload,
            )

        # Unwind linked PathNodes into chronological steps
        steps: List[Tuple[str, Any]] = []
        cursor: Optional[PathNode] = final_node
        while cursor is not None:
            steps.append((cursor.kind, cursor.payload))
            cursor = cursor.prev
        steps.reverse()

        connections = [payload for kind, payload in steps if kind == "ride"]
        first_dep = connections[0].dep_time if connections else start_time_sec
        if steps and steps[0][0] == "access" and steps[0][1]["walk_sec"] > 0:
            first_dep = steps[0][1]["start_time_sec"]

        return JourneyPlan(
            steps=steps,
            connections=connections,
            query_time_sec=int(start_time_sec),
            departure_time_sec=int(first_dep),
            arrival_time_sec=int(chosen_total_arr),
        )
