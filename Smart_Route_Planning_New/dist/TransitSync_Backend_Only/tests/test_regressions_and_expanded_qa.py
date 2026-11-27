"""Regression tests for Phase 2 confirmed bugs and expanded QA coverage."""

from __future__ import annotations

from pathlib import Path

import pandas as pd
import pytest
from fastapi.testclient import TestClient

from transitsync.backend.main import app, create_app
from transitsync.data_pipeline.multimodal_catalog import MultiModalCatalogBuilder
from transitsync.data_pipeline.providers import (
    BRTProvider,
    ENRProvider,
    GTFSProvider,
    MonorailProvider,
)
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.utils.geo_utils import haversine_distance_m
from transitsync.utils.time_utils import time_to_seconds

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data"


@pytest.fixture(scope="module")
def mm_service() -> RoutePlanningService:
    builder = MultiModalCatalogBuilder(
        providers=[
            GTFSProvider(DATA_DIR / "raw", align_out_of_range_dates=True),
            ENRProvider(DATA_DIR / "rail"),
            MonorailProvider(DATA_DIR / "monorail"),
            BRTProvider(DATA_DIR / "brt"),
        ],
        interchanges_path=DATA_DIR / "interchanges" / "transfers.csv",
    )
    return RoutePlanningService.from_multimodal(builder)


# --- Bug 1 Regression: GPS access walk timeline on next_wave & delayed ---
def test_regression_next_wave_gps_access_walk_has_no_phantom_gap(mm_service: RoutePlanningService):
    res = mm_service.search_journeys(
        origin_lat=30.0415,
        origin_lon=31.2357,
        destination_name="Dokki",
        departure_time="08:00:00",
        service_date="2026-11-27",
        max_alternatives=4,
    )
    alts = res["alternatives"]
    assert len(alts) >= 2
    for alt in alts:
        legs = alt["legs"]
        assert legs[0]["type"] == "walk"
        assert legs[0]["walk_kind"] == "access"
        assert legs[0]["departure_time"] == "08:00:00"
        m = alt["metrics"]
        assert m["total_duration_sec"] == m["waiting_time_sec"] + m["in_vehicle_sec"] + m["walking_sec"]


