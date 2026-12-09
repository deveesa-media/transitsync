import json

MASTER_FILE = 'stations.json'
NEW_FILE = 'tram_new.json'
OUT_FILE = 'stations_merged.json'

with open(MASTER_FILE, encoding='utf-8') as f:
    master_data = json.load(f)

if isinstance(master_data, dict):
    key = next((k for k in master_data.keys() if isinstance(master_data[k], list)), None)
    master_list = master_data[key] if key else []
    master_wrapper_key = key
else:
    master_list = master_data
    master_wrapper_key = None

with open(NEW_FILE, encoding='utf-8') as f:
    new_list = json.load(f)

def normalize(name):
    n = name or ""
    return n.replace('محطة ترام', '').replace('محطة', '').replace('Tram Station', '').replace('tram station', '').strip().lower()

master_map = {}
for s in master_list:
    nm = s.get('name_ar') or s.get('name') or s.get('name_en') or ""
    master_map[normalize(nm)] = s

added = 0
updated = 0
conflicts = []

for s in new_list:
    key = normalize(s['name_ar'])
    if key not in master_map:
        master_map[key] = s
        added += 1
    else:
        old = master_map[key]
        if s.get('status') == 'confirmed' and old.get('status') != 'confirmed':
            master_map[key] = s
            updated += 1
        elif s.get('status') == 'confirmed' and old.get('status') == 'confirmed':
            try:
                dlat = abs(float(s['lat']) - float(old.get('lat', 0)))
                dlng = abs(float(s['lng']) - float(old.get('lng', 0)))
                if dlat > 0.0005 or dlng > 0.0005:
                    conflicts.append((s['name_ar'], f"old {old.get('lat')},{old.get('lng')} vs new {s['lat']},{s['lng']}"))
            except:
                pass

merged = list(master_map.values())
print(f"Master كان: {len(master_list)} - الجديد: {len(new_list)} - بعد الدمج: {len(merged)} - اتضاف: {added} - اتحدث: {updated}")
print("تعارضات مؤكدة (سيبنا القديم):")
for c in conflicts:
    print(c)

if master_wrapper_key:
    master_data[master_wrapper_key] = merged
    out_data = master_data
else:
    out_data = merged

with open(OUT_FILE, 'w', encoding='utf-8') as f:
    json.dump(out_data, f, ensure_ascii=False, indent=2)

print(f"اتحفظ في {OUT_FILE}")