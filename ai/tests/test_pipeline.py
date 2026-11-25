"""Run from project root:  python -m pytest tests     (or: python tests/test_pipeline.py)"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import numpy as np
import pandas as pd

from src.features import chronological_split, clean, load_data, make_features, add_lag_features, make_calendar_features
from src.predict import MODEL_PATH, load_model, predict_demand, predict_crowding_level
from src import train
from src.cross_validate import temporal_cv, summarize_cv
from src.calendar_analysis import calendar_effects
from sklearn.ensemble import HistGradientBoostingRegressor
from src.crowding import LEVELS, crowding_level, predict_crowding


def _data():
    return clean(load_data())


def test_no_future_leakage():
    """Changing observations at/after T must not change any feature of rows at/before T."""
    df = _data()
    T = pd.Timestamp("2025-03-10 12:00")
    altered = df.copy()
    altered.loc[altered["timestamp"] >= T, "passengers"] *= 10
    cols = ["lag_1h", "lag_24h", "lag_168h", "rolling_mean_24h"]
    a = add_lag_features(df).set_index(["route_id", "timestamp"])[cols]
    b = add_lag_features(altered).set_index(["route_id", "timestamp"])[cols]
    idx = a.index[a.index.get_level_values("timestamp") <= T]
    pd.testing.assert_frame_equal(a.loc[idx], b.loc[idx])


def test_split_is_chronological():
    data, *_ = make_features(_data())
    tr, va, te = chronological_split(data)
    assert not (tr & va).any() and not (va & te).any() and not (tr & te).any()
    assert data.loc[tr, "date"].max() < data.loc[va, "date"].min() < data.loc[te, "date"].min()


def test_serving_matches_training_features():
    """predict_demand() must give the same number as model.predict on the training-time matrix."""
    if not MODEL_PATH.exists():
        train.main()
    art = load_model()
    df = _data()
    uses_calendar_features = "month_sin" in art["feature_columns"]
    data, X, _, cols = make_features(df, include_calendar=uses_calendar_features)
    assert cols == art["feature_columns"]
    _, _, te = chronological_split(data)
    sample = data[te].sample(60, random_state=0)
    for i, r in sample.iterrows():
        expected = float(art["model"].predict(X.loc[[i], cols])[0])
        got = predict_demand(r["route_id"], r["timestamp"], df, art)
        assert abs(expected - got) < 1e-6, (r["route_id"], r["timestamp"], expected, got)


def test_predict_rejects_bad_input():
    art, df = load_model(), _data()
    for ts in ["2025-06-10 03:00", "2023-01-01 10:00"]:       # night / no history
        try:
            predict_demand("M1", ts, df, art)
        except ValueError:
            continue
        raise AssertionError(f"expected ValueError for {ts}")


def test_crowding_levels():
    art, df = load_model(), _data()
    th = art["crowding_thresholds"]
    for low, high in th.values():
        assert 0 < low < high
    assert crowding_level("M1", th["M1"][0], th) == LEVELS[0]
    assert crowding_level("M1", th["M1"][1], th) == LEVELS[1]
    assert crowding_level("M1", th["M1"][1] + 1, th) == LEVELS[2]
    rush = predict_crowding("M1", "2025-12-30 07:00", df, art)    # Tuesday morning peak
    night = predict_crowding("M1", "2025-12-30 22:00", df, art)
    assert rush["crowding_level"] == "very_crowded" and night["crowding_level"] == "plenty_of_room"
    assert rush["estimated"] is True and rush["data_source"] == "synthetic"
    try:
        predict_crowding("B18", "2025-12-30 07:00", df, art)       # bus route: not covered
    except ValueError:
        return
    raise AssertionError("uncovered route must raise ValueError")


def test_temporal_cv_folds_are_forward_in_time():
    data, X, y, _ = make_features(_data())
    cv = temporal_cv(data, X, y, lambda: {"fast": HistGradientBoostingRegressor(max_iter=20, random_state=0)})
    assert cv["fold"].nunique() == 8
    starts = pd.to_datetime(cv.drop_duplicates("fold")["test_start"])
    assert starts.is_monotonic_increasing
    assert cv["ramadan_days"].max() > 0                      # at least one fold tests Ramadan
    assert (summarize_cv(cv).set_index("model").loc["fast", "gain_vs_baseline_%"] > 0)


def test_calendar_effects_sane():
    res = calendar_effects(_data())
    idx = res["day_type_index"]
    assert (idx["Friday"] < idx["Saturday"]).all() and (idx["Saturday"] < 100).all()
    assert (idx["Holiday on a workday"] < 100).all()


def test_calendar_features_and_standalone_inference():
    df = _data()
    data, X, _, columns = make_calendar_features(df)
    assert {"month_sin", "month_cos", "day_of_year_sin", "day_of_year_cos", "year_index"} <= set(columns)
    if not MODEL_PATH.exists():
        train.main()
    artifact = load_model()
    assert artifact["calendar_model"] is not None and columns == artifact["calendar_feature_columns"]
    sample = data.iloc[0]
    predicted = max(0.0, float(artifact["calendar_model"].predict(X.loc[[0], columns])[0]))
    low, high = artifact["crowding_thresholds"][sample["route_id"]]
    level = "أماكن كثيرة" if predicted <= low else "بعض الوقوف" if predicted <= high else "مزدحم جداً"
    assert predict_crowding_level(
        1, int(sample["hour"]), sample["date"], artifact=artifact
    ) == level
    for route, hour, day in [("B18", 8, "2025-03-20"), ("M1", 2, "2025-03-20"), ("M1", 8, "not-a-date")]:
        try:
            predict_crowding_level(route, hour, day, artifact=artifact)
        except ValueError:
            continue
        raise AssertionError(f"expected invalid input to fail: {route}, {hour}, {day}")
    try:
        predict_crowding_level("M1", 8, "2025-03-20", is_holiday=2, artifact=artifact)
    except ValueError:
        pass
    else:
        raise AssertionError("calendar flags outside {0, 1} must be rejected")


def test_model_selection_uses_validation_wape():
    artifact = load_model()
    results = pd.read_csv(train.ROOT / "results" / "model_comparison.csv")
    validation = results[results["split"] == "validation"]
    history = validation[
        ~validation["model"].str.startswith("Baseline:")
        & ~validation["model"].str.endswith("(calendar-only)")
    ]
    calendar = validation[validation["model"].str.endswith("(calendar-only)")]
    assert artifact["model_name"] == history.loc[history["WAPE_%"].idxmin(), "model"]
    best_calendar = calendar.loc[calendar["WAPE_%"].idxmin(), "model"].replace(" (calendar-only)", "")
    assert artifact["calendar_model_name"] == best_calendar


if __name__ == "__main__":
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            fn()
            print("PASS", name)
