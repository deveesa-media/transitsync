import json
import math
import os
import re
import socket
import sys
import tempfile
import unicodedata
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


ROOT_DIR = Path(__file__).resolve().parent
STATIONS_PATH = ROOT_DIR / "stations.json"
RAW_PATH = ROOT_DIR / "osm_stations_raw.json"
REPORT_PATH = ROOT_DIR / "stations_coordinates_report.md"
OVERPASS_URL = "https://overpass.openstreetmap.fr/api/interpreter"
OVERPASS_FALLBACK_URL = "https://overpass-api.de/api/interpreter"


class OverpassTimeoutError(RuntimeError):
    pass


def build_query(timeout_seconds: int) -> str:
    # OSM currently names the area in Arabic and exposes Egypt as name:en.
    return f"""[out:json][timeout:{timeout_seconds}];
(
  area["name"="Egypt"]["admin_level"="2"];
  area["name:en"="Egypt"]["admin_level"="2"];
)->.egypt;
(
  node["railway"="station"](area.egypt);
  node["railway"="halt"](area.egypt);
);
out body;"""


def _is_timeout_message(message: str) -> bool:
    return "timeout" in message.lower() or "timed out" in message.lower()


def fetch_overpass(query_timeout: int, endpoint: str = OVERPASS_URL) -> dict:
    query = build_query(query_timeout)
    request = Request(
        endpoint,
        data=urlencode({"data": query}).encode("utf-8"),
        headers={
            "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
            "User-Agent": "TransitSyncStationCoordinateRefresh/1.0",
        },
        method="POST",
    )
    try:
        with urlopen(request, timeout=query_timeout + 45) as response:
            response_body = response.read().decode("utf-8")
    except HTTPError as error:
        response_body = error.read().decode("utf-8", errors="replace")
        message = f"Overpass HTTP {error.code}: {response_body}"
        if error.code in (408, 504) or _is_timeout_message(message):
            raise OverpassTimeoutError(message) from error
        raise RuntimeError(message) from error
    except (TimeoutError, socket.timeout) as error:
        raise OverpassTimeoutError(
            f"Overpass request timed out after {query_timeout} seconds"
        ) from error
    except URLError as error:
        message = str(error.reason)
        if isinstance(error.reason, (TimeoutError, socket.timeout)) or (
            _is_timeout_message(message)
        ):
            raise OverpassTimeoutError(
                f"Overpass request timed out: {message}"
            ) from error
        raise RuntimeError(f"Could not reach Overpass API: {message}") from error

    try:
        payload = json.loads(response_body)
    except json.JSONDecodeError as error:
        if _is_timeout_message(response_body):
            raise OverpassTimeoutError(response_body[:1000]) from error
        raise RuntimeError("Overpass returned invalid JSON") from error

    if not isinstance(payload, dict) or not isinstance(payload.get("elements"), list):
        message = str(payload.get("remark", "Invalid Overpass response"))
        if _is_timeout_message(message):
            raise OverpassTimeoutError(message)
        raise RuntimeError(f"Overpass returned an invalid response: {message}")

    remark = payload.get("remark")
    if isinstance(remark, str) and _is_timeout_message(remark):
        raise OverpassTimeoutError(remark)
    return payload


def fetch_with_timeout_retry() -> dict:
    try:
        return fetch_overpass(120)
    except OverpassTimeoutError as error:
        print(f"Overpass timeout at 120 seconds; retrying with 180: {error}")
        try:
            return fetch_overpass(180)
        except OverpassTimeoutError as retry_error:
            print(
                "Primary Overpass endpoint is still timing out; "
                f"retrying its mirror with timeout 180: {retry_error}"
            )
            return fetch_overpass(180, OVERPASS_FALLBACK_URL)


def normalize_name(value: object) -> str:
    if not isinstance(value, str):
        return ""
    value = unicodedata.normalize("NFD", value)
    value = "".join(
        character
        for character in value
        if not unicodedata.category(character).startswith("M")
        and character != "\u0640"
    )
    value = re.sub("(?:ال)?محطة", " ", value, flags=re.IGNORECASE)
    value = value.translate(
        str.maketrans(
            {
                "أ": "ا",
                "إ": "ا",
                "آ": "ا",
                "ة": "ه",
                "ى": "ي",
            }
        )
    )
    return " ".join(value.casefold().split())


def valid_egypt_coordinates(latitude: object, longitude: object) -> bool:
    if (
        isinstance(latitude, bool)
        or isinstance(longitude, bool)
        or not isinstance(latitude, (int, float))
        or not isinstance(longitude, (int, float))
    ):
        return False
    return (
        math.isfinite(latitude)
        and math.isfinite(longitude)
        and (latitude != 0 or longitude != 0)
        and 22 <= latitude <= 31.7
        and 24.5 <= longitude <= 35
    )


