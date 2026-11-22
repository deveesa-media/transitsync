
"""Physical Vehicle Scheduler and Performance Evaluator.

Converts optimized departure allocations into physical vehicle
assignments and calculates operational performance metrics.
"""

import math
from bisect import bisect_left
from typing import List, Dict, Any, Set

from optimization.models import (
    OptimizationRequest,
    RouteDemand,
    RouteSchedule,
    VehicleAssignment,
    PerformanceMetrics,
)

from optimization.config import (
    TIME_SLOT_DURATION_MINUTES,
    LAYOVER_TIME_MINUTES,
)

from optimization.constraints import (
    time_to_mins,
    mins_to_time_str,
    OptimizationError,
)


# =====================================================
# 1. Time Utilities
# =====================================================

def _get_slot_duration(request: OptimizationRequest) -> int:
    """Returns the duration of one time slot."""

    if len(request.time_slots) > 1:

        duration = (
            time_to_mins(request.time_slots[1])
            - time_to_mins(request.time_slots[0])
        )

    else:
        duration = TIME_SLOT_DURATION_MINUTES

    if duration <= 0:
        raise OptimizationError(
            "Time slot duration must be positive."
        )

    return duration


def _get_turnaround(route: RouteDemand) -> int:
    """Returns complete round-trip operating time."""

    return (
        route.travel_time_minutes * 2
        + LAYOVER_TIME_MINUTES
    )


# =====================================================
# 2. Physical Schedule Generation
# =====================================================

