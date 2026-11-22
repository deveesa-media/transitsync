"""Validation and Operational Constraints for TransitSync Optimization Engine.

Enforces business logic, domain invariants, time-slot intervals, chronological
ordering, and physical fleet feasibility before passing data to the mathematical solver.
"""

import re
from typing import Set
from optimization.models import OptimizationRequest
from optimization.config import TIME_SLOT_DURATION_MINUTES


class OptimizationError(Exception):
    """Raised when an optimization request violates domain or operational constraints."""
    pass


_TIME_REGEX = re.compile(r"^(\d{1,2}):(\d{2})$")


def time_to_mins(t_str: str) -> int:
    """Parses a time string formatted as HH:MM into total minutes from midnight.
    
    Args:
        t_str: Time string (e.g., '08:30').
        
    Returns:
        Total minutes elapsed since 00:00.
        
    Raises:
        OptimizationError: If format is invalid or values out of bounds (0-23, 0-59).
    """
    match = _TIME_REGEX.match(t_str.strip())
    if not match:
        raise OptimizationError(f"Invalid time format: '{t_str}'. Expected HH:MM.")
    
    h, m = int(match.group(1)), int(match.group(2))
    if not (0 <= h < 24):
        raise OptimizationError(f"Invalid hour in time '{t_str}': {h}. Must be 0-23.")
    if not (0 <= m < 60):
        raise OptimizationError(f"Invalid minute in time '{t_str}': {m}. Must be 0-59.")
        
    return h * 60 + m


def mins_to_time_str(mins: int) -> str:
    """Formats minutes elapsed from midnight into an HH:MM string.
    
    Args:
        mins: Minutes from midnight (can exceed 1440 for multi-day/rollover, modulo applied).
        
    Returns:
        Formatted HH:MM string.
    """
    normalized_mins = mins % 1440
    h = normalized_mins // 60
    m = normalized_mins % 60
    return f"{h:02d}:{m:02d}"


def validate_request(request: OptimizationRequest) -> None:
    """Performs rigorous validation on optimization input data.
    
    Ensures:
      - Non-empty time slots.
      - Strictly chronological time slots without midnight crossover.
      - Consistent time-slot durations.
      - Non-empty routes and unique route IDs.
      - Matching demand array lengths to time-slot count.
      - Non-negative demand entries.
      - Total fleet satisfies the sum of route minimum vehicle allocations.
      
    Args:
        request: OptimizationRequest to validate.
        
    Raises:
        OptimizationError: If any operational constraint or consistency check fails.
    """
    num_slots = len(request.time_slots)
    if num_slots == 0:
        raise OptimizationError("Time slots cannot be empty.")

    # Validate slot formats, chronology, and intervals
    parsed_mins = []
    prev_mins = -1
    for slot in request.time_slots:
        mins = time_to_mins(slot)
        if mins <= prev_mins:
            raise OptimizationError(
                f"Time slots must be strictly chronological. Found {slot} after a later/equal time. "
                "Midnight crossover is not supported."
            )
        prev_mins = mins
        parsed_mins.append(mins)

    # Validate interval consistency
    if num_slots > 1:
        expected_interval = parsed_mins[1] - parsed_mins[0]
        if expected_interval <= 0:
            raise OptimizationError("Time slot interval must be strictly positive.")
        for i in range(1, num_slots):
            actual_interval = parsed_mins[i] - parsed_mins[i - 1]
            if actual_interval != expected_interval:
                raise OptimizationError(
                    f"Inconsistent time slot interval at slot '{request.time_slots[i]}'. "
                    f"Expected {expected_interval} minutes, found {actual_interval} minutes."
                )

    if not request.routes:
        raise OptimizationError("Routes list cannot be empty.")

    route_ids: Set[str] = set()
    total_min_vehicles = 0

    for r in request.routes:
        if not r.route_id.strip():
            raise OptimizationError("Route ID cannot be empty or blank.")
        if r.route_id in route_ids:
            raise OptimizationError(f"Duplicate route ID found: {r.route_id}")
        route_ids.add(r.route_id)

        if len(r.predicted_demand) != num_slots:
            raise OptimizationError(
                f"Route {r.route_id} demand array length ({len(r.predicted_demand)}) "
                f"does not match time_slots length ({num_slots})."
            )

        for d in r.predicted_demand:
            if d < 0:
                raise OptimizationError(f"Negative demand is not allowed on route {r.route_id}.")

        total_min_vehicles += r.minimum_vehicles

    if request.total_fleet < total_min_vehicles:
        raise OptimizationError(
            f"Infeasible: Total fleet ({request.total_fleet}) is less than the minimum "
            f"required vehicles ({total_min_vehicles})."
        )
