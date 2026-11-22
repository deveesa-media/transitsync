
"""Fleet Allocator for TransitSync Optimization Engine.

Uses Google OR-Tools CP-SAT to optimize route departures.

Optimization priorities:
    1. Minimize unserved passenger demand.
    2. Minimize peak simultaneous fleet requirement.
    3. Minimize total departures.

Fleet capacity is enforced using conservative time-slot
occupancy constraints.
"""

import math
from typing import Dict, List, Any

from ortools.sat.python import cp_model

from optimization.models import OptimizationRequest
from optimization.config import (
    TIME_SLOT_DURATION_MINUTES,
    LAYOVER_TIME_MINUTES,
    SOLVER_MAX_TIME_SECONDS,
)
from optimization.constraints import time_to_mins


def _get_slot_duration(request: OptimizationRequest) -> int:
    """Returns the duration of one time slot in minutes."""

    if len(request.time_slots) > 1:
        duration = (
            time_to_mins(request.time_slots[1])
            - time_to_mins(request.time_slots[0])
        )
    else:
        duration = TIME_SLOT_DURATION_MINUTES

    if duration <= 0:
        raise ValueError("Time slot duration must be positive.")

    return duration


def _get_turnaround_time(route) -> int:
    """Calculates the complete vehicle operating cycle."""

    return (
        route.travel_time_minutes * 2
        + LAYOVER_TIME_MINUTES
    )


