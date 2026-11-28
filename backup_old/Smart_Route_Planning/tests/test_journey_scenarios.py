"""Comprehensive functional, multimodal, and numerical verification tests."""

from __future__ import annotations

from pathlib import Path

import pytest

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.data_pipeline.schedule_manager import ServiceDateError
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.routing_engine.alternative_routes import JourneyEvaluator
from transitsync.routing_engine.journey_builder import JourneyBuilder, JourneyValidationError
from transitsync.routing_engine.schedule_router import CSARouter
from transitsync.routing_engine.transfer_manager import TransferManager
from transitsync.utils.time_utils import time_to_seconds

DATA_RAW = Path(__file__).resolve().parents[1] / "data" / "raw"


@pytest.fixture(scope="module")
def cairo_service() -> RoutePlanningService:
    return RoutePlanningService(DATA_RAW)


def assert_numerical_consistency(journey: dict, expected_query_sec: int) -> None:
    """Verify exact timeline and conservation identities on any journey dict."""
    m = journey["metrics"]
    legs = journey["legs"]

    assert m["total_duration_sec"] == (
        m["waiting_time_sec"] + m["in_vehicle_sec"] + m["walking_sec"]
    )
    assert m["waiting_time_sec"] == m["initial_waiting_sec"] + m["transfer_waiting_sec"]

    if legs:
        final_arr = legs[-1]["arrival_time_sec"]
        assert m["total_duration_sec"] == final_arr - expected_query_sec

    transit_legs = [leg for leg in legs if leg["type"] == "transit"]
    walk_legs = [leg for leg in legs if leg["type"] == "walk"]
    assert m["in_vehicle_sec"] == sum(leg["duration_sec"] for leg in transit_legs)
    assert m["walking_sec"] == sum(leg["duration_sec"] for leg in walk_legs)
    assert m["num_transfers"] == max(0, len(transit_legs) - 1)


def _write_synthetic_multimodal_gtfs(tmp_path: Path) -> Path:
    """Create a minimal valid multimodal GTFS feed (Metro, Bus, Rail, transfers)."""
    (tmp_path / "agency.txt").write_text(
        "agency_id,agency_name,agency_url,agency_timezone\n"
        "A1,CityTransit,https://example.com,UTC\n",
        encoding="utf-8",
    )
    (tmp_path / "calendar.txt").write_text(
        "service_id,monday,tuesday,wednesday,thursday,friday,saturday,sunday,start_date,end_date\n"
        "WKDAY,1,1,1,1,1,0,0,20250101,20251231\n"
        "SAT_ONLY,0,0,0,0,0,1,0,20250101,20251231\n",
        encoding="utf-8",
    )
    (tmp_path / "routes.txt").write_text(
        "route_id,agency_id,route_short_name,route_long_name,route_type\n"
        "M1,A1,M1,Metro Blue,1\n"
        "B1,A1,B1,Bus Express,3\n"
        "R1,A1,R1,Commuter Rail,2\n",
        encoding="utf-8",
    )
    (tmp_path / "stops.txt").write_text(
        "stop_id,stop_name,stop_lat,stop_lon\n"
        "S1,Central,30.0000,31.0000\n"
        "S2,Midtown Hub,30.0200,31.0000\n"
        "S3,East Terminal,30.0200,31.0300\n"
        "S3_WALK,East Walk Annex,30.0235,31.0300\n"
        "S4,North Station,30.0500,31.0300\n"
        "ISLAND,Unreachable Stop,30.1000,31.1000\n",
        encoding="utf-8",
    )
    (tmp_path / "trips.txt").write_text(
        "route_id,service_id,trip_id,trip_headsign\n"
        "M1,WKDAY,TM1,Midtown\n"
        "B1,WKDAY,TB1,East\n"
        "R1,WKDAY,TR1,North\n"
        "R1,SAT_ONLY,TR1_SAT,North Sat\n",
        encoding="utf-8",
    )
    (tmp_path / "stop_times.txt").write_text(
        "trip_id,arrival_time,departure_time,stop_id,stop_sequence\n"
        "TM1,08:00:00,08:00:00,S1,1\n"
        "TM1,08:10:00,08:10:00,S2,2\n"
        "TB1,08:15:00,08:15:00,S2,1\n"
        "TB1,08:30:00,08:30:00,S3,2\n"
        "TR1,08:40:00,08:40:00,S3_WALK,1\n"
        "TR1,09:00:00,09:00:00,S4,2\n"
        "TR1_SAT,09:00:00,09:00:00,S3_WALK,1\n"
        "TR1_SAT,09:20:00,09:20:00,S4,2\n",
        encoding="utf-8",
    )
    return tmp_path


