"""FastAPI service for schedule-derived operational pressure predictions."""
from collections import defaultdict
from contextlib import asynccontextmanager
from datetime import date
import heapq
import json
import math
from pathlib import Path
import re
import unicodedata
from typing import Literal

import uvicorn
from fastapi import FastAPI, HTTPException, Request
from pydantic import BaseModel, Field

from src.operational_pressure import load_operational_model, predict_operational_pressure

TRANSIT_NETWORK_PATH = (
    Path(__file__).resolve().parents[2]
    / "app"
    / "assets"
    / "data"
    / "transit_network.json"
)


class PredictionRequest(BaseModel):
    station_id: str = Field(min_length=1)
    date: date
    hour: int = Field(ge=5, le=23)
    day_of_week: int | None = Field(default=None, ge=0, le=6)
    is_holiday: bool | None = None


class PredictionResponse(BaseModel):
    scheduled_trips_per_hour: int | None
    operational_pressure: Literal["low", "medium", "high"]
    confidence: float
    data_source: Literal["gtfs_real", "rule_estimated"]


class RouteChatRequest(BaseModel):
    question: str = Field(min_length=1, max_length=500)


def _normalize_station_name(value: str) -> str:
    value = unicodedata.normalize("NFKC", value).casefold()
    value = "".join(
        character
        for character in value
        if unicodedata.category(character) != "Mn" and character != "ـ"
    )
    value = value.translate(
        str.maketrans({"أ": "ا", "إ": "ا", "آ": "ا", "ى": "ي", "ة": "ه"})
    )
    value = re.sub(r"^(?:محطة مترو|محطه مترو|محطة|محطه|مترو)\s*", "", value)
    for suffix in (" subway station", " metro station", " station"):
        if value.endswith(suffix):
            value = value[: -len(suffix)]
    return " ".join(re.sub(r"[^\w]+", " ", value).split())


_STATION_ALIASES = {
    _normalize_station_name("مصر الجديدة"): _normalize_station_name("هليوبوليس"),
    _normalize_station_name("heliopolis"): _normalize_station_name("هليوبوليس"),
}

_CITY_DATA = {
    "cairo": {
        "name": "القاهرة",
        "latitude": 30.0444,
        "longitude": 31.2357,
        "has_metro": True,
    },
    "minya": {
        "name": "المنيا",
        "latitude": 28.1099,
        "longitude": 30.7503,
        "has_metro": False,
    },
    "assiut": {
        "name": "أسيوط",
        "latitude": 27.1809,
        "longitude": 31.1837,
        "has_metro": False,
    },
    "alexandria": {
        "name": "الإسكندرية",
        "latitude": 31.2001,
        "longitude": 29.9187,
        "has_metro": False,
    },
    "giza": {
        "name": "الجيزة",
        "latitude": 30.0131,
        "longitude": 31.2089,
        "has_metro": True,
    },
}
_CITY_ALIAS_TO_KEY = {
    _normalize_station_name(alias): city_key
    for city_key, aliases in {
        "cairo": ("القاهرة", "القاهره", "Cairo", "Greater Cairo"),
        "minya": ("المنيا", "Minya", "El Minya"),
        "assiut": ("أسيوط", "اسيوط", "Assiut", "Asyut"),
        "alexandria": ("الإسكندرية", "الاسكندرية", "اسكندرية", "Alexandria"),
        "giza": ("الجيزة", "الجيزه", "Giza"),
    }.items()
    for alias in aliases
}


def _load_transit_network() -> dict:
    with TRANSIT_NETWORK_PATH.open(encoding="utf-8") as file:
        network = json.load(file)
    if not isinstance(network, dict) or not isinstance(network.get("stations"), list):
        raise ValueError(f"Invalid local transit network: {TRANSIT_NETWORK_PATH}")
    return network


