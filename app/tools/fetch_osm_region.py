#!/usr/bin/env python3
"""Fetch Minya public-transport features from Overpass; apply only when requested."""

import argparse
from copy import deepcopy
from datetime import datetime, timezone
import json
from pathlib import Path
import shutil
import sys
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

import clean_data


APP_ROOT = Path(__file__).resolve().parents[1]
DATA_PATH = APP_ROOT / "assets" / "data" / "transit_data.json"
SOURCE_CONFIG_PATH = APP_ROOT / "assets" / "data" / "source_config.json"
SOURCE_ID = "osm_eg-minya"
OVERPASS_URL = "https://overpass-api.de/api/interpreter"
FALLBACK_OVERPASS_URLS = (
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",
)
USER_AGENT = (
    "TransitSync/1.0 (https://github.com/deveesa-media/transitsync; "
    "Minya public-transit data import)"
)
QUERY_TIMEOUT_SECONDS = 60
BBOX = "27.6,30.4,28.7,31.4"
ROUTE_MODES = {"train": "train", "bus": "bus", "minibus": "microbus"}
RAILWAY_MODES = {"station": "train", "halt": "train", "tram_stop": "tram"}
STATION_TAG_FILTERS = (
    '["railway"~"^(station|halt|tram_stop)$"]',
    '["public_transport"~"^(station|stop_position|platform)$"]',
    '["highway"="bus_stop"]',
)
SOURCE_INFO_TEMPLATE = {
    "id": SOURCE_ID,
    "name": "Minya public-transport stops and routes from OpenStreetMap",
    "publisher": "OpenStreetMap contributors",
    "url": "https://www.openstreetmap.org/copyright",
    "license": "ODbL 1.0",
    "type": "osm",
    "notes": (
        "Fetched from Overpass API within Minya's administrative area and "
        "the documented fallback bounding box. Community-mapped; coverage "
        "varies. Attribution required: © OpenStreetMap contributors."
    ),
}


def build_query():
    selectors = [
        f"nwr(area.minya){tag};" for tag in STATION_TAG_FILTERS
    ] + [
        f"nwr({BBOX}){tag};" for tag in STATION_TAG_FILTERS
    ]
    selectors.extend(
        [
            'relation(area.minya)["route"~"^(train|bus|minibus)$"];',
            f'relation({BBOX})["route"~"^(train|bus|minibus)$"];',
        ]
    )
    return (
        f"[out:json][timeout:{QUERY_TIMEOUT_SECONDS}];\n"
        '(\n'
        '  area["name:en"~"^(Minya|El Minya|Al Minya)$",i]'
        '["admin_level"~"^(4|5|6)$"];\n'
        '  area["name:ar"="المنيا"]["admin_level"~"^(4|5|6)$"];\n'
        '  area["name"~"^(Minya|El Minya|Al Minya|المنيا)$",i]'
        '["admin_level"~"^(4|5|6)$"];\n'
        ')->.minya;\n'
        '(\n  '
        + "\n  ".join(selectors)
        + "\n);\nout body center;\n>;\nout skel qt;\n"
    )


def overpass_endpoints(custom_endpoints=()):
    return tuple(
        dict.fromkeys((*custom_endpoints, OVERPASS_URL, *FALLBACK_OVERPASS_URLS))
    )


def fetch_overpass(timeout_seconds, endpoints=None):
    body = urlencode({"data": build_query()}).encode("utf-8")
    endpoints = overpass_endpoints() if endpoints is None else endpoints
    failures = []
    for endpoint in endpoints:
        request = Request(
            endpoint,
            data=body,
            headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "User-Agent": USER_AGENT,
            },
            method="POST",
        )
        try:
            with urlopen(request, timeout=timeout_seconds) as response:
                if response.status != 200:
                    raise RuntimeError(
                        f"Overpass returned HTTP {response.status}"
                    )
                return json.loads(response.read().decode("utf-8")), endpoint
        except (HTTPError, URLError, TimeoutError, RuntimeError) as error:
            failures.append(f"{endpoint}: {error}")
    details = "\n".join(failures)
    raise SystemExit(
        f"All Overpass endpoints failed:\n{details}\nNo data was changed. "
        "Retry with: python -B tools\\fetch_osm_region.py --timeout 120"
    )


