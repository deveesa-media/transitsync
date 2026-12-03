import argparse
import json
import re
from pathlib import Path


PROJECT_ID = "transitsync-bd4f3"
APP_NAME = "transitsync_region_assignment"
REGIONS_FILE = (
    Path(__file__).resolve().parent
    / "app"
    / "lib"
    / "core"
    / "constants"
    / "egypt_regions.dart"
)
REPORT_FILE = Path(__file__).resolve().with_name("dry_run_report.json")

_MAP_PATTERN = re.compile(
    r"const Map<String,\s*List<String>>\s+(?P<name>\w+)\s*=\s*\{"
    r"(?P<body>.*?)\};",
    re.DOTALL,
)
_ENTRY_PATTERN = re.compile(r"'([^']+)'\s*:\s*\[([^\]]*)\]", re.DOTALL)
_NAME_PATTERN = re.compile(r"'([^']+)'")
CENTER_GOVERNORATE_ALIASES = {"الاسكندرية": "الإسكندرية"}
station_aliases = {
    "مطار برج العرب": {
        "governorate": "الإسكندرية",
        "city": "برج العرب",
    },
    "المرج": {"governorate": "القاهرة"},
    "المرج الجديدة": {"governorate": "القاهرة"},
    "عزبة النخل": {"governorate": "القاهرة"},
    "المطرية": {"governorate": "القاهرة"},
    "سيدي جابر": {"governorate": "الإسكندرية"},
    "محرم بك": {"governorate": "الإسكندرية"},
    "المنيب": {"governorate": "الجيزة"},
    "الدقي": {"governorate": "الجيزة"},
    "الجيزة": {"governorate": "الجيزة"},
}


def normalize_name(value):
    normalized = re.sub(r"\s+", " ", value.strip())
    normalized = normalized.translate(str.maketrans({"أ": "ا", "إ": "ا", "آ": "ا"}))
    if normalized.startswith("ال"):
        normalized = normalized[2:]
    return normalized.strip()


def load_region_data(path=REGIONS_FILE):
    source = path.read_text(encoding="utf-8")
    maps = {}
    for match in _MAP_PATTERN.finditer(source):
        entries = {
            key: _NAME_PATTERN.findall(values)
            for key, values in _ENTRY_PATTERN.findall(match.group("body"))
        }
        maps[match.group("name")] = entries
    regions = maps.get("egyptRegions")
    raw_centers = maps.get("egyptCenters")
    if not regions:
        raise ValueError(f"No egyptRegions map found in {path}.")
    if not raw_centers:
        raise ValueError(f"No egyptCenters map found in {path}.")
    centers = {}
    for governorate, center_names in raw_centers.items():
        canonical_governorate = CENTER_GOVERNORATE_ALIASES.get(
            governorate, governorate
        )
        if canonical_governorate in centers:
            raise ValueError(
                f"Duplicate center lists for {canonical_governorate!r}."
            )
        centers[canonical_governorate] = center_names
    if any(not governorates for governorates in regions.values()):
        raise ValueError("Every region must contain at least one governorate.")
    assigned_governorates = [
        governorate
        for governorates in regions.values()
        for governorate in governorates
    ]
    if len(assigned_governorates) != len(set(assigned_governorates)):
        raise ValueError("A governorate appears in more than one region.")
    unknown_governorates = set(centers) - set(assigned_governorates)
    if unknown_governorates:
        raise ValueError(
            "egyptCenters contains governorates missing from egyptRegions: "
            + ", ".join(sorted(unknown_governorates))
        )
    return regions, centers


def build_lookups(regions, centers):
    region_by_governorate = {
        normalize_name(governorate): (governorate, region_name)
        for region_name, governorates in regions.items()
        for governorate in governorates
    }
    governorates_by_center = {}
    for governorate, center_names in centers.items():
        for center_name in center_names:
            matches = governorates_by_center.setdefault(
                normalize_name(center_name), []
            )
            match = (governorate, center_name)
            if match not in matches:
                matches.append(match)
    aliases_by_name = {
        normalize_name(name): values for name, values in station_aliases.items()
    }
    return region_by_governorate, governorates_by_center, aliases_by_name


