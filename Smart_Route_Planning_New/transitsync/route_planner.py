"""
Legacy static-graph helpers and compatibility entry point for TransitSync.

For full schedule-aware, multimodal routing with frequency expansion, walking
transfers, and multi-criteria ranking, use ``RoutePlanningService``.
"""

from __future__ import annotations

import heapq
from collections import defaultdict
from functools import lru_cache
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import pandas as pd

from transitsync.route_planning_service import RoutePlanningService
from transitsync.utils.time_utils import time_to_seconds

DATA_RAW_DIR = Path(__file__).resolve().parent.parent / "data" / "raw"


def calculate_average_wait(headway_seconds: float) -> float:
    """Calculate theoretical average waiting time assuming random arrivals."""
    return headway_seconds / 2.0


def calculate_travel_time(departure_time: str, arrival_time: str) -> int:
    """Compute elapsed seconds between GTFS ``departure_time`` and ``arrival_time``."""
    departure_seconds = time_to_seconds(departure_time)
    arrival_seconds = time_to_seconds(arrival_time)
    if arrival_seconds < departure_seconds:
        raise ValueError("Arrival time cannot be before departure time")
    return arrival_seconds - departure_seconds


@lru_cache(maxsize=1)
def load_frequencies() -> pd.DataFrame:
    return pd.read_csv(DATA_RAW_DIR / "frequencies.txt", dtype=str, keep_default_na=False)


def get_headway(trip_id: str, passenger_time: str) -> Optional[int]:
    """Return headway in seconds for ``trip_id`` at ``passenger_time``."""
    frequencies_df = load_frequencies()
    passenger_seconds = time_to_seconds(passenger_time)
    trip_frequencies = frequencies_df[frequencies_df["trip_id"] == trip_id]
    for row in trip_frequencies.itertuples(index=False):
        start = time_to_seconds(row.start_time)
        end = time_to_seconds(row.end_time)
        if start <= passenger_seconds < end:
            return int(row.headway_secs)
    return None


def get_station_travel_time(trip_id: str, from_stop: str, to_stop: str) -> Optional[int]:
    """Return scheduled travel seconds between two stops on a template trip."""
    stop_times_df = pd.read_csv(DATA_RAW_DIR / "stop_times.txt", dtype=str, keep_default_na=False)
    trip_data = stop_times_df[stop_times_df["trip_id"] == trip_id].copy()
    if trip_data.empty:
        return None
    trip_data["stop_sequence"] = pd.to_numeric(trip_data["stop_sequence"])

    from_data = trip_data[trip_data["stop_id"] == from_stop]
    to_data = trip_data[trip_data["stop_id"] == to_stop]
    if from_data.empty or to_data.empty:
        return None

    from_row = from_data.iloc[0]
    to_row = to_data.iloc[0]
    if int(to_row["stop_sequence"]) <= int(from_row["stop_sequence"]):
        return None

    return calculate_travel_time(from_row["departure_time"], to_row["arrival_time"])


