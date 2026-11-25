# clean_data.py
# بينضف الداتا المستخرجة من OSM ويطلّع الشبكة الأساسية (transit_core.json)
# - بيشيل الخطوط اللي اسمها عبري (خطوط عابرة للحدود)
# - بيشيل الخطوط اللي محطاتها قليلة (غير قابلة للاستخدام)
# - بيدمج اتجاهات نفس الخط في خط واحد
# - بيحتفظ بكل اتجاه لوحده + اتحاد المحطات (عشان الفروع ما تضيعش)

import json
import os
import re
import sys
from collections import Counter, defaultdict

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

SRC = "assets/data/transit_data_egypt_osm.json"
OUT = "assets/data/transit_core.json"

HEBREW = re.compile(r"[\u0590-\u05FF]")
INVISIBLE = re.compile(r"[\u200e\u200f\u202a-\u202e]")

# أقل عدد محطات لكل نوع خط عشان نعتبره قابل للاستخدام
MIN_STOPS = {"subway": 2, "light_rail": 2, "train": 2, "tram": 2, "bus": 5}


def clean_text(s):
    return INVISIBLE.sub("", s or "").strip()


def base_name(r):
    """اسم الخط من غير جزء الاتجاه (اللي بعد النقطتين)."""
    n = clean_text(r.get("name_ar") or r.get("name_en") or "")
    return n.split(":")[0].strip()


def dedupe_keep_order(seq):
    seen, out = set(), []
    for x in seq:
        if x not in seen:
            seen.add(x)
            out.append(x)
    return out


def main():
    with open(SRC, encoding="utf-8") as f:
        d = json.load(f)

    stations = {s["id"]: s for s in d["stations"]}

    # 1) فلترة الخطوط
    kept, dropped = [], Counter()
    for r in d["routes"]:
        name = clean_text(r.get("name_ar")) + clean_text(r.get("name_en"))
        stops = [s for s in r.get("stops", []) if s in stations]
        if HEBREW.search(name):
            dropped["اسم عبري (عابر للحدود)"] += 1
            continue
        if len(stops) < MIN_STOPS.get(r["mode"], 5):
            dropped["محطات قليلة"] += 1
            continue
        r = dict(r)
        r["stops"] = stops
        kept.append(r)

    # 2) تجميع نفس الخط (النوع + الرقم + الاسم الأساسي)
    groups = defaultdict(list)
    for r in kept:
        groups[(r["mode"], r.get("ref", ""), base_name(r))].append(r)

    routes = []
    for (mode, ref, name), rs in groups.items():
        # اتجاهات فريدة (نفس تسلسل المحطات ما يتكررش)
        directions, seen = [], set()
        for x in rs:
            key = tuple(x["stops"])
            if key not in seen:
                seen.add(key)
                directions.append(x["stops"])

        union = dedupe_keep_order(s for dirn in directions for s in dirn)
        longest = max(directions, key=len)

        routes.append({
            "id": f"core-{mode}-{ref or 'x'}-{abs(hash(name)) % 10000}",
            "name_ar": name,
            "name_en": clean_text(rs[0].get("name_en")),
            "mode": mode,
            "ref": ref,
            "operator": clean_text(rs[0].get("operator")),
            "main_stops": longest,       # أطول اتجاه (للعرض كخط واحد)
            "directions": directions,    # كل اتجاه لوحده بترتيبه
            "stops_union": union,        # كل المحطات من كل الاتجاهات
            "osm_relations": [x["source_ref"] for x in rs],
            "source": "openstreetmap",
        })

    # ترتيب ثابت: المترو الأول
    order = {"subway": 0, "light_rail": 1, "tram": 2, "train": 3, "bus": 4}
    routes.sort(key=lambda r: (order.get(r["mode"], 9), r["ref"], r["name_ar"]))

    # 3) محطات الشبكة الأساسية = كل محطة مستخدمة في خط
    used = {s for r in routes for s in r["stops_union"]}
    core_stations = [stations[s] for s in used if s in stations]

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    tmp = OUT + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump({
            "meta": {
                "note": "core network: cleaned routes only",
                "source": "openstreetmap (Geofabrik extract)",
                "routes": len(routes),
                "stations": len(core_stations),
            },
            "stations": core_stations,
            "routes": routes,
        }, f, ensure_ascii=False)
    os.replace(tmp, OUT)

    # 4) تقرير
    print("اتشال:", dict(dropped))
    print(f"خطوط بعد التنضيف: {len(routes)}")
    for r in routes:
        print(
            f'- [{r["mode"]}] {r["ref"]} {r["name_ar"]} '
            f'| اتجاهات: {[len(x) for x in r["directions"]]} '
            f'| اتحاد المحطات: {len(r["stops_union"])}'
        )
    print("محطات الشبكة الأساسية:", len(core_stations))
    print("الملف:", OUT)


if __name__ == "__main__":
    main()