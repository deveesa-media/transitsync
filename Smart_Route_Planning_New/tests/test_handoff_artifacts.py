"""Verification tests for Backend handoff artifacts (crosswalks, spec, GTFS export, fixtures, provenance)."""

from __future__ import annotations

import json
from pathlib import Path

import pandas as pd
from fastapi.testclient import TestClient

from transitsync.backend.main import app
from transitsync.data_pipeline.gtfs_parser import GTFSParser

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data"
CROSSWALK_DIR = DATA_DIR / "crosswalk"
EXPORT_GTFS_DIR = DATA_DIR / "export_gtfs"
FIXTURES_PATH = ROOT / "tests" / "fixtures" / "expected_test_cases.json"


def test_data_sources_include_source_id_is_estimated_and_is_synthetic():
    for folder in ("raw", "rail", "monorail", "brt", "export_gtfs"):
        sources_path = DATA_DIR / folder / "sources.json"
        assert sources_path.is_file(), f"Missing sources.json in data/{folder}"
        payload = json.loads(sources_path.read_text(encoding="utf-8"))
        sources = payload.get("sources", [])
        assert sources
        for src in sources:
            assert isinstance(src.get("source_id"), str) and src["source_id"]
            assert isinstance(src.get("is_estimated"), bool)
            assert isinstance(src.get("is_synthetic"), bool)

    with TestClient(app) as client:
        modes_res = client.get("/modes")
        assert modes_res.status_code == 200
        body = modes_res.json()
        for mode_info in body["modes"].values():
            assert isinstance(mode_info["is_estimated"], bool)
            assert isinstance(mode_info["is_synthetic"], bool)
        for src in body["data_sources"].values():
            assert isinstance(src["source_id"], str) and src["source_id"]
            assert isinstance(src["is_estimated"], bool)
            assert isinstance(src["is_synthetic"], bool)


def test_crosswalk_files_are_separated_and_complete():
    stations_csv = CROSSWALK_DIR / "stations_crosswalk.csv"
    routes_csv = CROSSWALK_DIR / "routes_crosswalk.csv"
    assert stations_csv.is_file()
    assert routes_csv.is_file()

    st_df = pd.read_csv(stations_csv, dtype=str, keep_default_na=False)
    rt_df = pd.read_csv(routes_csv, dtype=str, keep_default_na=False)

    assert {
        "canonical_stop_id",
        "canonical_station_key",
        "mode",
        "gtfs_stop_id",
        "flutter_station_id",
        "ai_station_id",
    }.issubset(st_df.columns)
    assert {
        "canonical_route_id",
        "mode",
        "gtfs_route_id",
        "flutter_route_id",
        "ai_route_id",
    }.issubset(rt_df.columns)

    assert st_df["canonical_stop_id"].is_unique
    assert rt_df["canonical_route_id"].is_unique
    assert set(st_df["mode"].unique()) == {"Metro", "Rail", "Monorail", "BRT"}
    assert set(rt_df["mode"].unique()) == {"Metro", "Rail", "Monorail", "BRT"}
    assert len(st_df) == 196  # 183 routable + 13 West Nile testing
    assert len(rt_df) == 10


def test_importable_gtfs_bundle_is_valid_and_loadable():
    required = [
        "agency.txt",
        "stops.txt",
        "routes.txt",
        "calendar.txt",
        "calendar_dates.txt",
        "trips.txt",
        "stop_times.txt",
        "transfers.txt",
        "fare_attributes.txt",
        "fare_rules.txt",
        "sources.json",
    ]
    for name in required:
        assert (EXPORT_GTFS_DIR / name).is_file(), f"Missing exported GTFS file: {name}"

    parser = GTFSParser(EXPORT_GTFS_DIR, service_date="2026-11-27", expand_frequencies=False)
    conns, stops = parser.parse()
    assert len(stops) == 196
    assert len(conns) > 30000
    assert parser.get_fare("sideboard.axed.redouble", "spruced.yards.formed")["price"] == 20.0


def test_csa_spec_document_present():
    spec_path = ROOT / "CSA_SPEC.md"
    assert spec_path.is_file()
    content = spec_path.read_text(encoding="utf-8")
    for heading in (
        "Time, Date, and Timezone",
        "Mode Selection",
        "Walking & Transfers",
        "Alternative Generation",
        "Result Limits",
        "Midnight-Crossing",
        "Data Provenance",
    ):
        assert heading in content


def test_expected_test_cases_fixture_matches_live_api():
    assert FIXTURES_PATH.is_file()
    fixture = json.loads(FIXTURES_PATH.read_text(encoding="utf-8"))
    cases = fixture["cases"]
    categories = {c["category"] for c in cases}
    assert {"no_transfer", "with_transfer", "with_transfer_multimodal", "no_route"}.issubset(categories)

    with TestClient(app) as client:
        for case in cases:
            path = case["endpoint"].split(" ", 1)[1]
            resp = client.post(path, json=case["request"])
            assert resp.status_code == case["expected_http_status"], case["case_id"]
            if resp.status_code == 200:
                data = resp.json()["data"]
                assert len(data) == case["expected_alternatives_count"], case["case_id"]
                expected_top = case["expected_alternatives"][0]
                actual_top = data[0]
                assert actual_top["is_realtime"] is False
                assert actual_top["departure_time"] == expected_top["departure_time"]
                assert actual_top["arrival_time"] == expected_top["arrival_time"]
                assert actual_top["crosses_midnight"] == expected_top["crosses_midnight"]
                assert actual_top["metrics"]["num_transfers"] == expected_top["metrics"]["num_transfers"]
                assert actual_top["metrics"]["modes_used"] == expected_top["metrics"]["modes_used"]
                assert actual_top["metrics"]["total_duration_sec"] == expected_top["metrics"]["total_duration_sec"]
                if actual_top["has_estimated_legs"]:
                    assert actual_top["is_realtime"] is False
