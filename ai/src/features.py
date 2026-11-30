"""Data loading, cleaning, lag features and chronological split (shared by training and prediction)."""
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA_FILE = ROOT / "data" / "transitsync_synthetic_v1.csv"
SERVICE_HOURS = (5, 23)

RAW_FEATURES = ["route_id", "hour", "day_of_week", "is_weekend", "is_holiday", "is_ramadan",
                "lag_1h", "lag_24h", "lag_168h", "rolling_mean_24h"]
CALENDAR_FEATURES = [
    "hour", "day_of_week", "is_weekend", "is_holiday", "is_ramadan",
    "month_sin", "month_cos", "day_of_year_sin", "day_of_year_cos", "year_index",
]


def load_data(path=DATA_FILE):
    if not Path(path).exists():
        raise FileNotFoundError(f"{path} not found. Run: python src/generate_dataset.py")
    return pd.read_csv(path, parse_dates=["timestamp", "date"])


def clean(df):
    """Drop duplicates, clip negatives, validate, and sort. Returns a new frame."""
    df = df.drop_duplicates(subset=["timestamp", "route_id"]).copy()
    for col in df.select_dtypes(include=np.number).columns:
        df[col] = df[col].fillna(df[col].median())
    df["passengers"] = df["passengers"].clip(lower=0)
    assert df["hour"].between(*SERVICE_HOURS).all(), "unexpected hours"
    assert df.groupby("route_id").size().nunique() == 1, "routes have different numbers of rows"
    return df.sort_values(["route_id", "timestamp"]).reset_index(drop=True)


def add_lag_features(data):
    """lag_1h / lag_24h / lag_168h / rolling_mean_24h, using ONLY past observations.

    Works on a full hourly grid so a shift means 'N hours ago'; hours without service count as 0.
    """
    parts = []
    for _, g in data.groupby("route_id"):
        grid = pd.date_range(g["timestamp"].min().normalize(),
                             g["timestamp"].max().normalize() + pd.Timedelta(hours=23), freq="h")
        s = g.set_index("timestamp")["passengers"].reindex(grid).fillna(0)
        lags = pd.DataFrame({
            "lag_1h": s.shift(1),
            "lag_24h": s.shift(24),
            "lag_168h": s.shift(168),
            "rolling_mean_24h": s.shift(1).rolling(24).mean(),   # window ends at t-1
        })
        parts.append(g.merge(lags, left_on="timestamp", right_index=True, how="left"))
    return pd.concat(parts).sort_values(["timestamp", "route_id"]).reset_index(drop=True)


def add_calendar_features(data):
    """Add calendar effects that can be reconstructed at inference time."""
    data = data.copy()
    month_angle = 2 * np.pi * (data["date"].dt.month - 1) / 12
    year_length = np.where(data["date"].dt.is_leap_year, 366, 365)
    year_angle = 2 * np.pi * (data["date"].dt.day_of_year - 1) / year_length
    data["month_sin"] = np.sin(month_angle)
    data["month_cos"] = np.cos(month_angle)
    data["day_of_year_sin"] = np.sin(year_angle)
    data["day_of_year_cos"] = np.cos(year_angle)
    data["year_index"] = data["date"].dt.year + (data["date"].dt.day_of_year - 1) / year_length
    return data


def make_calendar_features(df):
    """Return date-only features for inference without requiring passenger history."""
    data = add_calendar_features(df)
    X = pd.get_dummies(data[["route_id"] + CALENDAR_FEATURES], columns=["route_id"], dtype=int)
    return data, X, data["passengers"], X.columns.tolist()


def make_features(df, include_calendar=True):
    """Return lag features, optionally extended with the Phase 3 calendar features."""
    data = add_lag_features(df)
    extra_features = CALENDAR_FEATURES[5:] if include_calendar else []
    if include_calendar:
        data = add_calendar_features(data)
    data = data.dropna(subset=["lag_168h"]).reset_index(drop=True)
    X = pd.get_dummies(data[RAW_FEATURES + extra_features], columns=["route_id"], dtype=int)
    return data, X, data["passengers"], X.columns.tolist()


def chronological_split(data, train=0.70, val=0.15):
    """Boolean masks (train, val, test) split by DATE in time order - never random."""
    dates = np.sort(data["date"].unique())
    n = len(dates)
    train_end = dates[int(n * train) - 1]
    val_end = dates[int(n * (train + val)) - 1]
    is_train = (data["date"] <= train_end).values
    is_val = ((data["date"] > train_end) & (data["date"] <= val_end)).values
    is_test = (data["date"] > val_end).values
    assert data.loc[is_train, "date"].max() < data.loc[is_val, "date"].min()
    assert data.loc[is_val, "date"].max() < data.loc[is_test, "date"].min()
    return is_train, is_val, is_test
