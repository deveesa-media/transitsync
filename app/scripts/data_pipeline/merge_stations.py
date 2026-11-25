# merge_stations.py
# بيدمج منصات الاتجاهين في محطة فعلية واحدة لكل خط، ويحسب أماكن التحويل بين الخطوط.
# المدخل: assets/data/transit_core.json
# المخرج: assets/data/transit_network.json

import hashlib
import json
import math
import os
import re
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

SRC = "assets/data/transit_core.json"
OUT = "assets/data/transit_network.json"

SAME_NAME_M = 400    # منصتين بنفس الاسم وأقرب من كده = نفس المحطة
SAME_PLACE_M = 150   # محطتين على نفس خط السكة أقرب من كده = نفس المحطة حتى لو الاسم مختلف
TRANSFER_M = 250     # محطتين من خطين مختلفين وأقرب من كده = مكان تحويل محتمل
RAIL_MODES = {"subway", "light_rail", "train", "tram"}

# خطوط تتشال من الشبكة الأساسية (جزء من الاسم، مش حساس لحالة الحروف)
EXCLUDE = [
    "Taf-Taf",
    "الإسكندرية-أسوان",
    "الاسكندرية-اسوان",
]

AR_JUNK = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u0640\u200e\u200f\u202a-\u202e]")
AR_LETTERS = re.compile(r"[\u0600-\u06FF]")


def norm(s):
    """توحيد الاسم العربي للمقارنة (همزات، تاء مربوطة، كلمة محطة/مترو)."""
    s = AR_JUNK.sub("", s or "")
    s = re.sub("[إأآٱ]", "ا", s)
    s = s.replace("ى", "ي").replace("ة", "ه")
    s = re.sub(r"^(محطه\s+مترو|محطه|مترو)\s+", "", s.strip())
    return re.sub(r"\s+", " ", s).lower()


def haversine_m(a, b):
    r = 6371000.0
    p1, p2 = math.radians(a[0]), math.radians(b[0])
    dp = p2 - p1
    dl = math.radians(b[1] - a[1])
    h = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(h))


def sha(text, n=10):
    return hashlib.sha1(text.encode("utf-8")).hexdigest()[:n]


def is_excluded(route):
    label = norm(route.get("name_ar", "")) + " " + (route.get("name_en", "") or "").lower()
    for x in EXCLUDE:
        if norm(x) in label or x.lower() in label:
            return True
    return False


def main():
    with open(SRC, encoding="utf-8") as f:
        d = json.load(f)
    raw = {s["id"]: s for s in d["stations"]}

    out_routes, out_stations = [], {}
    unnamed = 0
    excluded = []

    for r in d["routes"]:
        if is_excluded(r):
            excluded.append(r.get("name_ar") or r.get("name_en"))
            continue

        route_id = "line-" + sha(f'{r["mode"]}|{r["ref"]}|{r["name_ar"]}', 8)

        # 1) دمج منصات نفس الخط
        clusters = []
        member_to_cluster = {}
        for sid in r["stops_union"]:
            s = raw.get(sid)
            if not s:
                continue
            key = norm(s.get("name_ar")) or norm(s.get("name_en"))
            pos = (s["lat"], s["lng"])
            if not key:
                unnamed += 1

            target = None
            for c in clusters:
                dist = haversine_m(c["pos"], pos)
                same_name = bool(key) and c["key"] == key and dist <= SAME_NAME_M
                very_close = r["mode"] in RAIL_MODES and dist <= SAME_PLACE_M
                if same_name or very_close:
                    target = c
                    break

            if target is None:
                target = {"key": key, "members": [], "pos": pos}
                clusters.append(target)
            target["members"].append(sid)
            member_to_cluster[sid] = target

        # 2) هوية ثابتة لكل محطة فعلية + مركزها
        for c in clusters:
            c["id"] = "st-" + sha(route_id + "|" + "|".join(sorted(c["members"])))
            lats = [raw[m]["lat"] for m in c["members"]]
            lngs = [raw[m]["lng"] for m in c["members"]]
            c["pos"] = (sum(lats) / len(lats), sum(lngs) / len(lngs))

            # نفضّل اسم عربي لو أي عضو عنده اسم عربي
            first = raw[c["members"][0]]
            name_ar = next(
                (raw[m]["name_ar"] for m in c["members"] if AR_LETTERS.search(raw[m].get("name_ar", ""))),
                first.get("name_ar", ""),
            )
            out_stations[c["id"]] = {
                "id": c["id"],
                "name_ar": name_ar,
                "name_en": first.get("name_en", ""),
                "lat": c["pos"][0],
                "lng": c["pos"][1],
                "route_id": route_id,
                "mode": r["mode"],
                "osm_members": c["members"],
                "source": "openstreetmap",
            }

        # 3) كل اتجاه بمعرّفات المحطات الفعلية (من غير تكرار متتالي)
        directions = []
        for dirn in r["directions"]:
            seq = []
            for sid in dirn:
                c = member_to_cluster.get(sid)
                if c and (not seq or seq[-1] != c["id"]):
                    seq.append(c["id"])
            directions.append(seq)

        out_routes.append({
            "id": route_id,
            "name_ar": r["name_ar"],
            "name_en": r.get("name_en", ""),
            "mode": r["mode"],
            "ref": r.get("ref", ""),
            "operator": r.get("operator", ""),
            "stations_count": len(clusters),
            "directions": directions,
            "osm_relations": r.get("osm_relations", []),
            "source": "openstreetmap",
        })

    # 4) التحويلات: محطات من خطوط مختلفة قريبة من بعض (مسافة حقيقية فقط)
    sts = list(out_stations.values())
    transfers = []
    for i in range(len(sts)):
        for j in range(i + 1, len(sts)):
            a, b = sts[i], sts[j]
            if a["route_id"] == b["route_id"]:
                continue
            dist = haversine_m((a["lat"], a["lng"]), (b["lat"], b["lng"]))
            if dist <= TRANSFER_M:
                transfers.append({
                    "from_station_id": a["id"],
                    "to_station_id": b["id"],
                    "distance_m": round(dist),
                    "data_source": "derived_from_osm_coordinates",
                })

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    tmp = OUT + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump({
            "meta": {
                "scope": "Greater Cairo pilot (metro lines 1-3 + LRT)",
                "source": "openstreetmap (Geofabrik extract)",
                "note": "stations merged per line; transfers derived from coordinates and need manual verification",
            },
            "stations": sts,
            "routes": out_routes,
            "transfers": transfers,
        }, f, ensure_ascii=False)
    os.replace(tmp, OUT)

    # تقرير
    print(f"محطات فعلية بعد الدمج: {len(sts)} (كان {len(raw)} قبل)")
    if excluded:
        print("خطوط مستبعدة:", excluded)
    print(f"محطات من غير اسم: {unnamed}")
    for r in out_routes:
        print(f'- [{r["mode"]}] {r["ref"]} {r["name_ar"]} | محطات: {r["stations_count"]} '
              f'| اتجاهات: {[len(x) for x in r["directions"]]}')
    print(f"\nأماكن تحويل محتملة: {len(transfers)}")
    by_id = {s["id"]: s for s in sts}
    for t in sorted(transfers, key=lambda x: x["distance_m"]):
        a, b = by_id[t["from_station_id"]], by_id[t["to_station_id"]]
        print(f'  {a["name_ar"]} ({a["mode"]}) <-> {b["name_ar"]} ({b["mode"]}) | {t["distance_m"]} م')
    print("الملف:", OUT)


if __name__ == "__main__":
    main()