def _route_graph(network: dict):
    stations = {station["id"]: station for station in network["stations"]}
    route_lines = {
        route["id"]: f"M{route['ref']}"
        for route in network.get("routes", [])
        if route.get("mode") == "subway" and str(route.get("ref", "")).isdigit()
    }
    station_lines = {
        station_id: route_lines[station["route_id"]]
        for station_id, station in stations.items()
        if station.get("route_id") in route_lines
    }
    graph: dict[tuple[str, str], list[tuple[tuple[str, str], bool]]] = defaultdict(list)

    def add_edge(
        first: tuple[str, str], second: tuple[str, str], is_transfer: bool
    ) -> None:
        graph[first].append((second, is_transfer))
        graph[second].append((first, is_transfer))

    for route in network.get("routes", []):
        line = route_lines.get(route.get("id"))
        if line is None:
            continue
        for direction in route.get("directions", []):
            route_stations = [
                (station_id, line)
                for station_id in direction
                if station_id in station_lines
                and station_lines[station_id] == line
            ]
            for first, second in zip(route_stations, route_stations[1:]):
                add_edge(first, second, False)

    for transfer in network.get("transfers", []):
        first_id = transfer.get("from_station_id")
        second_id = transfer.get("to_station_id")
        first_line = station_lines.get(first_id)
        second_line = station_lines.get(second_id)
        if first_line is None or second_line is None or first_line == second_line:
            continue
        add_edge((first_id, first_line), (second_id, second_line), True)

    names: dict[str, set[str]] = defaultdict(set)
    for station_id, station in stations.items():
        if station_id not in station_lines:
            continue
        for name in (station.get("name_ar", ""), station.get("name_en", "")):
            normalized = _normalize_station_name(name)
            if normalized:
                names[normalized].add(station_id)
    return stations, station_lines, graph, names


def _parse_route_question(question: str) -> tuple[str, str] | None:
    question = " ".join(_normalize_station_name(question).split()).strip()

    match = re.search(
        r"(?:ازاي|ازاى|كيف)\s+(?:اروح|اذهب)\s+(.+?)\s+من\s+(.+)$",
        question,
    )
    if match is not None:
        destination, origin = match.groups()
        return origin.strip(), destination.strip()

    match = re.search(
        r"(?:عايز|اريد|ممكن)?\s*(?:اروح|اذهب|روح)\s+(.+?)"
        r"\s+و(?:انا|اني)\s+في\s+(.+)$",
        question,
    )
    if match is not None:
        destination, origin = match.groups()
        return origin.strip(), destination.strip()

    match = re.search(
        r"(?:انا|اني)\s+في\s+(.+?)\s+و?(?:عايز|اريد)\s+"
        r"(?:اروح|اذهب)\s+(.+)$",
        question,
    )
    if match is not None:
        origin, destination = match.groups()
        return origin.strip(), destination.strip()

    match = re.search(
        r"من\s+(.+?)\s+(?:الى|الي|ل)\s*(.+)$",
        question,
    )
    if match is None:
        match = re.search(r"from\s+(.+?)\s+to\s+(.+)$", question, re.IGNORECASE)
    if match is None:
        city_matches = []
        for alias, city_key in sorted(
            _CITY_ALIAS_TO_KEY.items(),
            key=lambda item: len(item[0]),
            reverse=True,
        ):
            for city_match in re.finditer(
                rf"(?<![\w]){re.escape(alias)}(?![\w])",
                question,
            ):
                city_matches.append(
                    (city_match.start(), city_match.end(), city_key)
                )
        city_matches.sort(key=lambda item: (item[0], -(item[1] - item[0])))
        selected = []
        for candidate in city_matches:
            if all(
                candidate[1] <= existing[0] or candidate[0] >= existing[1]
                for existing in selected
            ):
                selected.append(candidate)
        selected.sort(key=lambda item: item[0])
        if len(selected) < 2:
            return None
        first_city = _CITY_DATA[selected[0][2]]["name"]
        second_city = _CITY_DATA[selected[1][2]]["name"]
        return first_city, second_city

    origin, destination = (part.strip() for part in match.groups())
    return (origin, destination) if origin and destination else None


