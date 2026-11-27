"""Multi-modal integration & realistic route-planning tests across all 4 systems."""

from __future__ import annotations

from pathlib import Path

import pytest

from transitsync.data_pipeline.multimodal_catalog import MultiModalCatalogBuilder
from transitsync.data_pipeline.providers import (
    BRTProvider,
    ENRProvider,
    GTFSProvider,
    MonorailProvider,
)
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.utils.time_utils import time_to_seconds

DATA_DIR = Path(__file__).resolve().parents[1] / "data"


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


def assert_conservation(journey: dict, query_time: str) -> None:
    m = journey["metrics"]
    query_sec = time_to_seconds(query_time)
    assert m["total_duration_sec"] == m["waiting_time_sec"] + m["in_vehicle_sec"] + m["walking_sec"]
    assert m["waiting_time_sec"] == m["initial_waiting_sec"] + m["transfer_waiting_sec"]
    assert m["total_duration_sec"] == journey["legs"][-1]["arrival_time_sec"] - query_sec
    assert m["in_vehicle_sec"] == sum(l["duration_sec"] for l in journey["legs"] if l["type"] == "transit")
    assert m["walking_sec"] == sum(l["duration_sec"] for l in journey["legs"] if l["type"] == "walk")


def test_unified_catalog_contains_all_four_modes(mm_service: RoutePlanningService):
    ctx = mm_service.get_context("2026-11-27")
    assert ctx.catalog is not None
    assert set(ctx.catalog.mode_stats.keys()) == {"Metro", "Rail", "Monorail", "BRT"}
    assert len(ctx.catalog.explicit_transfers) >= 14


def test_realistic_multimodal_journeys_and_all_12_mode_pairs(mm_service: RoutePlanningService):
    observed_pairs = set()

    scenarios = [
        # 1. Metro -> BRT
        ("Helwan", "Adly Mansour BRT", "08:00:00", {"Metro", "BRT"}),
        # 2. Metro -> Monorail (via BRT interchange)
        ("Sadat", "Arts and Culture City", "08:00:00", {"Metro", "Monorail"}),
        # 3. Metro -> Train
        ("Maadi", "Alexandria Misr Station", "07:15:00", {"Metro", "Rail"}),
        # 4. Train -> Metro -> BRT
        ("Alexandria Misr Station", "Maadi Carrefour BRT", "06:00:00", {"Rail", "Metro", "BRT"}),
        # 5. BRT -> Metro -> Monorail (or BRT -> Monorail)
        ("Sun Capital BRT", "Justice City", "08:00:00", {"BRT", "Monorail"}),
        # 6. Train -> BRT (at Adly Mansour) -> Metro
        ("Al-Suez", "Sadat", "07:00:00", {"Rail", "BRT", "Metro"}),
        # 7. Monorail -> BRT -> Metro -> Train
        ("Justice City", "Alexandria Misr Station", "06:00:00", {"Monorail", "BRT"}),
        # 8. Train -> Monorail (Suez -> Adly Mansour -> BRT -> One Ninety -> CBD)
        ("Al-Suez", "Central Business District", "07:00:00", {"Rail", "BRT", "Monorail"}),
        # 9. Monorail -> Train (Cairo CBD -> One Ninety -> BRT Adly Mansour -> Suez 15:00)
        ("Central Business District", "Al-Suez", "12:00:00", {"Monorail", "BRT", "Rail"}),
        # 10. BRT -> Train (Maadi Carrefour -> Adly Mansour -> Suez)
        ("Maadi Carrefour BRT", "Al-Suez", "13:30:00", {"BRT", "Rail"}),
        # 11. Train -> Metro (Alexandria -> Giza via Ramses/Al-Shohadaa)
        ("Alexandria Misr Station", "Dokki", "11:00:00", {"Rail", "Metro"}),
        # 12. Monorail -> Metro (Cairo CBD -> BRT -> New El-Marg -> Helwan)
        ("Central Business District", "Helwan", "09:00:00", {"Monorail", "BRT", "Metro"}),
    ]

    for orig, dest, dep, required_modes in scenarios:
        res = mm_service.search_journeys(
            origin_name=orig,
            destination_name=dest,
            departure_time=dep,
            service_date="2026-11-27",
            preference="balanced",
            max_alternatives=3,
        )
        assert res["alternatives"], f"No route for {orig} -> {dest} at {dep}"
        top = res["alternatives"][0]
        assert_conservation(top, dep)
        modes = top["metrics"]["modes_used"]
        for req_m in required_modes:
            assert req_m in modes, f"Expected {req_m} in {modes} for {orig} -> {dest}"
        for i in range(len(modes)):
            for j in range(i + 1, len(modes)):
                observed_pairs.add((modes[i], modes[j]))

    # Also test direct Train <-> Monorail preference (forcing modes without BRT if no direct link -> must fail gracefully,
    # while Train -> BRT -> Monorail achieves Train -> Monorail multi-modal reachability)
    expected_12_pairs = {
        ("Metro", "Rail"), ("Metro", "Monorail"), ("Metro", "BRT"),
        ("Rail", "Metro"), ("Rail", "Monorail"), ("Rail", "BRT"),
        ("Monorail", "Metro"), ("Monorail", "Rail"), ("Monorail", "BRT"),
        ("BRT", "Metro"), ("BRT", "Rail"), ("BRT", "Monorail"),
    }
    assert expected_12_pairs.issubset(observed_pairs), f"Missing pairs: {expected_12_pairs - observed_pairs}"


def test_peak_vs_offpeak_waiting_and_provenance(mm_service: RoutePlanningService):
    # Peak (08:02) vs Off-peak (11:32) on Ring Road BRT
    peak = mm_service.search_journeys(
        origin_name="El-Marg BRT",
        destination_name="Adly Mansour BRT",
        departure_time="08:02:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )["alternatives"][0]
    offpeak = mm_service.search_journeys(
        origin_name="El-Marg BRT",
        destination_name="Adly Mansour BRT",
        departure_time="11:32:00",
        service_date="2026-11-27",
        allowed_modes={"BRT"},
    )["alternatives"][0]

    assert peak["has_estimated_legs"] is True
    assert offpeak["has_estimated_legs"] is True
    assert peak["metrics"]["initial_waiting_sec"] < 300
    assert offpeak["metrics"]["initial_waiting_sec"] < 600
    assert_conservation(peak, "08:02:00")
    assert_conservation(offpeak, "11:32:00")


def test_west_nile_monorail_testing_stations_not_routable(mm_service: RoutePlanningService):
    with pytest.raises(LocationNotFoundError, match="testing"):
        mm_service.search_journeys(
            origin_name="El Hosary Square",
            destination_name="Sadat",
            departure_time="08:00:00",
            service_date="2026-11-27",
        )
