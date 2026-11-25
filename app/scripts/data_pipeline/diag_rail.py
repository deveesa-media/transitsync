# diag_rail.py
# بيفحص علاقات القطارات اللي اسمها فيه "الإسكندرية" أو "أسوان" ويطبع أعضاءها.
import sys
from collections import Counter

import osmium

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

PBF = "data_raw/egypt-latest.osm.pbf"
KEYWORDS = ["اسكندر", "إسكندر", "اسوان", "أسوان", "alexandria", "aswan"]


class Rels(osmium.SimpleHandler):
    def __init__(self):
        super().__init__()
        self.found = []

    def relation(self, r):
        t = {x.k: x.v for x in r.tags}
        if t.get("type") != "route" or t.get("route") not in ("train", "railway"):
            return
        label = (t.get("name", "") + " " + t.get("name:en", "") + " " + t.get("from", "") + " " + t.get("to", "")).lower()
        if not any(k.lower() in label for k in KEYWORDS):
            return
        members = [(m.type, m.role, m.ref) for m in r.members]
        self.found.append((r.id, t, members))


class Names(osmium.SimpleHandler):
    def __init__(self, ids):
        super().__init__()
        self.ids = ids
        self.names = {}

    def node(self, n):
        if n.id in self.ids:
            t = {x.k: x.v for x in n.tags}
            self.names[n.id] = (t.get("name") or t.get("name:ar") or t.get("name:en") or "", t.get("railway", ""))


h = Rels()
h.apply_file(PBF)

print(f"علاقات قطار مطابقة: {len(h.found)}\n")
all_nodes = set()
for rid, t, members in h.found:
    roles = Counter((typ, role) for typ, role, _ in members)
    print(f"علاقة {rid} | {t.get('name','')} | from={t.get('from','')} to={t.get('to','')} | ref={t.get('ref','')}")
    print(f"  أعضاء: {len(members)} | حسب (النوع, الدور): {dict(roles)}")
    for typ, role, ref in members:
        if typ == "n":
            all_nodes.add(ref)

nm = Names(all_nodes)
nm.apply_file(PBF)

print("\n--- أسماء عقد الأعضاء لكل علاقة ---")
for rid, t, members in h.found:
    print(f"\nعلاقة {rid} ({t.get('name','')}):")
    for typ, role, ref in members:
        if typ == "n":
            name, rw = nm.names.get(ref, ("", ""))
            print(f"   [{role or 'بدون دور'}] {name or '(بدون اسم)'} {('railway=' + rw) if rw else ''}")# diag_rail.py
# بيفحص علاقات القطارات اللي اسمها فيه "الإسكندرية" أو "أسوان" ويطبع أعضاءها.
import sys
from collections import Counter

import osmium

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

PBF = "data_raw/egypt-latest.osm.pbf"
KEYWORDS = ["اسكندر", "إسكندر", "اسوان", "أسوان", "alexandria", "aswan"]


class Rels(osmium.SimpleHandler):
    def __init__(self):
        super().__init__()
        self.found = []

    def relation(self, r):
        t = {x.k: x.v for x in r.tags}
        if t.get("type") != "route" or t.get("route") not in ("train", "railway"):
            return
        label = (t.get("name", "") + " " + t.get("name:en", "") + " " + t.get("from", "") + " " + t.get("to", "")).lower()
        if not any(k.lower() in label for k in KEYWORDS):
            return
        members = [(m.type, m.role, m.ref) for m in r.members]
        self.found.append((r.id, t, members))


class Names(osmium.SimpleHandler):
    def __init__(self, ids):
        super().__init__()
        self.ids = ids
        self.names = {}

    def node(self, n):
        if n.id in self.ids:
            t = {x.k: x.v for x in n.tags}
            self.names[n.id] = (t.get("name") or t.get("name:ar") or t.get("name:en") or "", t.get("railway", ""))


h = Rels()
h.apply_file(PBF)

print(f"علاقات قطار مطابقة: {len(h.found)}\n")
all_nodes = set()
for rid, t, members in h.found:
    roles = Counter((typ, role) for typ, role, _ in members)
    print(f"علاقة {rid} | {t.get('name','')} | from={t.get('from','')} to={t.get('to','')} | ref={t.get('ref','')}")
    print(f"  أعضاء: {len(members)} | حسب (النوع, الدور): {dict(roles)}")
    for typ, role, ref in members:
        if typ == "n":
            all_nodes.add(ref)

nm = Names(all_nodes)
nm.apply_file(PBF)

print("\n--- أسماء عقد الأعضاء لكل علاقة ---")
for rid, t, members in h.found:
    print(f"\nعلاقة {rid} ({t.get('name','')}):")
    for typ, role, ref in members:
        if typ == "n":
            name, rw = nm.names.get(ref, ("", ""))
            print(f"   [{role or 'بدون دور'}] {name or '(بدون اسم)'} {('railway=' + rw) if rw else ''}")