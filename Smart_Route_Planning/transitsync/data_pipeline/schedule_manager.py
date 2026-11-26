"""Schedule calendar resolution and GTFS frequency expansion."""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date, datetime, timedelta
from pathlib import Path
from typing import Dict, List, Optional, Set, Tuple

import pandas as pd

from transitsync.utils.time_utils import seconds_to_time, time_to_seconds


class ServiceDateError(ValueError):
    """Raised when a requested service date is invalid or outside feed coverage."""

    def __init__(
        self,
        message: str,
        requested_date: Optional[str] = None,
        available_start_date: Optional[str] = None,
        available_end_date: Optional[str] = None,
    ) -> None:
        super().__init__(message)
        self.requested_date = requested_date
        self.available_start_date = available_start_date
        self.available_end_date = available_end_date


@dataclass(frozen=True)
class CalendarSummary:
    """Metadata describing the GTFS feed's operating date range."""

    start_date: str
    end_date: str
    feed_version: Optional[str] = None
    publisher_name: Optional[str] = None


def _parse_iso_date(date_str: str) -> date:
    try:
        return datetime.strptime(date_str.strip(), "%Y-%m-%d").date()
    except (AttributeError, ValueError) as exc:
        raise ServiceDateError(
            f"Invalid service_date '{date_str}'. Expected YYYY-MM-DD format.",
            requested_date=str(date_str),
        ) from exc


def _gtfs_date_to_iso(gtfs_date: str) -> str:
    dt = datetime.strptime(gtfs_date.strip(), "%Y%m%d").date()
    return dt.isoformat()


