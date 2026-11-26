#!/usr/bin/env python3
"""Audit transit station names and report likely duplicate-name candidates."""

from collections import Counter, defaultdict
import json
from pathlib import Path
import unicodedata


DATA_PATH = Path(__file__).resolve().parents[1] / "assets" / "data" / "transit_data.json"
NAME_FIELDS = ("name_ar", "name_en")


def normalize_name(value):
    normalized = unicodedata.normalize("NFKC", value).casefold()
    return "".join(
        char
        for char in normalized
        if not unicodedata.category(char).startswith(("P", "Z", "M"))
    )


def invalid_reasons(value):
    trimmed = value.strip()
    reasons = []
    if not trimmed:
        return ["empty"]
    if trimmed.isdigit():
        reasons.append("digits_only")
    if "unnamed" in trimmed.casefold():
        reasons.append("unnamed")
    if any(
        unicodedata.category(char).startswith(("S", "C"))
        or char in {"?", "\ufffd"}
        for char in trimmed
    ):
        reasons.append("unusual_symbols_or_controls")
    return reasons


def main():
    dataset = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    stations = dataset["stations"]
    distribution = defaultdict(Counter)
    findings = []
    duplicate_groups = defaultdict(list)

    for station in stations:
        city = station.get("city") or "(empty)"
        source = station.get("source") or "(empty)"
        key = f"{city} | {source}"
        distribution[key]["stations"] += 1

        missing_arabic = not station.get("name_ar", "").strip()
        if missing_arabic:
            distribution[key]["missing_name_ar"] += 1

        reasons = {
            field: invalid_reasons(station.get(field, ""))
            for field in NAME_FIELDS
        }
        reasons = {field: items for field, items in reasons.items() if items}
        if reasons:
            distribution[key]["invalid_names"] += 1
            findings.append(
                {
                    "id": station["id"],
                    "city": city,
                    "source": source,
                    "name_ar": station.get("name_ar", ""),
                    "name_en": station.get("name_en", ""),
                    "reasons": reasons,
                }
            )

        candidate_name = station.get("name_ar", "").strip() or station.get(
            "name_en", ""
        ).strip()
        normalized = normalize_name(candidate_name)
        if normalized:
            duplicate_groups[(city, normalized)].append(station)

    duplicates = []
    for (city, normalized), group in duplicate_groups.items():
        if len(group) < 2:
            continue
        duplicates.append(
            {
                "city": city,
                "normalized_name": normalized,
                "stations": [
                    {
                        "id": station["id"],
                        "name_ar": station.get("name_ar", ""),
                        "name_en": station.get("name_en", ""),
                        "types": station.get("types", []),
                        "source": station.get("source", ""),
                        "lat": station.get("lat"),
                        "lng": station.get("lng"),
                    }
                    for station in group
                ],
            }
        )

    report = {
        "dataset": str(DATA_PATH),
        "station_count": len(stations),
        "missing_name_ar_count": sum(
            1 for station in stations if not station.get("name_ar", "").strip()
        ),
        "invalid_name_station_count": len(findings),
        "duplicate_name_candidate_group_count": len(duplicates),
        "distribution_by_city_and_source": {
            key: dict(sorted(counts.items()))
            for key, counts in sorted(distribution.items())
        },
        "invalid_name_examples": findings,
        "duplicate_name_candidates": duplicates,
    }
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
