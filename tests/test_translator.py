import csv
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from translator import code_to_name, name_to_code


def test_requested_station_translations():
    assert code_to_name("M1-Shohadaa") == "الشهداء"
    assert name_to_code("الشهداء") == "M1-Shohadaa"
    assert name_to_code("سيدي جابر") == "ENR-SIDI-GABER"


def test_unknown_values_are_returned_unchanged():
    assert code_to_name("UNKNOWN-CODE") == "UNKNOWN-CODE"
    assert name_to_code("اسم غير موجود") == "اسم غير موجود"


def test_csv_has_exact_schema_and_all_source_modes():
    with (ROOT / "station_translator.csv").open(
        encoding="utf-8-sig", newline=""
    ) as file:
        reader = csv.DictReader(file)
        assert reader.fieldnames == ["station_code", "name_ar", "name_en", "line"]
        rows = list(reader)

    assert len(rows) == 141
    assert any(row["station_code"].startswith("M1-") for row in rows)
    assert any(row["station_code"].startswith("ENR-") for row in rows)
    assert any(row["station_code"].startswith("BRT-") for row in rows)
    assert any(row["station_code"].startswith("MONO-") for row in rows)
    shohadaa = next(row for row in rows if row["station_code"] == "M1-Shohadaa")
    assert shohadaa == {
        "station_code": "M1-Shohadaa",
        "name_ar": "الشهداء",
        "name_en": "Al-Shohadaa",
        "line": "M1",
    }


def test_station_prefix_is_optional_for_name_lookup():
    assert name_to_code("محطة الشهداء") == "M1-Shohadaa"