def _contains_arabic(value):
    return any("\u0600" <= character <= "\u06ff" for character in value)


def _names(tags):
    common_name = tags.get("name", "").strip()
    name_ar = tags.get("name:ar", "").strip()
    name_en = tags.get("name:en", "").strip()
    if common_name and _contains_arabic(common_name) and not name_ar:
        name_ar = common_name
    if common_name and not _contains_arabic(common_name) and not name_en:
        name_en = common_name
    return name_ar, name_en


def _station_modes(tags, inherited_modes):
    modes = set(inherited_modes)
    railway = tags.get("railway")
    if railway in RAILWAY_MODES:
        modes.add(RAILWAY_MODES[railway])
    if railway == "subway" or tags.get("station") == "subway":
        modes.add("metro")
    if tags.get("highway") == "bus_stop" or tags.get("station") == "bus":
        modes.add("bus")
    if tags.get("station") == "train":
        modes.add("train")
    if tags.get("station") == "tram":
        modes.add("tram")
    for tag, mode in (
        ("bus", "bus"),
        ("train", "train"),
        ("tram", "tram"),
        ("subway", "metro"),
    ):
        if tags.get(tag, "").casefold() in {"yes", "1", "true"}:
            modes.add(mode)
    return sorted(modes)


def _is_station_candidate(tags):
    return (
        tags.get("railway") in RAILWAY_MODES
        or tags.get("railway") == "subway"
        or tags.get("public_transport")
        in {"station", "stop_position", "platform"}
        or tags.get("highway") == "bus_stop"
    )


def _element_coordinates(element):
    coordinates = element.get("center", element)
    latitude = coordinates.get("lat")
    longitude = coordinates.get("lon")
    if not isinstance(latitude, (int, float)) or not isinstance(
        longitude, (int, float)
    ):
        return None
    if not -90 <= latitude <= 90 or not -180 <= longitude <= 180:
        return None
    return latitude, longitude