class ScheduleManager:
    """
    Resolves GTFS operating calendars, validates service dates, and expands
    frequency-based trips into concrete scheduled departure instances.
    """

    def __init__(self, gtfs_dir: str | Path) -> None:
        self.gtfs_dir = Path(gtfs_dir)
        self._calendar_df = self._load_optional_csv("calendar.txt")
        self._calendar_dates_df = self._load_optional_csv("calendar_dates.txt")
        self._feed_info_df = self._load_optional_csv("feed_info.txt")
        self._frequencies_df = self._load_optional_csv("frequencies.txt")
        self._summary = self._compute_summary()

    def _load_optional_csv(self, filename: str) -> Optional[pd.DataFrame]:
        path = self.gtfs_dir / filename
        if not path.exists():
            return None
        return pd.read_csv(path, dtype=str, keep_default_na=False)

    def _compute_summary(self) -> CalendarSummary:
        dates: List[str] = []
        if self._calendar_df is not None and not self._calendar_df.empty:
            dates.extend(self._calendar_df["start_date"].tolist())
            dates.extend(self._calendar_df["end_date"].tolist())
        if self._calendar_dates_df is not None and not self._calendar_dates_df.empty:
            dates.extend(self._calendar_dates_df["date"].tolist())

        feed_version = None
        publisher_name = None
        if self._feed_info_df is not None and not self._feed_info_df.empty:
            row = self._feed_info_df.iloc[0]
            feed_version = row.get("feed_version") or None
            publisher_name = row.get("feed_publisher_name") or None
            if not dates:
                if row.get("feed_start_date"):
                    dates.append(row["feed_start_date"])
                if row.get("feed_end_date"):
                    dates.append(row["feed_end_date"])

        if not dates:
            raise ServiceDateError(
                "GTFS feed does not contain calendar.txt, calendar_dates.txt, or feed_info.txt date coverage."
            )

        min_gtfs = min(d for d in dates if d)
        max_gtfs = max(d for d in dates if d)
        return CalendarSummary(
            start_date=_gtfs_date_to_iso(min_gtfs),
            end_date=_gtfs_date_to_iso(max_gtfs),
            feed_version=feed_version,
            publisher_name=publisher_name,
        )

    @property
    def summary(self) -> CalendarSummary:
        return self._summary

    def get_default_historical_date(self) -> str:
        """
        Return the latest date within the GTFS feed coverage that has active service.

        Used only when a caller explicitly omits ``service_date`` so historical
        schedules are never silently treated as today's live service.
        """
        start_dt = _parse_iso_date(self._summary.start_date)
        end_dt = _parse_iso_date(self._summary.end_date)
        cursor = end_dt
        while cursor >= start_dt:
            iso = cursor.isoformat()
            if self.get_active_services(iso, validate_range=False):
                return iso
            cursor -= timedelta(days=1)
        return self._summary.end_date

    def get_active_services(self, service_date: str, validate_range: bool = True) -> List[str]:
        """Return all active ``service_id``s for ``service_date`` (YYYY-MM-DD)."""
        target = _parse_iso_date(service_date)
        start_dt = _parse_iso_date(self._summary.start_date)
        end_dt = _parse_iso_date(self._summary.end_date)

        if validate_range and not (start_dt <= target <= end_dt):
            raise ServiceDateError(
                (
                    f"Requested service_date '{service_date}' is outside the available GTFS "
                    f"calendar range ({self._summary.start_date} to {self._summary.end_date})."
                ),
                requested_date=service_date,
                available_start_date=self._summary.start_date,
                available_end_date=self._summary.end_date,
            )

        date_compact = target.strftime("%Y%m%d")
        weekday_col = target.strftime("%A").lower()
        active: Set[str] = set()

        if self._calendar_df is not None and not self._calendar_df.empty:
            in_range = (
                (self._calendar_df["start_date"] <= date_compact)
                & (self._calendar_df["end_date"] >= date_compact)
            )
            if weekday_col in self._calendar_df.columns:
                matches = self._calendar_df[in_range & (self._calendar_df[weekday_col] == "1")]
                active.update(matches["service_id"].tolist())

        if self._calendar_dates_df is not None and not self._calendar_dates_df.empty:
            day_rows = self._calendar_dates_df[self._calendar_dates_df["date"] == date_compact]
            for row in day_rows.itertuples(index=False):
                exc_type = str(row.exception_type).strip()
                if exc_type == "1":
                    active.add(row.service_id)
                elif exc_type == "2":
                    active.discard(row.service_id)

        if validate_range and not active:
            raise ServiceDateError(
                (
                    f"No transit services operate on '{service_date}' "
                    f"(calendar range: {self._summary.start_date} to {self._summary.end_date})."
                ),
                requested_date=service_date,
                available_start_date=self._summary.start_date,
                available_end_date=self._summary.end_date,
            )

        return sorted(active)

    def get_frequency_departures(self, trip_id: str) -> List[Tuple[int, int]]:
        """
        Return sorted ``(departure_sec, headway_secs)`` pairs for a frequency-based trip.

        Returns an empty list when the trip uses explicit ``stop_times.txt`` entries
        rather than ``frequencies.txt``.
        """
        if self._frequencies_df is None or self._frequencies_df.empty:
            return []

        trip_rows = self._frequencies_df[self._frequencies_df["trip_id"] == trip_id]
        if trip_rows.empty:
            return []

        departures_by_time: Dict[int, int] = {}
        for row in trip_rows.itertuples(index=False):
            start_sec = time_to_seconds(row.start_time)
            end_sec = time_to_seconds(row.end_time)
            headway_sec = int(row.headway_secs)
            if headway_sec <= 0 or end_sec <= start_sec:
                continue

            for dep_sec in range(start_sec, end_sec, headway_sec):
                # Preserve earliest defined headway if windows touch
                departures_by_time.setdefault(dep_sec, headway_sec)

        return sorted(departures_by_time.items(), key=lambda item: item[0])

    @staticmethod
    def format_instance_trip_id(base_trip_id: str, first_departure_sec: int) -> str:
        return f"{base_trip_id}@{seconds_to_time(first_departure_sec)}"