def classify_station_name(name, region_by_governorate, centers_by_name, aliases):
    normalized_name = normalize_name(name)
    governorate_match = region_by_governorate.get(normalized_name)
    if governorate_match is not None:
        governorate, region = governorate_match
        return {
            "level": "governorate",
            "governorate": governorate,
            "region": region,
            "city": "",
            "match_type": "normalized_governorate",
            "needs_manual_center": False,
        }

    alias = aliases.get(normalized_name)
    if alias is not None:
        governorate_name = alias["governorate"]
        governorate_match = region_by_governorate.get(
            normalize_name(governorate_name)
        )
        if governorate_match is None:
            raise ValueError(
                f"Alias {name!r} references unknown governorate "
                f"{governorate_name!r}."
            )
        governorate, region = governorate_match
        city = alias.get("city", "")
        return {
            "level": "center" if city else "village_or_station",
            "governorate": governorate,
            "region": region,
            "city": city,
            "match_type": "alias_center" if city else "alias_governorate",
            "needs_manual_center": not bool(city),
        }

    center_matches = centers_by_name.get(normalized_name, [])
    if len(center_matches) == 1:
        governorate, city = center_matches[0]
        governorate_match = region_by_governorate[normalize_name(governorate)]
        return {
            "level": "center",
            "governorate": governorate_match[0],
            "region": governorate_match[1],
            "city": city,
            "match_type": "normalized_center",
            "needs_manual_center": False,
        }

    return {
        "level": "village_or_station",
        "governorate": "",
        "region": "",
        "city": "",
        "match_type": "ambiguous_center" if center_matches else "unmatched",
        "needs_manual_center": True,
    }


def load_local_stations(path):
    payload = json.loads(path.read_text(encoding="utf-8"))
    if isinstance(payload, list):
        records = [(None, item) for item in payload]
    elif isinstance(payload, dict):
        records = None
        for key in ("stations", "items", "documents"):
            collection = payload.get(key)
            if isinstance(collection, list):
                records = [(None, item) for item in collection]
                break
            if isinstance(collection, dict):
                records = list(collection.items())
                break
        if records is None:
            if "name" in payload or "data" in payload:
                records = [(None, payload)]
            else:
                records = list(payload.items())
    else:
        raise ValueError("Local JSON must be a station list or object.")

    stations = []
    for index, (key, record) in enumerate(records, start=1):
        if not isinstance(record, dict):
            raise ValueError(f"Local station record {index} must be an object.")
        data = record.get("data")
        if not isinstance(data, dict):
            data = {field: value for field, value in record.items() if field != "id"}
        station_id = record.get("id") or key or f"record-{index}"
        stations.append({"id": str(station_id), "data": data})
    return stations


def firestore_station_records(db):
    for document in db.collection("stations").stream():
        yield {"id": document.id, "data": document.to_dict() or {}}


def save_dry_run_report(report, summary_only, output_file=REPORT_FILE):
    if summary_only:
        summary_fields = {
            "project",
            "source",
            "station_data_source",
            "mode",
            "station_count",
            "classified_count_after_normalization",
            "matched_count",
            "unmatched_count",
            "village_or_station_count",
            "manual_link_count",
            "match_type_counts",
            "center_lists_missing_for_governorates",
            "classified_count_by_governorate",
            "governorates_with_zero_classified_stations",
        }
        report = {
            key: value
            for key, value in report.items()
            if key in summary_fields
        }
        report["summary_only"] = True

    report_json = json.dumps(report, ensure_ascii=False, indent=2)
    output_file.write_text(f"{report_json}\n", encoding="utf-8")
    return report_json


def firestore_client():
    try:
        import firebase_admin
        from firebase_admin import credentials, firestore
        from google.auth.exceptions import DefaultCredentialsError
    except ImportError as error:
        raise RuntimeError(
            "Firebase Admin SDK is missing. Install seed-requirements.txt first."
        ) from error

    try:
        try:
            app = firebase_admin.get_app(APP_NAME)
        except ValueError:
            app = firebase_admin.initialize_app(
                credentials.ApplicationDefault(),
                {"projectId": PROJECT_ID},
                name=APP_NAME,
            )
        client = firestore.client(app=app)
    except DefaultCredentialsError as error:
        raise RuntimeError(
            "Application Default Credentials are not configured; "
            "the Firestore dry-run could not read any documents."
        ) from error
    if app.project_id != PROJECT_ID:
        raise RuntimeError(
            f"Refusing to access project {app.project_id!r}; "
            f"expected {PROJECT_ID!r}."
        )
    return client