# --- 1. Simple single-mode journey (Real GTFS) ---
def test_scenario_01_single_mode_journey(cairo_service: RoutePlanningService):
    res = cairo_service.search_journeys(
        origin_id="sideboard.axed.redouble",       # Helwan
        destination_id="wedding.painter.apparatus", # Sadat (L1 N)
        departure_time="08:00:00",
        service_date="2025-06-02",
    )
    alt = res["alternatives"][0]
    assert alt["metrics"]["num_transfers"] == 0
    assert alt["metrics"]["modes_used"] == ["Metro"]
    assert len(alt["legs"]) == 1
    assert alt["legs"][0]["route_id"] == "L1"
    assert alt["legs"][0]["from_stop_name"] == "Helwan"
    assert alt["legs"][0]["to_stop_name"] == "Sadat"
    assert_numerical_consistency(alt, time_to_seconds("08:00:00"))


# --- 2 & 3. Two modes & multiple transfers (Synthetic Multimodal Metro + Bus + Rail + Walk) ---
def test_scenario_02_03_multimodal_and_multi_transfer(tmp_path: Path):
    gtfs_dir = _write_synthetic_multimodal_gtfs(tmp_path)
    svc = RoutePlanningService(gtfs_dir, default_min_transfer_sec=180, max_transfer_walk_m=600.0)

    # 2 modes: Metro -> Bus (S1 -> S3)
    two_mode = svc.search_journeys(
        origin_id="S1",
        destination_id="S3",
        departure_time="07:55:00",
        service_date="2025-06-02",
    )["alternatives"][0]
    assert two_mode["metrics"]["modes_used"] == ["Metro", "Bus"]
    assert two_mode["metrics"]["num_transfers"] == 1
    assert_numerical_consistency(two_mode, time_to_seconds("07:55:00"))

    # 3 modes + 2 transfers + walking transfer S3 -> S3_WALK (~389m)
    multi = svc.search_journeys(
        origin_id="S1",
        destination_id="S4",
        departure_time="07:55:00",
        service_date="2025-06-02",
    )["alternatives"][0]
    assert multi["metrics"]["modes_used"] == ["Metro", "Bus", "Rail"]
    assert multi["metrics"]["num_transfers"] == 2
    assert multi["metrics"]["walking_sec"] > 0
    # Query 07:55:00 -> Arrive S4 at 09:00:00 = 3900 sec
    assert multi["metrics"]["total_duration_sec"] == 3900
    assert multi["metrics"]["initial_waiting_sec"] == 300  # 07:55 -> 08:00
    assert multi["metrics"]["in_vehicle_sec"] == 600 + 900 + 1200  # 10m + 15m + 20m = 2700s
    assert_numerical_consistency(multi, time_to_seconds("07:55:00"))


# --- 4 & 5. Long waiting time vs Immediate departure (Real GTFS) ---
def test_scenario_04_05_long_wait_vs_immediate_departure(cairo_service: RoutePlanningService):
    # First train departs Helwan at 05:15:30; next departs 05:30:30 (900s headway)
    long_wait = cairo_service.search_journeys(
        origin_id="sideboard.axed.redouble",
        destination_id="detriment.gadgets.unfocused",  # Ain Helwan
        departure_time="05:16:00",  # Just missed 05:15:30!
        service_date="2025-06-02",
    )["alternatives"][0]
    assert long_wait["departure_time"] == "05:30:30"
    assert long_wait["metrics"]["initial_waiting_sec"] == 870  # 14m 30s wait
    assert_numerical_consistency(long_wait, time_to_seconds("05:16:00"))

    # Immediate departure: arrive at 05:15:30 right as train leaves
    immediate = cairo_service.search_journeys(
        origin_id="sideboard.axed.redouble",
        destination_id="detriment.gadgets.unfocused",
        departure_time="05:15:30",
        service_date="2025-06-02",
    )["alternatives"][0]
    assert immediate["departure_time"] == "05:15:30"
    assert immediate["metrics"]["initial_waiting_sec"] == 0
    assert immediate["metrics"]["in_vehicle_sec"] == 156  # 05:15:30 -> 05:18:06
    assert_numerical_consistency(immediate, time_to_seconds("05:15:30"))