def parse_overpass(elements):
    by_reference = {}
    for element in elements:
        reference = (element["type"], str(element["id"]))
        previous = by_reference.get(reference, {})
        combined = {**previous, **element}
        for key in ("tags", "members", "center", "lat", "lon"):
            if key not in element and key in previous:
                combined[key] = previous[key]
        by_reference[reference] = combined
    elements = list(by_reference.values())
    inherited_modes = {}
    route_relations = []
    for element in elements:
        tags = element.get("tags", {})
        if element["type"] != "relation" or tags.get("route") not in ROUTE_MODES:
            continue
        route_relations.append(element)
        mode = ROUTE_MODES[tags["route"]]
        for member in element.get("members", []):
            role = member.get("role", "").casefold()
            if member.get("type") not in {"node", "way", "relation"}:
                continue
            if role.startswith(("stop", "platform", "station")):
                reference = (member["type"], str(member["ref"]))
                inherited_modes.setdefault(reference, set()).add(mode)

    stations = []
    station_ids_by_reference = {}
    skipped_without_mode = 0
    skipped_without_coordinates = 0
    for element in elements:
        tags = element.get("tags", {})
        if not _is_station_candidate(tags):
            continue
        reference = (element["type"], str(element["id"]))
        modes = _station_modes(tags, inherited_modes.get(reference, set()))
        if not modes:
            skipped_without_mode += 1
            continue
        coordinates = _element_coordinates(element)
        if coordinates is None:
            skipped_without_coordinates += 1
            continue
        name_ar, name_en = _names(tags)
        if not name_ar and not name_en:
            continue
        station_id = f"osm_{element['type']}_{element['id']}"
        station_ids_by_reference[reference] = station_id
        stations.append(
            {
                "id": station_id,
                "name_ar": name_ar,
                "name_en": name_en,
                "city": "Minya",
                "country": "EG",
                "lat": coordinates[0],
                "lng": coordinates[1],
                "types": modes,
                "source": "osm",
                "source_ref": f"{SOURCE_ID}:{element['type']}/{element['id']}",
            }
        )

    lines = []
    unnamed_route_ids = []
    routes_without_two_stops = []
    for relation in route_relations:
        tags = relation.get("tags", {})
        name_ar, name_en = _names(tags)
        if not name_ar and not name_en:
            unnamed_route_ids.append(relation["id"])
            continue
        station_ids = []
        for member in relation.get("members", []):
            role = member.get("role", "").casefold()
            if not role.startswith(("stop", "platform", "station")):
                continue
            station_id = station_ids_by_reference.get(
                (member.get("type"), str(member.get("ref")))
            )
            if station_id and (not station_ids or station_ids[-1] != station_id):
                station_ids.append(station_id)
        if len(set(station_ids)) < 2:
            routes_without_two_stops.append(relation["id"])
            continue
        lines.append(
            {
                "id": f"osm_line_relation_{relation['id']}",
                "code": tags.get("ref", ""),
                "name_ar": name_ar,
                "name_en": name_en,
                "transport_type": ROUTE_MODES[tags["route"]],
                "company": tags.get("operator", ""),
                "city": "Minya",
                "country": "EG",
                "station_ids": station_ids,
                "source": "osm",
                "source_ref": f"{SOURCE_ID}:relation/{relation['id']}",
            }
        )

    return {
        "stations": sorted(stations, key=lambda station: station["id"]),
        "lines": sorted(lines, key=lambda line: line["id"]),
        "skipped_without_mode": skipped_without_mode,
        "skipped_without_coordinates": skipped_without_coordinates,
        "unnamed_route_relation_ids": unnamed_route_ids,
        "route_relation_ids_without_two_stops": routes_without_two_stops,
        "azba_matches": [
            station
            for station in stations
            if any(
                name in station["name_ar"]
                for name in ("العزبة", "العزبه", "عزبة")
            )
            or any(
                name in station["name_en"].casefold()
                for name in ("azba", "ezba", "ezbet", "azbet")
            )
        ],
    }


def _active_source_ids(dataset):
    return {
        record["source_ref"].split(":", 1)[0]
        for key in ("stations", "lines", "routes")
        for record in dataset[key]
        if record.get("source_ref")
    }


def _validate_references(dataset):
    station_ids = {station["id"] for station in dataset["stations"]}
    line_ids = {line["id"] for line in dataset["lines"]}
    orphan_lines = [
        f"{line['id']} -> {station_id}"
        for line in dataset["lines"]
        for station_id in line["station_ids"]
        if station_id not in station_ids
    ]
    orphan_routes = [
        route["id"]
        for route in dataset["routes"]
        if route["from_station_id"] not in station_ids
        or route["to_station_id"] not in station_ids
        or (route.get("line_id") and route["line_id"] not in line_ids)
    ]
    if orphan_lines or orphan_routes:
        raise ValueError(
            f"OSM merge left orphan references: lines={orphan_lines}, "
            f"routes={orphan_routes}"
        )


