import json
from collections import Counter

d = json.load(open("assets/data/transit_network.json", encoding="utf-8"))
st = {s["id"]: s for s in d["stations"]}

for r in d["routes"]:
    if r["stations_count"] < 10:
        continue
    dirs = r["directions"]
    cnt = Counter(s for dd in dirs for s in set(dd))
    partial = [s for s, c in cnt.items() if c < len(dirs)]
    names = Counter(st[s]["name_ar"] for s in cnt)
    dup = [n for n, c in names.items() if c > 1]

    print(f'\n=== {r["name_ar"]} | {r["stations_count"]} محطة | {len(dirs)} اتجاه')
    print(f"محطات مش موجودة في كل الاتجاهات: {len(partial)}")
    for s in partial:
        print(f'   {st[s]["name_ar"]} ({cnt[s]}/{len(dirs)})')
    if dup:
        print("نفس الاسم لمحطتين مختلفتين:", dup)