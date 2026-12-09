import json

fix = {
    'القاهرة': (30.06263, 31.24635),
    'الاسكندرية': (31.19334, 29.69945),
    'سيدي جابر': (31.21911, 29.94409),
    'شبرا الخيمة': (30.12343, 31.27615),
    'طنطا': (30.78651, 31.00042),
    'اسوان': (24.0881, 32.8998),
    'جمال عبد الناصر': (30.0444, 31.2357),
    'محرم بك': (31.1964, 29.9692),
    'منفلوط': (27.3122, 30.9689),
    'ملوي': (27.7306, 30.8422),
}

with open('stations.json', encoding='utf-8') as f:
    data = json.load(f)

lst = data if isinstance(data, list) else list(data.values())[0]

c = 0
for s in lst:
    name = s.get('name')
    if name in fix and not s.get('lat'):
        s['lat'], s['lng'] = fix[name]
        c += 1
        print('اتصلحت:', name)

with open('stations.json', 'w', encoding='utf-8') as f:
    json.dump(lst, f, ensure_ascii=False, indent=2)

print('المجموع اتصلح:', c)