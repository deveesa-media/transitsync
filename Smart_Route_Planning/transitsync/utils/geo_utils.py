"""Geographic distance and walking-time utilities."""

from __future__ import annotations

import math
from typing import Any, Dict, List, Tuple

EARTH_RADIUS_M = 6_371_000.0
DEFAULT_WALKING_SPEED_MPS = 1.25  # 4.5 km/h urban pedestrian speed


def validate_coordinates(lat: float, lon: float) -> Tuple[float, float]:
    """Validate and coerce latitude/longitude coordinates."""
    try:
        lat_f = float(lat)
        lon_f = float(lon)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"Invalid coordinates: ({lat!r}, {lon!r})") from exc

    if not math.isfinite(lat_f) or not math.isfinite(lon_f):
        raise ValueError(f"Coordinates must be finite numbers: ({lat!r}, {lon!r})")
    if not (-90.0 <= lat_f <= 90.0) or not (-180.0 <= lon_f <= 180.0):
        raise ValueError(f"Coordinates out of geographic range: ({lat_f}, {lon_f})")
    return lat_f, lon_f


def haversine_distance_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Compute great-circle distance in meters between two WGS84 points."""
    lat1_f, lon1_f = validate_coordinates(lat1, lon1)
    lat2_f, lon2_f = validate_coordinates(lat2, lon2)

    phi1 = math.radians(lat1_f)
    phi2 = math.radians(lat2_f)
    d_phi = math.radians(lat2_f - lat1_f)
    d_lam = math.radians(lon2_f - lon1_f)

    a = (
        math.sin(d_phi / 2.0) ** 2
        + math.cos(phi1) * math.cos(phi2) * math.sin(d_lam / 2.0) ** 2
    )
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(max(0.0, 1.0 - a)))
    return EARTH_RADIUS_M * c


def estimate_walking_seconds(
    distance_m: float,
    walking_speed_mps: float = DEFAULT_WALKING_SPEED_MPS,
    min_seconds: int = 0,
) -> int:
    """Estimate walking duration in integer seconds for a distance in meters."""
    if distance_m < 0:
        raise ValueError(f"Distance cannot be negative: {distance_m}")
    if walking_speed_mps <= 0:
        raise ValueError(f"Walking speed must be positive: {walking_speed_mps}")

    walk_sec = int(math.ceil(distance_m / walking_speed_mps))
    return max(min_seconds, walk_sec)


def find_nearby_stops(
    lat: float,
    lon: float,
    stops: Dict[str, Dict[str, Any]],
    max_distance_m: float = 1000.0,
    max_results: int = 5,
) -> List[Tuple[str, float]]:
    """
    Find stops within ``max_distance_m`` of ``(lat, lon)`` sorted by distance.
    """
    lat_f, lon_f = validate_coordinates(lat, lon)
    matches: List[Tuple[str, float]] = []

    for stop_id, info in stops.items():
        stop_lat = info.get("lat")
        stop_lon = info.get("lon")
        if stop_lat is None or stop_lon is None:
            continue
        dist = haversine_distance_m(lat_f, lon_f, stop_lat, stop_lon)
        if dist <= max_distance_m:
            matches.append((stop_id, dist))

    matches.sort(key=lambda item: (item[1], item[0]))
    if max_results > 0:
        return matches[:max_results]
    return matches
