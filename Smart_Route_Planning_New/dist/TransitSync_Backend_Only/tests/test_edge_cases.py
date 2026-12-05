"""Edge-case and failure-handling tests across TransitSync."""

from __future__ import annotations

from pathlib import Path

import pytest

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.data_pipeline.multimodal_catalog import MultiModalCatalogBuilder
from transitsync.data_pipeline.providers import BRTProvider, ENRProvider, GTFSProvider, MonorailProvider
from transitsync.route_planning_service import LocationNotFoundError, RoutePlanningService
from transitsync.routing_engine.schedule_router import CSARouter
from transitsync.utils.geo_utils import validate_coordinates

DATA_DIR = Path(__file__).resolve().parents[1] / "data"


def test_edge_cases_in_multimodal_service(tmp_path: Path):
    builder = MultiModalCatalogBuilder(
        providers=[
            GTFSProvider(DATA_DIR / "raw", align_out_of_range_dates=True),
            ENRProvider(DATA_DIR / "rail"),
            MonorailProvider(DATA_DIR / "monorail"),
            BRTProvider(DATA_DIR / "brt"),
        ],
        interchanges_path=DATA_DIR / "interchanges" / "transfers.csv",
    )
    svc = RoutePlanningService.from_multimodal(builder)

    # 1. Invalid station ID
    with pytest.raises(LocationNotFoundError):
        svc.search_journeys(
            origin_id="NO_SUCH_STOP",
            destination_id="ENR_RAMSES",
            departure_time="08:00:00",
            service_date="2026-11-27",
        )

    # 2. Disconnected mode filter (Metro -> Monorail with Rail-only allowed_modes)
    res_impossible = svc.search_journeys(
        origin_name="Helwan",
        destination_name="Justice City",
        departure_time="08:00:00",
        service_date="2026-11-27",
        allowed_modes={"Rail"},
    )
    assert res_impossible["alternatives"] == []

    # 3. After East Nile Monorail closing (18:00) -> no Monorail route at 22:00
    res_late = svc.search_journeys(
        origin_name="Cairo Stadium",
        destination_name="Justice City",
        departure_time="22:00:00",
        service_date="2026-11-27",
        allowed_modes={"Monorail"},
    )
    assert res_late["alternatives"] == []

    # 4. Empty providers catalog fails gracefully
    empty_svc = RoutePlanningService.from_multimodal(
        MultiModalCatalogBuilder(
            providers=[ENRProvider(tmp_path / "empty_rail")],
        )
    )
    with pytest.raises(LocationNotFoundError):
        empty_svc.search_journeys(
            origin_id="ENR_RAMSES",
            destination_id="ENR_ALEXANDRIA",
            departure_time="08:00:00",
            service_date="2026-11-27",
        )


def test_invalid_coordinates_and_duplicate_stations(tmp_path: Path):
    with pytest.raises(ValueError):
        validate_coordinates(95.0, 31.0)
    with pytest.raises(ValueError):
        validate_coordinates(30.0, float("nan"))

    # Duplicate stop_ids across providers are deduplicated without crashing
    d1 = tmp_path / "r1"
    d2 = tmp_path / "r2"
    for d in (d1, d2):
        d.mkdir()
        (d / "stations.csv").write_text(
            "stop_id,stop_name,stop_lat,stop_lon,operational_status\n"
            "DUP,Dup Station,30.0,31.0,operational\n",
            encoding="utf-8",
        )
        (d / "routes.csv").write_text(
            "route_id,route_short_name,route_long_name,operational_status\n",
            encoding="utf-8",
        )
        (d / "schedules.csv").write_text(
            "trip_id,route_id,train_number,train_class,headsign,service_days,stop_id,stop_sequence,arrival_time,departure_time,is_estimated\n",
            encoding="utf-8",
        )
    cat = MultiModalCatalogBuilder([ENRProvider(d1), ENRProvider(d2)]).build("2026-11-27")
    assert len(cat.stations) == 1


def test_insufficient_transfer_buffer_blocks_connection():
    conns = [
        Connection("A", "B", 3600, 3900, "T1", "R1", "Rail"),
        Connection("B", "C", 4000, 4500, "T2", "R2", "BRT"),  # 100s gap < 300s min
    ]
    stops = {"A": {"name": "A"}, "B": {"name": "B"}, "C": {"name": "C"}}
    router = CSARouter(conns, stops, min_transfer_time=300)
    assert router.find_journey_plan("A", "C", 3500) is None