def build_transit_graph() -> Dict[str, List[Dict[str, Any]]]:
    """Build a static adjacency graph from template GTFS stop_times."""
    stops_df = pd.read_csv(DATA_RAW_DIR / "stops.txt", dtype=str, keep_default_na=False)
    stop_times_df = pd.read_csv(DATA_RAW_DIR / "stop_times.txt", dtype=str, keep_default_na=False)
    trips_df = pd.read_csv(DATA_RAW_DIR / "trips.txt", dtype=str, keep_default_na=False)
    routes_df = pd.read_csv(DATA_RAW_DIR / "routes.txt", dtype=str, keep_default_na=False)

    stop_names = dict(zip(stops_df["stop_id"], stops_df["stop_name"]))
    trip_routes = dict(zip(trips_df["trip_id"], trips_df["route_id"]))
    route_types = dict(zip(routes_df["route_id"], routes_df["route_type"]))

    graph: Dict[str, List[Dict[str, Any]]] = defaultdict(list)
    for stop_id in stops_df["stop_id"]:
        graph[stop_id]

    stop_times_df["stop_sequence"] = pd.to_numeric(stop_times_df["stop_sequence"])
    stop_times_df = stop_times_df.sort_values(["trip_id", "stop_sequence"])

    for trip_id, trip_data in stop_times_df.groupby("trip_id"):
        trip_data = trip_data.reset_index(drop=True)
        route_id = trip_routes.get(trip_id)
        mode_code = route_types.get(route_id, "1")
        for i in range(len(trip_data) - 1):
            current = trip_data.iloc[i]
            following = trip_data.iloc[i + 1]
            from_stop = current["stop_id"]
            to_stop = following["stop_id"]
            departure = current["departure_time"]
            arrival = following["arrival_time"]
            travel_time = calculate_travel_time(departure, arrival)
            graph[from_stop].append(
                {
                    "to": to_stop,
                    "from_name": stop_names.get(from_stop, from_stop),
                    "to_name": stop_names.get(to_stop, to_stop),
                    "travel_time": travel_time,
                    "trip_id": trip_id,
                    "headway": get_headway(trip_id, departure),
                    "route_id": route_id,
                    "type": "metro" if mode_code == "1" else "transit",
                }
            )
    return graph


def build_station_mapping() -> Tuple[Dict[str, str], Dict[str, List[str]]]:
    stops_df = pd.read_csv(DATA_RAW_DIR / "stops.txt", dtype=str, keep_default_na=False)
    stops_df["stop_name"] = stops_df["stop_name"].str.strip()
    stop_id_to_station: Dict[str, str] = {}
    station_to_stop_ids: Dict[str, List[str]] = defaultdict(list)
    for row in stops_df.itertuples(index=False):
        canonical = row.stop_name.lower()
        stop_id_to_station[row.stop_id] = canonical
        station_to_stop_ids[canonical].append(row.stop_id)
    return stop_id_to_station, station_to_stop_ids


def get_station_lines() -> Dict[str, set]:
    stop_times_df = pd.read_csv(DATA_RAW_DIR / "stop_times.txt", dtype=str, keep_default_na=False)
    trips_df = pd.read_csv(DATA_RAW_DIR / "trips.txt", dtype=str, keep_default_na=False)
    stops_df = pd.read_csv(DATA_RAW_DIR / "stops.txt", dtype=str, keep_default_na=False)

    stop_id_to_station = dict(zip(stops_df["stop_id"], stops_df["stop_name"]))
    trip_info = trips_df.merge(stop_times_df, on="trip_id")
    station_lines: Dict[str, set] = defaultdict(set)
    for row in trip_info.itertuples(index=False):
        station_name = stop_id_to_station.get(row.stop_id)
        if station_name:
            station_lines[station_name].add(row.route_id)
    return station_lines


def build_transfer_connections(transfer_time_seconds: int = 180) -> Dict[str, List[Dict[str, Any]]]:
    stop_times_df = pd.read_csv(DATA_RAW_DIR / "stop_times.txt", dtype=str, keep_default_na=False)
    trips_df = pd.read_csv(DATA_RAW_DIR / "trips.txt", dtype=str, keep_default_na=False)
    stops_df = pd.read_csv(DATA_RAW_DIR / "stops.txt", dtype=str, keep_default_na=False)

    stop_id_to_station = dict(
        zip(stops_df["stop_id"], stops_df["stop_name"].str.strip().str.lower())
    )
    trip_info = stop_times_df.merge(trips_df[["trip_id", "route_id"]], on="trip_id")
    station_stop_lines: Dict[str, Dict[str, set]] = defaultdict(lambda: defaultdict(set))
    for row in trip_info.itertuples(index=False):
        station_name = stop_id_to_station.get(row.stop_id)
        if station_name:
            station_stop_lines[station_name][row.route_id].add(row.stop_id)

    transfer_graph: Dict[str, List[Dict[str, Any]]] = defaultdict(list)
    for station_name, line_map in station_stop_lines.items():
        lines = list(line_map.keys())
        for i in range(len(lines)):
            for j in range(i + 1, len(lines)):
                line_a, line_b = lines[i], lines[j]
                for stop_a in line_map[line_a]:
                    for stop_b in line_map[line_b]:
                        if stop_a == stop_b:
                            continue
                        transfer_graph[stop_a].append(
                            {
                                "to": stop_b,
                                "station": station_name,
                                "from_line": line_a,
                                "to_line": line_b,
                                "transfer_time": transfer_time_seconds,
                                "type": "transfer",
                            }
                        )
                        transfer_graph[stop_b].append(
                            {
                                "to": stop_a,
                                "station": station_name,
                                "from_line": line_b,
                                "to_line": line_a,
                                "transfer_time": transfer_time_seconds,
                                "type": "transfer",
                            }
                        )
    return transfer_graph


