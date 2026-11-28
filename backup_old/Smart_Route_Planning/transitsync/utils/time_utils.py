"""Time conversion and formatting utilities for GTFS schedules."""

from __future__ import annotations


def time_to_seconds(time_str: str) -> int:
    """
    Convert a GTFS time string into seconds since service-day midnight.

    Supports ``HH:MM`` and ``HH:MM:SS`` as well as post-midnight GTFS
    service hours (e.g. ``24:30:00`` or ``25:15:00``).
    """
    if not isinstance(time_str, str) or not time_str.strip():
        raise ValueError(f"Invalid GTFS time: {time_str!r}")

    parts = time_str.strip().split(":")
    if len(parts) == 2:
        h_str, m_str = parts
        s_str = "0"
    elif len(parts) == 3:
        h_str, m_str, s_str = parts
    else:
        raise ValueError(f"Invalid GTFS time format (expected HH:MM or HH:MM:SS): {time_str!r}")

    try:
        hours = int(h_str)
        minutes = int(m_str)
        seconds = int(s_str)
    except ValueError as exc:
        raise ValueError(f"Non-numeric GTFS time value: {time_str!r}") from exc

    if hours < 0 or not (0 <= minutes < 60) or not (0 <= seconds < 60):
        raise ValueError(f"Out-of-range GTFS time value: {time_str!r}")

    return hours * 3600 + minutes * 60 + seconds


def seconds_to_time(seconds: int, wrap_24h: bool = False) -> str:
    """Format an integer number of seconds since midnight as ``HH:MM:SS``."""
    total = int(seconds)
    if total < 0:
        raise ValueError(f"Seconds must be non-negative, got {seconds}")

    if wrap_24h:
        total %= 86400

    hours = total // 3600
    minutes = (total % 3600) // 60
    secs = total % 60
    return f"{hours:02d}:{minutes:02d}:{secs:02d}"


def format_duration(seconds: int) -> str:
    """Format a duration in seconds into a concise human-readable string."""
    total = max(0, int(round(seconds)))
    hours, rem = divmod(total, 3600)
    minutes, secs = divmod(rem, 60)
    if hours > 0:
        return f"{hours}h {minutes}m" if secs == 0 else f"{hours}h {minutes}m {secs}s"
    if minutes > 0:
        return f"{minutes}m" if secs == 0 else f"{minutes}m {secs}s"
    return f"{secs}s"
