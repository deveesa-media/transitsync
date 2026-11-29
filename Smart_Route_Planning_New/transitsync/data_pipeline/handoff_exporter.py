"""Export Backend handoff artifacts: crosswalks, importable GTFS bundle, and test fixtures."""

from __future__ import annotations

import csv
import json
import shutil
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, List

from transitsync.data_pipeline.multimodal_catalog import MultiModalCatalogBuilder
from transitsync.data_pipeline.providers import (
    BRTProvider,
    ENRProvider,
    GTFSProvider,
    MonorailProvider,
)
from transitsync.models.transit_models import TransportMode
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.utils.time_utils import seconds_to_time

DEFAULT_SERVICE_DATE = "2026-11-27"
DEFAULT_METRO_DATE = "2025-06-02"


def _canonical_station_key(mode: str, name: str) -> str:
    slug = "_".join(name.strip().lower().replace("-", " ").split())
    return f"{mode.lower()}:{slug}"


def export_crosswalks(catalog, out_dir: Path) -> Dict[str, Path]:
    """Export separated station and route crosswalk CSVs with canonical Backend IDs."""
    out_dir.mkdir(parents=True, exist_ok=True)
    stations_path = out_dir / "stations_crosswalk.csv"
    routes_path = out_dir / "routes_crosswalk.csv"

    station_rows: List[List[Any]] = []
    for stop_id, st in sorted(
        catalog.stations.items(),
        key=lambda item: (item[1].mode, item[1].name, item[0]),
    ):
        gtfs_stop_id = stop_id if st.mode == TransportMode.METRO.value else ""
        station_rows.append(
            [
                stop_id,
                _canonical_station_key(st.mode, st.name),
                st.mode,
                st.name,
                st.name_ar,
                gtfs_stop_id,
                "",  # flutter_station_id (to be populated by Flutter team or mapped 1:1 to canonical_stop_id)
                "",  # ai_station_id (to be populated by AI team or mapped 1:1 to canonical_stop_id)
                st.parent_station,
                "|".join(st.line_ids),
                st.lat,
                st.lon,
                st.operational_status.value,
                st.data_source_id or "",
            ]
        )

    with stations_path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "canonical_stop_id",
                "canonical_station_key",
                "mode",
                "stop_name_en",
                "stop_name_ar",
                "gtfs_stop_id",
                "flutter_station_id",
                "ai_station_id",
                "parent_station",
                "line_ids",
                "stop_lat",
                "stop_lon",
                "operational_status",
                "data_source_id",
            ]
        )
        writer.writerows(station_rows)

    route_rows: List[List[Any]] = []
    for route_id, r in sorted(
        catalog.routes.items(),
        key=lambda item: (item[1].get("mode", ""), item[0]),
    ):
        mode = r.get("mode", "")
        gtfs_route_id = route_id if mode == TransportMode.METRO.value else ""
        route_rows.append(
            [
                route_id,
                mode,
                r.get("short_name", route_id),
                r.get("long_name", route_id),
                r.get("route_type", ""),
                gtfs_route_id,
                "",  # flutter_route_id
                "",  # ai_route_id
                r.get("operational_status", "operational"),
                r.get("data_source_id") or "",
            ]
        )

    with routes_path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "canonical_route_id",
                "mode",
                "short_name",
                "long_name",
                "route_type",
                "gtfs_route_id",
                "flutter_route_id",
                "ai_route_id",
                "operational_status",
                "data_source_id",
            ]
        )
        writer.writerows(route_rows)

    readme_path = out_dir / "README.md"
    readme_path.write_text(
        "# IDs Crosswalk (Backend Canonical <-> GTFS <-> Flutter <-> AI)\n\n"
        "- `stations_crosswalk.csv`: Maps every stop/platform (`canonical_stop_id`, `canonical_station_key`) "
        "across all 4 modes (183 routable stops + 13 `testing` West Nile Monorail stops).\n"
        "- `routes_crosswalk.csv`: Maps all 10 routes/corridors (`canonical_route_id`).\n"
        "- `canonical_stop_id` and `canonical_route_id` are the authoritative IDs used by the Backend Routing API "
        "(`/stops`, `/modes`, `/journeys/search`, `/multimodal/journeys/search`).\n"
        "- `gtfs_stop_id` and `gtfs_route_id` are pre-filled for Cairo Metro GTFS (`data/raw/`).\n"
        "- `flutter_station_id`, `ai_station_id`, `flutter_route_id`, and `ai_route_id` are reserved columns "
        "ready to be filled with the external Flutter and AI team IDs (or set equal to `canonical_*_id` if those "
        "teams consume `/stops` and `/modes` directly).\n",
        encoding="utf-8",
    )

    return {
        "stations": stations_path,
        "routes": routes_path,
        "readme": readme_path,
    }


