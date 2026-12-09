import json
import math
import time
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


ROOT = Path(__file__).resolve().parent
STATIONS_PATH = ROOT / "stations.json"
TARGET_NAMES = [
    "الشهيد محمد البغدادي",
    "شبرا قبالة",
    "الضبعية",
    "المتانية",
    "كفر المسلمية",
    "شبراقاص",
    "الرقة",
    "بير عمارة",
    "سلوا",
    "بورسعيد",
    "قمة فايد",
    "مطار برج العرب",
    "النخاس",
    "نهطاي",
    "محجر ابو حماد",
    "مواصلة المكس",
    "30 يونيو",
    "تل روزن",
    "شبرا بخوم",
    "منية شنتا عياش",
]
NOMINATIM_URL = "https://nominatim.openstreetmap.org/search"
USER_AGENT = "TransitSync/1.0"
MIN_REQUEST_INTERVAL = 1.0
last_request_at = None


def search_nominatim(query):
    global last_request_at
    if last_request_at is not None:
        delay = MIN_REQUEST_INTERVAL - (time.monotonic() - last_request_at)
        if delay > 0:
            time.sleep(delay)

    params = urlencode(
        {
            "q": query,
            "format": "json",
            "limit": 1,
            "countrycodes": "eg",
        }
    )
    request = Request(
        f"{NOMINATIM_URL}?{params}",
        headers={"User-Agent": USER_AGENT, "Accept": "application/json"},
    )
    last_request_at = time.monotonic()
    try:
        with urlopen(request, timeout=30) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except (HTTPError, URLError, TimeoutError, json.JSONDecodeError, UnicodeDecodeError) as exc:
        raise RuntimeError(f"Nominatim request failed for {query!r}: {exc}") from exc

    if not isinstance(payload, list):
        raise RuntimeError(f"Nominatim returned an unexpected response for {query!r}")
    return payload


def station_coordinates(result):
    if result.get("class") != "railway" or result.get("type") not in {"station", "halt"}:
        return None
    try:
        lat = float(result["lat"])
        lon = float(result["lon"])
    except (KeyError, TypeError, ValueError):
        return None
    if not math.isfinite(lat) or not math.isfinite(lon):
        return None
    if not 22 <= lat <= 32 or not 24 <= lon <= 36:
        return None
    return lat, lon


def main():
    stations = json.loads(STATIONS_PATH.read_text(encoding="utf-8-sig"))
    if not isinstance(stations, list):
        raise ValueError("stations.json must contain a JSON list")

    rows_by_name = {}
    for station in stations:
        rows_by_name.setdefault(station.get("name"), []).append(station)

    for name in TARGET_NAMES:
        rows = rows_by_name.get(name, [])
        if len(rows) != 1:
            raise ValueError(f"Expected exactly one station named {name!r}; found {len(rows)}")
        if rows[0].get("lat") is not None or rows[0].get("lng") is not None:
            raise ValueError(f"Refusing to overwrite existing coordinates for {name!r}")

    found = []
    not_found = []
    stopped_on_error = None
    for name in TARGET_NAMES:
        try:
            results = search_nominatim(f"محطة قطار {name}")
            coordinate = station_coordinates(results[0]) if results else None
            if coordinate is None:
                results = search_nominatim(f"{name} railway station Egypt")
                coordinate = station_coordinates(results[0]) if results else None
        except RuntimeError as exc:
            stopped_on_error = str(exc)
            break

        if coordinate is None:
            not_found.append(name)
            continue

        station = rows_by_name[name][0]
        station["lat"], station["lng"] = coordinate
        found.append(name)

    if found:
        STATIONS_PATH.write_text(
            json.dumps(stations, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    print(f"Found: {len(found)} / {len(TARGET_NAMES)}")
    for name in found:
        print(f"FOUND: {name}")
    print(f"Not found: {len(not_found)}")
    for name in not_found:
        print(f"NOT FOUND: {name}")
    if stopped_on_error:
        print(f"Stopped early: {stopped_on_error}")
        print(f"Not queried: {len(TARGET_NAMES) - len(found) - len(not_found)}")


if __name__ == "__main__":
    main()