def _city_key(query: str) -> str | None:
    return _CITY_ALIAS_TO_KEY.get(_normalize_station_name(query))


def _distance_meters(
    latitude1: float,
    longitude1: float,
    latitude2: float,
    longitude2: float,
) -> float:
    earth_radius_meters = 6_371_000
    first_latitude = math.radians(latitude1)
    second_latitude = math.radians(latitude2)
    latitude_delta = math.radians(latitude2 - latitude1)
    longitude_delta = math.radians(longitude2 - longitude1)
    value = (
        math.sin(latitude_delta / 2) ** 2
        + math.cos(first_latitude)
        * math.cos(second_latitude)
        * math.sin(longitude_delta / 2) ** 2
    )
    return earth_radius_meters * 2 * math.atan2(
        math.sqrt(value),
        math.sqrt(1 - min(value, 1)),
    )


def _nearest_metro_station(
    city_key: str,
    stations: dict,
    station_lines: dict[str, str],
) -> str | None:
    city = _CITY_DATA[city_key]
    candidates = []
    for station_id in station_lines:
        station = stations.get(station_id)
        if station is None:
            continue
        latitude = station.get("lat")
        longitude = station.get("lng")
        if not isinstance(latitude, (int, float)) or not isinstance(
            longitude, (int, float)
        ):
            continue
        candidates.append(
            (
                _distance_meters(
                    city["latitude"],
                    city["longitude"],
                    latitude,
                    longitude,
                ),
                station_id,
            )
        )
    return min(candidates)[1] if candidates else None


def _station_candidates(query: str, names: dict[str, set[str]]) -> set[str]:
    normalized = _normalize_station_name(query)
    normalized = _STATION_ALIASES.get(normalized, normalized)
    candidates = names.get(normalized, set())
    if not candidates and normalized.startswith("ال"):
        candidates = names.get(normalized[2:], set())
    elif not candidates and normalized:
        candidates = names.get(f"ال{normalized}", set())
    return set(candidates)


def _resolve_endpoint(
    query: str,
    stations: dict,
    station_lines: dict[str, str],
    names: dict[str, set[str]],
) -> tuple[set[str], str | None]:
    city_key = _city_key(query)
    if city_key is not None:
        nearest = _nearest_metro_station(city_key, stations, station_lines)
        return ({nearest} if nearest is not None else set()), city_key
    return _station_candidates(query, names), None


def _station_label(station: dict) -> str:
    return re.sub(
        r"^(?:محطة مترو|محطه مترو|محطة|محطه)\s*",
        "",
        station.get("name_ar", "").strip(),
    )


def _unavailable_route_reply(
    origin: str | None,
    destination: str | None,
    source: str,
) -> dict:
    return {
        "route_found": False,
        "reply": (
            "لم أتمكن من تحديد مسار. اكتب السؤال بصيغة: "
            "من محطة البداية إلى محطة الوصول."
        ),
        "origin": origin,
        "destination": destination,
        "lines": [],
        "stations_count": 0,
        "duration_min": None,
        "transfers": 0,
        "steps": [],
        "duration_note": "المدة تقديرية وليست جدولًا لحظيًا.",
        "source": source,
    }


