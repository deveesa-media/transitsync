"""Unit tests for the Cairo Ring Road BRT provider."""

from __future__ import annotations

from pathlib import Path

from transitsync.data_pipeline.providers.brt_provider import BRTProvider
from transitsync.models.transit_models import OperationalStatus, TransportMode

DATA_BRT = Path(__file__).resolve().parents[1] / "data" / "brt"


def test_brt_loads_ring_road_stations_and_headways():
    provider = BRTProvider(DATA_BRT)
    ds = provider.load("2026-11-27")

    assert ds.mode == TransportMode.BRT.value
    assert len(ds.stations) == 30
    assert all(s.operational_status == OperationalStatus.OPERATIONAL for s in ds.stations.values())
    assert all(s.mode == "BRT" for s in ds.stations.values())

    # Check both directions run from 05:00 to 23:00
    assert len(ds.connections) > 0
    assert {c.mode for c in ds.connections} == {"BRT"}
    assert all(c.is_estimated is True for c in ds.connections)
    assert all(c.schedule_source == "published_service_span_estimated_travel" for c in ds.connections)

    # Peak headway (08:00) = 300s vs Off-peak headway (12:00) = 600s
    peak_conns = [c for c in ds.connections if c.trip_id == "BRT_RING_D0@08:00:00"]
    offpeak_conns = [c for c in ds.connections if c.trip_id == "BRT_RING_D0@12:00:00"]
    assert len(peak_conns) == 29
    assert peak_conns[0].headway_secs == 300
    assert len(offpeak_conns) == 29
    assert offpeak_conns[0].headway_secs == 600


def test_brt_handles_missing_dataset(tmp_path: Path):
    ds = BRTProvider(tmp_path / "missing").load("2026-11-27")
    assert ds.connections == []
    assert ds.stations == {}
