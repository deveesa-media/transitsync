import csv
import heapq
import json
import math
import os
import re
import unicodedata
from collections import defaultdict
from functools import lru_cache
from pathlib import Path

from fastapi import FastAPI, Query, Request
from fastapi.middleware.cors import CORSMiddleware

from backend.api import (
    attach_backend,
    passenger_trip_options,
    router as backend_router,
)
from ratings import RatingStore, router as ratings_router
from translator import code_to_name, name_to_code


ROOT_DIR = Path(__file__).resolve().parent
GTFS_DIR = ROOT_DIR / "Smart_Route_Planning_New" / "data" / "raw"
TRANSLATOR_CSV = ROOT_DIR / "station_translator.csv"
STATIONS_JSON = ROOT_DIR / "app" / "assets" / "data" / "stations.json"
COORDINATE_STATIONS_JSON = ROOT_DIR / "stations.json"
_LEGACY_RAIL_STATION_IDS = {
    "csv_station_0247ba71cb4ea8fd832026db7e76": "enr-cairo-aswan-022",
    "csv_station_9a10791c3a563efaa8081bb82be1": "enr-cairo-aswan-023",
}


def _load_station_names() -> dict[str, str]:
    with STATIONS_JSON.open(encoding="utf-8") as file:
        data = json.load(file)
    return {
        station["id"]: station["name_ar"]
        for station in data["stations"]
        if station.get("id") and station.get("name_ar")
    }


_STATION_NAMES = _load_station_names()

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
ratings_db_path = Path(
    os.environ.get(
        "TRANSITSYNC_RATINGS_DB",
        str(ROOT_DIR / "data" / "ratings.sqlite3"),
    )
)
app.state.rating_store = RatingStore(ratings_db_path)
backend_db_path = Path(
    os.environ.get(
        "TRANSITSYNC_BACKEND_DB",
        str(ROOT_DIR / "data" / "backend.sqlite3"),
    )
)
attach_backend(app, backend_db_path)
app.include_router(ratings_router)


@app.get("/")
@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@lru_cache(maxsize=1)
def _load_station_metadata() -> dict[str, dict[str, object]]:
    with STATIONS_JSON.open(encoding="utf-8") as file:
        dataset = json.load(file)
    if not isinstance(dataset, dict) or not isinstance(dataset.get("stations"), list):
        raise ValueError(f"Invalid station metadata: {STATIONS_JSON}")

    matches: dict[str, list[dict[str, object]]] = defaultdict(list)
    for record in dataset["stations"]:
        if not isinstance(record, dict):
            raise ValueError("Invalid station metadata record")
        name = record.get("name_ar")
        if isinstance(name, str) and name.strip():
            matches[_normalize_station_name(name)].append(record)
    return {
        name: records[0]
        for name, records in matches.items()
        if len(records) == 1
    }


def _normalize_station_name(value: str) -> str:
    value = unicodedata.normalize("NFD", value)
    value = "".join(
        character
        for character in value
        if not unicodedata.category(character).startswith("M")
        and character != "\u0640"
    )
    value = re.sub("(?:ال)?محطة", " ", value)
    value = value.translate(
        str.maketrans({"أ": "ا", "إ": "ا", "آ": "ا", "ة": "ه", "ى": "ي"})
    )
    return " ".join(value.casefold().split())