def generate_schedule(
    request: OptimizationRequest,
    allocation: Dict[str, Any],
) -> Dict[str, Any]:
    """
    Generates conflict-free physical vehicle assignments.

    The scheduler never silently delays optimized departures.
    If no vehicle is available, it raises OptimizationError.
    """

    slot_duration = _get_slot_duration(request)

    horizon_start = time_to_mins(
        request.time_slots[0]
    )

    horizon_end = (
        time_to_mins(request.time_slots[-1])
        + slot_duration
    )

    total_horizon_mins = (
        horizon_end - horizon_start
    )

    if total_horizon_mins <= 0:
        raise OptimizationError(
            "Invalid scheduling horizon."
        )

    # -------------------------------------------------
    # Global Physical Vehicle Pool
    # -------------------------------------------------

    global_pool = [
        {
            "id": f"V{str(i + 1).zfill(3)}",
            "available_at": horizon_start,
        }
        for i in range(request.total_fleet)
    ]

    # -------------------------------------------------
    # Collect Requested Departure Events
    # -------------------------------------------------

    requested_departures = []

    for route in request.routes:

        deps_per_slot = allocation["departures"].get(
            route.route_id,
            [],
        )

        if len(deps_per_slot) != len(request.time_slots):
            raise OptimizationError(
                f"Invalid departure allocation for route "
                f"{route.route_id}."
            )

        turnaround = _get_turnaround(route)

        for t_idx, num_deps in enumerate(deps_per_slot):

            if num_deps < 0:
                raise OptimizationError(
                    "Negative departure count detected."
                )

            if num_deps == 0:
                continue

            if num_deps > slot_duration:
                raise OptimizationError(
                    f"Route {route.route_id} has more "
                    "departures than the minute-based "
                    "scheduler can represent uniquely."
                )

            slot_start = time_to_mins(
                request.time_slots[t_idx]
            )

            for i in range(num_deps):

                # Integer distribution without losing
                # the remainder of the time slot.

                req_time = (
                    slot_start
                    + (i * slot_duration) // num_deps
                )

                requested_departures.append(
                    {
                        "route_id": route.route_id,
                        "req_time": req_time,
                        "turnaround": turnaround,
                        "slot_idx": t_idx,
                    }
                )

    # Chronological ordering
    requested_departures.sort(
        key=lambda x: (
            x["req_time"],
            x["route_id"],
        )
    )

    # -------------------------------------------------
    # Assign Physical Vehicles
    # -------------------------------------------------

    assigned_schedules: Dict[
        str, List[VehicleAssignment]
    ] = {
        route.route_id: []
        for route in request.routes
    }

    unique_vehicles_used: Set[str] = set()

    for dep in requested_departures:

        req_time = dep["req_time"]

        available_vehicles = [
            vehicle
            for vehicle in global_pool
            if vehicle["available_at"] <= req_time
        ]

        if not available_vehicles:

            raise OptimizationError(
                "Physical Scheduling Failure: "
                f"No vehicle available at "
                f"{mins_to_time_str(req_time)} "
                f"for route '{dep['route_id']}'. "
                "Allocator and scheduler are inconsistent."
            )

        # Earliest available vehicle, deterministic tie-break.
        vehicle = min(
            available_vehicles,
            key=lambda v: (
                v["available_at"],
                v["id"],
            ),
        )

        actual_dep_time = req_time

        return_time = (
            actual_dep_time + dep["turnaround"]
        )

        vehicle["available_at"] = return_time

        unique_vehicles_used.add(vehicle["id"])

        assignment = VehicleAssignment(
            vehicle_id=vehicle["id"],
            departure_time=mins_to_time_str(
                actual_dep_time
            ),
            return_available_time=mins_to_time_str(
                return_time
            ),
            departure_mins=actual_dep_time,
            return_mins=return_time,
        )

        assigned_schedules[
            dep["route_id"]
        ].append(assignment)

    # -------------------------------------------------
    # Independent Physical Validation
    # -------------------------------------------------

    verify_no_overlaps(
        assigned_schedules
    )

    verify_rolling_departure_limits(
        assigned_schedules,
        request,
    )

    # -------------------------------------------------
    # Compile Route Schedules and Metrics
    # -------------------------------------------------

    schedules: List[RouteSchedule] = []

    opt_total_wait = 0.0

    total_pax = 0
    total_unserved = 0
    opt_departures = 0

    for route in request.routes:

        assignments = assigned_schedules[
            route.route_id
        ]

        deps_count = len(assignments)

        opt_departures += deps_count

        route_pax = sum(
            route.predicted_demand
        )

        total_pax += route_pax

        # Unserved demand per original time slot.
        # Demand is not transferred between slots.

        route_unserved = 0

        deps_per_slot = allocation["departures"][
            route.route_id
        ]

        for t_idx, d_count in enumerate(
            deps_per_slot
        ):

            slot_demand = route.predicted_demand[t_idx]

            slot_capacity = (
                d_count * route.vehicle_capacity
            )

            route_unserved += max(
                0,
                slot_demand - slot_capacity,
            )

        total_unserved += route_unserved

        available_capacity = (
            deps_count * route.vehicle_capacity
        )

        # Passenger waiting time
        opt_wait = calculate_dynamic_waiting_time(
            route,
            request.time_slots,
            assignments,
            slot_duration,
        )

        opt_total_wait += opt_wait

        used_by_route = len(
            {
                assignment.vehicle_id
                for assignment in assignments
            }
        )

        schedules.append(
            RouteSchedule(
                route_id=route.route_id,
                departure_times=[
                    assignment.departure_time
                    for assignment in assignments
                ],
                vehicle_assignments=assignments,
                allocated_vehicles=used_by_route,
                required_departures=deps_count,
                predicted_demand=route_pax,
                available_capacity=available_capacity,
                unserved_demand=route_unserved,
            )
        )

    avg_wait_opt = (
        opt_total_wait / total_pax
        if total_pax > 0
        else 0.0
    )

    # -------------------------------------------------
    # Fleet Utilization
    # -------------------------------------------------

    total_active_mins = 0

    for assignments in assigned_schedules.values():

        for assignment in assignments:

            op_start = max(
                assignment.departure_mins,
                horizon_start,
            )

            op_end = min(
                assignment.return_mins,
                horizon_end,
            )

            if op_end > op_start:
                total_active_mins += (
                    op_end - op_start
                )

    total_fleet_mins = (
        request.total_fleet * total_horizon_mins
    )

    opt_utilization = (
        total_active_mins / total_fleet_mins * 100.0
        if total_fleet_mins > 0
        else 0.0
    )

    # -------------------------------------------------
    # Actual Peak Simultaneous Fleet
    # -------------------------------------------------

    all_dep_times = sorted(
        {
            assignment.departure_mins
            for assignments in assigned_schedules.values()
            for assignment in assignments
        }
    )

    actual_peak_fleet = 0

    for t_check in all_dep_times:

        current_active = sum(
            1
            for assignments in assigned_schedules.values()
            for assignment in assignments
            if (
                assignment.departure_mins
                <= t_check
                < assignment.return_mins
            )
        )

        actual_peak_fleet = max(
            actual_peak_fleet,
            current_active,
        )

    if actual_peak_fleet > request.total_fleet:
        raise OptimizationError(
            "Physical fleet capacity exceeded."
        )

    # -------------------------------------------------
    # Baseline Comparison
    # -------------------------------------------------

    baseline_metrics = calculate_baseline(
        request,
        slot_duration,
    )

    return {
        "schedules": schedules,

        "max_simultaneous_fleet": actual_peak_fleet,

        "unique_vehicles_used": len(
            unique_vehicles_used
        ),

        "unused_vehicles": (
            request.total_fleet
            - len(unique_vehicles_used)
        ),

        "metrics_optimized": PerformanceMetrics(
            average_waiting_time_minutes=round(
                avg_wait_opt,
                2,
            ),
            total_unserved_demand=total_unserved,
            vehicle_utilization_percentage=round(
                opt_utilization,
                2,
            ),
            total_departures=opt_departures,
        ),

        "metrics_baseline": baseline_metrics,
    }


