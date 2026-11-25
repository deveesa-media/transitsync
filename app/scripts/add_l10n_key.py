# Run from app/:  python scripts/add_l10n_key.py   then:  flutter gen-l10n
import json
T = {
  "en": "No transit data for this governorate yet.",
  "ar": "لا توجد بيانات مواصلات لهذه المحافظة بعد.",
  "fr": "Pas encore de données de transport pour ce gouvernorat.",
  "es": "Aún no hay datos de transporte para esta gobernación.",
}
for lang, text in T.items():
    path = f"lib/l10n/app_{lang}.arb"
    data = json.load(open(path, encoding="utf-8"))
    data["noDataForGovernorate"] = text
    json.dump(data, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
    print("ok", path)
