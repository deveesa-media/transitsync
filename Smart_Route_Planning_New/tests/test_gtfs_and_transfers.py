"""Unit and GTFS data-pipeline tests for TransitSync."""

from __future__ import annotations

from pathlib import Path

import pytest

from transitsync.data_pipeline.gtfs_parser import Connection, GTFSParser
from transitsync.data_pipeline.schedule_manager import ScheduleManager, ServiceDateError
from transitsync.routing_engine.transfer_manager import TransferManager
from transitsync.utils.geo_utils import estimate_walking_seconds, haversine_distance_m
from transitsync.utils.time_utils import format_duration, seconds_to_time, time_to_seconds

DATA_RAW = Path(__file__).resolve().parents[1] / "data" / "raw"


def test_time_utils_and_midnight_support():
    assert time_to_seconds("07:30") == 27000
    assert time_to_seconds("07:30:15") == 27015
    assert time_to_seconds("24:30:00") == 88200
    assert time_to_seconds("25:15:30") == 90930
    assert seconds_to_time(88200) == "24:30:00"
    assert seconds_to_time(88200, wrap_24h=True) == "00:30:00"
    assert format_duration(3665) == "1h 1m 5s"

    with pytest.raises(ValueError):
        time_to_seconds("")
    with pytest.raises(ValueError):
        time_to_seconds("12:99:00")
    with pytest.raises(ValueError):
        time_to_seconds("-1:00:00")


def test_geo_utils_distance_and_walking():
    # Sadat L1 to L2 platform ~10-20 meters; Nasser to Orabi ~538.5 meters
    dist = haversine_distance_m(30.053375, 31.238632, 30.056992, 31.242352)
    assert 500.0 < dist < 600.0
    walk_sec = estimate_walking_seconds(538.5, walking_speed_mps=1.25)
    assert walk_sec == 431


def test_schedule_manager_calendar_and_frequencies():
    mgr = ScheduleManager(DATA_RAW)
    assert mgr.summary.start_date == "2024-10-28"
    assert mgr.summary.end_date == "2025-10-27"

    # Monday 2025-06-02 -> summer_std
    assert mgr.get_active_services("2025-06-02") == ["summer_std"]
    # Friday 2025-06-06 -> summer_vac
    assert mgr.get_active_services("2025-06-06") == ["summer_vac"]
    # Monday 2025-01-20 -> winter_std
    assert mgr.get_active_services("2025-01-20") == ["winter_std"]

    # Out-of-range date raises structured ServiceDateError
    with pytest.raises(ServiceDateError) as exc_info:
        mgr.get_active_services("2026-11-27")
    assert exc_info.value.available_start_date == "2024-10-28"
    assert exc_info.value.available_end_date == "2025-10-27"


def test_gtfs_parser_expands_frequencies_and_loads_fares():
    parser = GTFSParser(DATA_RAW, service_date="2025-06-02")
    connections, stops = parser.parse()

    assert len(stops) == 108
    assert parser.active_services == ["summer_std"]
    # Expanded all-day connections far exceed the 4 template trips (~106 edges)
    assert len(connections) > 10000
    assert connections == sorted(connections, key=lambda c: (c.dep_time, c.arr_time, c.trip_id))

    # Verify late-night post-midnight departures exist from frequencies.txt
    assert max(c.arr_time for c in connections) >= 86400

    # Verify station name resolution for Sadat (4 platforms)
    sadat_ids = parser.resolve_stop_ids_by_name("Sadat")
    assert len(sadat_ids) == 4

    # Verify fare lookup from fare_rules.txt
    fare = parser.get_fare("sideboard.axed.redouble", "spruced.yards.formed")
    assert fare is not None
    assert fare["currency"] == "EGP"
    assert fare["price"] == 20.0


def test_transfer_manager_builds_platform_and_walk_links():
    parser = GTFSParser(DATA_RAW, service_date="2025-06-02")
    _, stops = parser.parse()
    tm = TransferManager(stops, gtfs_dir=DATA_RAW, min_platform_transfer_sec=180, max_walk_distance_m=650.0)

    # Sadat L1 platform connects to Sadat L2 platforms
    sadat_l1 = "wedding.painter.apparatus"
    sadat_transfers = {e.to_stop: e for e in tm.get_transfers_from(sadat_l1)}
    assert "scooped.duet.rushed" in sadat_transfers
    assert "extent.shorter.remark" in sadat_transfers
    assert sadat_transfers["scooped.duet.rushed"].duration_sec >= 180

    # Inter-station walkable transfer: Nasser <-> Orabi (~538.5m)
    nasser = "regime.scarred.truckload"
    nasser_walks = {e.to_stop: e for e in tm.get_transfers_from(nasser) if e.transfer_type == "walk"}
    assert "immune.runners.limit" in nasser_walks


def test_legacy_route_planner_imports_cleanly_without_side_effects(capsys):
    import transitsync.route_planner as rp

    captured = capsys.readouterr()
    assert captured.out == ""
    assert rp.time_to_seconds("08:00:00") == 28800
