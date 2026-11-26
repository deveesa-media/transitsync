#!/usr/bin/env python3
"""Merge nearby duplicate stations and rewrite their references safely."""

import argparse
from copy import deepcopy
from datetime import datetime, timezone
import json
import math
import os
from pathlib import Path
import shutil

from audit_data import invalid_reasons, normalize_name


APP_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_INPUT = APP_ROOT / "assets" / "data" / "transit_data.json"
DEFAULT_BACKUP = APP_ROOT / "tools" / "backup" / "transit_data.original.json"
DEFAULT_SOURCE_CONFIG = APP_ROOT / "assets" / "data" / "source_config.json"
SOURCE_CONFIG_BACKUP = APP_ROOT / "tools" / "backup" / "source_config.original.json"
SOURCE_PRIORITY = {"official": 0, "open_data": 1, "osm": 2}
TYPE_ORDER = ("metro", "train", "tram", "bus", "microbus", "ferry")
EARTH_RADIUS_METERS = 6_371_000
DUPLICATE_DISTANCE_METERS = 50


def distance_meters(first, second):
    latitude1 = math.radians(first["lat"])
    latitude2 = math.radians(second["lat"])
    delta_latitude = latitude2 - latitude1
    delta_longitude = math.radians(second["lng"] - first["lng"])
    haversine = (
        math.sin(delta_latitude / 2) ** 2
        + math.cos(latitude1)
        * math.cos(latitude2)
        * math.sin(delta_longitude / 2) ** 2
    )
    return 2 * EARTH_RADIUS_METERS * math.asin(math.sqrt(haversine))


def primary_name(station):
    for field in ("name_ar", "name_en"):
        candidate = station.get(field, "").strip()
        if candidate and not invalid_reasons(candidate):
            return candidate
    return ""


def station_order(station):
    return (
        SOURCE_PRIORITY.get(station.get("source"), len(SOURCE_PRIORITY)),
        station["id"],
    )


def duplicate_clusters(stations):
    named_groups = {}
    for station in stations:
        normalized = normalize_name(primary_name(station))
        if normalized:
            named_groups.setdefault((station["country"], normalized), []).append(
                station
            )

    clusters = []
    for (country, normalized), group in sorted(named_groups.items()):
        group_clusters = []
        for station in sorted(group, key=station_order):
            station_types = set(station["types"])
            matching_cluster = next(
                (
                    cluster
                    for cluster in group_clusters
                    if all(
                        station_types.intersection(member["types"])
                        and distance_meters(station, member)
                        < DUPLICATE_DISTANCE_METERS
                        for member in cluster
                    )
                ),
                None,
            )
            if matching_cluster is None:
                group_clusters.append([station])
            else:
                matching_cluster.append(station)
        clusters.extend(
            (country, normalized, cluster)
            for cluster in group_clusters
            if len(cluster) > 1
        )
    return clusters


def merge_group(group):
    ordered = sorted(group, key=station_order)
    merged = deepcopy(ordered[0])

    for field in ("name_ar", "name_en"):
        if not merged.get(field, "").strip():
            merged[field] = next(
                (
                    station[field]
                    for station in ordered[1:]
                    if station.get(field, "").strip()
                ),
                "",
            )

    merged_types = {
        transport_type
        for station in ordered
        for transport_type in station.get("types", [])
    }
    merged["types"] = [
        transport_type
        for transport_type in TYPE_ORDER
        if transport_type in merged_types
    ] + sorted(merged_types.difference(TYPE_ORDER))
    return merged


