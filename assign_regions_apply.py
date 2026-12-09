import argparse, json
from pathlib import Path
from datetime import datetime

REPORT = Path(__file__).resolve().with_name("dry_run_report.json")
BACKUP_DIR = Path(__file__).resolve().parent / "backups"
COLLECTION = "stations"

def load_report():
    d = json.loads(REPORT.read_text(encoding="utf-8"))
    updates = d.get("planned_updates", [])
    matched = [u for u in updates if u.get("match_type") != "unmatched" and (u.get("region") or u.get("governorate"))]
    return d, matched

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--apply", action="store_true")
    p.add_argument("--limit", type=int, default=0)
    args = p.parse_args()
    d, matched = load_report()
    if args.limit:
        matched = matched[:args.limit]
    print(f"Matched to write: {len(matched)} / total planned: {len(d.get('planned_updates', []))}")
    for u in matched[:5]:
        print(u.get("id"), "|", u.get("name"), "|", u.get("region"), "|", u.get("governorate"), "|", u.get("city"), "|", u.get("match_type"))
    if not args.apply:
        print("\nDRY-RUN: nothing written. Add --apply to write.")
        return
    import firebase_admin
    from firebase_admin import firestore
    if not firebase_admin._apps:
        firebase_admin.initialize_app()
    db = firestore.client()
    BACKUP_DIR.mkdir(exist_ok=True)
    ts = datetime.now().strftime("%Y%m%d_%H%M%S")
    backup_file = BACKUP_DIR / f"stations_before_regions_{ts}.json"
    backup = {}
    for u in matched:
        doc = db.collection(COLLECTION).document(u.get("id")).get()
        if doc.exists:
            backup[u.get("id")] = doc.to_dict()
    backup_file.write_text(json.dumps(backup, ensure_ascii=False, indent=2, default=str), encoding="utf-8")
    print(f"Backup saved: {backup_file} ({len(backup)} docs)")
    confirm = input(f"Write {len(matched)} docs? Type YES: ")
    if confirm != "YES":
        print("Aborted.")
        return
    batch = db.batch()
    count = 0
    for u in matched:
        data = {}
        if u.get("region"): data["region"] = u["region"]
        if u.get("governorate"): data["governorate"] = u["governorate"]
        if u.get("city"): data["city"] = u["city"]
        if not data: continue
        batch.set(db.collection(COLLECTION).document(u.get("id")), data, merge=True)
        count += 1
        if count % 400 == 0:
            batch.commit()
            batch = db.batch()
    if count % 400 != 0:
        batch.commit()
    print(f"DONE: wrote {count} docs.")

if __name__ == "__main__":
    main()