# --- 6. Unreachable / no available connection ---
def test_scenario_06_no_available_connection(cairo_service: RoutePlanningService, tmp_path: Path):
    # After last service of the day (25:30:00)
    res = cairo_service.search_journeys(
        origin_name="Helwan",
        destination_name="Sadat",
        departure_time="25:30:00",
        service_date="2025-06-02",
    )
    assert res["alternatives"] == []

    # Disconnected island stop
    gtfs_dir = _write_synthetic_multimodal_gtfs(tmp_path)
    svc = RoutePlanningService(gtfs_dir)
    island_res = svc.search_journeys(
        origin_id="S1",
        destination_id="ISLAND",
        departure_time="08:00:00",
        service_date="2025-06-02",
    )
    assert island_res["alternatives"] == []


# --- 7. Invalid origin / destination / time / date ---
def test_scenario_07_invalid_inputs(cairo_service: RoutePlanningService):
    with pytest.raises(LocationNotFoundError):
        cairo_service.search_journeys(
            origin_id="nonexistent.stop.id",
            destination_id="wedding.painter.apparatus",
            departure_time="08:00:00",
            service_date="2025-06-02",
        )

    with pytest.raises(LocationNotFoundError):
        cairo_service.search_journeys(
            origin_name="Atlantis Station",
            destination_name="Sadat",
            departure_time="08:00:00",
            service_date="2025-06-02",
        )

    with pytest.raises(LocationNotFoundError):
        cairo_service.search_journeys(
            origin_lat=0.0,
            origin_lon=0.0,  # Middle of Atlantic Ocean
            destination_name="Sadat",
            departure_time="08:00:00",
            service_date="2025-06-02",
        )

    with pytest.raises(ValueError):
        cairo_service.search_journeys(
            origin_name="Helwan",
            destination_name="Sadat",
            departure_time="invalid-time",
            service_date="2025-06-02",
        )


# --- 8. Multiple alternative routes (No duplicates, ranked & explained) ---
def test_scenario_08_alternative_routes_sadat_vs_shohadaa(cairo_service: RoutePlanningService):
    res = cairo_service.search_journeys(
        origin_name="Helwan",
        destination_name="Shubra El-Kheima",
        departure_time="08:00:00",
        service_date="2025-06-02",
        preference="balanced",
        max_alternatives=4,
    )
    alts = res["alternatives"]
    assert len(alts) >= 2

    # Ensure no duplicate transit signatures
    sigs = [
        tuple(
            (leg["route_id"], leg["from_stop_id"], leg["to_stop_id"], leg["departure_time_sec"])
            for leg in alt["legs"]
            if leg["type"] == "transit"
        )
        for alt in alts
    ]
    assert len(sigs) == len(set(sigs))

    # Transfer alternatives should discover distinct transfer stations (e.g., Sadat and Al-Shohadaa)
    transfer_stations = {
        tuple(alt["metrics"]["transfer_stations"])
        for alt in alts
        if alt["metrics"]["transfer_stations"]
    }
    assert len(transfer_stations) >= 2
    assert any("Sadat" in ts for ts in transfer_stations)
    assert any("Al-Shohadaa" in ts for ts in transfer_stations)

    for idx, alt in enumerate(alts):
        assert alt["rank"] == idx + 1
        assert alt["explanation"]
        assert_numerical_consistency(alt, time_to_seconds("08:00:00"))


# --- 9. Journey crossing midnight ---
def test_scenario_09_midnight_crossing(cairo_service: RoutePlanningService):
    # L1 Northbound runs until 24:00:00; departing Helwan around 23:50 arrives past 24:00:00
    res = cairo_service.search_journeys(
        origin_name="Helwan",
        destination_name="Sadat",
        departure_time="23:45:00",
        service_date="2025-06-02",
    )
    alts = res["alternatives"]
    assert len(alts) >= 1
    alt = alts[0]
    assert alt["crosses_midnight"] is True
    assert alt["legs"][-1]["arrival_time_sec"] >= 86400
    assert_numerical_consistency(alt, time_to_seconds("23:45:00"))


