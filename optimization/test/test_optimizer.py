import pytest
from types import SimpleNamespace

from optimization.optimizer import run_optimization
from optimization.scheduler import verify_no_overlaps
from optimization.constraints import OptimizationError
def create_payload(
    time_slots=None,
    demand=None,
    total_fleet=10,
    vehicle_capacity=40,
    travel_time=10,
    max_departures=10,
    minimum_vehicles=1,
):
    """Create a reusable optimization request for tests."""

    time_slots = time_slots or ["08:00", "08:30"]
    demand = demand if demand is not None else [100] * len(time_slots)

    return {
        "date": "2026-11-23",
        "time_slots": time_slots,
        "routes": [
            {
                "route_id": "R01",
                "predicted_demand": demand,
                "vehicle_capacity": vehicle_capacity,
                "minimum_vehicles": minimum_vehicles,
                "maximum_departures_per_hour": max_departures,
                "travel_time_minutes": travel_time,
            }
        ],
        "total_fleet": total_fleet,
    }


def assert_successful_result(result):
    """Ensure the optimizer returned a valid solution."""

    assert result["status"] in ("OPTIMAL", "FEASIBLE"), (
        f"Optimization failed: {result}"
    )

    assert "metrics_optimized" in result
    assert "schedules" in result


# =========================================================
# 1. Independent Schedule Validation
# =========================================================

def test_validator_detects_overlapping_trips():
    """A vehicle must not operate two overlapping trips."""

    bad_schedule = {
        "R01": [
            SimpleNamespace(
                vehicle_id="V1",
                departure_mins=100,
                return_mins=200,
            ),
            SimpleNamespace(
                vehicle_id="V1",
                departure_mins=150,
                return_mins=250,
            ),
        ]
    }

    with pytest.raises(OptimizationError, match="(?i)overlap"):
        verify_no_overlaps(bad_schedule)
def test_validator_allows_consecutive_trips():
    """A vehicle can start a new trip exactly when the previous one ends."""

    valid_schedule = {
        "R01": [
            SimpleNamespace(
                vehicle_id="V1",
                departure_mins=100,
                return_mins=150,
            ),
            SimpleNamespace(
                vehicle_id="V1",
                departure_mins=150,
                return_mins=200,
            ),
        ]
    }

    # Should not raise an exception.
    verify_no_overlaps(valid_schedule)


# =========================================================
# 2. Fleet Allocation and Vehicle Utilization
# =========================================================

def test_overlapping_trips_prevention_and_utilization():
    """
    Verify that trips with a 60-minute turnaround
    are assigned to different available vehicles.
    """

    payload = create_payload(
        time_slots=["08:00", "08:30"],
        demand=[100, 100],
        total_fleet=10,
        vehicle_capacity=40,
        travel_time=25,
        max_departures=10,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    # 100 passengers / 40 seats = at least 3 departures per slot.
    assert result["metrics_optimized"]["total_departures"] >= 6

    assert result["unique_vehicles_used"] == 6
    assert result["unused_vehicles"] == 4

    assert result["unused_vehicles"] >= 0
    assert result["unique_vehicles_used"] <= payload["total_fleet"]


def test_fleet_usage_never_exceeds_available_fleet():
    """The optimizer must respect the total physical fleet."""

    payload = create_payload(
        time_slots=["08:00", "08:30"],
        demand=[300, 300],
        total_fleet=4,
        vehicle_capacity=40,
        travel_time=30,
        max_departures=10,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert result["unique_vehicles_used"] <= 4
    assert result["unused_vehicles"] >= 0


# =========================================================
# 3. Rolling Hour Departure Constraints
# =========================================================

def test_rolling_hour_departure_limit():
    """
    Total departures within the rolling 60-minute window
    must not exceed the configured route limit.
    """

    payload = create_payload(
        time_slots=["08:00", "08:30"],
        demand=[500, 500],
        total_fleet=20,
        vehicle_capacity=40,
        travel_time=10,
        max_departures=3,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert result["metrics_optimized"]["total_departures"] == 3


def test_departures_respect_route_hourly_limit_with_multiple_slots():
    """A larger number of slots must not bypass the hourly limit."""

    payload = create_payload(
        time_slots=["08:00", "08:15", "08:30", "08:45"],
        demand=[500, 500, 500, 500],
        total_fleet=20,
        vehicle_capacity=40,
        travel_time=5,
        max_departures=4,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert result["metrics_optimized"]["total_departures"] <= 4


# =========================================================
# 4. Input Validation
# =========================================================

def test_infeasible_minimum_vehicle_requirement():
    """Minimum required vehicles cannot exceed the available fleet."""

    payload = create_payload(
        time_slots=["08:00"],
        demand=[10],
        total_fleet=2,
        minimum_vehicles=5,
        max_departures=1,
    )

    result = run_optimization(payload)

    assert result["status"] == "INFEASIBLE"
    assert "minimum required vehicles" in result["error"].lower()


def test_invalid_non_chronological_time_slots():
    """Time slots must be strictly chronological."""

    payload = create_payload(
        time_slots=["09:00", "08:00"],
        demand=[10, 10],
    )

    result = run_optimization(payload)

    assert result["status"] == "INFEASIBLE"
    assert "strictly chronological" in result["error"].lower()


def test_duplicate_time_slots_are_rejected():
    """Duplicate time slots must not be accepted."""

    payload = create_payload(
        time_slots=["08:00", "08:00"],
        demand=[10, 10],
    )

    result = run_optimization(payload)

    assert result["status"] == "INFEASIBLE"


# =========================================================
# 5. Demand and Capacity
# =========================================================

def test_demand_exceeds_available_capacity():
    """
    The optimizer must report unserved passengers
    when available departures cannot serve all demand.
    """

    payload = create_payload(
        time_slots=["08:00"],
        demand=[500],
        total_fleet=5,
        vehicle_capacity=10,
        travel_time=10,
        max_departures=1,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert result["metrics_optimized"]["total_unserved_demand"] > 0


def test_zero_demand_does_not_require_departures():
    """Zero demand should not create unnecessary optimized trips."""

    payload = create_payload(
        time_slots=["08:00", "08:30"],
        demand=[0, 0],
        total_fleet=10,
        vehicle_capacity=40,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert result["metrics_optimized"]["total_unserved_demand"] == 0
    assert result["metrics_optimized"]["total_departures"] == 0


# =========================================================
# 6. Basic Result Consistency
# =========================================================

def test_unused_vehicles_calculation():
    """Used and unused vehicles must add up to the total fleet."""

    payload = create_payload(
        time_slots=["08:00"],
        demand=[100],
        total_fleet=10,
        vehicle_capacity=40,
    )

    result = run_optimization(payload)

    assert_successful_result(result)

    assert (
        result["unique_vehicles_used"] + result["unused_vehicles"]
        == payload["total_fleet"]
    )

def test_optimized_metrics_are_non_negative():
    """All numeric optimization metrics must be non-negative."""

    payload = create_payload()

    result = run_optimization(payload)

    assert_successful_result(result)

    metrics = result["metrics_optimized"]

    assert metrics["total_departures"] >= 0
    assert metrics["total_unserved_demand"] >= 0
    assert metrics["average_waiting_time_minutes"] >= 0

    for metric_name, value in metrics.items():

        if isinstance(value, (int, float)) and not isinstance(value, bool):
            assert value >= 0, (
                f"Metric '{metric_name}' has a negative value: {value}"
            )