@lru_cache(maxsize=1)
def _load_stations() -> list[dict[str, object]]:
    with COORDINATE_STATIONS_JSON.open(encoding="utf-8") as file:
        records = json.load(file)
    if not isinstance(records, list):
        raise ValueError(f"Invalid station data: {COORDINATE_STATIONS_JSON}")

    metadata_by_name = _load_station_metadata()
    stations = []
    seen_ids = set()
    for record in records:
        if not isinstance(record, dict):
            raise ValueError("Invalid station record in stations.json")
        station_id = record.get("id")
        name = record.get("name")
        lat = record.get("lat")
        lng = record.get("lng")
        if (
            not isinstance(station_id, str)
            or not station_id
            or not isinstance(name, str)
            or not name.strip()
            or (lat is None) != (lng is None)
        ):
            raise ValueError(
                f"Station {station_id!r} has invalid id, name, or coordinates"
            )
        if lat is not None and (
            isinstance(lat, bool)
            or isinstance(lng, bool)
            or not isinstance(lat, (int, float))
            or not isinstance(lng, (int, float))
            or not math.isfinite(lat)
            or not math.isfinite(lng)
        ):
            raise ValueError(f"Station {station_id!r} has invalid coordinates")
        if station_id in seen_ids:
            continue
        seen_ids.add(station_id)
        metadata = metadata_by_name.get(_normalize_station_name(name), {})
        station = {
            "id": station_id,
            "name": name,
            "name_ar": name,
            "name_en": metadata.get("name_en", name),
            "city": metadata.get("city", ""),
            "governorate": metadata.get("governorate", ""),
            "last_updated": metadata.get("last_updated", ""),
            "country": metadata.get("country", "EG"),
            "lat": lat,
            "lng": lng,
            "types": metadata.get("types", []),
            "source": metadata.get("source", "unknown"),
        }
        for optional_key in ("source_ref", "region", "lit", "is_demo"):
            if optional_key in metadata:
                station[optional_key] = metadata[optional_key]
        stations.append(station)
    return stations


@app.get("/stations")
def get_stations() -> list[dict[str, object]]:
    return _load_stations()


def _read_csv(path: Path) -> list[dict[str, str]]:
    with path.open(encoding="utf-8-sig", newline="") as file:
        return list(csv.DictReader(file))


def _parse_gtfs_time(value: str) -> int:
    hours, minutes, seconds = (int(part) for part in value.split(":"))
    return hours * 3600 + minutes * 60 + seconds


def _format_gtfs_time(value: int) -> str:
    hours, remainder = divmod(value, 3600)
    minutes = remainder // 60
    return f"{hours:02d}:{minutes:02d}"


def _load_station_data() -> dict[str, tuple[str, set[str]]]:
    stop_ids_by_name: dict[str, set[str]] = defaultdict(set)
    for stop in _read_csv(GTFS_DIR / "stops.txt"):
        stop_ids_by_name[stop["stop_name"].strip().casefold()].add(stop["stop_id"])

    metro_codes: dict[str, tuple[str, str]] = {}
    for station in _read_csv(TRANSLATOR_CSV):
        line = station["line"]
        if line not in {"M1", "M2"}:
            continue
        stop_ids = stop_ids_by_name.get(station["name_en"].strip().casefold())
        if stop_ids:
            metro_codes[station["station_code"]] = (line, set(stop_ids))
    return metro_codes


def _station_aliases(code: str) -> list[str]:
    aliases = [code]
    name = _STATION_NAMES.get(code) or code_to_name(code)
    if name not in aliases:
        aliases.append(name)
    translated_code = name_to_code(name)
    if translated_code not in aliases:
        aliases.append(translated_code)
    return aliases


@lru_cache(maxsize=1)
def _load_rail_network() -> tuple[
    dict[str, dict[str, object]],
    dict[str, list[tuple[str, str, float | None]]],
    dict[str, str],
    dict[str, str],
]:
    with STATIONS_JSON.open(encoding="utf-8") as file:
        dataset = json.load(file)

    stations_by_id: dict[str, dict[str, object]] = {}
    corridors: dict[str, list[tuple[int, str]]] = defaultdict(list)
    aliases_by_name: dict[str, set[str]] = defaultdict(set)
    for record in dataset.get("stations", []):
        if (
            not isinstance(record, dict)
            or "train" not in record.get("types", [])
            or not isinstance(record.get("id"), str)
        ):
            continue
        station_id = record["id"]
        match = re.fullmatch(r"(enr-[a-z0-9-]+)-(\d+)", station_id)
        if match is None:
            continue
        line_id, sequence = match.groups()
        stations_by_id[station_id] = record
        corridors[line_id].append((int(sequence), station_id))
        for name_key in ("name_ar", "name_en"):
            name = record.get(name_key)
            if isinstance(name, str) and name.strip():
                aliases_by_name[_normalize_station_name(name)].add(station_id)

    graph: dict[str, list[tuple[str, str, float | None]]] = defaultdict(list)
    for line_id, corridor in corridors.items():
        ordered_station_ids = [
            station_id for _, station_id in sorted(corridor)
        ]
        for first_id, second_id in zip(
            ordered_station_ids, ordered_station_ids[1:]
        ):
            distance = _station_distance_km(
                stations_by_id[first_id], stations_by_id[second_id]
            )
            graph[first_id].append((second_id, line_id, distance))
            graph[second_id].append((first_id, line_id, distance))

    for alias in ("Abu Qorgas", "Abu Qirqas", "Abu Qurqas"):
        aliases_by_name[_normalize_station_name(alias)].add(
            "enr-cairo-aswan-023"
        )

    unique_aliases = {
        name: next(iter(station_ids))
        for name, station_ids in aliases_by_name.items()
        if len(station_ids) == 1
    }
    with COORDINATE_STATIONS_JSON.open(encoding="utf-8") as file:
        coordinate_records = json.load(file)
    legacy_codes = {
        record["id"]: unique_aliases[_normalize_station_name(record["name"])]
        for record in coordinate_records
        if isinstance(record, dict)
        and isinstance(record.get("id"), str)
        and isinstance(record.get("name"), str)
        and _normalize_station_name(record["name"]) in unique_aliases
    }
    return stations_by_id, dict(graph), unique_aliases, legacy_codes