def remap_references(dataset, clusters):
    station_by_id = {station["id"]: station for station in dataset["stations"]}
    id_mapping = {}
    merged_groups = []
    for _, normalized, group in clusters:
        merged_station = merge_group(group)
        kept_id = merged_station["id"]
        member_ids = [station["id"] for station in group]
        for station_id in member_ids:
            id_mapping[station_id] = kept_id
        merged_groups.append(
            {
                "normalized_name": normalized,
                "kept_id": kept_id,
                "removed_ids": [station_id for station_id in member_ids if station_id != kept_id],
                "types": merged_station["types"],
                "max_distance_m": round(
                    max(
                        distance_meters(first, second)
                        for index, first in enumerate(group)
                        for second in group[index + 1 :]
                    ),
                    3,
                ),
                "members": [
                    {
                        "id": station["id"],
                        "city": station["city"],
                        "source": station["source"],
                        "lat": station["lat"],
                        "lng": station["lng"],
                    }
                    for station in group
                ],
            }
        )
        station_by_id[kept_id] = merged_station

    output_stations = []
    emitted_ids = set()
    for station in dataset["stations"]:
        kept_id = id_mapping.get(station["id"], station["id"])
        if kept_id in emitted_ids:
            continue
        emitted_ids.add(kept_id)
        output_stations.append(station_by_id[kept_id])

    line_reference_updates = 0
    for line in dataset["lines"]:
        remapped = []
        for station_id in line["station_ids"]:
            kept_id = id_mapping.get(station_id, station_id)
            if kept_id != station_id:
                line_reference_updates += 1
            if not remapped or remapped[-1] != kept_id:
                remapped.append(kept_id)
        if len(remapped) < 2:
            raise ValueError(
                f"Deduplication would leave line {line['id']} with fewer than two stations"
            )
        line["station_ids"] = remapped

    route_reference_updates = 0
    for route in dataset["routes"]:
        for field in ("from_station_id", "to_station_id"):
            station_id = route[field]
            kept_id = id_mapping.get(station_id, station_id)
            if kept_id != station_id:
                route_reference_updates += 1
            route[field] = kept_id

    dataset["stations"] = output_stations
    dataset["meta"]["counts"]["stations"] = len(output_stations)
    dataset["meta"]["generated_at"] = datetime.now(timezone.utc).isoformat()
    dataset["meta"]["generator"] = "tools/clean_data.py"
    return merged_groups, line_reference_updates, route_reference_updates


def filter_to_egypt(dataset):
    removed_by_city = {}

    def record_removed(record, kind, fallback_station=None):
        city = record.get("city") or (
            fallback_station.get("city") if fallback_station else None
        )
        country = record.get("country") or (
            fallback_station.get("country") if fallback_station else None
        )
        key = f"{city or '(empty)'} | {country or '(empty)'}"
        removed_by_city.setdefault(
            key, {"stations": 0, "lines": 0, "routes": 0}
        )[kind] += 1

    original_stations = {station["id"]: station for station in dataset["stations"]}
    kept_stations = []
    for station in dataset["stations"]:
        if station["country"] == "EG":
            kept_stations.append(station)
        else:
            record_removed(station, "stations")
    station_ids = {station["id"] for station in kept_stations}

    kept_lines = []
    orphan_station_references_removed = 0
    for line in dataset["lines"]:
        if line["country"] != "EG":
            record_removed(line, "lines")
            continue
        station_ids_for_line = [
            station_id
            for station_id in line["station_ids"]
            if station_id in station_ids
        ]
        orphan_station_references_removed += len(
            line["station_ids"]
        ) - len(station_ids_for_line)
        if len(station_ids_for_line) < 2:
            record_removed(line, "lines")
            continue
        line["station_ids"] = station_ids_for_line
        kept_lines.append(line)
    line_ids = {line["id"] for line in kept_lines}

    kept_routes = []
    for route in dataset["routes"]:
        from_station = original_stations.get(route["from_station_id"])
        to_station = original_stations.get(route["to_station_id"])
        route_country = route.get("country")
        if route_country is None and from_station is not None and to_station is not None:
            if from_station["country"] == to_station["country"]:
                route_country = from_station["country"]
        references_available = (
            route["from_station_id"] in station_ids
            and route["to_station_id"] in station_ids
            and (route.get("line_id") is None or route["line_id"] in line_ids)
        )
        if route_country == "EG" and references_available:
            kept_routes.append(route)
        else:
            record_removed(route, "routes", from_station)

    dataset["stations"] = kept_stations
    dataset["lines"] = kept_lines
    dataset["routes"] = kept_routes
    active_sources = {
        record["source_ref"].split(":", 1)[0]
        for key in ("stations", "lines", "routes")
        for record in dataset[key]
        if record.get("source_ref")
    }
    original_sources = dataset["meta"]["sources"]
    dataset["meta"]["sources"] = [
        source for source in original_sources if source["id"] in active_sources
    ]
    dataset["meta"]["counts"] = {
        "stations": len(kept_stations),
        "lines": len(kept_lines),
        "routes": len(kept_routes),
    }
    dataset["meta"]["generated_at"] = datetime.now(timezone.utc).isoformat()
    dataset["meta"]["generator"] = "tools/clean_data.py --egypt-only"
    return {
        "removed_by_city_and_country": dict(sorted(removed_by_city.items())),
        "orphan_line_station_references_removed": orphan_station_references_removed,
        "source_metadata_before": len(original_sources),
        "source_metadata_after": len(dataset["meta"]["sources"]),
        "removed_source_metadata_ids": [
            source["id"]
            for source in original_sources
            if source["id"] not in active_sources
        ],
    }


