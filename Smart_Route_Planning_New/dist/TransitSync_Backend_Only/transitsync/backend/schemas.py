"""Pydantic request and response schemas for the TransitSync Routing API."""

from __future__ import annotations

from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field, model_validator


class SearchRequest(BaseModel):
    """
    Journey search request supporting GTFS stop IDs, station names, or
    geographic coordinates while remaining backward-compatible with
    ``{origin_id, destination_id, departure_time}``.
    """

    origin_id: Optional[str] = Field(default=None, description="Origin GTFS stop_id")
    destination_id: Optional[str] = Field(default=None, description="Destination GTFS stop_id")
    departure_time: str = Field(..., description="Departure time as HH:MM or HH:MM:SS (24h+ supported)")

    service_date: Optional[str] = Field(
        default=None,
        description="Operating date in YYYY-MM-DD format. If omitted, uses the dataset's historical default.",
    )
    origin_name: Optional[str] = Field(default=None, description="Origin station name")
    destination_name: Optional[str] = Field(default=None, description="Destination station name")
    origin_lat: Optional[float] = Field(default=None, description="Origin latitude")
    origin_lon: Optional[float] = Field(default=None, description="Origin longitude")
    destination_lat: Optional[float] = Field(default=None, description="Destination latitude")
    destination_lon: Optional[float] = Field(default=None, description="Destination longitude")

    preference: str = Field(
        default="fastest",
        description="Optimization preference: fastest | least_transfers | least_walking | balanced",
    )
    max_alternatives: int = Field(default=3, ge=1, le=10)
    min_transfer_time_sec: int = Field(default=180, ge=0, le=3600)
    max_walk_distance_m: float = Field(default=1200.0, gt=0.0, le=5000.0)
    allowed_modes: Optional[List[str]] = Field(
        default=None,
        description="Optional filter of allowed mode names (e.g., ['Metro', 'Rail', 'Monorail', 'BRT'])",
    )
    multimodal: bool = Field(
        default=False,
        description="Route across the unified multi-modal network (Metro, Rail, Monorail, BRT).",
    )

    @model_validator(mode="after")
    def validate_endpoints(self) -> "SearchRequest":
        has_origin_coords = self.origin_lat is not None and self.origin_lon is not None
        if (self.origin_lat is None) != (self.origin_lon is None):
            raise ValueError("Both origin_lat and origin_lon must be provided together.")
        if not (self.origin_id or self.origin_name or has_origin_coords):
            raise ValueError(
                "An origin must be specified via origin_id, origin_name, or origin_lat/origin_lon."
            )

        has_dest_coords = self.destination_lat is not None and self.destination_lon is not None
        if (self.destination_lat is None) != (self.destination_lon is None):
            raise ValueError("Both destination_lat and destination_lon must be provided together.")
        if not (self.destination_id or self.destination_name or has_dest_coords):
            raise ValueError(
                "A destination must be specified via destination_id, destination_name, or destination_lat/destination_lon."
            )
        if self.allowed_modes is not None:
            cleaned = [m.strip() for m in self.allowed_modes if isinstance(m, str) and m.strip()]
            if not cleaned:
                raise ValueError("allowed_modes cannot be empty when provided.")
        return self


class JourneyMetricsOut(BaseModel):
    total_duration_sec: int
    initial_waiting_sec: int
    transfer_waiting_sec: int
    waiting_time_sec: int
    in_vehicle_sec: int
    transfer_time_sec: int
    walking_sec: int
    walking_distance_m: float
    total_duration_mins: float
    initial_waiting_mins: float
    waiting_time_mins: float
    transfer_time_mins: float
    in_vehicle_mins: float
    walking_mins: float
    num_transfers: int
    modes_used: List[str]
    transfer_stations: List[str]


class JourneyOptionOut(BaseModel):
    rank: int
    preference: str
    explanation: str
    is_realtime: bool
    has_estimated_legs: bool = False
    schedule_note: str
    query_time: str
    departure_time: str
    arrival_time: str
    crosses_midnight: bool
    metrics: JourneyMetricsOut
    fare: Optional[Dict[str, Any]] = None
    legs: List[Dict[str, Any]]
    segments: List[Dict[str, Any]]


class SearchResponse(BaseModel):
    status: str = "success"
    data: List[JourneyOptionOut]
    metadata: Dict[str, Any]


class HealthResponse(BaseModel):
    status: str
    is_realtime: bool
    default_service_date: str
    calendar_coverage: Dict[str, Any]
    stops_loaded: int
    connections_loaded: int
    multimodal_enabled: bool = False
    multimodal_modes: List[str] = Field(default_factory=list)
    multimodal_stops_loaded: int = 0
    multimodal_connections_loaded: int = 0
    mode_breakdown: Dict[str, Any] = Field(default_factory=dict)