def _station_distance_km(
    first: dict[str, object], second: dict[str, object]
) -> float | None:
    latitude = first.get("lat")
    longitude = first.get("lng")
    destination_latitude = second.get("lat")
    destination_longitude = second.get("lng")
    if not all(
        isinstance(value, (int, float)) and not isinstance(value, bool)
        for value in (latitude, longitude, destination_latitude, destination_longitude)
    ):
        return None
    return _haversine_km(
        float(latitude),
        float(longitude),
        float(destination_latitude),
        float(destination_longitude),
    )


def _haversine_km(
    latitude: float, longitude: float, destination_latitude: float, destination_longitude: float
) -> float:
    earth_radius_km = 6371.0
    latitude_delta = math.radians(destination_latitude - latitude)
    longitude_delta = math.radians(destination_longitude - longitude)
    haversine = (
        math.sin(latitude_delta / 2) ** 2
        + math.cos(math.radians(latitude))
        * math.cos(math.radians(destination_latitude))
        * math.sin(longitude_delta / 2) ** 2
    )
    return earth_radius_km * 2 * math.asin(math.sqrt(haversine))


def _resolve_rail_station_id(code: str) -> str | None:
    stations_by_id, _, aliases_by_name, legacy_codes = _load_rail_network()
    if code in stations_by_id:
        return code
    if code in legacy_codes:
        return legacy_codes[code]
    legacy_id = _LEGACY_RAIL_STATION_IDS.get(code)
    if legacy_id in stations_by_id:
        return legacy_id
    name = _STATION_NAMES.get(code, code)
    return aliases_by_name.get(_normalize_station_name(name))


