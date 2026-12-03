import csv
import json
import os
from collections import defaultdict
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
    allow_credentials=True,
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
) -> list[dict[str, str | int]]:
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

    return [journeys[key] for key in sorted(journeys)]


app.include_router(backend_router)
