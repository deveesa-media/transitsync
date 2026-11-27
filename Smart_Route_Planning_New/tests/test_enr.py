"""Unit tests for the Egyptian National Railways (ENR) provider."""

from __future__ import annotations

from pathlib import Path

from transitsync.data_pipeline.providers.enr_provider import ENRProvider
from transitsync.models.transit_models import OperationalStatus, TransportMode

DATA_RAIL = Path(__file__).resolve().parents[1] / "data" / "rail"


def test_enr_provider_loads_stations_routes_and_schedules():
    provider = ENRProvider(DATA_RAIL)
    ds = provider.load("2026-11-27")

    assert ds.mode == TransportMode.RAIL.value
    assert len(ds.stations) >= 20
    assert len(ds.routes) == 5
    assert len(ds.connections) > 0
    assert ds.data_sources

    # Verify key hubs & valid WGS84 coordinates
    for sid in ("ENR_RAMSES", "ENR_ALEXANDRIA", "ENR_GIZA", "ENR_ASWAN", "ENR_ADLY_MANSOUR", "ENR_SUEZ"):
        assert sid in ds.stations
        st = ds.stations[sid]
        assert -90.0 <= st.lat <= 90.0
        assert -180.0 <= st.lon <= 180.0
        assert st.operational_status == OperationalStatus.OPERATIONAL

    # Verify Talgo 2025 Cairo (08:00) -> Sidi Gaber (10:23) -> Alexandria (10:30)
    t2025 = [c for c in ds.connections if c.trip_id == "ENR_2025"]
    assert len(t2025) == 2
    assert t2025[0].dep_stop == "ENR_RAMSES"
    assert t2025[0].dep_time == 8 * 3600
    assert t2025[1].arr_stop == "ENR_ALEXANDRIA"
    assert t2025[1].arr_time == 10 * 3600 + 30 * 60
    assert t2025[0].schedule_source == "published_timetable"
    assert t2025[0].is_estimated is False


def test_enr_provider_handles_invalid_rows_and_missing_dir(tmp_path: Path):
    # Missing directory degrades safely
    empty_ds = ENRProvider(tmp_path / "missing").load("2026-11-27")
    assert empty_ds.connections == []
    assert empty_ds.stations == {}

    # Bad coordinates and reverse timetable chronology are skipped safely
    rail_dir = tmp_path / "rail"
    rail_dir.mkdir()
    (rail_dir / "stations.csv").write_text(
        "stop_id,stop_name,stop_lat,stop_lon,operational_status\n"
        "A,Station A,30.0,31.0,operational\n"
        "B,Station B,30.1,31.1,operational\n"
        "BAD,Bad Coords,not_a_number,31.2,operational\n",
        encoding="utf-8",
    )
    (rail_dir / "routes.csv").write_text(
        "route_id,route_short_name,route_long_name,operational_status\n"
        "R1,R1,Route 1,operational\n",
        encoding="utf-8",
    )
    (rail_dir / "schedules.csv").write_text(
        "trip_id,route_id,train_number,train_class,headsign,service_days,stop_id,stop_sequence,arrival_time,departure_time,is_estimated\n"
        "T_BAD,R1,100,Express,B,1111111,A,1,10:00:00,10:00:00,0\n"
        "T_BAD,R1,100,Express,B,1111111,B,2,09:00:00,09:00:00,0\n"
        "T_OK,R1,101,Express,B,1111111,A,1,08:00:00,08:00:00,0\n"
        "T_OK,R1,101,Express,B,1111111,B,2,09:00:00,09:00:00,0\n",
        encoding="utf-8",
    )
    ds = ENRProvider(rail_dir).load("2026-11-27")
    assert "BAD" not in ds.stations
    assert len(ds.connections) == 1
    assert ds.connections[0].trip_id == "T_OK"