def main():
    parser = argparse.ArgumentParser(
        description=(
            "Assign exact governorate/center-name matches using egypt_regions.dart "
            "and egyptCenters. This script is read-only."
        )
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Report exact matches without writing (the default and only mode).",
    )
    parser.add_argument(
        "--local",
        type=Path,
        metavar="FILE",
        help="Read station records from a local JSON file instead of Firestore.",
    )
    parser.add_argument(
        "--summary-only",
        action="store_true",
        help="Print and save aggregate counts without station-level details.",
    )
    args = parser.parse_args()

    regions, centers = load_region_data()
    region_by_governorate, governorates_by_center, aliases = build_lookups(
        regions, centers
    )
    if args.local is not None:
        try:
            station_records = load_local_stations(args.local)
        except (OSError, json.JSONDecodeError, ValueError) as error:
            parser.exit(2, f"ERROR: Could not read local stations: {error}\n")
        source = str(args.local.resolve())
    else:
        try:
            db = firestore_client()
        except RuntimeError as error:
            parser.exit(2, f"ERROR: {error}\n")
        station_records = firestore_station_records(db)
        source = "Firestore stations collection"

    planned_updates = []
    manual_link_stations = []
    classified_count_by_governorate = {
        governorate: 0
        for governorates in regions.values()
        for governorate in governorates
    }
    match_type_counts = {
        "normalized_governorate": 0,
        "normalized_center": 0,
        "alias_center": 0,
        "alias_governorate": 0,
        "ambiguous_center": 0,
        "unmatched": 0,
    }
    total_count = 0
    for station in station_records:
        total_count += 1
        data = station["data"]
        name = data.get("name")
        if not isinstance(name, str):
            name = data.get("name_ar")
        if not isinstance(name, str):
            name = ""
        classification = classify_station_name(
            name,
            region_by_governorate,
            governorates_by_center,
            aliases,
        )
        match_type_counts[classification["match_type"]] += 1
        item = {
            "id": station["id"],
            "name": name,
            "level": classification["level"],
            "region": classification["region"],
            "governorate": classification["governorate"],
            "city": classification["city"],
            "match_type": classification["match_type"],
        }
        planned_updates.append(item)
        if classification["governorate"]:
            classified_count_by_governorate[classification["governorate"]] += 1
        if classification["needs_manual_center"]:
            manual_link_stations.append(
                {
                    "id": station["id"],
                    "name": name,
                    "level": classification["level"],
                    "known_governorate": classification["governorate"],
                    "match_type": classification["match_type"],
                }
            )

    zero_governorates = [
        governorate
        for governorate, count in classified_count_by_governorate.items()
        if count == 0
    ]
    report = {
        "project": PROJECT_ID,
        "source": str(REGIONS_FILE),
        "station_data_source": source,
        "mode": "dry-run",
        "station_count": total_count,
        "classified_count_after_normalization": (
            match_type_counts["normalized_governorate"]
            + match_type_counts["normalized_center"]
            + match_type_counts["alias_center"]
        ),
        "village_or_station_count": match_type_counts["alias_governorate"]
        + match_type_counts["ambiguous_center"]
        + match_type_counts["unmatched"],
        "matched_count": (
            match_type_counts["normalized_governorate"]
            + match_type_counts["normalized_center"]
            + match_type_counts["alias_center"]
            + match_type_counts["alias_governorate"]
        ),
        "unmatched_count": match_type_counts["ambiguous_center"]
        + match_type_counts["unmatched"],
        "manual_link_count": len(manual_link_stations),
        "match_type_counts": match_type_counts,
        "center_lists_missing_for_governorates": sorted(
            set(classified_count_by_governorate) - set(centers)
        ),
        "classified_count_by_governorate": classified_count_by_governorate,
        "governorates_with_zero_classified_stations": zero_governorates,
        "manual_link_stations": manual_link_stations,
        "planned_updates": [
            {key: value for key, value in item.items() if key != "reference"}
            for item in planned_updates
        ],
    }
    report_json = save_dry_run_report(report, args.summary_only)
    print(report_json)
    print(f"Saved dry-run report to {REPORT_FILE}.")
    print("DRY RUN: no Firestore documents were changed.")


if __name__ == "__main__":
    main()