def _plan_route(question: str, network: dict) -> dict:
    parsed = _parse_route_question(question)
    source = str(network.get("meta", {}).get("source", "OpenStreetMap"))
    if parsed is None:
        return _unavailable_route_reply(None, None, source)

    origin_query, destination_query = parsed
    stations, station_lines, graph, names = _route_graph(network)
    origins, origin_city_key = _resolve_endpoint(
        origin_query,
        stations,
        station_lines,
        names,
    )
    destinations, destination_city_key = _resolve_endpoint(
        destination_query,
        stations,
        station_lines,
        names,
    )
    origin_nodes = {
        (station_id, station_lines[station_id])
        for station_id in origins
        if station_id in station_lines
    }
    destination_nodes = {
        (station_id, station_lines[station_id])
        for station_id in destinations
        if station_id in station_lines
    }
    if not origin_nodes or not destination_nodes:
        return _unavailable_route_reply(origin_query, destination_query, source)

    best: dict[tuple[str, str], tuple[int, int, int]] = {}
    previous: dict[tuple[str, str], tuple[tuple[str, str], bool]] = {}
    queue: list[tuple[int, int, int, tuple[str, str]]] = []
    for node in origin_nodes:
        best[node] = (0, 0, 0)
        heapq.heappush(queue, (0, 0, 0, node))

    destination_node = None
    while queue:
        duration, transfers, stations_count, node = heapq.heappop(queue)
        if best.get(node) != (duration, transfers, stations_count):
            continue
        if node in destination_nodes:
            destination_node = node
            break
        for neighbor, is_transfer in graph.get(node, []):
            next_cost = (
                duration + (5 if is_transfer else 2),
                transfers + int(is_transfer),
                stations_count + int(not is_transfer),
            )
            if next_cost >= best.get(neighbor, (10**9, 10**9, 10**9)):
                continue
            best[neighbor] = next_cost
            previous[neighbor] = (node, is_transfer)
            heapq.heappush(queue, (*next_cost, neighbor))

    if destination_node is None:
        return _unavailable_route_reply(origin_query, destination_query, source)

    edges = []
    node = destination_node
    while node in previous:
        prior, is_transfer = previous[node]
        edges.append((prior, node, is_transfer))
        node = prior
    edges.reverse()
    origin_node = node
    steps = []
    segment_start = None
    segment_end = None
    segment_line = None
    segment_stations = 0

    def append_segment() -> None:
        if segment_stations == 0 or segment_start is None or segment_end is None:
            return
        steps.append(
            {
                "line": segment_line,
                "from": _station_label(stations[segment_start[0]]),
                "to": _station_label(stations[segment_end[0]]),
                "stations": segment_stations,
            }
        )

    for prior, current, is_transfer in edges:
        if is_transfer:
            append_segment()
            segment_start = current
            segment_end = None
            segment_line = current[1]
            segment_stations = 0
        else:
            if segment_start is None:
                segment_start = prior
                segment_line = current[1]
            segment_end = current
            segment_stations += 1
    append_segment()

    metro_origin_name = _station_label(stations[origin_node[0]])
    metro_destination_name = _station_label(stations[destination_node[0]])
    origin_name = (
        _CITY_DATA[origin_city_key]["name"]
        if origin_city_key is not None
        else metro_origin_name
    )
    destination_name = (
        _CITY_DATA[destination_city_key]["name"]
        if destination_city_key is not None
        else metro_destination_name
    )
    if (
        destination_city_key is None
        and _normalize_station_name(destination_query)
        == _normalize_station_name("مصر الجديدة")
    ):
        destination_name = "مصر الجديدة (هليوبوليس)"

    if steps:
        steps[-1]["to"] = (
            metro_destination_name
            if destination_city_key is not None
            else destination_name
        )
    metro_route_text = "، ثم ".join(
        f"الخط {step['line']} من {step['from']} إلى {step['to']} "
        f"({step['stations']} محطة)"
        for step in steps
    )
    duration, transfer_count, station_count = best[destination_node]
    lines = list(dict.fromkeys(step["line"] for step in steps))
    has_non_metro_city = any(
        city_key is not None and not _CITY_DATA[city_key]["has_metro"]
        for city_key in (origin_city_key, destination_city_key)
    )
    duration_note = (
        "مدة المترو تقديرية ولا تشمل المواصلات بين المحافظات؛ "
        "مواعيد المواصلات البرية غير متاحة."
        if has_non_metro_city
        else "المسار من شبكة محطات OpenStreetMap المحلية؛ "
        "المدة تقديرية وليست جدولًا لحظيًا."
    )

    if origin_city_key is None and destination_city_key is None:
        reply = (
            f"من {origin_name} إلى {destination_name}: "
            f"{metro_route_text}. "
        )
    else:
        reply = f"من {origin_name} إلى {destination_name}: "
        if origin_city_key is not None:
            origin_city = _CITY_DATA[origin_city_key]
            if origin_city["has_metro"]:
                reply += (
                    f"ابدأ من أقرب محطة مترو مناسبة للمسار، "
                    f"{metro_origin_name}. "
                )
            else:
                reply += (
                    f"{origin_name} مفيهاش مترو، أقرب محطة مترو ليك هي "
                    f"{metro_origin_name}. اركب مواصلة من {origin_name} "
                    f"ل{metro_origin_name} (مواعيدها غير متاحة)، "
                    "وبعدين اركب المترو: "
                )
        else:
            reply += "اركب المترو: "
        reply += f"{metro_route_text}."
        if destination_city_key is not None:
            destination_city = _CITY_DATA[destination_city_key]
            if destination_city["has_metro"]:
                reply += (
                    f" توصل لأقرب محطة مترو مناسبة في {destination_name}، "
                    f"{metro_destination_name}."
                )
            else:
                reply += (
                    f" بعد المترو، اركب مواصلة من {metro_destination_name} "
                    f"إلى {destination_name} (مواعيدها غير متاحة)."
                )

    reply += (
        f" عدد المحطات بالمترو: {station_count}، "
        f"المدة التقريبية: {duration} دقيقة، "
        f"والتبديلات: {transfer_count}. {duration_note}"
    )
    return {
        "route_found": True,
        "reply": reply,
        "origin": origin_name,
        "destination": destination_name,
        "lines": lines,
        "stations_count": station_count,
        "duration_min": duration,
        "transfers": transfer_count,
        "steps": steps,
        "duration_note": duration_note,
        "source": source,
    }