# --- Bug 2 Regression: allowed_modes overlap, identity stop, and empty filter ---
def test_regression_allowed_modes_filtering(mm_service: RoutePlanningService):
    # Station name overlap: "El-Marg" with allowed_modes={"BRT"} resolves to "El-Marg BRT"
    brt_res = mm_service.search_journeys(
        origin_name="El-Marg",
        destination_name="Adly Mansour BRT",
        departure_time="08:00:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )
    assert len(brt_res["alternatives"]) >= 1
    assert brt_res["alternatives"][0]["metrics"]["modes_used"] == ["BRT"]

    # Identity stop whose mode is excluded by allowed_modes must return empty alternatives
    id_excl = mm_service.search_journeys(
        origin_id="wedding.painter.apparatus",
        destination_id="wedding.painter.apparatus",
        departure_time="08:00:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )
    assert id_excl["alternatives"] == []

    # Empty allowed_modes raises ValueError
    with pytest.raises(ValueError, match="empty"):
        mm_service.search_journeys(
            origin_name="Helwan",
            destination_name="Sadat",
            departure_time="08:00:00",
            service_date="2026-11-27",
            allowed_modes=set(),
        )


# --- Bug 3 Regression: Coordinate auto-promotion on /journeys/search ---
def test_regression_coordinate_auto_promotion_and_api_edge_cases():
    with TestClient(app) as client:
        # New Cairo Monorail coordinates without multimodal=True
        resp = client.post(
            "/journeys/search",
            json={
                "origin_lat": 30.01725,
                "origin_lon": 31.68915,
                "destination_lat": 30.00803,
                "destination_lon": 31.72558,
                "departure_time": "08:00:00",
            },
        )
        assert resp.status_code == 200
        top = resp.json()["data"][0]
        assert top["metrics"]["modes_used"] == ["Monorail"]

        # Empty allowed_modes -> HTTP 422
        empty_modes = client.post(
            "/multimodal/journeys/search",
            json={
                "origin_name": "Helwan",
                "destination_name": "Sadat",
                "departure_time": "08:00:00",
                "allowed_modes": [],
                "multimodal": True,
            },
        )
        assert empty_modes.status_code == 422

        # Mode-filtered /stops endpoints
        assert client.get("/stops?mode=Rail").json()["count"] == 23
        assert client.get("/stops?mode=BRT").json()["count"] == 30
        assert client.get("/stops?mode=Monorail").json()["count"] == 22
        assert client.get("/stops?mode=Monorail&include_non_routable=true").json()["count"] == 35
        assert client.get("/modes?service_date=bad-date").status_code == 422


# --- Bug 4 Regression: Seasonal winter vs summer Metro alignment ---
def test_regression_metro_seasonal_alignment():
    provider = GTFSProvider(DATA_DIR / "raw", align_out_of_range_dates=True)
    eff_winter, aligned_w = provider._resolve_effective_date("2026-11-27")
    assert aligned_w is True
    assert eff_winter.startswith("2024-11-") or eff_winter.startswith("2024-12-")
    assert "winter_vac" in provider.get_parser("2026-11-27").active_services

    eff_summer, aligned_s = provider._resolve_effective_date("2026-06-01")
    assert aligned_s is True
    assert "summer_std" in provider.get_parser("2026-06-01").active_services


# --- Bug 5 Regression: Partial Metro fare preserved on multi-modal trips ---
def test_regression_multimodal_partial_metro_fare(mm_service: RoutePlanningService):
    res = mm_service.search_journeys(
        origin_name="Helwan",
        destination_name="Adly Mansour BRT",
        departure_time="08:00:00",
        service_date="2026-11-27",
    )
    top = res["alternatives"][0]
    assert top["metrics"]["modes_used"] == ["Metro", "BRT"]
    fare = top["fare"]
    assert fare is not None
    assert fare["price"] == 20.0
    assert fare["currency"] == "EGP"
    assert fare["scope"] == "partial"
    assert fare["covered_modes"] == ["Metro"]
    assert "BRT" in fare["uncovered_modes"]


# --- Bug 6 Regression: Exact opening and closing service boundaries ---
def test_regression_brt_and_monorail_closing_boundaries(mm_service: RoutePlanningService):
    # BRT opening 05:00:00 and final 23:00:00 departure
    brt_open = mm_service.search_journeys(
        origin_name="Alexandria Agricultural Road BRT",
        destination_name="Adly Mansour BRT",
        departure_time="05:00:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )
    assert brt_open["alternatives"][0]["departure_time"] == "05:00:00"

    brt_close = mm_service.search_journeys(
        origin_name="Alexandria Agricultural Road BRT",
        destination_name="Adly Mansour BRT",
        departure_time="22:55:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )
    assert len(brt_close["alternatives"]) >= 1
    assert brt_close["alternatives"][0]["departure_time"] == "23:00:00"

    brt_after = mm_service.search_journeys(
        origin_name="Alexandria Agricultural Road BRT",
        destination_name="Adly Mansour BRT",
        departure_time="23:00:01",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )
    assert brt_after["alternatives"] == []

    # Monorail opening 06:00:00 and closing 18:00:00 departure
    mono_close = mm_service.search_journeys(
        origin_name="Cairo Stadium",
        destination_name="Marshal Tantawi",
        departure_time="17:58:00",
        service_date="2026-11-27",
        allowed_modes={"Monorail"},
    )
    assert len(mono_close["alternatives"]) >= 1
    assert mono_close["alternatives"][0]["departure_time"] == "18:00:00"

    mono_after = mm_service.search_journeys(
        origin_name="Cairo Stadium",
        destination_name="Marshal Tantawi",
        departure_time="18:00:01",
        service_date="2026-11-27",
        allowed_modes={"Monorail"},
    )
    assert mono_after["alternatives"] == []


# --- Expanded GPS Coordinate Searches Across All 4 Modes ---
def test_gps_coordinate_searches_all_modes(mm_service: RoutePlanningService):
    cases = [
        # Metro (near Sadat) -> Rail (near Ramses)
        ((30.0439, 31.2357), (31.1934, 29.9068), "07:00:00", {"Metro", "Rail"}),
        # BRT (near Maadi Carrefour) -> Monorail (near Arts & Culture)
        ((29.9838, 31.3164), (30.0080, 31.7256), "08:00:00", {"BRT", "Monorail"}),
    ]
    for orig_c, dest_c, dep, req_modes in cases:
        res = mm_service.search_journeys(
            origin_lat=orig_c[0],
            origin_lon=orig_c[1],
            destination_lat=dest_c[0],
            destination_lon=dest_c[1],
            departure_time=dep,
            service_date="2026-11-27",
        )
        assert res["alternatives"]
        top = res["alternatives"][0]
        for m in req_modes:
            assert m in top["metrics"]["modes_used"]


# --- Dataset & Transfer Integrity Regression ---
def test_all_datasets_and_transfers_integrity(mm_service: RoutePlanningService):
    ctx = mm_service.get_context("2026-11-27")
    cat = ctx.catalog
    assert cat is not None

    # Zero duplicate connections
    keys = {(c.dep_stop, c.arr_stop, c.dep_time, c.arr_time, c.trip_id) for c in cat.connections}
    assert len(keys) == len(cat.connections)

    # All 19 ENR trains parsed and chronologically valid
    enr_trips = {c.trip_id for c in cat.connections if c.mode == "Rail"}
    assert len(enr_trips) == 19

    # Every row in transfers.csv resolves to routable stops with valid duration
    x_df = pd.read_csv(DATA_DIR / "interchanges" / "transfers.csv", dtype=str, keep_default_na=False)
    for row in x_df.itertuples(index=False):
        a = cat.stations[row.from_stop_id]
        b = cat.stations[row.to_stop_id]
        assert a.operational_status.is_routable and b.operational_status.is_routable
        dist = haversine_distance_m(a.lat, a.lon, b.lat, b.lon)
        assert dist < 1000.0
        assert int(row.duration_sec) >= int(row.min_transfer_time_sec)


# --- Backend-Only Operation Verification (Default Backend-Only & Missing Frontend Directory) ---
def test_backend_operates_independently_without_frontend(tmp_path: Path, monkeypatch: pytest.MonkeyPatch):
    monkeypatch.delenv("TRANSITSYNC_ENABLE_FRONTEND", raising=False)

    # 1. Default app configuration serves NO frontend assets
    default_app = create_app()
    with TestClient(default_app) as client:
        root = client.get("/")
        assert root.status_code == 200
        assert root.json()["mode"] == "backend_only"
        assert client.get("/static/app.js").status_code == 404
        assert client.get("/static/styles.css").status_code == 404

    # 2. Missing frontend directory
    no_ui_app = create_app(frontend_dir=tmp_path / "missing_frontend")
    with TestClient(no_ui_app) as client:
        root = client.get("/")
        assert root.status_code == 200
        body = root.json()
        assert body["docs"] == "/docs"
        assert body["health"] == "/health"
        assert body["mode"] == "backend_only"

        assert client.get("/static/app.js").status_code == 404
        assert client.get("/docs").status_code == 200
        assert client.get("/health").status_code == 200
        assert set(client.get("/modes").json()["modes"].keys()) == {"Metro", "Rail", "Monorail", "BRT"}
        assert client.get("/stops?multimodal=true&include_non_routable=true").json()["count"] == 141

        mm_search = client.post(
            "/multimodal/journeys/search",
            json={
                "origin_name": "Sadat",
                "destination_name": "Arts and Culture City",
                "departure_time": "08:00:00",
                "service_date": "2026-11-27",
                "multimodal": True,
            },
        )
        assert mm_search.status_code == 200
        assert len(mm_search.json()["data"]) >= 1
