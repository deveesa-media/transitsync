# extract_from_pbf.py
# بيستخرج محطات وخطوط المواصلات من ملف مصر (Geofabrik) بدون إنترنت.
# نفس شكل الملف اللي التطبيق بيقراه، وكمان بيحفظ محطات كل خط بالترتيب.

import json
import os
import sys
from collections import Counter

import osmium

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

PBF = "data_raw/egypt-latest.osm.pbf"
OLD = "assets/data/transit_data.json"
OUT = "assets/data/transit_data_egypt_osm.json"

ROUTE_TYPES = {"bus", "train", "tram", "ferry", "subway", "light_rail", "minibus", "share_taxi"}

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


def is_transit(t):
    return (
        "public_transport" in t
        or t.get("railway") in ("station", "halt", "tram_stop")
        or t.get("amenity") in ("bus_station", "ferry_terminal", "taxi")
        or t.get("highway") in ("bus_stop", "bus_station")
    )


def classify(t):
    if t.get("station") == "subway" or t.get("subway") == "yes":
        return "metro"
    if t.get("railway") in ("station", "halt"):
        return "rail"
    if t.get("railway") == "tram_stop":
        return "tram"
    if t.get("amenity") == "ferry_terminal":
        return "ferry"
    if t.get("amenity") == "taxi":
        return "taxi"
    return "bus"


class Handler(osmium.SimpleHandler):
    def __init__(self):
        super().__init__()
        self.stations = {}
        self.routes = {}
        self.pending_routes = []

    def _add(self, kind, oid, t, lat, lng):
        if not (22 <= lat <= 31.7 and 24.5 <= lng <= 36.8):
            return
        name_en = t.get("name:en") or t.get("name") or t.get("ref") or ""
        name_ar = t.get("name:ar") or t.get("name") or name_en
        if not name_en and not name_ar:
            return
        sid = f"osm-{kind}-{oid}"
        self.stations[sid] = {
            "id": sid,
            "name_ar": name_ar,
            "name_en": name_en,
            "city": nearest_gov(lat, lng),
            "country": "EG",
            "lat": lat,
            "lng": lng,
            "types": [classify(t)],
            "source": "openstreetmap",
            "source_ref": f"osm:{'node' if kind == 'node' else 'way'}/{oid}",
            "ref": t.get("ref") or "",
            "network": t.get("network") or "",
        }

    def node(self, n):
        t = {x.k: x.v for x in n.tags}
        if not t or not is_transit(t) or not n.location.valid():
            return
        self._add("node", n.id, t, n.location.lat, n.location.lon)

    def way(self, w):
        t = {x.k: x.v for x in w.tags}
        if not t or not is_transit(t):
            return
        pts = [(nd.location.lat, nd.location.lon) for nd in w.nodes if nd.location.valid()]
        if not pts:
            return
        lat = sum(p[0] for p in pts) / len(pts)
        lng = sum(p[1] for p in pts) / len(pts)
        self._add("way", w.id, t, lat, lng)

    def relation(self, r):
        t = {x.k: x.v for x in r.tags}
        if t.get("type") != "route" or t.get("route") not in ROUTE_TYPES:
            return
        stops, platforms = [], []
        for m in r.members:
            if m.type not in ("n", "w"):
                continue
            sid = f"osm-{'node' if m.type == 'n' else 'way'}-{m.ref}"
            if m.role.startswith("stop"):
                stops.append(sid)
            elif m.role.startswith("platform"):
                platforms.append(sid)
        self.pending_routes.append((r.id, t, stops or platforms))


def main():
    if not os.path.exists(PBF):
        print("الملف مش موجود:", PBF)
        return

    print("بقرأ الملف... ممكن ياخد كام دقيقة.")
    h = Handler()
    h.apply_file(PBF, locations=True)
    print(f"محطات من OSM: {len(h.stations)}")

    routes = []
    for rid, t, stop_ids in h.pending_routes:
        stop_ids = [s for s in stop_ids if s in h.stations]
        routes.append({
            "id": f"osm-route-{rid}",
            "name_en": t.get("name:en") or t.get("name") or f"Route {rid}",
            "name_ar": t.get("name:ar") or t.get("name") or "",
            "mode": t.get("route") or "bus",
            "ref": t.get("ref") or "",
            "operator": t.get("operator") or "",
            "stops": stop_ids,
            "source": "openstreetmap",
            "source_ref": f"osm:relation/{rid}",
        })

    stations = dict(h.stations)

    # دمج المحطات القديمة (مصدرها غير معروف، علّمناها عشان تتراجع قبل العرض)
    if os.path.exists(OLD):
        with open(OLD, encoding="utf-8") as f:
            old = json.load(f)
        added = 0
        for s in old.get("stations", []):
            if str(s.get("country")) == "EG" and s["id"] not in stations:
                s.setdefault("source", "legacy_unverified")
                stations[s["id"]] = s
                added += 1
        print(f"محطات قديمة مضافة: {added}")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    data = {
        "meta": {"source": "openstreetmap (Geofabrik extract)", "country": "EG", "count": len(stations)},
        "stations": list(stations.values()),
        "lines": [],
        "routes": routes,
    }
    tmp = OUT + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    os.replace(tmp, OUT)

    print("=== خلصت ===")
    print("محطات:", len(stations))
    print("خطوط:", len(routes), "| منها فيها محطات:", sum(1 for r in routes if r["stops"]))
    print(Counter(s["city"] for s in stations.values()).most_common(10))
    print("الملف:", OUT)


if __name__ == "__main__":
    main()