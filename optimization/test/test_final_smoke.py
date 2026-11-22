
import json
from optimization.optimizer import run_optimization


def test_final_optimization_smoke():
    payload = {
        "date": "2026-11-23",
        "time_slots": ["08:00", "08:30"],
        "routes": [
            {
                "route_id": "R01",
                "predicted_demand": [100, 100],
                "vehicle_capacity": 40,
                "minimum_vehicles": 1,
                "maximum_departures_per_hour": 10,
                "travel_time_minutes": 10,
            },
            {
                "route_id": "R02",
                "predicted_demand": [80, 120],
                "vehicle_capacity": 40,
                "minimum_vehicles": 1,
                "maximum_departures_per_hour": 10,
                "travel_time_minutes": 15,
            },
        ],
        "total_fleet": 10,
    }

    result = run_optimization(payload)

    assert result["status"] in ("OPTIMAL", "FEASIBLE")

    required_fields = [
        "status",
        "date",
        "schedules",
        "max_simultaneous_fleet_usage",
        "unique_vehicles_used",
        "unused_vehicles",
        "metrics_optimized",
        "metrics_baseline",
    ]

    for field in required_fields:
        assert field in result, f"Missing field: {field}"

    assert result["unique_vehicles_used"] >= 0
    assert result["unused_vehicles"] >= 0

    assert (
        result["unique_vehicles_used"] + result["unused_vehicles"]
        == payload["total_fleet"]
    )

    assert result["max_simultaneous_fleet_usage"] <= payload["total_fleet"]

    metrics = result["metrics_optimized"]

    assert metrics["total_departures"] >= 0
    assert metrics["total_unserved_demand"] >= 0
    assert metrics["average_waiting_time_minutes"] >= 0

    serialized_result = json.dumps(result)
    assert len(serialized_result) > 0