# =====================================================
# 3. Independent Physical Validators
# =====================================================

def verify_no_overlaps(
    assigned_schedules: Dict[
        str, List[VehicleAssignment]
    ],
) -> None:
    """Ensures no physical vehicle is double-booked."""

    vehicle_timelines: Dict[
        str, List[tuple]
    ] = {}

    for route_id, assignments in (
        assigned_schedules.items()
    ):

        for assignment in assignments:

            vehicle_timelines.setdefault(
                assignment.vehicle_id,
                [],
            ).append(
                (
                    assignment.departure_mins,
                    assignment.return_mins,
                    route_id,
                )
            )

    for vehicle_id, timeline in (
        vehicle_timelines.items()
    ):

        timeline.sort(
            key=lambda x: x[0]
        )

        for i in range(1, len(timeline)):

            previous_return = timeline[i - 1][1]

            current_departure = timeline[i][0]

            if current_departure < previous_return:

                raise OptimizationError(
                    f"Vehicle {vehicle_id} has overlapping "
                    f"assignments between "
                    f"{mins_to_time_str(previous_return)} "
                    f"and "
                    f"{mins_to_time_str(current_departure)}."
                )


def verify_rolling_departure_limits(
    assigned_schedules: Dict[
        str, List[VehicleAssignment]
    ],
    request: OptimizationRequest,
) -> None:
    """
    Verifies the maximum departures in every rolling
    60-minute interval for each route.
    """

    for route in request.routes:

        assignments = assigned_schedules.get(
            route.route_id,
            [],
        )

        departure_minutes = sorted(
            assignment.departure_mins
            for assignment in assignments
        )

        for i, start_time in enumerate(
            departure_minutes
        ):

            end_time = start_time + 60

            count = (
                bisect_left(
                    departure_minutes,
                    end_time,
                )
                - i
            )

            if count > route.maximum_departures_per_hour:

                raise OptimizationError(
                    f"Route {route.route_id} exceeds "
                    f"the rolling hourly departure limit. "
                    f"Found {count}, limit is "
                    f"{route.maximum_departures_per_hour}."
                )


# =====================================================
# 4. Dynamic Passenger Waiting Time
# =====================================================

