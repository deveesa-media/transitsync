"""Pydantic V2 Data Models for TransitSync Optimization Engine.

Defines schemas for optimization inputs, route configurations, vehicle assignments,
schedules, and performance evaluation metrics.
"""

from typing import List, Optional
from pydantic import BaseModel, Field, field_validator


class RouteDemand(BaseModel):
    """Specification of transit demand and operational constraints for a single route."""
    route_id: str = Field(..., min_length=1, description="Unique route identifier")
    predicted_demand: List[int] = Field(..., description="Predicted passenger demand per time slot")
    vehicle_capacity: int = Field(..., gt=0, description="Passenger capacity of each vehicle on this route")
    minimum_vehicles: int = Field(default=1, ge=0, description="Minimum fleet allocation reserved for this route")
    maximum_departures_per_hour: int = Field(..., gt=0, description="Maximum departures permitted within any rolling 60-minute window")
    travel_time_minutes: int = Field(..., gt=0, description="One-way travel time in minutes")

    @field_validator("predicted_demand")
    @classmethod
    def validate_non_negative_demand(cls, demand_list: List[int]) -> List[int]:
        for idx, val in enumerate(demand_list):
            if val < 0:
                raise ValueError(f"Predicted demand cannot be negative at index {idx}: {val}")
        return demand_list


class OptimizationRequest(BaseModel):
    """Input payload representing an entire transit optimization scenario."""
    date: str = Field(..., description="Date of the optimization horizon (e.g. YYYY-MM-DD)")
    time_slots: List[str] = Field(..., min_length=1, description="Chronological time slot start times (HH:MM)")
    routes: List[RouteDemand] = Field(..., min_length=1, description="List of routes with operational requirements")
    total_fleet: int = Field(..., gt=0, description="Total physical vehicles available across all routes")


class VehicleAssignment(BaseModel):
    """Assignment of a physical vehicle to a specific scheduled trip."""
    vehicle_id: str = Field(..., description="Unique physical vehicle identifier")
    departure_time: str = Field(..., description="Departure time in HH:MM")
    return_available_time: str = Field(..., description="Time vehicle returns and becomes available again in HH:MM")
    departure_mins: int = Field(..., description="Internal minutes from midnight for departure")
    return_mins: int = Field(..., description="Internal minutes from midnight for return readiness")


class RouteSchedule(BaseModel):
    """Comprehensive scheduled timetable and operational output for a route."""
    route_id: str
    departure_times: List[str]
    vehicle_assignments: List[VehicleAssignment]
    allocated_vehicles: int
    required_departures: int
    predicted_demand: int
    available_capacity: int
    unserved_demand: int


class PerformanceMetrics(BaseModel):
    """Key performance indicators for evaluating timetable and resource quality."""
    average_waiting_time_minutes: float
    total_unserved_demand: int
    vehicle_utilization_percentage: float
    total_departures: int


class OptimizationResponse(BaseModel):
    """Final output response containing schedules, fleet metrics, and baseline comparisons."""
    status: str
    date: str
    schedules: List[RouteSchedule] = Field(default_factory=list)
    max_simultaneous_fleet_usage: int = 0
    unique_vehicles_used: int = 0
    unused_vehicles: int = 0
    metrics_optimized: Optional[PerformanceMetrics] = None
    metrics_baseline: Optional[PerformanceMetrics] = None
    error: Optional[str] = None