def merge_fetched_records(dataset, source_config, fetched_stations, fetched_lines):
    existing_station_ids = {station["id"] for station in dataset["stations"]}
    existing_line_ids = {line["id"] for line in dataset["lines"]}
    new_stations = [
        station
        for station in fetched_stations
        if station["id"] not in existing_station_ids
    ]
    new_lines = [
        line for line in fetched_lines if line["id"] not in existing_line_ids
    ]
    dataset["stations"].extend(new_stations)
    dataset["lines"].extend(new_lines)

    duplicate_groups = []
    line_reference_updates = 0
    route_reference_updates = 0
    clusters = clean_data.duplicate_clusters(dataset["stations"])
    if clusters:
        (
            duplicate_groups,
            line_reference_updates,
            route_reference_updates,
        ) = clean_data.remap_references(dataset, clusters)

    active_sources = _active_source_ids(dataset)
    sources_by_id = {source["id"]: source for source in dataset["meta"]["sources"]}
    if SOURCE_ID in active_sources:
        sources_by_id[SOURCE_ID] = {
            **SOURCE_INFO_TEMPLATE,
            "retrieved_at": datetime.now(timezone.utc).date().isoformat(),
        }
    dataset["meta"]["sources"] = [
        source for source in sources_by_id.values() if source["id"] in active_sources
    ]
    dataset["meta"]["counts"] = {
        "stations": len(dataset["stations"]),
        "lines": len(dataset["lines"]),
        "routes": len(dataset["routes"]),
    }
    dataset["meta"]["generated_at"] = datetime.now(timezone.utc).isoformat()
    dataset["meta"]["generator"] = "tools/fetch_osm_region.py"
    source_config["transit_sources"] = deepcopy(dataset["meta"]["sources"])
    _validate_references(dataset)

    return {
        "new_station_ids": [station["id"] for station in new_stations],
        "new_line_ids": [line["id"] for line in new_lines],
        "duplicate_groups_merged": duplicate_groups,
        "line_reference_updates": line_reference_updates,
        "route_reference_updates": route_reference_updates,
        "counts_after": dataset["meta"]["counts"],
        "active_sources": sorted(active_sources),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=DATA_PATH)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--source-config", type=Path, default=SOURCE_CONFIG_PATH)
    parser.add_argument("--timeout", type=int, default=90)
    parser.add_argument(
        "--endpoint",
        action="append",
        default=[],
        metavar="URL",
        help=(
            "try this Overpass endpoint first; may be supplied more than once, "
            "then built-in endpoints are used as fallbacks"
        ),
    )
    parser.add_argument(
        "--apply",
        action="store_true",
        help="merge the fetched records into the dataset and source config",
    )
    args = parser.parse_args()
    if args.timeout < 1:
        parser.error("--timeout must be positive")

    dataset_path = args.input.resolve()
    output_path = (args.output or args.input).resolve()
    source_config_path = args.source_config.resolve()
    dataset = json.loads(dataset_path.read_text(encoding="utf-8"))
    source_config = json.loads(source_config_path.read_text(encoding="utf-8"))
    response, endpoint = fetch_overpass(
        args.timeout,
        endpoints=overpass_endpoints(args.endpoint),
    )
    parsed = parse_overpass(response.get("elements", []))

    report = {
        "overpass_endpoint": endpoint,
        "bbox_fallback": BBOX,
        "apply": args.apply,
        "fetched_station_count": len(parsed["stations"]),
        "fetched_line_count": len(parsed["lines"]),
        "skipped_without_mode": parsed["skipped_without_mode"],
        "skipped_without_coordinates": parsed["skipped_without_coordinates"],
        "unnamed_route_relation_ids": parsed["unnamed_route_relation_ids"],
        "route_relation_ids_without_two_stops": parsed[
            "route_relation_ids_without_two_stops"
        ],
        "azba_matches": parsed["azba_matches"],
        "fetched_stations": parsed["stations"],
        "fetched_lines": parsed["lines"],
    }
    if args.apply:
        if dataset_path == DATA_PATH.resolve() and not clean_data.DEFAULT_BACKUP.exists():
            clean_data.DEFAULT_BACKUP.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dataset_path, clean_data.DEFAULT_BACKUP)
        merge_report = merge_fetched_records(
            dataset,
            source_config,
            parsed["stations"],
            parsed["lines"],
        )
        clean_data.write_json_atomically(output_path, dataset)
        clean_data.write_json_atomically(source_config_path, source_config)
        report["merge"] = merge_report
    print(json.dumps(report, ensure_ascii=True, indent=2))


if __name__ == "__main__":
    main()