def calculate_dynamic_waiting_time(
    route: RouteDemand,
    time_slots: List[str],
    assignments: List[VehicleAssignment],
    slot_duration: int,
) -> float:
    """
    Calculates total passenger waiting minutes.

    Assumes uniform passenger arrivals within each slot.

    Passengers arriving after the final departure wait
    until the simulation horizon ends.
    """

    horizon_end = (
        time_to_mins(time_slots[-1])
        + slot_duration
    )

    departure_minutes = sorted(
        assignment.departure_mins
        for assignment in assignments
    )

    total_wait = 0.0

    for t_idx, slot in enumerate(time_slots):

        passengers = route.predicted_demand[t_idx]

        if passengers <= 0:
            continue

        slot_start = time_to_mins(slot)

        slot_end = slot_start + slot_duration

        passengers_per_minute = (
            passengers / slot_duration
        )

        for minute in range(
            slot_start,
            slot_end,
        ):

            next_idx = bisect_left(
                departure_minutes,
                minute,
            )

            if next_idx < len(departure_minutes):

                wait = (
                    departure_minutes[next_idx]
                    - minute
                )

            else:

                wait = max(
                    0,
                    horizon_end - minute,
                )

            total_wait += (
                wait * passengers_per_minute
            )

    return total_wait


# =====================================================
# 5. Baseline Performance Evaluation
# =====================================================

