"""Journey leg consolidation, exact time-breakdown calculation, and validation."""

from __future__ import annotations

from typing import Any, Dict, List, Optional

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.routing_engine.schedule_router import JourneyPlan
from transitsync.utils.time_utils import seconds_to_time


class JourneyValidationError(ValueError):
    """Raised when a reconstructed journey violates timeline or transfer invariants."""


class JourneyBuilder:
    """
    Converts a raw ``JourneyPlan`` from ``CSARouter`` into consolidated legs,
    exact time/distance metrics, and backward-compatible segment lists.
    """

    def __init__(
        self,
        stops: Dict[str, dict],
        routes: Optional[Dict[str, dict]] = None,
        min_transfer_time_sec: int = 180,
    ) -> None:
        self.stops = stops
        self.routes = routes or {}
        self.min_transfer_time_sec = int(min_transfer_time_sec)

    def _stop_name(self, stop_id: str) -> str:
        return self.stops.get(stop_id, {}).get("name", stop_id)

    def _route_info(self, route_id: str) -> dict:
        return self.routes.get(route_id, {})

    def build(
        self,
        plan: JourneyPlan,
        preference_label: str = "Fastest",
        fare_info: Optional[dict] = None,
        schedule_disclaimer: str = "Schedule-based GTFS estimate (no live real-time feed).",
    ) -> Dict[str, Any]:
        """Build a structured journey dictionary and validate timeline invariants."""
        legs: List[Dict[str, Any]] = []
        segments: List[Dict[str, Any]] = []

        access_walk_sec = 0
        egress_walk_sec = 0
        transfer_walk_sec = 0
        walking_distance_m = 0.0

        # Group consecutive ride steps sharing the same trip_id into one transit leg
        current_ride_group: List[Connection] = []

        def flush_ride_group() -> None:
            if not current_ride_group:
                return
            first = current_ride_group[0]
            last = current_ride_group[-1]
            r_info = self._route_info(first.route_id)
            intermediate = [
                {
                    "stop_id": c.dep_stop,
                    "stop_name": self._stop_name(c.dep_stop),
                    "arrival_time_sec": c.dep_time,
                    "departure_time_sec": c.dep_time,
                    "departure_time": seconds_to_time(c.dep_time),
                }
                for c in current_ride_group
            ]
            intermediate.append(
                {
                    "stop_id": last.arr_stop,
                    "stop_name": self._stop_name(last.arr_stop),
                    "arrival_time_sec": last.arr_time,
                    "departure_time_sec": last.arr_time,
                    "arrival_time": seconds_to_time(last.arr_time),
                }
            )
            legs.append(
                {
                    "type": "transit",
                    "mode": first.mode,
                    "route_id": first.route_id,
                    "route_short_name": r_info.get("short_name", first.route_id),
                    "route_long_name": r_info.get("long_name", first.route_id),
                    "trip_id": first.trip_id,
                    "base_trip_id": first.base_trip_id,
                    "headsign": first.headsign,
                    "from_stop_id": first.dep_stop,
                    "from_stop_name": self._stop_name(first.dep_stop),
                    "to_stop_id": last.arr_stop,
                    "to_stop_name": self._stop_name(last.arr_stop),
                    "departure_time_sec": first.dep_time,
                    "arrival_time_sec": last.arr_time,
                    "departure_time": seconds_to_time(first.dep_time),
                    "arrival_time": seconds_to_time(last.arr_time),
                    "duration_sec": last.arr_time - first.dep_time,
                    "num_stops": len(current_ride_group) + 1,
                    "stops": intermediate,
                    "headway_secs": first.headway_secs,
                    "schedule_source": first.schedule_source,
                    "data_source_id": first.data_source_id,
                    "is_estimated": any(c.is_estimated for c in current_ride_group),
                    "is_synthetic": any(c.is_synthetic for c in current_ride_group),
                    "service_label": first.service_label,
                }
            )
            current_ride_group.clear()

        for kind, payload in plan.steps:
            if kind == "access":
                walk_sec = int(payload["walk_sec"])
                if walk_sec > 0:
                    access_walk_sec += walk_sec
                    dist_m = float(payload.get("distance_m", round(walk_sec * 1.25, 1)))
                    walking_distance_m += dist_m
                    legs.append(
                        {
                            "type": "walk",
                            "walk_kind": "access",
                            "mode": "Walk",
                            "from_stop_id": None,
                            "from_stop_name": "Origin Location",
                            "to_stop_id": payload["stop_id"],
                            "to_stop_name": self._stop_name(payload["stop_id"]),
                            "departure_time_sec": payload["start_time_sec"],
                            "arrival_time_sec": payload["arrival_time_sec"],
                            "departure_time": seconds_to_time(payload["start_time_sec"]),
                            "arrival_time": seconds_to_time(payload["arrival_time_sec"]),
                            "duration_sec": walk_sec,
                            "distance_m": dist_m,
                        }
                    )
            elif kind == "ride":
                conn: Connection = payload
                if current_ride_group and current_ride_group[-1].trip_id != conn.trip_id:
                    flush_ride_group()
                current_ride_group.append(conn)
                segments.append(
                    {
                        "dep_stop": conn.dep_stop,
                        "dep_stop_name": self._stop_name(conn.dep_stop),
                        "arr_stop": conn.arr_stop,
                        "arr_stop_name": self._stop_name(conn.arr_stop),
                        "mode": conn.mode,
                        "route_id": conn.route_id,
                        "trip_id": conn.trip_id,
                        "dep_time": conn.dep_time,
                        "arr_time": conn.arr_time,
                        "dep_time_str": seconds_to_time(conn.dep_time),
                        "arr_time_str": seconds_to_time(conn.arr_time),
                    }
                )
            elif kind == "transfer_walk":
                flush_ride_group()
                edge = payload["edge"]
                dep_t = int(payload["dep_time"])
                arr_t = int(payload["arr_time"])
                dur = arr_t - dep_t
                if dur > 0:
                    transfer_walk_sec += dur
                    walking_distance_m += float(edge.distance_m)
                    legs.append(
                        {
                            "type": "walk",
                            "walk_kind": "transfer" if payload.get("is_transfer", True) else "access_platform",
                            "mode": "Walk",
                            "from_stop_id": edge.from_stop,
                            "from_stop_name": self._stop_name(edge.from_stop),
                            "to_stop_id": edge.to_stop,
                            "to_stop_name": self._stop_name(edge.to_stop),
                            "departure_time_sec": dep_t,
                            "arrival_time_sec": arr_t,
                            "departure_time": seconds_to_time(dep_t),
                            "arrival_time": seconds_to_time(arr_t),
                            "duration_sec": dur,
                            "distance_m": float(edge.distance_m),
                            "transfer_type": edge.transfer_type,
                        }
                    )
            elif kind == "egress":
                flush_ride_group()
                walk_sec = int(payload["walk_sec"])
                if walk_sec > 0:
                    egress_walk_sec += walk_sec
                    dist_m = float(payload.get("distance_m", round(walk_sec * 1.25, 1)))
                    walking_distance_m += dist_m
                    legs.append(
                        {
                            "type": "walk",
                            "walk_kind": "egress",
                            "mode": "Walk",
                            "from_stop_id": payload["stop_id"],
                            "from_stop_name": self._stop_name(payload["stop_id"]),
                            "to_stop_id": None,
                            "to_stop_name": "Destination Location",
                            "departure_time_sec": payload["dep_time"],
                            "arrival_time_sec": payload["arrival_time_sec"],
                            "departure_time": seconds_to_time(payload["dep_time"]),
                            "arrival_time": seconds_to_time(payload["arrival_time_sec"]),
                            "duration_sec": walk_sec,
                            "distance_m": dist_m,
                        }
                    )

        flush_ride_group()

        transit_legs = [leg for leg in legs if leg["type"] == "transit"]
        in_vehicle_sec = sum(leg["duration_sec"] for leg in transit_legs)

        # Compute exact initial wait and transfer gaps
        query_t = plan.query_time_sec
        final_arr = plan.arrival_time_sec

        # Time passenger is ready at the first boarding stop (after any initial access/platform walks)
        initial_walk_before_first_ride = 0
        for leg in legs:
            if leg["type"] == "transit":
                break
            initial_walk_before_first_ride += leg["duration_sec"]

        if transit_legs:
            first_board_t = transit_legs[0]["departure_time_sec"]
            ready_at_first_stop = query_t + initial_walk_before_first_ride
            initial_waiting_sec = max(0, first_board_t - ready_at_first_stop)
        else:
            initial_waiting_sec = 0

        num_transfers = max(0, len(transit_legs) - 1)
        transfer_total_sec = 0
        transfer_walk_between_rides_sec = 0
        transfer_stations: List[str] = []

        for idx in range(len(transit_legs) - 1):
            prev_ride = transit_legs[idx]
            next_ride = transit_legs[idx + 1]
            gap = next_ride["departure_time_sec"] - prev_ride["arrival_time_sec"]
            transfer_total_sec += gap
            transfer_stations.append(prev_ride["to_stop_name"])

            # Sum any walk legs placed strictly between prev_ride and next_ride
            prev_idx = legs.index(prev_ride)
            next_idx = legs.index(next_ride)
            for mid_leg in legs[prev_idx + 1 : next_idx]:
                if mid_leg["type"] == "walk":
                    transfer_walk_between_rides_sec += mid_leg["duration_sec"]

        transfer_waiting_sec = max(0, transfer_total_sec - transfer_walk_between_rides_sec)
        walking_sec = access_walk_sec + transfer_walk_sec + egress_walk_sec
        waiting_time_sec = initial_waiting_sec + transfer_waiting_sec
        total_duration_sec = final_arr - query_t

        modes_used: List[str] = []
        for leg in transit_legs:
            if leg["mode"] not in modes_used:
                modes_used.append(leg["mode"])

        journey = {
            "preference": preference_label,
            "is_realtime": False,
            "has_estimated_legs": any(bool(leg.get("is_estimated")) for leg in transit_legs),
            "schedule_note": schedule_disclaimer,
            "query_time": seconds_to_time(query_t),
            "departure_time": seconds_to_time(
                transit_legs[0]["departure_time_sec"] if transit_legs else query_t
            ),
            "arrival_time": seconds_to_time(final_arr),
            "crosses_midnight": final_arr >= 86400,
            "metrics": {
                "total_duration_sec": total_duration_sec,
                "initial_waiting_sec": initial_waiting_sec,
                "transfer_waiting_sec": transfer_waiting_sec,
                "waiting_time_sec": waiting_time_sec,
                "in_vehicle_sec": in_vehicle_sec,
                "transfer_time_sec": transfer_total_sec,
                "walking_sec": walking_sec,
                "walking_distance_m": round(walking_distance_m, 1),
                "total_duration_mins": round(total_duration_sec / 60.0, 2),
                "initial_waiting_mins": round(initial_waiting_sec / 60.0, 2),
                "waiting_time_mins": round(waiting_time_sec / 60.0, 2),
                "transfer_time_mins": round(transfer_total_sec / 60.0, 2),
                "in_vehicle_mins": round(in_vehicle_sec / 60.0, 2),
                "walking_mins": round(walking_sec / 60.0, 2),
                "num_transfers": num_transfers,
                "modes_used": modes_used,
                "transfer_stations": transfer_stations,
            },
            "fare": fare_info,
            "legs": legs,
            "segments": segments,
        }

        self.validate_journey(journey, query_t)
        return journey

    def validate_journey(self, journey: Dict[str, Any], query_time_sec: int) -> None:
        """Validate chronological order, transfer feasibility, and time conservation."""
        legs = journey["legs"]
        metrics = journey["metrics"]

        prev_arr = query_time_sec
        prev_ride: Optional[Dict[str, Any]] = None

        for leg in legs:
            dep = leg["departure_time_sec"]
            arr = leg["arrival_time_sec"]
            if arr < dep:
                raise JourneyValidationError(
                    f"Leg arrival ({arr}) precedes departure ({dep})"
                )
            if dep < prev_arr:
                raise JourneyValidationError(
                    f"Leg departure ({dep}) overlaps previous arrival ({prev_arr})"
                )
            if leg["type"] == "transit":
                if prev_ride is not None and prev_ride["trip_id"] != leg["trip_id"]:
                    gap = dep - prev_ride["arrival_time_sec"]
                    if gap < self.min_transfer_time_sec:
                        raise JourneyValidationError(
                            f"Transfer gap ({gap}s) below minimum ({self.min_transfer_time_sec}s)"
                        )
                prev_ride = leg
            prev_arr = arr

        expected_total = metrics["waiting_time_sec"] + metrics["in_vehicle_sec"] + metrics["walking_sec"]
        if metrics["total_duration_sec"] != expected_total:
            raise JourneyValidationError(
                f"Time conservation mismatch: total={metrics['total_duration_sec']}s vs "
                f"wait+ride+walk={expected_total}s"
            )
