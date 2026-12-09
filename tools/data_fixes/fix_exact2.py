import json, urllib.parse, urllib.request

print("بننزل كل محطات مصر مرة واحدة...")

# استخدمنا bbox بدل area عشان اسرع وميضربش
query = '[out:json][timeout:120][bbox:22,24.5,31.7,36.5];(node["railway"~"station|halt|stop"];way["railway"~"station|halt|stop"];);out center;'
url = "https://overpass-api.de/api/interpreter"

# لازم نبعت User-Agent والا هيدينا 406 تاني
req = urllib.request.Request(url, data=urllib.parse.urlencode({'data': query}).encode(), headers={
    "User-Agent": "TransitSync/1.0 (dev@example.com)",
    "Content-Type": "application/x-www-form-urlencoded"
})

with urllib.request.urlopen(req, timeout=130) as r:
    osm = json.load(r)

print(f"لقينا {len(osm['elements'])} محطة على OSM")

osm_map = {}
for el in osm['elements']:
    tags = el.get('tags', {})
    lat = el.get('lat') or el.get('center', {}).get('lat')
    lon = el.get('lon') or el.get('center', {}).get('lon')
    if not lat or not lon:
        continue
    for k in ['name:ar', 'name']:
        if tags.get(k):
            osm_map[tags[k].strip()] = (float(lat), float(lon))
            clean = tags[k].replace('محطة', '').strip()
            osm_map[clean] = (float(lat), float(lon))

with open('stations.json', encoding='utf-8') as f:
    data = json.load(f)
lst = data if isinstance(data, list) else list(data.values())[0]

fixed = 0
failed = []
for s in lst:
    if not s.get('lat'):
        name = s.get('name', '').strip()
        c = osm_map.get(name)
        if c:
            s['lat'], s['lng'] = c
            fixed += 1
            print(f"بالظبط: {name} -> {c}")
        else:
            failed.append(name)

with open('stations.json', 'w', encoding='utf-8') as f:
    json.dump(lst, f, ensure_ascii=False, indent=2)

print(f"\nبالظبط: {fixed} | لسه فاضي: {len(failed)}")
print(failed)