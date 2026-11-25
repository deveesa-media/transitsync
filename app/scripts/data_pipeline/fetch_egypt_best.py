# fetch_egypt_best.py
# بيجمع محطات وخطوط المواصلات في مصر من OpenStreetMap (Overpass API)
# بيكمل لوحده، بيحفظ بعد كل مربع، وبيجرب 3 سيرفرات.
# لو وقف، شغّله تاني وهيكمل من آخر مربع خلص.

import json
import os
import sys
import time
from collections import Counter

import requests

# عشان العربي يظهر صح في PowerShell
try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

OUT = "assets/data/transit_data_egypt_osm.json"
OLD = "assets/data/transit_data.json"
PROGRESS = "fetch_progress_best.json"
SCHED_OUT = "assets/data/schedules.json"

SERVERS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
]

HEADERS = {
    "User-Agent": "TransitSync-Hackathon/1.0 (student project; contact: deveesa.media@gmail.com)",
    "Accept": "*/*",
}

GOVS = [
    ("Cairo", 30.0444, 31.2357), ("Giza", 30.0131, 31.2089),
    ("Alexandria", 31.2001, 29.9187), ("Qalyubia", 30.3292, 31.1056),
    ("Sharqia", 30.5877, 31.502), ("Dakahlia", 31.0409, 31.3815),
    ("Gharbia", 30.7965, 30.9996), ("Monufia", 30.5972, 30.9876),
    ("Beheira", 30.8481, 30.9341), ("Kafr El-Sheikh", 31.1107, 30.9388),
    ("Damietta", 31.4175, 31.8144), ("Port Said", 31.2653, 32.3019),
    ("Ismailia", 30.5965, 32.2715), ("Suez", 30.4252, 32.3422),
    ("North Sinai", 30.9825, 33.7981), ("South Sinai", 29.5321, 33.9),
    ("Matrouh", 31.3543, 27.2373), ("Fayoum", 29.3084, 30.8428),
    ("Beni Suef", 29.0661, 31.0994), ("Minya", 28.1099, 30.7503),
    ("Assiut", 27.1783, 31.1859), ("Sohag", 26.557, 31.6948),
    ("Qena", 26.1642, 32.7267), ("Luxor", 25.6872, 32.6396),
    ("Aswan", 24.0889, 32.8998), ("Red Sea", 27.2579, 33.8116),
    ("New Valley", 25.4506, 30.5465),
]


def nearest_gov(lat, lng):
    """انتساب تقريبي لأقرب مركز محافظة (مش حدود إدارية دقيقة)."""
    best, bestd = None, 1e9
    for name, la, lo in GOVS:
        d = (lat - la) ** 2 + (lng - lo) ** 2
        if d < bestd:
            bestd, best = d, name
    return best


def load(path, default):
    if os.path.exists(path):
        try:
            with open(path, encoding="utf-8") as f:
                return json.load(f)
        except Exception:
            return default
    return default


def save(path, data, indent=None):
    """كتابة آمنة: بنكتب في ملف مؤقت وبعدين نستبدل، عشان الملف ما يبوظش لو الجهاز اتقفل."""
    folder = os.path.dirname(path)
    if folder:
        os.makedirs(folder, exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=indent)
    os.replace(tmp, path)


def build_tiles():
    """
    مربعات 1 درجة لكل مصر، ومربعات 0.25 درجة في منطقة القاهرة الكبرى
    (الكثافة عالية هناك والمربع الكبير بيعمل Timeout).
    كل عنصر: (جنوب, غرب, شمال, شرق)
    """
    tiles = []
    for lat in range(22, 32):
        for lng in range(25, 36):
            dense = (29 <= lat <= 31) and (30 <= lng <= 32)
            if dense:
                step = 0.25
                n = int(1 / step)
                for i in range(n):
                    for j in range(n):
                        s = lat + i * step
                        w = lng + j * step
                        tiles.append((s, w, s + step, w + step))
            else:
                tiles.append((float(lat), float(lng), float(lat + 1), float(lng + 1)))
    return tiles


def fetch_tile(s_lat, s_lng, e_lat, e_lng):
    bbox = f"({s_lat},{s_lng},{e_lat},{e_lng})"
    q = f"""
    [out:json][timeout:180];
    (
      node["public_transport"]{bbox};
      node["railway"~"station|halt|stop"]{bbox};
      node["amenity"~"bus_station|ferry_terminal|taxi"]{bbox};
      node["highway"~"bus_stop|bus_station"]{bbox};
      node["railway"="tram_stop"]{bbox};
      way["public_transport"]{bbox};
      way["railway"~"station|halt"]{bbox};
      way["amenity"="bus_station"]{bbox};
      relation["type"="route"]["route"~"bus|train|tram|ferry|subway"]{bbox};
    );
    out center;
    """
    for server in SERVERS:
        for attempt in range(3):
            try:
                r = requests.post(server, data={"data": q}, headers=HEADERS, timeout=200)
                if r.status_code in (403, 406):
                    print(f"  السيرفر {server} رفض الطلب ({r.status_code})، هجرب اللي بعده")
                    break
                if r.status_code in (429, 504, 502):
                    print(f"  سيرفر {server} مضغوط ({r.status_code})، هستنى 30 ثانية")
                    time.sleep(30)
                    continue
                r.raise_for_status()
                return r.json().get("elements", []), True
            except Exception as e:
                print(f"  محاولة فشلت {server} - {e} - هعيد بعد 15 ثانية")
                time.sleep(15)
    print("  كل السيرفرات فشلت في المربع ده")
    return [], False


