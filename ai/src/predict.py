"""Demand prediction API used by the Backend and the Dashboard.

    from src.predict import load_model, predict_demand
    artifact = load_model()
    predict_demand("M1", "2025-12-30 18:00", history_df, artifact)

CLI:  python -m src.predict --route M1 --timestamp "2025-12-30 18:00"
"""
import argparse
from datetime import date, datetime

import joblib
import numpy as np
import pandas as pd

from src.features import CALENDAR_FEATURES, ROOT, SERVICE_HOURS, clean, load_data

MODEL_PATH = ROOT / "models" / "transitsync_model.pkl"


def load_model(path=MODEL_PATH):
    if not path.exists():
        raise FileNotFoundError(f"{path} not found. Train first: python -m src.train")
    return joblib.load(path)


def predict_demand(route_id, timestamp, history, artifact=None):
    """Predicted passengers for `route_id` in the hour starting at `timestamp` (next-hour forecast).

    `history` is a DataFrame with the dataset's columns and the observed demand of at least the
    previous 7 days for this route. Only observations BEFORE `timestamp` are used.
    Multi-hour-ahead forecasting is NOT implemented.
    """
    artifact = artifact or load_model()
    ts = pd.Timestamp(timestamp).floor("h")
    if not SERVICE_HOURS[0] <= ts.hour <= SERVICE_HOURS[1]:
        raise ValueError("Outside service hours (05:00-23:59).")
    h = history[history["route_id"] == route_id].set_index("timestamp")["passengers"]
    if h.empty:
        raise ValueError(f"No history for route {route_id!r}.")
    if ts - pd.Timedelta(hours=168) < h.index.min() or ts > h.index.max() + pd.Timedelta(hours=1):
        raise ValueError("History does not cover the 7 days before this timestamp.")

    def at(hours_back):                       # no observation (no service) -> 0 passengers
        return float(h.get(ts - pd.Timedelta(hours=hours_back), 0.0))

    cal = history[history["date"] == ts.normalize()]
    is_hol = int(cal["is_holiday"].iloc[0]) if len(cal) else 0     # unknown future calendar -> normal day
    is_ram = int(cal["is_ramadan"].iloc[0]) if len(cal) else 0

    year_length = 366 if ts.is_leap_year else 365
    month_angle = 2 * np.pi * (ts.month - 1) / 12
    year_angle = 2 * np.pi * (ts.day_of_year - 1) / year_length
    row = {
        "hour": ts.hour, "day_of_week": ts.day_of_week, "is_weekend": int(ts.day_of_week in (4, 5)),
        "is_holiday": is_hol, "is_ramadan": is_ram,
        "month_sin": np.sin(month_angle), "month_cos": np.cos(month_angle),
        "day_of_year_sin": np.sin(year_angle), "day_of_year_cos": np.cos(year_angle),
        "year_index": ts.year + (ts.day_of_year - 1) / year_length,
        "lag_1h": at(1), "lag_24h": at(24), "lag_168h": at(168),
        "rolling_mean_24h": float(np.mean([at(k) for k in range(1, 25)])),
    }
    x = pd.DataFrame([row])
    for col in artifact["feature_columns"]:
        if col.startswith("route_id_"):
            x[col] = int(col == f"route_id_{route_id}")
    return float(artifact["model"].predict(x[artifact["feature_columns"]])[0])


ARABIC_CROWDING_LEVELS = {
    "plenty_of_room": "أماكن كثيرة",
    "some_standing": "بعض الوقوف",
    "very_crowded": "مزدحم جداً",
}


def predict_crowding_level(route_id, hour, day, *, is_holiday=None, is_ramadan=None, artifact=None):
    """Predict an Arabic crowding label from a route, service hour, and ISO calendar date.

    Holiday and Ramadan flags default to the bundled synthetic calendar where available,
    and to zero otherwise. Callers should supply flags for future or updated calendars.
    """
    artifact = artifact or load_model()
    if isinstance(route_id, (int, np.integer)) and not isinstance(route_id, (bool, np.bool_)):
        route_id = f"M{route_id}"
    elif isinstance(route_id, str) and route_id.strip().isdigit():
        route_id = f"M{route_id.strip()}"
    else:
        route_id = str(route_id).strip()
    if route_id not in artifact["crowding_thresholds"]:
        raise ValueError(f"Route {route_id!r} is not covered by the demand model.")
    if isinstance(hour, bool) or not isinstance(hour, (int, np.integer)) or not SERVICE_HOURS[0] <= hour <= SERVICE_HOURS[1]:
        raise ValueError("hour must be an integer from 5 through 23.")
    if not isinstance(day, (str, date, datetime, pd.Timestamp)):
        raise ValueError("day must be a date or ISO date string (YYYY-MM-DD).")
    try:
        ts = pd.Timestamp(day)
    except (TypeError, ValueError) as error:
        raise ValueError("day must be a valid calendar date.") from error
    if pd.isna(ts):
        raise ValueError("day must be a valid calendar date.")
    ts = ts.normalize()

    calendar = artifact.get("calendar_flags", {}).get(ts.date().isoformat(), {})
    def calendar_flag(value, name):
        if value is None:
            return int(calendar.get(name, 0))
        if value not in (0, 1, False, True):
            raise ValueError(f"{name} must be 0 or 1.")
        return int(value)

    holiday = calendar_flag(is_holiday, "is_holiday")
    ramadan = calendar_flag(is_ramadan, "is_ramadan")
    year_length = 366 if ts.is_leap_year else 365
    month_angle = 2 * np.pi * (ts.month - 1) / 12
    year_angle = 2 * np.pi * (ts.day_of_year - 1) / year_length
    row = {
        "hour": int(hour),
        "day_of_week": ts.day_of_week,
        "is_weekend": int(ts.day_of_week in (4, 5)),
        "is_holiday": int(holiday),
        "is_ramadan": int(ramadan),
        "month_sin": np.sin(month_angle),
        "month_cos": np.cos(month_angle),
        "day_of_year_sin": np.sin(year_angle),
        "day_of_year_cos": np.cos(year_angle),
        "year_index": ts.year + (ts.day_of_year - 1) / year_length,
    }
    x = pd.DataFrame([row])
    for column in artifact["calendar_feature_columns"]:
        if column.startswith("route_id_"):
            x[column] = int(column == f"route_id_{route_id}")
    model = artifact.get("calendar_model")
    if model is None:
        raise ValueError("The saved model artifact does not contain a calendar-only inference model.")
    predicted = max(0.0, float(model.predict(x[CALENDAR_FEATURES + [
        column for column in artifact["calendar_feature_columns"] if column.startswith("route_id_")
    ]])[0]))
    low, high = artifact["crowding_thresholds"][route_id]
    level = "plenty_of_room" if predicted <= low else "some_standing" if predicted <= high else "very_crowded"
    return ARABIC_CROWDING_LEVELS[level]


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--route", required=True)
    ap.add_argument("--timestamp", required=True)
    a = ap.parse_args()
    hist = clean(load_data())
    print(round(predict_demand(a.route, a.timestamp, hist)))