def calculate_baseline(
    request: OptimizationRequest,
    slot_duration: int,
) -> PerformanceMetrics:
    """
    Calculates a traditional fixed-headway baseline.

    Uses the same total fleet as the optimized solution.

    Remaining vehicles are distributed proportionally
    to route demand using the largest remainder method.
    """

    total_fleet = request.total_fleet

    routes = request.routes

    horizon_start = time_to_mins(
        request.time_slots[0]
    )

    horizon_end = (
        time_to_mins(request.time_slots[-1])
        + slot_duration
    )

    total_horizon_mins = (
        horizon_end - horizon_start
    )

    # -------------------------------------------------
    # 1. Minimum Fleet Allocation
    # -------------------------------------------------

    allocated_fleet = {
        route.route_id: route.minimum_vehicles
        for route in routes
    }

    minimum_total = sum(
        allocated_fleet.values()
    )

    if minimum_total > total_fleet:

        raise OptimizationError(
            "Baseline minimum vehicle requirements "
            "exceed the available fleet."
        )

    remaining_fleet = (
        total_fleet - minimum_total
    )

    total_demand = sum(
        sum(route.predicted_demand)
        for route in routes
    )

    if remaining_fleet > 0 and routes:

        if total_demand > 0:

            fractions = {}

            for route in routes:

                route_demand = sum(
                    route.predicted_demand
                )

                quota = (
                    route_demand
                    / total_demand
                    * remaining_fleet
                )

                whole = int(quota)

                allocated_fleet[
                    route.route_id
                ] += whole

                fractions[
                    route.route_id
                ] = quota - whole

            leftover = (
                total_fleet
                - sum(allocated_fleet.values())
            )

            ordered_routes = sorted(
                fractions.items(),
                key=lambda x: (
                    -x[1],
                    x[0],
                ),
            )

            for route_id, _ in ordered_routes[
                :leftover
            ]:

                allocated_fleet[route_id] += 1

        else:

            for i in range(remaining_fleet):

                route_id = routes[
                    i % len(routes)
                ].route_id

                allocated_fleet[route_id] += 1

    # -------------------------------------------------
    # 2. Fixed Headway Schedule
    # -------------------------------------------------

    base_assignments: Dict[
        str, List[VehicleAssignment]
    ] = {
        route.route_id: []
        for route in routes
    }

    global_base_pool = [
        {
            "id": f"BV{str(i + 1).zfill(3)}",
            "available_at": horizon_start,
        }
        for i in range(total_fleet)
    ]

    pool_idx = 0

    base_departures = 0
    base_unserved = 0
    base_total_wait = 0.0
    total_pax = 0

    for route in routes:

        route_pax = sum(
            route.predicted_demand
        )

        total_pax += route_pax

        vehicle_count = allocated_fleet[
            route.route_id
        ]

        if vehicle_count == 0:

            base_unserved += route_pax

            base_total_wait += (
                calculate_dynamic_waiting_time(
                    route,
                    request.time_slots,
                    [],
                    slot_duration,
                )
            )

            continue

        if route.maximum_departures_per_hour <= 0:

            raise OptimizationError(
                f"Invalid hourly departure limit "
                f"for route {route.route_id}."
            )

        turnaround = _get_turnaround(route)

        min_headway = (
            60.0
            / route.maximum_departures_per_hour
        )

        headway = max(
            turnaround / vehicle_count,
            min_headway,
        )

        route_pool = global_base_pool[
            pool_idx: pool_idx + vehicle_count
        ]

        pool_idx += vehicle_count

        if not route_pool:
            raise OptimizationError(
                "Baseline vehicle allocation failed."
            )

        target_time = float(horizon_start)

        route_assignments = []

        while target_time < horizon_end:

            target_departure = int(
                round(target_time)
            )

            if target_departure >= horizon_end:
                break

            # Select the earliest available vehicle.
            vehicle = min(
                route_pool,
                key=lambda v: (
                    v["available_at"],
                    v["id"],
                ),
            )

            departure_time = max(
                target_departure,
                vehicle["available_at"],
            )

            if departure_time >= horizon_end:
                break

            return_time = (
                departure_time + turnaround
            )

            vehicle["available_at"] = return_time

            route_assignments.append(
                VehicleAssignment(
                    vehicle_id=vehicle["id"],
                    departure_time=mins_to_time_str(
                        departure_time
                    ),
                    return_available_time=mins_to_time_str(
                        return_time
                    ),
                    departure_mins=departure_time,
                    return_mins=return_time,
                )
            )

            target_time += headway

        base_assignments[
            route.route_id
        ] = route_assignments

        base_departures += len(
            route_assignments
        )

        # -------------------------------------------------
        # Baseline Unserved Demand Per Slot
        # -------------------------------------------------

        slot_departures = [
            0
            for _ in request.time_slots
        ]

        for assignment in route_assignments:

            slot_idx = (
                assignment.departure_mins
                - horizon_start
            ) // slot_duration

            if 0 <= slot_idx < len(slot_departures):

                slot_departures[slot_idx] += 1

        route_unserved = 0

        for t_idx, count in enumerate(
            slot_departures
        ):

            slot_demand = (
                route.predicted_demand[t_idx]
            )

            slot_capacity = (
                count * route.vehicle_capacity
            )

            route_unserved += max(
                0,
                slot_demand - slot_capacity,
            )

        base_unserved += route_unserved

        # -------------------------------------------------
        # Baseline Waiting Time
        # -------------------------------------------------

        base_total_wait += (
            calculate_dynamic_waiting_time(
                route,
                request.time_slots,
                route_assignments,
                slot_duration,
            )
        )

    # -------------------------------------------------
    # 3. Independent Baseline Validation
    # -------------------------------------------------

    verify_no_overlaps(
        base_assignments
    )

    verify_rolling_departure_limits(
        base_assignments,
        request,
    )

    # -------------------------------------------------
    # 4. Baseline Average Waiting Time
    # -------------------------------------------------

    avg_wait_base = (
        base_total_wait / total_pax
        if total_pax > 0
        else 0.0
    )

    # -------------------------------------------------
    # 5. Baseline Fleet Utilization
    # -------------------------------------------------

    total_base_active_mins = 0

    for assignments in base_assignments.values():

        for assignment in assignments:

            op_start = max(
                assignment.departure_mins,
                horizon_start,
            )

            op_end = min(
                assignment.return_mins,
                horizon_end,
            )

            if op_end > op_start:

                total_base_active_mins += (
                    op_end - op_start
                )

    total_fleet_mins = (
        total_fleet * total_horizon_mins
    )

    base_utilization = (
        total_base_active_mins
        / total_fleet_mins
        * 100.0
        if total_fleet_mins > 0
        else 0.0
    )

    return PerformanceMetrics(
        average_waiting_time_minutes=round(
            avg_wait_base,
            2,
        ),
        total_unserved_demand=base_unserved,
        vehicle_utilization_percentage=round(
            base_utilization,
            2,
        ),
        total_departures=base_departures,
    )
