import pytest
from transitsync.routing_engine.schedule_router import CSARouter
from transitsync.data_pipeline.gtfs_parser import Connection


def test_missed_connection_handling():
    # Setup synthetic fixture mimicking a missed Cairo Metro transfer
    conns = [
        Connection("A", "B", 3600, 3900, "Trip1", "R1", "Metro"),  # Arrives B at 01:05:00
        Connection("B", "C", 3960, 4200, "Trip2", "R2", "Bus"),    # Departs B at 01:06:00 (Only 60 sec transfer)
        Connection("B", "C", 4800, 5100, "Trip3", "R2", "Bus"),    # Departs B at 01:20:00 (Valid transfer)
    ]
    router = CSARouter(conns, {"A": {}, "B": {}, "C": {}})
    router.MIN_TRANSFER_TIME = 180  # 3 minutes required

    journey = router.find_fastest_journey("A", "C", 3500)

    # Must wait for Trip3, because Trip2 is missed (1 min transfer < 3 min limit)
    assert journey is not None
    assert journey[1].trip_id == "Trip3"
