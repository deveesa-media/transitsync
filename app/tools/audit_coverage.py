#!/usr/bin/env python3
"""Summarize Egyptian transit coverage by city and list Minya stations."""

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path


APP_ROOT = Path(__file__).resolve().parents[1]
DATA_PATH = APP_ROOT / "assets" / "data" / "transit_data.json"
TRANSPORT_TYPES = ("metro", "train", "tram", "bus", "microbus", "ferry")


def city_key(value):
    words = value.casefold().replace("-", " ").split()
    if words and words[0] in {"al", "el"}:
        words = words[1:]
    return " ".join(words)


def build_report(dataset):
    coverage = defaultdict(lambda: {"stations": 0, "by_type": Counter(), "lines": 0})

    for station in dataset["stations"]:
        city = station.get("city") or "(empty)"
        entry = coverage[city]
        entry["stations"] += 1
        entry["by_type"].update(set(station.get("types", [])))

    for line in dataset["lines"]:
        city = line.get("city") or "(empty)"
        coverage[city]["lines"] += 1

    governorates = []
    for city, entry in coverage.items():
        governorates.append(
            {
                "city": city,
                "stations": entry["stations"],
                "by_type": {
                    transport_type: entry["by_type"].get(transport_type, 0)
                    for transport_type in TRANSPORT_TYPES
                },
                "lines": entry["lines"],
            }
        )
    governorates.sort(key=lambda entry: (entry["stations"], entry["city"].casefold()))

    minya_stations = [
        {
            "id": station["id"],
            "name_ar": station.get("name_ar", ""),
            "name_en": station.get("name_en", ""),
            "city": station.get("city", ""),
            "lat": station["lat"],
            "lng": station["lng"],
            "types": station.get("types", []),
            "source": station.get("source", ""),
            "source_ref": station.get("source_ref", ""),
        }
        for station in dataset["stations"]
        if city_key(station.get("city", "")) == "minya"
    ]
    return {
        "dataset_counts": dataset["meta"]["counts"],
        "governorates_by_station_count_ascending": governorates,
        "minya_station_count": len(minya_stations),
        "minya_stations": minya_stations,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=DATA_PATH)
    args = parser.parse_args()
    dataset = json.loads(args.input.read_text(encoding="utf-8"))
    print(json.dumps(build_report(dataset), ensure_ascii=True, indent=2))


if __name__ == "__main__":
    main()
