"""Unit tests for the Cairo Monorail (East Nile & West Nile) provider."""

from __future__ import annotations

from pathlib import Path

from transitsync.data_pipeline.providers.monorail_provider import MonorailProvider
from transitsync.models.transit_models import OperationalStatus, TransportMode

DATA_MONORAIL = Path(__file__).resolve().parents[1] / "data" / "monorail"


def test_monorail_loads_east_operational_and_gates_west_testing():
    provider = MonorailProvider(DATA_MONORAIL)
    ds = provider.load("2026-11-27")

    assert ds.mode == TransportMode.MONORAIL.value
    east_stations = [s for s in ds.stations.values() if "MONO_EAST" in s.line_ids]
    west_stations = [s for s in ds.stations.values() if "MONO_WEST" in s.line_ids]

    assert len(east_stations) == 22
    assert len(west_stations) == 13
    assert all(s.operational_status == OperationalStatus.OPERATIONAL for s in east_stations)
    assert all(s.operational_status == OperationalStatus.TESTING for s in west_stations)

    # Connections must ONLY exist for operational East Nile line, never West Nile testing line
    assert len(ds.connections) > 0
    assert {c.route_id for c in ds.connections} == {"MONO_EAST"}
    assert all(c.is_estimated is True for c in ds.connections)
    assert all(c.schedule_source == "published_service_span_estimated_headway" for c in ds.connections)

    # Verify operating span (06:00-18:00) and end-to-end runtime (~65 mins)
    first_trips = [c for c in ds.connections if c.trip_id == "MONO_EAST_D0@06:00:00"]
    assert len(first_trips) == 21
    assert first_trips[0].dep_stop == "MONO_E_01"
    assert first_trips[-1].arr_stop == "MONO_E_22"
    runtime_min = (first_trips[-1].arr_time - first_trips[0].dep_time) / 60.0
    assert 60.0 <= runtime_min <= 70.0


def test_monorail_handles_missing_dataset(tmp_path: Path):
    ds = MonorailProvider(tmp_path / "none").load("2026-11-27")
    assert ds.connections == []
    assert ds.stations == {}