def export_importable_gtfs(
    catalog,
    transfer_manager,
    raw_gtfs_dir: Path,
    out_dir: Path,
) -> Path:
    """
    Export a unified, directly importable GTFS-compatible dataset covering all
    routable schedules, stops, calendar, exceptions schema, transfers, fares,
    and source provenance for ``catalog.service_date``.
    """
    out_dir.mkdir(parents=True, exist_ok=True)

    # 1. agency.txt
    with (out_dir / "agency.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["agency_id", "agency_name", "agency_url", "agency_timezone", "agency_lang"])
        writer.writerow(["NAT", "Cairo Metro (NAT)", "https://cairometro.gov.eg/", "Africa/Cairo", "en"])
        writer.writerow(["ENR", "Egyptian National Railways", "https://enr.gov.eg/", "Africa/Cairo", "en"])
        writer.writerow(["NAT_MONO", "Cairo Monorail (NAT)", "https://www.nat.gov.eg/", "Africa/Cairo", "en"])
        writer.writerow(["ECBRT", "Cairo Ring Road BRT (ECBRT)", "https://www.sis.gov.eg/", "Africa/Cairo", "en"])

    # 2. stops.txt (all stations including operational_status & source provenance)
    with (out_dir / "stops.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "stop_id",
                "stop_name",
                "stop_name_ar",
                "stop_lat",
                "stop_lon",
                "zone_id",
                "parent_station",
                "mode",
                "operational_status",
                "data_source_id",
            ]
        )
        for stop_id, st in sorted(catalog.stations.items()):
            writer.writerow(
                [
                    stop_id,
                    st.name,
                    st.name_ar,
                    st.lat,
                    st.lon,
                    st.zone_id,
                    st.parent_station,
                    st.mode,
                    st.operational_status.value,
                    st.data_source_id or "",
                ]
            )

    # 3. routes.txt
    with (out_dir / "routes.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "route_id",
                "agency_id",
                "route_short_name",
                "route_long_name",
                "route_desc",
                "route_type",
                "mode",
                "operational_status",
                "data_source_id",
            ]
        )
        for route_id, r in sorted(catalog.routes.items()):
            mode = r.get("mode", "")
            agency = r.get("agency_id") or (
                "NAT" if mode == "Metro" else "ENR" if mode == "Rail" else "ECBRT" if mode == "BRT" else "NAT_MONO"
            )
            writer.writerow(
                [
                    route_id,
                    agency,
                    r.get("short_name", route_id),
                    r.get("long_name", route_id),
                    r.get("desc", ""),
                    r.get("route_type", 1),
                    mode,
                    r.get("operational_status", "operational"),
                    r.get("data_source_id") or "",
                ]
            )

    # 4. calendar.txt & calendar_dates.txt (schema included; Metro base + unified service)
    with (out_dir / "calendar.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "service_id",
                "monday",
                "tuesday",
                "wednesday",
                "thursday",
                "friday",
                "saturday",
                "sunday",
                "start_date",
                "end_date",
            ]
        )
        compact_date = catalog.service_date.replace("-", "")
        writer.writerow(["MULTIMODAL_DAILY", 1, 1, 1, 1, 1, 1, 1, compact_date, compact_date])

    with (out_dir / "calendar_dates.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["service_id", "date", "exception_type"])

    # 5. trips.txt & stop_times.txt (materialized from catalog.connections for direct import)
    trips_conns: Dict[str, List[Any]] = defaultdict(list)
    for conn in catalog.connections:
        trips_conns[conn.trip_id].append(conn)

    with (out_dir / "trips.txt").open("w", newline="", encoding="utf-8") as fh_trips, (
        out_dir / "stop_times.txt"
    ).open("w", newline="", encoding="utf-8") as fh_st:
        t_writer = csv.writer(fh_trips)
        s_writer = csv.writer(fh_st)

        t_writer.writerow(
            [
                "route_id",
                "service_id",
                "trip_id",
                "trip_headsign",
                "mode",
                "schedule_source",
                "data_source_id",
                "is_estimated",
                "is_synthetic",
            ]
        )
        s_writer.writerow(
            [
                "trip_id",
                "arrival_time",
                "departure_time",
                "stop_id",
                "stop_sequence",
            ]
        )

        for trip_id in sorted(trips_conns):
            conns = sorted(
                trips_conns[trip_id],
                key=lambda c: (c.dep_seq if c.dep_seq is not None else 0, c.dep_time),
            )
            first = conns[0]
            t_writer.writerow(
                [
                    first.route_id,
                    "MULTIMODAL_DAILY",
                    trip_id,
                    first.headsign or "",
                    first.mode,
                    first.schedule_source,
                    first.data_source_id or "",
                    1 if any(c.is_estimated for c in conns) else 0,
                    1 if any(c.is_synthetic for c in conns) else 0,
                ]
            )

            # Reconstruct ordered stop_times rows from consecutive connections
            for idx, c in enumerate(conns):
                dep_seq = c.dep_seq if c.dep_seq is not None else idx + 1
                dep_str = seconds_to_time(c.dep_time)
                arr_str = dep_str if idx == 0 else seconds_to_time(conns[idx - 1].arr_time)
                s_writer.writerow([trip_id, arr_str, dep_str, c.dep_stop, dep_seq])
            last = conns[-1]
            last_seq = last.arr_seq if last.arr_seq is not None else len(conns) + 1
            last_arr = seconds_to_time(last.arr_time)
            s_writer.writerow([trip_id, last_arr, last_arr, last.arr_stop, last_seq])

    # 6. transfers.txt (all resolved platform + intra-Metro walk + curated intermodal edges)
    transfer_rows: List[List[Any]] = []
    seen_pairs = set()
    for from_stop in sorted(catalog.routable_stops):
        for edge in transfer_manager.get_transfers_from(from_stop):
            pair = (edge.from_stop, edge.to_stop)
            if pair in seen_pairs:
                continue
            seen_pairs.add(pair)
            gtfs_type = 2
            transfer_rows.append(
                [
                    edge.from_stop,
                    edge.to_stop,
                    gtfs_type,
                    edge.min_transfer_time_sec,
                    edge.duration_sec,
                    edge.distance_m,
                    edge.transfer_type,
                ]
            )

    with (out_dir / "transfers.txt").open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(
            [
                "from_stop_id",
                "to_stop_id",
                "transfer_type",
                "min_transfer_time",
                "duration_sec",
                "distance_m",
                "transitsync_transfer_type",
            ]
        )
        writer.writerows(transfer_rows)

    # 7. Fares (copy Metro GTFS fare_attributes.txt & fare_rules.txt directly)
    for fare_file in ("fare_attributes.txt", "fare_rules.txt"):
        src = raw_gtfs_dir / fare_file
        if src.exists():
            shutil.copyfile(src, out_dir / fare_file)

    # 8. sources.json (complete provenance registry)
    sources_payload = {
        "service_date": catalog.service_date,
        "is_realtime": False,
        "sources": [ds.to_dict() for ds in sorted(catalog.data_sources.values(), key=lambda d: d.source_id)],
    }
    (out_dir / "sources.json").write_text(
        json.dumps(sources_payload, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    (out_dir / "README.md").write_text(
        f"# Importable Unified GTFS Snapshot ({catalog.service_date})\n\n"
        "Materialized GTFS-compatible export across all 4 TransitSync modes "
        "(Cairo Metro L1/L2, ENR Rail, Cairo Monorail, and Cairo Ring Road BRT):\n\n"
        "- `agency.txt`, `stops.txt`, `routes.txt`: Unified network inventory (including `operational_status` & `data_source_id`).\n"
        "- `calendar.txt`, `calendar_dates.txt`: Service calendar & calendar exceptions schema.\n"
        "- `trips.txt`, `stop_times.txt`: Materialized trips & stop schedules with `is_estimated` and `is_synthetic` provenance.\n"
        "- `transfers.txt`: Intra-station platforms, Metro walkable footpaths, and verified inter-modal interchanges.\n"
        "- `fare_attributes.txt`, `fare_rules.txt`: Cairo Metro GTFS fare rules (`8-20 EGP`).\n"
        "- `sources.json`: Source provenance (`source_id`, `is_estimated`, `is_synthetic`, `is_realtime=false`).\n\n"
        "Regenerate for any target date with:\n"
        "```powershell\n"
        ".\\.venv\\Scripts\\python.exe -m transitsync.data_pipeline.handoff_exporter\n"
        "```\n",
        encoding="utf-8",
    )

    return out_dir


def _summarize_journey(j: Dict[str, Any]) -> Dict[str, Any]:
    return {
        "rank": j["rank"],
        "preference": j["preference"],
        "is_realtime": j["is_realtime"],
        "has_estimated_legs": j["has_estimated_legs"],
        "departure_time": j["departure_time"],
        "arrival_time": j["arrival_time"],
        "crosses_midnight": j["crosses_midnight"],
        "fare": j["fare"],
        "metrics": j["metrics"],
        "legs": [
            {
                "type": leg["type"],
                "mode": leg["mode"],
                "route_id": leg.get("route_id"),
                "from_stop_id": leg.get("from_stop_id"),
                "from_stop_name": leg.get("from_stop_name"),
                "to_stop_id": leg.get("to_stop_id"),
                "to_stop_name": leg.get("to_stop_name"),
                "departure_time": leg["departure_time"],
                "arrival_time": leg["arrival_time"],
                "duration_sec": leg["duration_sec"],
                "is_estimated": leg.get("is_estimated", False),
                "is_synthetic": leg.get("is_synthetic", False),
                "data_source_id": leg.get("data_source_id"),
            }
            for leg in j["legs"]
        ],
    }


def export_expected_test_cases(
    metro_service: RoutePlanningService,
    mm_service: RoutePlanningService,
    out_path: Path,
) -> Path:
    """Run verified reference queries and save expected inputs/outputs as JSON."""
    out_path.parent.mkdir(parents=True, exist_ok=True)
    cases: List[Dict[str, Any]] = []

    def add_search_case(
        case_id: str,
        category: str,
        description: str,
        service: RoutePlanningService,
        endpoint: str,
        req: Dict[str, Any],
    ) -> None:
        try:
            res = service.search_journeys(
                departure_time=req["departure_time"],
                origin_id=req.get("origin_id"),
                destination_id=req.get("destination_id"),
                origin_name=req.get("origin_name"),
                destination_name=req.get("destination_name"),
                origin_lat=req.get("origin_lat"),
                origin_lon=req.get("origin_lon"),
                destination_lat=req.get("destination_lat"),
                destination_lon=req.get("destination_lon"),
                service_date=req.get("service_date"),
                preference=req.get("preference", "fastest"),
                max_alternatives=req.get("max_alternatives", 3),
                min_transfer_time_sec=req.get("min_transfer_time_sec"),
                max_walk_distance_m=req.get("max_walk_distance_m", 1200.0),
                allowed_modes=set(req["allowed_modes"]) if req.get("allowed_modes") is not None else None,
            )
            alts = res["alternatives"]
            cases.append(
                {
                    "case_id": case_id,
                    "category": category,
                    "description": description,
                    "endpoint": endpoint,
                    "request": req,
                    "expected_http_status": 200 if alts else 404,
                    "expected_alternatives_count": len(alts),
                    "expected_alternatives": [_summarize_journey(a) for a in alts],
                }
            )
        except LocationNotFoundError as exc:
            cases.append(
                {
                    "case_id": case_id,
                    "category": category,
                    "description": description,
                    "endpoint": endpoint,
                    "request": req,
                    "expected_http_status": 404,
                    "expected_error": str(exc),
                    "expected_alternatives_count": 0,
                    "expected_alternatives": [],
                }
            )

    # 1. Direct journey (0 transfers)
    add_search_case(
        case_id="direct_metro_no_transfer",
        category="no_transfer",
        description="Direct Metro L1 trip from Helwan to Sadat with 0 transfers.",
        service=metro_service,
        endpoint="POST /journeys/search",
        req={
            "origin_id": "sideboard.axed.redouble",
            "destination_id": "wedding.painter.apparatus",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_METRO_DATE,
            "preference": "fastest",
            "max_alternatives": 3,
        },
    )

    # 2. Intra-Metro transfer with alternatives (Sadat vs Al-Shohadaa)
    add_search_case(
        case_id="metro_with_transfer_alternatives",
        category="with_transfer",
        description="Helwan (L1) to Shubra El-Kheima (L2) producing distinct transfer alternatives.",
        service=metro_service,
        endpoint="POST /journeys/search",
        req={
            "origin_name": "Helwan",
            "destination_name": "Shubra El-Kheima",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_METRO_DATE,
            "preference": "balanced",
            "max_alternatives": 3,
        },
    )

    # 3. Multi-modal journey with transfers (Metro -> BRT -> Monorail)
    add_search_case(
        case_id="multimodal_metro_brt_monorail_transfer",
        category="with_transfer_multimodal",
        description="Sadat (Metro) to Arts and Culture City (Monorail) via BRT interchange with partial Metro fare.",
        service=mm_service,
        endpoint="POST /multimodal/journeys/search",
        req={
            "origin_name": "Sadat",
            "destination_name": "Arts and Culture City",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_SERVICE_DATE,
            "preference": "balanced",
            "max_alternatives": 3,
            "multimodal": True,
        },
    )

    # 4. Midnight-crossing journey
    add_search_case(
        case_id="metro_midnight_crossing",
        category="midnight_crossing",
        description="Late-night Helwan to Sadat departure crossing 24:00:00 (crosses_midnight=true).",
        service=metro_service,
        endpoint="POST /journeys/search",
        req={
            "origin_name": "Helwan",
            "destination_name": "Sadat",
            "departure_time": "23:45:00",
            "service_date": DEFAULT_METRO_DATE,
            "preference": "fastest",
            "max_alternatives": 3,
        },
    )

    # 5. GPS access/egress walking
    add_search_case(
        case_id="gps_coordinates_access_egress",
        category="gps_walk",
        description="Coordinate search near Sadat to Dokki verifying access and egress walking legs.",
        service=mm_service,
        endpoint="POST /multimodal/journeys/search",
        req={
            "origin_lat": 30.0415,
            "origin_lon": 31.2357,
            "destination_name": "Dokki",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_SERVICE_DATE,
            "preference": "fastest",
            "max_alternatives": 3,
            "multimodal": True,
        },
    )

    # 6. No route: after closing hours
    add_search_case(
        case_id="no_route_after_service_hours",
        category="no_route",
        description="Query after last daily Metro departure (25:30:00) returns no feasible route (HTTP 404).",
        service=metro_service,
        endpoint="POST /journeys/search",
        req={
            "origin_name": "Helwan",
            "destination_name": "Sadat",
            "departure_time": "25:30:00",
            "service_date": DEFAULT_METRO_DATE,
            "preference": "fastest",
            "max_alternatives": 3,
        },
    )

    # 7. No route: impossible mode filter
    add_search_case(
        case_id="no_route_impossible_mode_filter",
        category="no_route",
        description="Helwan (Metro) to Justice City (Monorail) restricted to Rail-only returns no route (HTTP 404).",
        service=mm_service,
        endpoint="POST /multimodal/journeys/search",
        req={
            "origin_name": "Helwan",
            "destination_name": "Justice City",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_SERVICE_DATE,
            "allowed_modes": ["Rail"],
            "multimodal": True,
        },
    )

    # 8. No route: non-operational West Nile Monorail station
    add_search_case(
        case_id="no_route_testing_station_rejected",
        category="no_route",
        description="West Nile Monorail station in 'testing' status is gated from passenger routing (HTTP 404).",
        service=mm_service,
        endpoint="POST /multimodal/journeys/search",
        req={
            "origin_name": "El Hosary Square",
            "destination_name": "Sadat",
            "departure_time": "08:00:00",
            "service_date": DEFAULT_SERVICE_DATE,
            "multimodal": True,
        },
    )

    payload = {
        "schema_version": "1.0",
        "generated_for": "TransitSync Backend Integration Verification",
        "cases": cases,
    }
    out_path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return out_path


def generate_all_handoff_artifacts(
    repo_root: Path | None = None,
    service_date: str = DEFAULT_SERVICE_DATE,
) -> Dict[str, Any]:
    root = repo_root or Path(__file__).resolve().parents[2]
    data_dir = root / "data"
    raw_dir = data_dir / "raw"

    metro_service = RoutePlanningService(raw_dir)
    builder = MultiModalCatalogBuilder(
        providers=[
            GTFSProvider(raw_dir, align_out_of_range_dates=True),
            ENRProvider(data_dir / "rail"),
            MonorailProvider(data_dir / "monorail"),
            BRTProvider(data_dir / "brt"),
        ],
        interchanges_path=data_dir / "interchanges" / "transfers.csv",
    )
    mm_service = RoutePlanningService.from_multimodal(builder)
    ctx = mm_service.get_context(service_date)
    assert ctx.catalog is not None

    crosswalk_files = export_crosswalks(ctx.catalog, data_dir / "crosswalk")
    gtfs_export_dir = export_importable_gtfs(
        ctx.catalog,
        ctx.transfer_manager,
        raw_dir,
        data_dir / "export_gtfs",
    )
    fixtures_path = export_expected_test_cases(
        metro_service,
        mm_service,
        root / "tests" / "fixtures" / "expected_test_cases.json",
    )

    return {
        "crosswalk": {k: str(v) for k, v in crosswalk_files.items()},
        "export_gtfs": str(gtfs_export_dir),
        "expected_test_cases": str(fixtures_path),
    }


if __name__ == "__main__":
    summary = generate_all_handoff_artifacts()
    print(json.dumps(summary, indent=2))
