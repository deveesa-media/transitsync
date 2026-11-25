# build_schedules.py
# بيكتب assets/data/schedules.json من إعلان وزارة النقل (الهيئة القومية للأنفاق)
# لمواعيد التوقيت الشتوي 2026، وبيربط نهايات الخطوط بمحطات transit_network.json.
# كل الأرقام منقولة من الإعلان، مفيش أي رقم مضاف من عندنا.

import json
import os
import re
import sys

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

NET = "assets/data/transit_network.json"
OUT = "assets/data/schedules.json"

SOURCE_URL = (
    "https://www.egyin.com/article/156863/"
    "%C2%AB%D8%A7%D9%84%D9%86%D9%82%D9%84%C2%BB-%D8%AA%D8%B9%D9%84%D9%86-"
    "%D9%85%D9%88%D8%A7%D8%B9%D9%8A%D8%AF-%D8%AA%D8%B4%D8%BA%D9%8A%D9%84-"
    "%D9%85%D8%AA%D8%B1%D9%88-%D8%A7%D9%84%D8%A3%D9%86%D9%81%D8%A7%D9%82-"
    "%D9%88%D8%A7%D9%84%D9%82%D8%B7%D8%A7%D8%B1"
)
SOURCE_NOTE = "Ministry of Transport / National Authority for Tunnels statement, published 2026-10-28"
RETRIEVED = "2026-11-25"
SEASON = "winter_2026"

AR_JUNK = re.compile(r"[\u0610-\u061A\u064B-\u065F\u0670\u0640\u200e\u200f\u202a-\u202e]")


def norm(s):
    s = AR_JUNK.sub("", s or "")
    s = re.sub("[إأآٱ]", "ا", s)
    s = s.replace("ى", "ي").replace("ة", "ه")
    return re.sub(r"\s+", " ", s).lower().strip()


ROUTE_RULES = {
    "L1": lambda r: r["mode"] == "subway" and r["ref"] == "1",
    "L2": lambda r: r["mode"] == "subway" and r["ref"] == "2",
    "L3": lambda r: r["mode"] == "subway" and r["ref"] == "3",
    "LRT": lambda r: "LRT" in r.get("ref", "") or "الخفيف" in r.get("name_ar", ""),
}

# مفتاح النهاية: (اسم للعرض، كلمة للبحث في أسماء المحطات)
TERMINALS = {
    "helwan": ("حلوان", "حلوان"),
    "marg": ("المرج الجديدة", "المرج الجديده"),
    "shubra": ("شبرا الخيمة", "شبرا الخيمه"),
    "mounib": ("المنيب", "المنيب"),
    "adly": ("عدلي منصور", "عدلي منصور"),
    "cairo_univ": ("جامعة القاهرة", "جامعه القاهره"),
    "rod": ("محور روض الفرج", "روض الفرج"),
    "arts": ("مدينة الفنون والثقافة", "الفنون"),
    "badr": ("بدر", "بدر"),
    "maarefa": ("العبور الجديدة (المعرفة)", "المعارف"),
}

# (خط، نوع، من، إلى، وقت، يوم_تالي، ملاحظة)
ROWS = [
    ("L1", "first", "helwan", None, "05:15", False, ""),
    ("L1", "first", "marg", None, "05:15", False, ""),
    ("L1", "last", "helwan", None, "23:40", False, ""),
    ("L1", "last", "marg", None, "23:40", False, ""),

    ("L2", "first", "shubra", None, "05:15", False, ""),
    ("L2", "first", "mounib", None, "05:15", False, ""),
    ("L2", "last", "shubra", None, "23:55", False, ""),
    ("L2", "last", "mounib", None, "00:05", True, ""),

    ("L3", "first", "adly", "cairo_univ", "05:15", False, ""),
    ("L3", "first", "cairo_univ", "adly", "05:15", False, "ذُكر في الإعلان كـ 'أو العكس'"),
    ("L3", "first", "adly", "rod", "05:20", False, ""),
    ("L3", "first", "rod", "adly", "05:15", False, ""),
    ("L3", "last", "adly", "cairo_univ", "23:33", False, ""),
    ("L3", "last", "adly", "rod", "23:29", False, ""),
    ("L3", "last", "cairo_univ", "adly", "23:52", False, ""),
    ("L3", "last", "rod", "adly", "23:55", False, ""),

    ("LRT", "first", "adly", "arts", "06:00", False, ""),
    ("LRT", "first", "arts", "adly", "06:00", False, "ذُكر في الإعلان كـ 'أو العكس'"),
    ("LRT", "first", "badr", "adly", "06:01", False, ""),
    ("LRT", "first", "badr", "maarefa", "06:25", False, ""),
    ("LRT", "first", "maarefa", None, "06:38", False, "الاتجاه غير مذكور في الإعلان"),
    ("LRT", "direct", "adly", "arts", "07:30", False, "قطار مباشر"),
    ("LRT", "direct", "adly", "arts", "08:00", False, "قطار مباشر"),
    ("LRT", "last", "adly", "arts", "23:20", False, ""),
    ("LRT", "last", "arts", "adly", "23:20", False, "ذُكر في الإعلان كـ 'أو العكس'"),
    ("LRT", "last", "adly", "badr", "23:40", False, ""),
    ("LRT", "last", "arts", "badr", "23:40", False, ""),
    ("LRT", "last", "badr", "maarefa", "23:30", False, ""),
    ("LRT", "last", "maarefa", "badr", "23:47", False, ""),
]

