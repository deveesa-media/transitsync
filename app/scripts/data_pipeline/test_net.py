import requests

H = {"User-Agent": "TransitSync-Hackathon/1.0 (student project; contact: deveesa.media@gmail.com)"}

URLS = [
    ("إنترنت عام (google)", "https://www.google.com"),
    ("overpass-api.de", "https://overpass-api.de/api/status"),
    ("overpass.private.coffee", "https://overpass.private.coffee/api/status"),
    ("overpass.kumi.systems", "https://overpass.kumi.systems/api/status"),
    ("openstreetmap.org", "https://www.openstreetmap.org"),
    ("geofabrik", "https://download.geofabrik.de/africa/egypt.html"),
]

for name, url in URLS:
    try:
        r = requests.get(url, headers=H, timeout=15)
        print(f"{name}: OK ({r.status_code})")
    except Exception as e:
        print(f"{name}: فشل ({type(e).__name__})")