def _rail_trip_options(from_code: str, to_code: str) -> list[dict[str, object]]:
    if from_code == to_code:
        return []

    stations_by_id, graph, _, _ = _load_rail_network()
    origin_id = _resolve_rail_station_id(from_code)
    destination_id = _resolve_rail_station_id(to_code)
    if (
        origin_id is None
        or destination_id is None
        or origin_id == destination_id
    ):
        return []

    distances = {origin_id: 0.0}
    previous: dict[str, tuple[str, str, float | None]] = {}
    queue = [(0.0, origin_id)]
    while queue:
        distance_so_far, station_id = heapq.heappop(queue)
        if distance_so_far != distances.get(station_id):
            continue
        if station_id == destination_id:
            break
        for neighbor_id, line_id, segment_distance in graph.get(station_id, []):
            next_distance = distance_so_far + (
                segment_distance if segment_distance is not None else 1.0
            )
            if next_distance >= distances.get(neighbor_id, math.inf):
                continue
            distances[neighbor_id] = next_distance
            previous[neighbor_id] = (station_id, line_id, segment_distance)
            heapq.heappush(queue, (next_distance, neighbor_id))

    if destination_id not in previous:
        return []

    reversed_path = [destination_id]
    reversed_edges = []
    current_id = destination_id
    while current_id != origin_id:
        previous_id, line_id, segment_distance = previous[current_id]
        reversed_edges.append((previous_id, current_id, line_id, segment_distance))
        reversed_path.append(previous_id)
        current_id = previous_id
    station_ids = list(reversed(reversed_path))
    edges = list(reversed(reversed_edges))

    leg_groups: list[dict[str, object]] = []
    for first_id, second_id, line_id, segment_distance in edges:
        if not leg_groups or leg_groups[-1]["line_id"] != line_id:
            leg_groups.append(
                {
                    "line_id": line_id,
                    "station_ids": [first_id, second_id],
                    "distances": [segment_distance],
                }
            )
        else:
            leg_groups[-1]["station_ids"].append(second_id)
            leg_groups[-1]["distances"].append(segment_distance)

    def distance_for(group: dict[str, object]) -> float | None:
        segment_distances = group["distances"]
        if any(distance is None for distance in segment_distances):
            return None
        return sum(segment_distances)

    def leg_for(group: dict[str, object]) -> dict[str, object]:
        leg_station_ids = group["station_ids"]
        leg_distance = distance_for(group)
        line_id = group["line_id"]
        leg_duration = (
            math.ceil(leg_distance * 1.15 / 70 * 60)
            if leg_distance is not None
            else None
        )
        return {
            "from_code": leg_station_ids[0],
            "to_code": leg_station_ids[-1],
            "line": line_id.removeprefix("enr-").replace("-", " ").title(),
            "station_ids": leg_station_ids,
            "distance_km": round(leg_distance, 1) if leg_distance is not None else None,
            "duration_min": leg_duration,
        }

    distance_km = distance_for(
        {
            "distances": [edge[3] for edge in edges],
        }
    )
    duration_min = (
        math.ceil(distance_km * 1.15 / 70 * 60)
        if distance_km is not None
        else None
    )
    legs = [leg_for(group) for group in leg_groups]
    line_ids = [str(group["line_id"]) for group in leg_groups]
    transfer_city = None
    if len(leg_groups) > 1:
        transfer_station_id = leg_groups[0]["station_ids"][-1]
        transfer_city = stations_by_id[transfer_station_id].get("city")

    origin = stations_by_id[origin_id]
    destination = stations_by_id[destination_id]
    return [
        {
            "from_code": from_code,
            "from_name_ar": origin.get("name_ar", from_code),
            "to_code": to_code,
            "to_name_ar": destination.get("name_ar", to_code),
            "line": line_ids[0].removeprefix("enr-").replace("-", " ").title()
            if len(line_ids) == 1
            else " / ".join(
                line_id.removeprefix("enr-").replace("-", " ").title()
                for line_id in line_ids
            ),
            "duration_min": duration_min,
            "distance_km": round(distance_km, 1) if distance_km is not None else None,
            "transfers": len(legs) - 1,
            "transfer_city": transfer_city,
            "station_ids": station_ids,
            "legs": legs,
            "estimated": True,
        }
    ]


def _verified_trip_options(
    request: Request, from_code: str, to_code: str
) -> list[dict[str, str | int]]:
    store = request.app.state.backend_store
    for origin in _station_aliases(from_code):
        for destination in _station_aliases(to_code):
            if origin == destination:
                continue
            trips = passenger_trip_options(store, origin, destination)
            if not trips:
                continue
            from_name = _STATION_NAMES.get(from_code) or code_to_name(origin)
            to_name = _STATION_NAMES.get(to_code) or code_to_name(destination)
            for trip in trips:
                trip.update(
                    from_code=from_code,
                    from_name_ar=from_name,
                    to_code=to_code,
                    to_name_ar=to_name,
                )
            return trips
    return []


_METRO_CODES = _load_station_data()
_ROUTES = {route["route_id"]: route for route in _read_csv(GTFS_DIR / "routes.txt")}
_TRIPS = {trip["trip_id"]: trip for trip in _read_csv(GTFS_DIR / "trips.txt")}

_STOP_TIMES: dict[str, list[dict[str, str]]] = defaultdict(list)
for stop_time in _read_csv(GTFS_DIR / "stop_times.txt"):
    _STOP_TIMES[stop_time["trip_id"]].append(stop_time)
