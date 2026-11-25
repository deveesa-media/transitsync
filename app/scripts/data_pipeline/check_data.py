import json
from collections import Counter

d = json.load(open("assets/data/transit_data_egypt_osm.json", encoding="utf-8"))
st = {s["id"]: s for s in d["stations"]}

print("حسب النوع:", Counter(t for s in st.values() for t in s.get("types", [])))
print("حسب المصدر:", Counter(s.get("source") for s in st.values()))
print()
print("الخطوط اللي فيها محطات:")
for r in d["routes"]:
    if r["stops"]:
        print(f'- [{r["mode"]}] {r["ref"]} {r["name_ar"] or r["name_en"]} ({len(r["stops"])} محطة)')