def classify(tags):
    if tags.get("railway") in ("station", "halt") or tags.get("route") == "train":
        # مترو: لو فيه وسم subway أو station=subway
        if tags.get("station") == "subway" or tags.get("subway") == "yes":
            return "metro"
        return "rail"
    if tags.get("public_transport") == "station" and (
        tags.get("station") == "subway" or tags.get("subway") == "yes"
    ):
        return "metro"
    if tags.get("amenity") == "ferry_terminal" or "ferry" in str(tags.values()):
        return "ferry"
    if tags.get("amenity") == "taxi":
        return "taxi"
    if tags.get("railway") == "tram_stop":
        return "tram"
    return "bus"


def main():
    prog = load(PROGRESS, {"done": [], "failed": [], "stations": {}, "routes": {}})
    prog.setdefault("failed", [])
    done = set(prog["done"])

    # 1) دمج الملف القديم مرة واحدة فقط (المحطات المصرية)
    if os.path.exists(OLD) and len(prog["stations"]) == 0:
        old = load(OLD, {})
        for s in old.get("stations", []):
            if str(s.get("country")) == "EG":
                s.setdefault("source", "legacy_unverified")  # مصدره مش معروف، راجعه قبل العرض
                prog["stations"][s["id"]] = s
        print(f"دمجت الملف القديم: {len(prog['stations'])} محطة مصرية قديمة")

    TILES = build_tiles()
    print(f"هبدأ: {len(done)}/{len(TILES)} مربع خلصان، {len(prog['stations'])} محطة")

    for i, (s_lat, s_lng, e_lat, e_lng) in enumerate(TILES):
        key = f"{s_lat},{s_lng},{e_lat},{e_lng}"
        if key in done:
            continue
        print(f"[{i + 1}/{len(TILES)}] مربع {s_lat},{s_lng} -> {e_lat},{e_lng} ...")
        els, ok = fetch_tile(s_lat, s_lng, e_lat, e_lng)

        if not ok:
            # ما نعتبرش المربع خلصان، عشان نقدر نعيده بعدين
            if key not in prog["failed"]:
                prog["failed"].append(key)
            save(PROGRESS, prog)
            continue

        added = 0
        for el in els:
            tags = el.get("tags", {})

            if el["type"] == "relation":
                rid = f"osm-route-{el['id']}"
                if rid not in prog["routes"]:
                    prog["routes"][rid] = {
                        "id": rid,
                        "name_en": tags.get("name:en") or tags.get("name") or f"Route {el['id']}",
                        "name_ar": tags.get("name:ar") or tags.get("name") or "",
                        "mode": tags.get("route") or "bus",
                        "ref": tags.get("ref") or "",
                        "operator": tags.get("operator") or "",
                        "source": "openstreetmap",
                        "source_ref": f"osm:relation/{el['id']}",
                    }
                continue

            lat = el.get("lat") or (el.get("center") or {}).get("lat")
            lng = el.get("lon") or (el.get("center") or {}).get("lon")
            if lat is None or lng is None:
                continue
            if not (22 <= lat <= 31.7 and 24.5 <= lng <= 36.8):
                continue

            name_en = tags.get("name:en") or tags.get("name") or tags.get("ref") or ""
            name_ar = tags.get("name:ar") or tags.get("name") or name_en
            if not name_en and not name_ar:
                continue

            sid = f"osm-{el['type']}-{el['id']}"
            if sid in prog["stations"]:
                continue

            prog["stations"][sid] = {
                "id": sid,
                "name_ar": name_ar,
                "name_en": name_en,
                "city": nearest_gov(lat, lng),
                "country": "EG",
                "lat": lat,
                "lng": lng,
                "types": [classify(tags)],
                "source": "openstreetmap",
                "source_ref": f"osm:{el['type']}/{el['id']}",
                "ref": tags.get("ref") or "",
                "network": tags.get("network") or "",
            }
            added += 1

        done.add(key)
        if key in prog["failed"]:
            prog["failed"].remove(key)
        prog["done"] = list(done)
        save(PROGRESS, prog)

        stations = list(prog["stations"].values())
        routes = list(prog["routes"].values())
        save(OUT, {
            "meta": {"source": "openstreetmap+legacy", "country": "EG", "count": len(stations)},
            "stations": stations,
            "lines": [],
            "routes": routes,
        })

        # ملف مواعيد فاضي: المواعيد لازم تتملى من مصدر رسمي بس
        if not os.path.exists(SCHED_OUT):
            save(SCHED_OUT, {
                "schedules": [],
                "note": "املأ المواعيد من مصدر رسمي فقط، ولا تكتب مواعيد تقديرية.",
            }, indent=1)

        print(f"  +{added} جديد - الاجمالي: {len(stations)} محطة - {len(routes)} خط")
        time.sleep(1)

    print("=== خلصت ===")
    print("محطات:", len(prog["stations"]))
    print("خطوط:", len(prog["routes"]))
    print("مربعات فشلت:", len(prog["failed"]))
    if prog["failed"]:
        print("  (شغّل السكربت تاني وهيعيد المربعات اللي فشلت)")
    print(Counter(s["city"] for s in prog["stations"].values()))
    print("الملف:", OUT)


if __name__ == "__main__":
    main()