def _osm_display_name(tags: dict, node_id: str) -> str:
    for key in ("name:ar", "name", "name:en"):
        value = tags.get(key)
        if isinstance(value, str) and value.strip():
            return value.strip()
    return f"OSM node {node_id}"


def _osm_matching_name(tags: dict, station_name: str, node_id: str) -> str:
    normalized_station_name = normalize_name(station_name)
    for key in ("name:ar", "name", "name:en"):
        value = tags.get(key)
        if (
            isinstance(value, str)
            and value.strip()
            and normalize_name(value) == normalized_station_name
        ):
            return value.strip()
    return _osm_display_name(tags, node_id)


def merge_station_coordinates(
    stations: list[dict], osm_elements: list[dict]
) -> dict:
    osm_nodes = {}
    name_index = {}
    for element in osm_elements:
        if not isinstance(element, dict) or element.get("type") != "node":
            continue
        node_id = str(element.get("id", ""))
        tags = element.get("tags")
        if not node_id or not isinstance(tags, dict):
            continue
        osm_nodes[node_id] = element
        for key in ("name:ar", "name", "name:en"):
            normalized = normalize_name(tags.get(key))
            if normalized:
                name_index.setdefault(normalized, set()).add(node_id)

    original_coordinates = {}
    seen_ids = set()
    for station in stations:
        if not isinstance(station, dict):
            raise ValueError("stations.json contains a non-object record")
        station_id = station.get("id")
        name = station.get("name")
        if not isinstance(station_id, str) or not isinstance(name, str):
            raise ValueError("Each station must have string id and name fields")
        if station_id in seen_ids:
            raise ValueError(f"Duplicate station id: {station_id}")
        seen_ids.add(station_id)
        latitude = station.get("lat")
        longitude = station.get("lng")
        if (latitude is None) != (longitude is None):
            raise ValueError(f"{name}: latitude and longitude must be paired")
        if latitude is not None:
            if not valid_egypt_coordinates(latitude, longitude):
                raise ValueError(f"{name}: existing coordinates are invalid")
            original_coordinates[station_id] = (latitude, longitude)

    added = []
    ambiguous = []
    unmatched = []
    invalid_matches = []
    name_differences = []

    for station in stations:
        if station.get("lat") is not None:
            continue

        station_name = station["name"]
        candidate_ids = name_index.get(normalize_name(station_name), set())
        if not candidate_ids:
            unmatched.append({"name": station_name, "reason": None})
            continue
        if len(candidate_ids) > 1:
            candidates = sorted(
                (
                    {
                        "id": node_id,
                        "name": _osm_matching_name(
                            osm_nodes[node_id].get("tags", {}),
                            station_name,
                            node_id,
                        ),
                    }
                    for node_id in candidate_ids
                ),
                key=lambda candidate: (candidate["name"], candidate["id"]),
            )
            ambiguous.append({"name": station_name, "candidates": candidates})
            continue

        node_id = next(iter(candidate_ids))
        element = osm_nodes[node_id]
        latitude = element.get("lat")
        longitude = element.get("lon")
        tags = element.get("tags", {})
        osm_name = _osm_matching_name(tags, station_name, node_id)
        if not valid_egypt_coordinates(latitude, longitude):
            reason = (
                f"OSM node {node_id} coordinates are missing, zero, "
                "or outside the requested Egypt bounds"
            )
            unmatched.append({"name": station_name, "reason": reason})
            invalid_matches.append(
                {"station": station_name, "osm_name": osm_name, "reason": reason}
            )
            continue

        station["lat"] = latitude
        station["lng"] = longitude
        added.append(
            {
                "station": station_name,
                "osm_name": osm_name,
                "latitude": latitude,
                "longitude": longitude,
            }
        )
        if station_name != osm_name:
            name_differences.append(
                {"station": station_name, "osm_name": osm_name}
            )

    for station in stations:
        station_id = station["id"]
        previous = original_coordinates.get(station_id)
        if previous is not None and (
            station.get("lat"), station.get("lng")
        ) != previous:
            raise ValueError(f"{station['name']}: existing coordinates changed")
        latitude = station.get("lat")
        longitude = station.get("lng")
        if (latitude is None) != (longitude is None):
            raise ValueError(f"{station['name']}: result has unpaired coordinates")
        if latitude is not None and not valid_egypt_coordinates(latitude, longitude):
            raise ValueError(f"{station['name']}: result coordinates are invalid")

    if len(ambiguous) + len(unmatched) != sum(
        station.get("lat") is None for station in stations
    ):
        raise ValueError("Blank station totals do not match classifications")

    return {
        "added": added,
        "ambiguous": ambiguous,
        "unmatched": unmatched,
        "invalid_matches": invalid_matches,
        "name_differences": name_differences,
        "existing_count": len(original_coordinates),
        "coordinate_count": sum(station.get("lat") is not None for station in stations),
    }