# --- 10. Day when a service is unavailable ---
def test_scenario_10_service_calendar_unavailability(cairo_service: RoutePlanningService, tmp_path: Path):
    # Outside feed calendar coverage (2024-10-28 to 2025-10-27)
    with pytest.raises(ServiceDateError) as exc_info:
        cairo_service.search_journeys(
            origin_name="Helwan",
            destination_name="Sadat",
            departure_time="08:00:00",
            service_date="2026-11-27",
        )
    assert "2024-10-28" in str(exc_info.value)

    # Synthetic feed: weekday-only Metro/Bus unavailable on Saturday
    gtfs_dir = _write_synthetic_multimodal_gtfs(tmp_path)
    svc = RoutePlanningService(gtfs_dir)
    # 2025-06-07 is Saturday -> only SAT_ONLY (S3_WALK->S4) runs, S1->S2 does NOT run!
    sat_res = svc.search_journeys(
        origin_id="S1",
        destination_id="S2",
        departure_time="08:00:00",
        service_date="2025-06-07",
    )
    assert sat_res["alternatives"] == []


# --- 11. Walking connections (coordinates + inter-station walk) ---
def test_scenario_11_walking_connections(cairo_service: RoutePlanningService):
    # Coordinates ~300m south of Sadat -> destination ~250m from Dokki
    res = cairo_service.search_journeys(
        origin_lat=30.0415,
        origin_lon=31.2357,
        destination_lat=30.0365,
        destination_lon=31.2121,
        departure_time="08:00:00",
        service_date="2025-06-02",
    )
    alt = res["alternatives"][0]
    walk_legs = [leg for leg in alt["legs"] if leg["type"] == "walk"]
    assert len(walk_legs) >= 2  # access walk + egress walk
    assert alt["metrics"]["walking_sec"] > 0
    assert alt["metrics"]["walking_distance_m"] > 0
    assert_numerical_consistency(alt, time_to_seconds("08:00:00"))


# --- 12. Minimum transfer time requirements & CSA trip-entry regression ---
def test_scenario_12_min_transfer_time_and_csa_reconstruction():
    # Regression test: Trip A boards at S1 and stays seated S1->S2->S3.
    # Meanwhile Trip B arrives at S2 at 1040 (faster than Trip A's 1050),
    # which is too late to catch Trip A's S2->S3 leg at 1100 (transfer < 180s).
    # CSA must reconstruct S1->S2->S3 on Trip A, NOT jump onto Trip B!
    conns = [
        Connection("S1", "S2", 1000, 1050, "TripA", "R1", "Metro"),
        Connection("S1", "S2", 1010, 1040, "TripB", "R2", "Bus"),
        Connection("S2", "S3", 1100, 1200, "TripA", "R1", "Metro"),
    ]
    stops = {"S1": {"name": "S1"}, "S2": {"name": "S2"}, "S3": {"name": "S3"}}
    router = CSARouter(conns, stops, min_transfer_time=180)
    plan = router.find_journey_plan("S1", "S3", 1000)
    assert plan is not None
    assert [c.trip_id for c in plan.connections] == ["TripA", "TripA"]

    # Also verify TransferManager + JourneyBuilder enforce custom min_transfer_time
    built = JourneyBuilder(stops, min_transfer_time_sec=180).build(plan)
    assert built["metrics"]["num_transfers"] == 0

    # Injecting an invalid short transfer must fail JourneyValidationError
    bad_plan = router.find_journey_plan("S1", "S3", 1000)
    assert bad_plan is not None
    with pytest.raises(JourneyValidationError):
        JourneyBuilder(stops, min_transfer_time_sec=999).validate_journey(
            {
                "legs": [
                    {"type": "transit", "trip_id": "T1", "departure_time_sec": 100, "arrival_time_sec": 200},
                    {"type": "transit", "trip_id": "T2", "departure_time_sec": 250, "arrival_time_sec": 400},
                ],
                "metrics": {
                    "total_duration_sec": 300,
                    "waiting_time_sec": 50,
                    "in_vehicle_sec": 250,
                    "walking_sec": 0,
                },
            },
            query_time_sec=100,
        )


def test_omitted_service_date_flags_historical_default(cairo_service: RoutePlanningService):
    res = cairo_service.search_journeys(
        origin_name="Helwan",
        destination_name="Sadat",
        departure_time="08:00:00",
        service_date=None,
    )
    assert res["metadata"]["is_historical_default"] is True
    assert res["metadata"]["is_realtime"] is False
    assert res["metadata"]["service_date"] == "2025-10-27"
    assert len(res["alternatives"]) >= 1