def filter_source_configuration(dataset, configuration):
    original_sources = configuration["transit_sources"]
    original_source_ids = {source["id"] for source in original_sources}
    retained_sources = deepcopy(dataset["meta"]["sources"])
    retained_source_ids = {source["id"] for source in retained_sources}
    configuration["transit_sources"] = retained_sources
    return {
        "sources_before": len(original_sources),
        "sources_after": len(configuration["transit_sources"]),
        "removed_source_ids": [
            source["id"]
            for source in original_sources
            if source["id"] not in retained_source_ids
        ],
        "added_source_ids": [
            source["id"]
            for source in retained_sources
            if source["id"] not in original_source_ids
        ],
    }


def write_json_atomically(path, dataset):
    temporary_path = path.with_name(path.name + ".tmp")
    try:
        temporary_path.write_text(
            json.dumps(dataset, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        os.replace(temporary_path, path)
    finally:
        if temporary_path.exists():
            temporary_path.unlink()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT)
    parser.add_argument("--output", type=Path, default=DEFAULT_INPUT)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--egypt-only", action="store_true")
    args = parser.parse_args()

    input_path = args.input.resolve()
    output_path = args.output.resolve()
    backup_path = DEFAULT_BACKUP.resolve()
    backup_path.parent.mkdir(parents=True, exist_ok=True)
    if input_path == DEFAULT_INPUT.resolve() and not backup_path.exists():
        shutil.copy2(input_path, backup_path)

    source_config_path = DEFAULT_SOURCE_CONFIG.resolve()
    if args.egypt_only and not SOURCE_CONFIG_BACKUP.exists():
        shutil.copy2(source_config_path, SOURCE_CONFIG_BACKUP)

    dataset = json.loads(input_path.read_text(encoding="utf-8"))
    before_count = len(dataset["stations"])
    groups = []
    line_updates = 0
    route_updates = 0
    while True:
        clusters = duplicate_clusters(dataset["stations"])
        if not clusters:
            break
        previous_count = len(dataset["stations"])
        merged, line_changes, route_changes = remap_references(dataset, clusters)
        if len(dataset["stations"]) >= previous_count:
            raise RuntimeError("Deduplication did not reduce the station count")
        groups.extend(merged)
        line_updates += line_changes
        route_updates += route_changes

    dedup_counts = {
        "stations": len(dataset["stations"]),
        "lines": len(dataset["lines"]),
        "routes": len(dataset["routes"]),
    }
    filter_report = filter_to_egypt(dataset) if args.egypt_only else None
    source_config = None
    source_config_report = None
    if args.egypt_only:
        source_config = json.loads(source_config_path.read_text(encoding="utf-8"))
        source_config_report = filter_source_configuration(dataset, source_config)

    station_ids = {station["id"] for station in dataset["stations"]}
    orphan_references = [
        f"{line['id']} -> {station_id}"
        for line in dataset["lines"]
        for station_id in line["station_ids"]
        if station_id not in station_ids
    ] + [
        f"{route['id']} -> {station_id}"
        for route in dataset["routes"]
        for station_id in (route["from_station_id"], route["to_station_id"])
        if station_id not in station_ids
    ]
    if orphan_references:
        raise ValueError(f"Deduplication left orphan station references: {orphan_references}")

    report = {
        "input": str(input_path),
        "output": str(output_path),
        "dry_run": args.dry_run,
        "stations_before": before_count,
        "stations_after": len(dataset["stations"]),
        "stations_merged": before_count - len(dataset["stations"]),
        "duplicate_groups": len(groups),
        "line_station_references_remapped": line_updates,
        "route_endpoint_references_remapped": route_updates,
        "egypt_only": args.egypt_only,
        "counts_after_deduplication": dedup_counts,
        "filtered_records": filter_report,
        "source_config": source_config_report,
        "counts_after": dataset["meta"]["counts"],
        "merged_groups": groups,
    }
    if not args.dry_run:
        output_path.parent.mkdir(parents=True, exist_ok=True)
        write_json_atomically(output_path, dataset)
        if source_config is not None:
            write_json_atomically(source_config_path, source_config)
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