def build_report(stations: list[dict], result: dict) -> str:
    blank_count = sum(station.get("lat") is None for station in stations)
    lines = [
        "# Station coordinate merge report",
        "",
        "## Summary",
        "",
        "| Result | Count |",
        "|---|---:|",
        f"| Total stations | {len(stations)} |",
        f"| Existing coordinates preserved | {result['existing_count']} |",
        f"| Unique Overpass matches added | {len(result['added'])} |",
        f"| Stations with coordinates after Overpass | {result['coordinate_count']} |",
        f"| Stations still blank | {blank_count} |",
        f"| Ambiguous Overpass matches | {len(result['ambiguous'])} |",
        f"| No unique valid match | {len(result['unmatched'])} |",
        "",
        "Existing coordinates were preserved. New coordinates were accepted only "
        "for one uniquely matching OSM node and only when inside the requested "
        "Egypt bounds (latitude 22–31.7, longitude 24.5–35).",
        "",
        "The requested `name=\"Egypt\"` area selector returned no nodes because "
        "the current OSM area uses `name=\"مصر\"` and `name:en=\"Egypt\"`. "
        "The query keeps the requested selector and includes the English-name "
        "selector as a fallback.",
        "",
        "Source: Overpass API, OpenStreetMap contributors (ODbL 1.0). "
        "Nominatim was not used. `transit_data.json` was not modified.",
        "",
        "## Ambiguous matches left blank",
        "",
    ]
    if result["ambiguous"]:
        for match in result["ambiguous"]:
            candidates = "; ".join(
                f"{item['name']} (node {item['id']})"
                for item in match["candidates"]
            )
            lines.append(f"- {match['name']} — {candidates}")
    else:
        lines.append("- None")

    lines.extend(["", "## No unique valid match; left blank", ""])
    if result["unmatched"]:
        for match in result["unmatched"]:
            suffix = f" — {match['reason']}" if match["reason"] else ""
            lines.append(f"- {match['name']}{suffix}")
    else:
        lines.append("- None")

    lines.extend(["", "## OSM names differing from stations.json", ""])
    if result["name_differences"]:
        lines.extend(
            f"- `{match['station']}` → `{match['osm_name']}`"
            for match in result["name_differences"]
        )
    else:
        lines.append("- None")

    return "\n".join(lines) + "\n"


def _write_json_temp(path: Path, payload: object) -> Path:
    with tempfile.NamedTemporaryFile(
        mode="w",
        encoding="utf-8",
        dir=path.parent,
        prefix=f".{path.name}.",
        suffix=".tmp",
        delete=False,
    ) as temporary:
        json.dump(payload, temporary, ensure_ascii=False, indent=2)
        temporary.write("\n")
        return Path(temporary.name)


def save_raw_response(payload: dict) -> None:
    raw_temp = _write_json_temp(RAW_PATH, payload)
    os.replace(raw_temp, RAW_PATH)


def update_files(payload: dict) -> dict:
    if not STATIONS_PATH.is_file():
        raise FileNotFoundError(f"Missing station file: {STATIONS_PATH}")
    stations = json.loads(STATIONS_PATH.read_text(encoding="utf-8-sig"))
    if not isinstance(stations, list) or not stations:
        raise ValueError("stations.json must contain a non-empty JSON list")

    elements = payload["elements"]
    if any(not isinstance(element, dict) for element in elements):
        raise ValueError("Overpass returned a malformed station element")

    result = merge_station_coordinates(stations, elements)
    report = build_report(stations, result)
    stations_temp = _write_json_temp(STATIONS_PATH, stations)
    report_temp = None
    try:
        report_temp = REPORT_PATH.with_name(f".{REPORT_PATH.name}.tmp")
        report_temp.write_text(report, encoding="utf-8")
        checked = json.loads(stations_temp.read_text(encoding="utf-8"))
        if len(checked) != len(stations):
            raise ValueError("Temporary stations.json failed validation")
        if sum(item.get("lat") is not None for item in checked) != result[
            "coordinate_count"
        ]:
            raise ValueError("Temporary stations.json coordinate count mismatch")
        os.replace(stations_temp, STATIONS_PATH)
        os.replace(report_temp, REPORT_PATH)
    finally:
        for temporary in (stations_temp, report_temp):
            if temporary is not None and temporary.exists():
                temporary.unlink()
    return result


def main() -> int:
    payload = fetch_with_timeout_retry()
    save_raw_response(payload)
    if not payload["elements"]:
        raise RuntimeError("Overpass returned no station nodes; files not updated")
    print(f"Fetched {len(payload['elements'])} OSM station/halt nodes")
    result = update_files(payload)
    print(
        "Coordinates: "
        f"{result['coordinate_count']} populated, "
        f"{len(result['ambiguous']) + len(result['unmatched'])} blank "
        f"({len(result['ambiguous'])} ambiguous, "
        f"{len(result['unmatched'])} without a unique valid match)"
    )
    print(f"Added from Overpass: {len(result['added'])}")
    print(f"Report: {REPORT_PATH}")
    print(f"Raw response: {RAW_PATH}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1) from error