def allocate_vehicles(
    request: OptimizationRequest,
) -> Dict[str, Any]:
    """
    Optimizes route departures using CP-SAT.

    Returns:
        status
        departures
        max_simultaneous_fleet
        turnaround_slots
    """

    num_slots = len(request.time_slots)
    slot_duration = _get_slot_duration(request)

    if num_slots == 0:
        return {"status": "INFEASIBLE"}

    horizon_start = time_to_mins(request.time_slots[0])

    slot_starts = [
        time_to_mins(slot)
        for slot in request.time_slots
    ]

    slot_ends = [
        start + slot_duration
        for start in slot_starts
    ]

    route_turnarounds = {
        route.route_id: _get_turnaround_time(route)
        for route in request.routes
    }

    model = cp_model.CpModel()

    departures = {}
    unserved = {}

    # -------------------------------------------------
    # 1. Decision Variables
    # -------------------------------------------------

    for route in request.routes:

        for t in range(num_slots):

            d = model.NewIntVar(
                0,
                route.maximum_departures_per_hour,
                f"dep_{route.route_id}_{t}",
            )

            departures[route.route_id, t] = d

            demand = route.predicted_demand[t]

            u = model.NewIntVar(
                0,
                demand,
                f"unserved_{route.route_id}_{t}",
            )

            unserved[route.route_id, t] = u

            # Unserved demand cannot be lower than
            # demand minus available departure capacity.

            model.Add(
                u >= demand - d * route.vehicle_capacity
            )

    # -------------------------------------------------
    # 2. Rolling Hourly Departure Constraints
    # -------------------------------------------------

    # A 60-minute interval can intersect an additional
    # partial slot at each edge.
    #
    # Counting all departures in every potentially
    # intersecting slot is conservative but safe.

    window_slots = max(
        1,
        math.ceil(60 / slot_duration) + 1,
    )

    for route in request.routes:

        for start_idx in range(num_slots):

            window = [
                departures[route.route_id, s]
                for s in range(
                    start_idx,
                    min(
                        start_idx + window_slots,
                        num_slots,
                    ),
                )
            ]

            if window:
                model.Add(
                    sum(window)
                    <= route.maximum_departures_per_hour
                )

    # -------------------------------------------------
    # 3. Global Fleet Capacity Constraints
    # -------------------------------------------------

    max_simultaneous_fleet = model.NewIntVar(
        0,
        request.total_fleet,
        "max_simultaneous_fleet",
    )

    for t in range(num_slots):

        potentially_active = []

        interval_start = slot_starts[t]
        interval_end = slot_ends[t]

        for route in request.routes:

            turnaround = route_turnarounds[route.route_id]

            for s in range(num_slots):

                departure_slot_start = slot_starts[s]
                departure_slot_end = slot_ends[s]

                # A departure from slot s may overlap
                # the target interval t if its possible
                # operating interval intersects it.

                can_overlap = (
                    departure_slot_start < interval_end
                    and departure_slot_end + turnaround
                    > interval_start
                )

                if can_overlap:

                    potentially_active.append(
                        departures[route.route_id, s]
                    )

        if potentially_active:

            active_upper_bound = sum(potentially_active)

            model.Add(
                active_upper_bound <= request.total_fleet
            )

            model.Add(
                active_upper_bound <= max_simultaneous_fleet
            )

    # -------------------------------------------------
    # 4. Optimization Expressions
    # -------------------------------------------------

    total_unserved = sum(unserved.values())

    total_departures = sum(departures.values())

    # -------------------------------------------------
    # 5. Lexicographic Optimization
    # -------------------------------------------------

    # Stage 1:
    # Minimize unserved passenger demand.

    model.Minimize(total_unserved)

    solver = cp_model.CpSolver()

    solver.parameters.max_time_in_seconds = (
        SOLVER_MAX_TIME_SECONDS
    )

    solver.parameters.num_search_workers = 4

    status_1 = solver.Solve(model)

    if status_1 not in (
        cp_model.OPTIMAL,
        cp_model.FEASIBLE,
    ):
        return {
            "status": solver.StatusName(status_1)
        }

    best_unserved = solver.Value(total_unserved)

    model.Add(
        total_unserved == best_unserved
    )

    # Stage 2:
    # Minimize peak fleet requirement.

    model.Minimize(max_simultaneous_fleet)

    solver_2 = cp_model.CpSolver()

    solver_2.parameters.max_time_in_seconds = (
        SOLVER_MAX_TIME_SECONDS
    )

    solver_2.parameters.num_search_workers = 4

    status_2 = solver_2.Solve(model)

    if status_2 not in (
        cp_model.OPTIMAL,
        cp_model.FEASIBLE,
    ):
        return {
            "status": solver_2.StatusName(status_2)
        }

    best_peak_fleet = solver_2.Value(
        max_simultaneous_fleet
    )

    model.Add(
        max_simultaneous_fleet == best_peak_fleet
    )

    # Stage 3:
    # Minimize unnecessary departures.

    model.Minimize(total_departures)

    solver_3 = cp_model.CpSolver()

    solver_3.parameters.max_time_in_seconds = (
        SOLVER_MAX_TIME_SECONDS
    )

    solver_3.parameters.num_search_workers = 4

    status_3 = solver_3.Solve(model)

    if status_3 not in (
        cp_model.OPTIMAL,
        cp_model.FEASIBLE,
    ):
        return {
            "status": solver_3.StatusName(status_3)
        }

    # -------------------------------------------------
    # 6. Extract Final Solution
    # -------------------------------------------------

    extracted_departures = {
        route.route_id: []
        for route in request.routes
    }

    for route in request.routes:

        for t in range(num_slots):

            value = solver_3.Value(
                departures[route.route_id, t]
            )

            extracted_departures[
                route.route_id
            ].append(int(value))

    # OPTIMAL is reported only if all three
    # optimization stages proved optimality.

    all_optimal = (
        status_1 == cp_model.OPTIMAL
        and status_2 == cp_model.OPTIMAL
        and status_3 == cp_model.OPTIMAL
    )

    final_status = (
        "OPTIMAL"
        if all_optimal
        else "FEASIBLE"
    )

    return {
        "status": final_status,

        "departures": extracted_departures,

        # This is the conservative modelled peak,
        # not necessarily the exact physical peak.

        "max_simultaneous_fleet": int(
            solver_3.Value(max_simultaneous_fleet)
        ),

        "turnaround_slots": {
            route.route_id: max(
                1,
                math.ceil(
                    route_turnarounds[route.route_id]
                    / slot_duration
                ),
            )
            for route in request.routes
        },
    }
