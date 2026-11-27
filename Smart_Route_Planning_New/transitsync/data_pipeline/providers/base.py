"""Base abstractions and dataset containers for multi-modal transit providers."""

from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from typing import Dict, List, Optional

from transitsync.data_pipeline.gtfs_parser import Connection
from transitsync.models.transit_models import DataSource, Route, Schedule, Station, Transfer


@dataclass
class ModeDataset:
    """Normalized output produced by any transportation mode provider."""

    mode: str
    data_sources: List[DataSource] = field(default_factory=list)
    stations: Dict[str, Station] = field(default_factory=dict)
    routes: Dict[str, Route] = field(default_factory=dict)
    connections: List[Connection] = field(default_factory=list)
    transfers: List[Transfer] = field(default_factory=list)
    schedule: Optional[Schedule] = None
    fares: Dict[str, dict] = field(default_factory=dict)


class TransitDataProvider(ABC):
    """Abstract interface implemented by every transportation mode adapter."""

    @property
    @abstractmethod
    def mode(self) -> str:
        """Canonical mode name (e.g. Metro, Rail, Monorail, BRT)."""

    @abstractmethod
    def load(self, service_date: str) -> ModeDataset:
        """Load stations, routes, schedules/connections, and provenance for ``service_date``."""