def build_complete_transit_graph() -> Dict[str, List[Dict[str, Any]]]:
    transit_graph = build_transit_graph()
    transfer_graph = build_transfer_connections()
    for stop_id, connections in transfer_graph.items():
        transit_graph[stop_id].extend(connections)
    return transit_graph


def find_shortest_route(
    graph: Dict[str, List[Dict[str, Any]]], start: str, destination: str
) -> Tuple[Optional[int], List[str]]:
    """Static Dijkstra over edge durations (does not model schedules or waiting times)."""
    priority_queue: List[Tuple[int, str, List[str]]] = [(0, start, [start])]
    visited = set()
    while priority_queue:
        current_time, current_stop, path = heapq.heappop(priority_queue)
        if current_stop in visited:
            continue
        visited.add(current_stop)
        if current_stop == destination:
            return current_time, path
        for connection in graph.get(current_stop, []):
            next_stop = connection["to"]
            if next_stop in visited:
                continue
            cost = (
                connection["transfer_time"]
                if connection.get("type") == "transfer"
                else connection["travel_time"]
            )
            heapq.heappush(priority_queue, (current_time + cost, next_stop, path + [next_stop]))
    return None, []


def get_trip_route(trip_id: str, from_stop: str, to_stop: str) -> Optional[Dict[str, Any]]:
    """Extract ordered station slice and travel time along a single template trip."""
    stop_times_df = pd.read_csv(DATA_RAW_DIR / "stop_times.txt", dtype=str, keep_default_na=False)
    stops_df = pd.read_csv(DATA_RAW_DIR / "stops.txt", dtype=str, keep_default_na=False)
    stop_names = dict(zip(stops_df["stop_id"], stops_df["stop_name"]))

    trip_data = stop_times_df[stop_times_df["trip_id"] == trip_id].copy()
    if trip_data.empty:
        return None
    trip_data["stop_sequence"] = pd.to_numeric(trip_data["stop_sequence"])
    trip_data = trip_data.sort_values("stop_sequence").reset_index(drop=True)

    start = trip_data[trip_data["stop_id"] == from_stop]
    end = trip_data[trip_data["stop_id"] == to_stop]
    if start.empty or end.empty:
        return None

    start_pos = int(start.index[0])
    end_pos = int(end.index[0])
    if end_pos <= start_pos:
        return None

    route = trip_data.iloc[start_pos : end_pos + 1]
    stations = [stop_names.get(stop_id, stop_id) for stop_id in route["stop_id"]]
    departure = route.iloc[0]["departure_time"]
    arrival = route.iloc[-1]["arrival_time"]
    return {
        "stations": stations,
        "departure": departure,
        "arrival": arrival,
        "travel_time": calculate_travel_time(departure, arrival),
    }


__all__ = [
    "RoutePlanningService",
    "time_to_seconds",
    "calculate_average_wait",
    "calculate_travel_time",
    "get_station_travel_time",
    "build_transit_graph",
    "build_station_mapping",
    "get_station_lines",
    "build_transfer_connections",
    "build_complete_transit_graph",
    "find_shortest_route",
    "load_frequencies",
    "get_headway",
    "get_trip_route",
]