INTERCHANGES = [
    {"station_ar": "أنور السادات", "lines": ["L1", "L2"], "last_connection": "00:25", "next_day": True},
    {"station_ar": "جمال عبد الناصر", "lines": ["L1", "L3"], "last_connection": "00:00", "next_day": True},
    {"station_ar": "العتبة", "lines": ["L2", "L3"], "last_connection": "00:00", "next_day": True},
    {"station_ar": "جامعة القاهرة", "lines": ["L2", "L3"], "last_connection": "23:45", "next_day": False},
]


def main():
    with open(NET, encoding="utf-8") as f:
        net = json.load(f)

    route_by_key = {}
    for key, rule in ROUTE_RULES.items():
        match = [r for r in net["routes"] if rule(r)]
        if match:
            route_by_key[key] = match[0]
        else:
            print(f"تحذير: الخط {key} مش موجود في transit_network.json")

    stations_by_route = {}
    for s in net["stations"]:
        stations_by_route.setdefault(s["route_id"], []).append(s)

    def find_station(line_key, terminal_key):
        route = route_by_key.get(line_key)
        if not route:
            return None
        kw = norm(TERMINALS[terminal_key][1])
        cands = [s for s in stations_by_route.get(route["id"], []) if kw in norm(s["name_ar"])]
        if not cands:
            return None
        if len(cands) > 1:
            print(f"  تنبيه: {line_key}/{terminal_key} طابق {len(cands)} محطات، اخترت: {cands[0]['name_ar']}")
        return cands[0]

    schedules, unmatched = [], []
    for line, kind, frm, to, time, next_day, note in ROWS:
        route = route_by_key.get(line)
        s_from = find_station(line, frm)
        s_to = find_station(line, to) if to else None
        if s_from is None:
            unmatched.append(f"{line}: {TERMINALS[frm][0]}")
        if to and s_to is None:
            unmatched.append(f"{line}: {TERMINALS[to][0]}")

        schedules.append({
            "line": line,
            "route_id": route["id"] if route else None,
            "kind": kind,                         # first | last | direct
            "from_terminal_ar": TERMINALS[frm][0],
            "from_station_id": s_from["id"] if s_from else None,
            "to_terminal_ar": TERMINALS[to][0] if to else None,
            "to_station_id": s_to["id"] if s_to else None,
            "time": time,                         # HH:MM
            "next_day": next_day,                 # true = بعد منتصف الليل
            "day_type": None,                     # الإعلان ما حددش نوع اليوم
            "season": SEASON,
            "headway_min": None,                  # مش موجود في الإعلان، ما بنخمّنش
            "note": note,
            "data_source": "official_announcement_via_news",
            "source_url": SOURCE_URL,
            "source_note": SOURCE_NOTE,
            "retrieved_at": RETRIEVED,
        })

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    tmp = OUT + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump({
            "meta": {
                "season": SEASON,
                "effective": "after midnight Thursday 2026-10-29 (winter time switch)",
                "scope": "Cairo Metro lines 1-3 and LRT, first/last trains only",
                "limits": [
                    "No official headway in this announcement (headway_min is null).",
                    "Announcement does not distinguish weekday/Friday/holidays.",
                    "Schedules change in Ramadan and with the next time switch.",
                    "Source is a news outlet republishing the official statement; verify against NAT.",
                ],
            },
            "schedules": schedules,
            "last_train_interchanges": [
                dict(i, season=SEASON, data_source="official_announcement_via_news",
                     source_url=SOURCE_URL, retrieved_at=RETRIEVED)
                for i in INTERCHANGES
            ],
        }, f, ensure_ascii=False, indent=1)
    os.replace(tmp, OUT)

    print(f"اتكتب {len(schedules)} صف مواعيد -> {OUT}")
    if unmatched:
        print("\nنهايات ما اتربطتش بمحطة في الشبكة (راجع الاسم في OSM):")
        for u in sorted(set(unmatched)):
            print("  -", u)
    else:
        print("كل النهايات اتربطت بمحطات.")

    print("\nالربط (راجعه بعينك):")
    seen = set()
    for row in schedules:
        for side in ("from", "to"):
            sid, name = row[f"{side}_station_id"], row[f"{side}_terminal_ar"]
            if sid and (row["line"], name) not in seen:
                seen.add((row["line"], name))
                st = next(s for s in net["stations"] if s["id"] == sid)
                print(f'  {row["line"]} | {name}  ->  {st["name_ar"]}')


if __name__ == "__main__":
    main()