for stop_times in _STOP_TIMES.values():
    stop_times.sort(key=lambda row: int(row["stop_sequence"]))

_FREQUENCIES: dict[str, list[dict[str, str]]] = defaultdict(list)
for frequency in _read_csv(GTFS_DIR / "frequencies.txt"):
    _FREQUENCIES[frequency["trip_id"]].append(frequency)


def _trip_times(
    trip_id: str,
    stop_times: list[dict[str, str]],
    from_stop_ids: set[str],
    to_stop_ids: set[str],
) -> list[tuple[int, int]]:
    from_index = next(
        (i for i, row in enumerate(stop_times) if row["stop_id"] in from_stop_ids),
        None,
    )
    if from_index is None:
        return []

    to_index = next(
        (
            i
            for i, row in enumerate(stop_times)
            if i > from_index and row["stop_id"] in to_stop_ids
        ),
        None,
    )
    if to_index is None:
        return []

    from_stop = stop_times[from_index]
    to_stop = stop_times[to_index]
    base_departure = _parse_gtfs_time(
        from_stop["departure_time"] or from_stop["arrival_time"]
    )
    base_arrival = _parse_gtfs_time(to_stop["arrival_time"])

    frequencies = _FREQUENCIES.get(trip_id)
    if not frequencies:
        return [(base_departure, base_arrival)]

    first_stop = stop_times[0]
    base_trip_start = _parse_gtfs_time(
        first_stop["departure_time"] or first_stop["arrival_time"]
    )
    scheduled_times = []
    for frequency in frequencies:
        start = _parse_gtfs_time(frequency["start_time"])
        end = _parse_gtfs_time(frequency["end_time"])
        headway = int(frequency["headway_secs"])
        while start < end:
            offset = start - base_trip_start
            scheduled_times.append((base_departure + offset, base_arrival + offset))
            start += headway
    return scheduled_times


@app.get("/trips")
def get_trips(
    request: Request,
    from_code: str = Query(...),
    to_code: str = Query(...),
) -> list[dict[str, object]]:
    from_station = _METRO_CODES.get(from_code)
    to_station = _METRO_CODES.get(to_code)
    journeys: dict[tuple[int, int, str], dict[str, str | int]] = {}

    if (
        from_code != to_code
        and from_station is not None
        and to_station is not None
        and from_station[0] == to_station[0]
    ):
        from_line, from_stop_ids = from_station
        to_line, to_stop_ids = to_station
        for trip_id, trip in _TRIPS.items():
            route = _ROUTES.get(trip["route_id"])
            stop_times = _STOP_TIMES.get(trip_id)
            if (
                route is None
                or stop_times is None
                or route["route_short_name"] != from_line
                or route["route_short_name"] != to_line
            ):
                continue

            for departure, arrival in _trip_times(
                trip_id, stop_times, from_stop_ids, to_stop_ids
            ):
                if arrival <= departure:
                    continue
                key = (departure, arrival, route["route_short_name"])
                journeys[key] = {
                    "from_code": from_code,
                    "from_name_ar": code_to_name(from_code),
                    "to_code": to_code,
                    "to_name_ar": code_to_name(to_code),
                    "line": route["route_short_name"],
                    "duration_min": (arrival - departure + 30) // 60,
                    "transfers": 0,
                    "departure_time": _format_gtfs_time(departure),
                    "arrival_time": _format_gtfs_time(arrival),
                }

    for trip in _verified_trip_options(request, from_code, to_code):
        hour, minute = (int(part) for part in trip["departure_time"].split(":"))
        departure = hour * 3600 + minute * 60
        arrival = departure + int(trip["duration_min"]) * 60
        key = (departure, arrival, str(trip["line"]))
        journeys.setdefault(key, trip)

    results: list[dict[str, object]] = list(journeys.values())
    results.extend(_rail_trip_options(from_code, to_code))
    return sorted(
        results,
        key=lambda journey: (
            journey.get("duration_min")
            if isinstance(journey.get("duration_min"), (int, float))
            else math.inf,
            journey.get("distance_km")
            if isinstance(journey.get("distance_km"), (int, float))
            else math.inf,
            str(journey.get("departure_time", "")),
        ),
    )


app.include_router(backend_router)