@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.artifact = load_operational_model()
    app.state.transit_network = _load_transit_network()
    yield


app = FastAPI(title="TransitSync AI Demand Prediction", lifespan=lifespan)


def _resolve_station_id(station_id: str, artifact: dict) -> str:
    if station_id in artifact["station_thresholds"]:
        return station_id

    alias = station_id.strip().lower()
    if alias.startswith("eg-metro-"):
        alias = alias.removeprefix("eg-metro-")
    alias = re.sub(r"[^a-z0-9]+", "-", alias).strip("-")
    matches = sorted(
        entry["station_id"]
        for entry in artifact["station_catalog"]
        if entry["mode"] == "metro"
        and re.sub(r"[^a-z0-9]+", "-", entry["station_name"].lower()).strip("-")
        == alias
    )
    return matches[0] if matches else station_id


@app.get("/health")
def health(request: Request):
    artifact = getattr(request.app.state, "artifact", None)
    if artifact is None or artifact.get("model") is None:
        raise HTTPException(status_code=503, detail="Operational pressure model is not loaded.")
    return {"status": "ok", "operational_pressure_model_loaded": True}


@app.post("/chat/route")
def chat_route(payload: RouteChatRequest, request: Request) -> dict:
    return _plan_route(payload.question, request.app.state.transit_network)


@app.post("/predict", response_model=PredictionResponse)
def predict(payload: PredictionRequest, request: Request):
    artifact = request.app.state.artifact
    try:
        result = predict_operational_pressure(
            station_id=_resolve_station_id(payload.station_id, artifact),
            day=payload.date,
            hour=payload.hour,
            day_of_week=(
                payload.day_of_week
                if payload.day_of_week is not None
                else payload.date.weekday()
            ),
            is_holiday=(
                payload.is_holiday
                if payload.is_holiday is not None
                else payload.date.isoformat() in artifact["candidate_holiday_dates"]
            ),
            artifact=artifact,
        )
    except ValueError as error:
        raise HTTPException(status_code=422, detail=str(error)) from error
    return PredictionResponse(
        scheduled_trips_per_hour=result["scheduled_trips_per_hour"],
        operational_pressure=result["operational_pressure"],
        confidence=result["confidence"],
        data_source=result["data_source"],
    )


if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8001)
