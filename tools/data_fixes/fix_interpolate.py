import json

with open('stations.json', encoding='utf-8') as f:
    data = json.load(f)
lst = data if isinstance(data, list) else list(data.values())[0]

# جروب حسب الخط لو موجود، ولو مش موجود اعتبرهم كلهم خط واحد بالترتيب
# لو عندك حقل line او line_id غيره هنا
def get_line(s):
    return s.get('line') or s.get('line_id') or s.get('route') or 'default'

from collections import defaultdict
groups = defaultdict(list)
for i, s in enumerate(lst):
    s['_idx'] = i
    groups[get_line(s)].append(s)

fixed = 0
for line, arr in groups.items():
    # رتب بالترتيب الاصلي
    arr = sorted(arr, key=lambda x: x.get('order', x['_idx']))
    n = len(arr)
    i = 0
    while i < n:
        if not arr[i].get('lat'):
            # لاقي اللي قبله معروف واللي بعده معروف
            j = i
            while j < n and not arr[j].get('lat'):
                j += 1
            prev = arr[i-1] if i > 0 else None
            nxt = arr[j] if j < n else None
            if prev and prev.get('lat') and nxt and nxt.get('lat'):
                # وزع اللي في النص بينهم
                gap = j - (i-1)
                for k in range(i, j):
                    t = (k - (i-1)) / gap
                    arr[k]['lat'] = prev['lat'] + (nxt['lat'] - prev['lat']) * t
                    arr[k]['lng'] = prev['lng'] + (nxt['lng'] - prev['lng']) * t
                    print(f"اتحسبت بالتقريب: {arr[k].get('name')} بين {prev.get('name')} و {nxt.get('name')}")
                    fixed += 1
            i = j
        else:
            i += 1

for s in lst:
    s.pop('_idx', None)

with open('stations.json', 'w', encoding='utf-8') as f:
    json.dump(lst, f, ensure_ascii=False, indent=2)

print(f"\nخلصنا! اتحسب: {fixed} محطة بالتقريب")
print("لسه فاضي:", sum(1 for s in lst if not s.get('lat')))