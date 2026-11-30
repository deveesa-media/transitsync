import csv
from pathlib import Path


_CSV_PATH = Path(__file__).with_name("station_translator.csv")
with _CSV_PATH.open(encoding="utf-8-sig", newline="") as _file:
    _rows = list(csv.DictReader(_file))

_CODE_TO_NAME = {row["station_code"]: row["name_ar"] for row in _rows}
_NAME_TO_CODE = {}
for _row in _rows:
    _NAME_TO_CODE.setdefault(_row["name_ar"].strip(), _row["station_code"])


def code_to_name(code: str) -> str:
    """Translate a station code to its Arabic name; preserve unknown codes."""
    return _CODE_TO_NAME.get(code, code)


def name_to_code(name_ar: str) -> str:
    """Translate an Arabic station name to its code; preserve unknown names."""
    if not isinstance(name_ar, str):
        return name_ar

    name = name_ar.strip()
    code = _NAME_TO_CODE.get(name)
    if code is None and name.startswith("محطة "):
        code = _NAME_TO_CODE.get(name[len("محطة "):])
    elif code is None:
        code = _NAME_TO_CODE.get("محطة " + name)

    return code if code is not None else name_ar
