import difflib
import json
import re
import unicodedata
from pathlib import Path


ROOT = Path(__file__).resolve().parent
STATIONS_PATH = ROOT / "stations.json"
CACHE_PATH = ROOT / "osm_cache.json"
METRO_EXCLUSIONS = {
    "المعادي",
    "الدقي",
    "السادات",
    "الاوبرا",
    "البحوث",
    "مسره",
    "سانت تيريزا",
    "المظلات",
    "روض الفرج",
    "حلمية الزيتون",
    "محمد نجيب",
    "نجيب",
}


def normalize_name(value):
    value = unicodedata.normalize("NFKC", str(value or "")).casefold()
    value = "".join(
        char
        for char in unicodedata.normalize("NFD", value)
        if not unicodedata.combining(char) and char != "ـ"
    )
    value = value.translate(
        str.maketrans(
            {
                "أ": "ا",
                "إ": "ا",
                "آ": "ا",
                "ٱ": "ا",
                "ؤ": "و",
                "ئ": "ي",
                "ء": "",
                "ى": "ي",
                "ة": "ه",
            }
        )
    )
    value = re.sub(r"\b(?:train\s+station|station|railway|metro)\b", " ", value)
    value = re.sub(r"(?:للسكه\s+الحديد|سكه\s+حديد|محطه|مترو)", " ", value)

    words = re.findall(r"[a-z0-9\u0621-\u064a\u0660-\u0669]+", value)
    normalized_words = []
    for word in words:
        if word.startswith("ال") and len(word) > 2:
            word = word[2:]
        elif word.startswith(("al", "el")) and len(word) > 2:
            word = word[2:]
        if word not in {"station", "railway", "محطة"}:
            normalized_words.append(word)
    return "".join(normalized_words)


def load_osm_cache():
    if not CACHE_PATH.exists():
        raise FileNotFoundError(
            f"{CACHE_PATH} is required for offline matching. "
            "The previous 778-element response was not saved, so no network request "
            "will be made and stations.json will not be changed."
        )
    with CACHE_PATH.open("r", encoding="utf-8-sig") as file:
        cache = json.load(file)
    elements = cache.get("elements") if isinstance(cache, dict) else cache
    if not isinstance(elements, list) or len(elements) != 778:
        raise ValueError("osm_cache.json must contain the previously fetched 778 OSM elements")
    return elements


def osm_coordinate(element):
    lat = element.get("lat")
    lon = element.get("lon")
    if lat is None or lon is None:
        center = element.get("center", {})
        lat = center.get("lat")
        lon = center.get("lon")
    if lat is None or lon is None:
        return None
    return float(lat), float(lon)


def main():
    with STATIONS_PATH.open("r", encoding="utf-8-sig", newline="") as file:
        stations_text = file.read()
    stations = json.loads(stations_text)
    if not isinstance(stations, list):
        raise ValueError(f"{STATIONS_PATH} must contain a JSON list")

    elements = load_osm_cache()
    print("OSM elements:", len(elements))
    print("First 50 OSM names: name:ar | name | name:en")
    for index, element in enumerate(elements[:50], 1):
        tags = element.get("tags", {})
        print(
            f"{index:02d}. {tags.get('name:ar', '')} | "
            f"{tags.get('name', '')} | {tags.get('name:en', '')}"
        )

    name_index = {}
    for element in elements:
        tags = element.get("tags", {})
        if tags.get("railway") not in {"station", "halt"}:
            continue
        coordinate = osm_coordinate(element)
        if coordinate is None:
            continue
        if any(normalize_name(tags.get(field)) in {
            normalize_name(name) for name in METRO_EXCLUSIONS
        } for field in ("name:ar", "name", "name:en")):
            continue
        candidate = {
            "id": f"{element.get('type')}/{element.get('id')}",
            "coordinate": coordinate,
            "name_ar": tags.get("name:ar"),
            "name": tags.get("name"),
            "name_en": tags.get("name:en"),
        }
        for field in ("name:ar", "name", "name:en"):
            normalized = normalize_name(tags.get(field))
            if normalized:
                name_index.setdefault(normalized, {})[candidate["id"]] = candidate

    fixed = 0
    unresolved = []
    partial = []
    for station in stations:
        lat, lon = station.get("lat"), station.get("lng")
        if lat is not None or lon is not None:
            if lat is None or lon is None:
                partial.append(station.get("name", ""))
            continue

        name = station.get("name", "")
        normalized = normalize_name(name)
        candidates = list(name_index.get(normalized, {}).values())
        coordinates = {candidate["coordinate"] for candidate in candidates}

        if len(coordinates) == 1:
            station["lat"], station["lng"] = next(iter(coordinates))
            fixed += 1
            print(
                f"Matched: {name} -> "
                f"{station['lat']},{station['lng']}"
            )
            continue

        if len(coordinates) > 1:
            unresolved.append((name, "ambiguous OSM objects with different coordinates"))
            continue

        close_key = max(
            name_index,
            key=lambda key: difflib.SequenceMatcher(None, normalized, key).ratio(),
            default="",
        )
        close_ratio = difflib.SequenceMatcher(None, normalized, close_key).ratio()
        if close_key and close_ratio >= 0.72:
            close = next(iter(name_index[close_key].values()))
            label = close["name_ar"] or close["name"] or close["name_en"]
            unresolved.append((name, f"name differs; possible OSM name: {label}"))
        else:
            unresolved.append((name, "no normalized station-name match in OSM"))

    if fixed:
        serialized = json.dumps(stations, ensure_ascii=False, indent=2)
        if "\r\n" in stations_text:
            serialized = serialized.replace("\n", "\r\n")
            newline = "\r\n"
        else:
            newline = "\n"
        with STATIONS_PATH.open("w", encoding="utf-8", newline="") as file:
            file.write(serialized + newline)

    print(f"\nFixed from OSM: {fixed}")
    print(f"Still missing: {len(unresolved)}")
    print(f"Partial coordinate pairs left untouched: {len(partial)}")
    for name, reason in unresolved:
        print(f"- {name}: {reason}")
    if partial:
        print("Partial coordinate rows left unchanged:")
        for name in partial:
            print(f"- {name}")


if __name__ == "__main__":
    main()
