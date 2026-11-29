"""Canonical unified data models shared across all TransitSync transport modes."""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from typing import Any, Dict, Optional


class TransportMode(str, Enum):
    """Supported public transportation modes in TransitSync."""

    METRO = "Metro"
    RAIL = "Rail"
    MONORAIL = "Monorail"
    BRT = "BRT"
    BUS = "Bus"

    @classmethod
    def normalize(cls, value: str) -> str:
        raw = (value or "").strip()
        lowered = raw.lower()
        mapping = {
            "metro": cls.METRO.value,
            "subway": cls.METRO.value,
            "rail": cls.RAIL.value,
            "train": cls.RAIL.value,
            "trains": cls.RAIL.value,
            "enr": cls.RAIL.value,
            "monorail": cls.MONORAIL.value,
            "brt": cls.BRT.value,
            "bus rapid transit": cls.BRT.value,
            "bus": cls.BUS.value,
        }
        return mapping.get(lowered, raw)


class OperationalStatus(str, Enum):
    """Operational readiness classification for stations, lines, and services."""

    OPERATIONAL = "operational"
    PARTIALLY_OPERATIONAL = "partially_operational"
    TESTING = "testing"
    PLANNED = "planned"

    @property
    def is_routable(self) -> bool:
        return self in (
            OperationalStatus.OPERATIONAL,
            OperationalStatus.PARTIALLY_OPERATIONAL,
        )


class VerificationLevel(str, Enum):
    """Data-provenance and verification tier."""

    OFFICIAL_GTFS = "official_gtfs"
    PUBLISHED_TIMETABLE = "published_timetable"
    PUBLISHED_FREQUENCY_ESTIMATE = "published_frequency_estimate"
    OSM_GEOGRAPHIC_REFERENCE = "osm_geographic_reference"


@dataclass(frozen=True)
class DataSource:
    """Provenance record for an external or bundled transit dataset."""

    source_id: str
    name: str
    publisher: str
    url: str
    retrieval_date: str
    license: str
    verification_level: VerificationLevel
    is_estimated: bool = False
    is_synthetic: bool = False
    notes: str = ""

    def to_dict(self) -> Dict[str, Any]:
        return {
            "source_id": self.source_id,
            "name": self.name,
            "publisher": self.publisher,
            "url": self.url,
            "retrieval_date": self.retrieval_date,
            "license": self.license,
            "verification_level": self.verification_level.value,
            "is_estimated": self.is_estimated,
            "is_synthetic": self.is_synthetic,
            "notes": self.notes,
        }


@dataclass
class Station:
    """Unified station/platform representation compatible with GTFSParser stop dicts."""

    stop_id: str
    name: str
    mode: str
    lat: Optional[float] = None
    lon: Optional[float] = None
    name_ar: str = ""
    zone_id: str = ""
    parent_station: str = ""
    operational_status: OperationalStatus = OperationalStatus.OPERATIONAL
    data_source_id: Optional[str] = None
    line_ids: tuple[str, ...] = ()
    metadata: Dict[str, Any] = field(default_factory=dict)

    def to_stop_dict(self) -> Dict[str, Any]:
        """Convert to the dictionary schema consumed by TransferManager, CSARouter, and JourneyBuilder."""
        return {
            "name": self.name,
            "name_ar": self.name_ar,
            "lat": self.lat,
            "lon": self.lon,
            "zone_id": self.zone_id,
            "parent_station": self.parent_station,
            "mode": self.mode,
            "operational_status": self.operational_status.value,
            "data_source_id": self.data_source_id,
            "line_ids": list(self.line_ids),
            "metadata": dict(self.metadata),
        }


@dataclass
class Route:
    """Unified transit line/corridor definition."""

    route_id: str
    short_name: str
    long_name: str
    mode: str
    route_type: int
    agency_id: str = ""
    desc: str = ""
    operational_status: OperationalStatus = OperationalStatus.OPERATIONAL
    data_source_id: Optional[str] = None

    def to_route_dict(self) -> Dict[str, Any]:
        return {
            "route_id": self.route_id,
            "short_name": self.short_name,
            "long_name": self.long_name,
            "desc": self.desc,
            "route_type": self.route_type,
            "mode": self.mode,
            "agency_id": self.agency_id,
            "operational_status": self.operational_status.value,
            "data_source_id": self.data_source_id,
        }


@dataclass
class Trip:
    """Scheduled or modeled vehicle journey along a route."""

    trip_id: str
    route_id: str
    service_id: str
    mode: str
    headsign: str = ""
    direction_id: str = ""
    schedule_source: str = "published_timetable"
    is_estimated: bool = False
    data_source_id: Optional[str] = None


@dataclass(frozen=True)
class StopTime:
    """Single stop call along a trip."""

    trip_id: str
    stop_id: str
    stop_sequence: int
    arrival_time_sec: int
    departure_time_sec: int


@dataclass(frozen=True)
class Transfer:
    """Verified physical transfer or walking interchange between two stops."""

    from_stop_id: str
    to_stop_id: str
    duration_sec: int
    distance_m: float
    transfer_type: str = "intermodal_transfer"
    min_transfer_time_sec: int = 180
    from_mode: Optional[str] = None
    to_mode: Optional[str] = None
    verified: bool = True
    notes: str = ""


@dataclass(frozen=True)
class Schedule:
    """Operating schedule envelope and provenance metadata for a mode/provider."""

    schedule_id: str
    mode: str
    service_date: str
    calendar_start: Optional[str] = None
    calendar_end: Optional[str] = None
    is_estimated: bool = False
    is_synthetic: bool = False
    schedule_source: str = "static_gtfs_schedule"
    notes: str = ""
