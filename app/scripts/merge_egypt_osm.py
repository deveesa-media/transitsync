# Merges transit_data_egypt_osm.json (stations only) into transit_data.json
# and converts it to the contract. Run from app/:  python scripts/merge_egypt_osm.py
# Nothing is invented: it only converts, filters and reports.
import json, re, sys, shutil, datetime, collections, os

BASE = sys.argv[1] if len(sys.argv) > 1 else "assets/data/transit_data.json"
SRC = sys.argv[2] if len(sys.argv) > 2 else "assets/data/transit_data_egypt_osm.json"
SOURCE_ID = "osm_egypt_geofabrik_20261123"

TYPE_MAP = {"metro": "metro", "subway": "metro", "train": "train", "rail": "train",
            "tram": "tram", "bus": "bus", "microbus": "microbus", "minibus": "microbus",
            "ferry": "ferry"}
SRC_MAP = {"official": "official", "open_data": "open_data", "osm": "osm", "openstreetmap": "osm"}
HEBREW = re.compile(r"[\u0590-\u05FF]")
ID_OK = re.compile(r"^[a-z0-9][a-z0-9_.-]*$")

base = json.load(open(BASE, encoding="utf-8"))
src = json.load(open(SRC, encoding="utf-8"))

backup = BASE.replace(".json", ".before_egypt_merge.json")
if not os.path.exists(backup):
    shutil.copyfile(BASE, backup)
    print("backup:", backup)

known_sources = {s["id"] for s in base["meta"]["sources"]}
have = {s["id"] for s in base["stations"]}
dropped = collections.Counter()
added = []

for s in src.get("stations", []):
    raw_id = str(s.get("id", "")).strip()
    sid = re.sub(r"[^a-z0-9_.-]+", "-", raw_id.lower()).strip("-")
    if not sid or not ID_OK.match(sid):
        dropped["bad id"] += 1; continue
    if sid in have:
        dropped["already in file"] += 1; continue
    types = []
    for t in s.get("types", []):
        m = TYPE_MAP.get(str(t).lower())
        if m and m not in types:
            types.append(m)
    if not types:
        dropped["type not in contract (taxi, ...)"] += 1; continue
    ar = HEBREW.sub("", str(s.get("name_ar") or "")).strip()
    en = HEBREW.sub("", str(s.get("name_en") or "")).strip()
    if not ar and not en:
        dropped["no usable name"] += 1; continue
    try:
        lat = float(s["lat"]); lng = float(s.get("lng", s.get("lon")))
    except (KeyError, TypeError, ValueError):
        dropped["no coordinates"] += 1; continue
    if not (21.5 <= lat <= 31.9 and 24.5 <= lng <= 37.0):
        dropped["outside Egypt"] += 1; continue
    city = str(s.get("city") or "").strip()
    if not city:
        dropped["no city"] += 1; continue
    ref = str(s.get("source_ref") or "")
    if ref.split(":")[0] not in known_sources:
        ref = f"{SOURCE_ID}:{raw_id}"
    added.append({
        "id": sid, "name_ar": ar, "name_en": en, "city": city, "country": "EG",
        "lat": round(lat, 6), "lng": round(lng, 6), "types": types,
        "source": SRC_MAP.get(str(s.get("source", "")).lower(), "osm"),
        "source_ref": ref,
    })
    have.add(sid)

base["stations"].extend(added)
base["stations"].sort(key=lambda x: x["id"])
if any(a["source_ref"].startswith(SOURCE_ID + ":") for a in added):
    base["meta"]["sources"] = [s for s in base["meta"]["sources"] if s["id"] != SOURCE_ID] + [{
        "id": SOURCE_ID,
        "name": "OpenStreetMap Egypt extract (Geofabrik)",
        "publisher": "OpenStreetMap contributors",
        "url": "https://download.geofabrik.de/africa/egypt.html",
        "license": "ODbL 1.0",
        "type": "osm",
        "retrieved_at": "2026-11-24",
        "notes": "Stations extracted from the Geofabrik Egypt .pbf. Names and coverage are as mapped by volunteers. Attribution required: (c) OpenStreetMap contributors.",
    }]
    base["meta"]["sources"].sort(key=lambda x: x["id"])
base["meta"]["counts"] = {"stations": len(base["stations"]), "lines": len(base["lines"]), "routes": len(base["routes"])}
base["meta"]["generated_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z")

# checks (same rules as DATA_CONTRACT.md section 8)
ids = [s["id"] for s in base["stations"]]
assert len(ids) == len(set(ids)), "duplicate station ids"
idset = set(ids)
bad_lines = [l["id"] for l in base["lines"] if any(i not in idset for i in l["station_ids"])]
assert not bad_lines, f"lines pointing to missing stations: {bad_lines[:5]}"
srcs = {s["id"] for s in base["meta"]["sources"]}
bad_ref = [s["id"] for s in base["stations"] if s.get("source_ref", "").split(":")[0] not in srcs]
assert not bad_ref, f"source_ref not in meta.sources: {bad_ref[:5]}"

json.dump(base, open(BASE, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
print(f"added {len(added)} Egyptian stations; file now has {len(base['stations'])}")
print("dropped:", dict(dropped))
eg = collections.Counter(s["city"] for s in base["stations"] if s["country"] == "EG")
print("Egypt by city/governorate:", eg.most_common())
size = os.path.getsize(BASE) / 1e6
print(f"file size: {size:.1f} MB", "(over 8 MB: tell me)" if size > 8 else "")
