import json, time, urllib.parse, urllib.request

with open('stations.json', encoding='utf-8') as f:
    data = json.load(f)
lst = data if isinstance(data, list) else list(data.values())[0]

def geocode(name):
    q = f"{name} محطة قطار مصر"
    url = "https://nominatim.openstreetmap.org/search?" + urllib.parse.urlencode({
        "q": q, "format": "json", "limit": 1, "countrycodes": "eg"
    })
    req = urllib.request.Request(url, headers={"User-Agent": "TransitSync/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            res = json.load(r)
            if res:
                return float(res[0]['lat']), float(res[0]['lon'])
    except Exception as e:
        print("فشل:", name, e)
    return None

fixed = 0
failed = []
for s in lst:
    if not s.get('lat') or not s.get('lng'):
        name = s.get('name')
        coords = geocode(name)
        if coords:
            s['lat'], s['lng'] = coords
            fixed += 1
            print(f"اتصلحت: {name} -> {coords}")
        else:
            failed.append(name)
        time.sleep(1)

with open('stations.json', 'w', encoding='utf-8') as f:
    json.dump(lst, f, ensure_ascii=False, indent=2)

print(f"\nخلصنا! اتصلح: {fixed} | فشل: {len(failed)}")
print("اللي فشلوا:", failed)