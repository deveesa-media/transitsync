"""Train and compare demand models, then save the best one.

Run from the project root:   python -m src.train
Outputs: models/transitsync_model.pkl, results/model_comparison.csv, results/metrics.json
"""
import json
from datetime import datetime, timezone

import joblib
import numpy as np
import pandas as pd
import sklearn
from sklearn.base import clone
from sklearn.ensemble import HistGradientBoostingRegressor, RandomForestRegressor
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score

from src.crowding import CROWDING_PERCENTILES, compute_thresholds
from src.features import (
    DATA_FILE,
    ROOT,
    chronological_split,
    clean,
    load_data,
    make_calendar_features,
    make_features,
)

SEED = 42
MODEL_PATH = ROOT / "models" / "transitsync_model.pkl"
MODEL_VERSION = "1.0.0"


def evaluate(y_true, y_pred):
    y_true, y_pred = np.asarray(y_true, float), np.asarray(y_pred, float)
    return {
        "MAE": mean_absolute_error(y_true, y_pred),
        "RMSE": float(np.sqrt(mean_squared_error(y_true, y_pred))),
        "R2": r2_score(y_true, y_pred),
        "WAPE_%": float(np.abs(y_true - y_pred).sum() / y_true.sum() * 100),
    }


def candidate_models():
    models = {
        "Random Forest": RandomForestRegressor(n_estimators=200, min_samples_leaf=2, n_jobs=1, random_state=SEED),
        "HistGradientBoosting": HistGradientBoostingRegressor(max_iter=300, learning_rate=0.05, random_state=SEED),
    }
    try:
        from xgboost import XGBRegressor
        models["XGBoost"] = XGBRegressor(n_estimators=300, learning_rate=0.05, max_depth=6, random_state=SEED, n_jobs=1)
        models["XGBoost (absolute error)"] = XGBRegressor(
            n_estimators=500, learning_rate=0.03, max_depth=5, min_child_weight=2,
            subsample=0.9, colsample_bytree=0.9, objective="reg:absoluteerror",
            random_state=SEED, n_jobs=1,
        )
    except ImportError:
        print("[skipped] XGBoost not installed")
    try:
        from lightgbm import LGBMRegressor
        models["LightGBM"] = LGBMRegressor(n_estimators=300, learning_rate=0.05, random_state=SEED, n_jobs=-1, verbose=-1)
    except ImportError:
        print("[skipped] LightGBM not installed")
    return models


def main():
    df = clean(load_data())
    data, X, y, feature_cols = make_features(df)
    is_train, is_val, is_test = chronological_split(data)
    X_tr, y_tr, X_va, y_va, X_te, y_te = X[is_train], y[is_train], X[is_val], y[is_val], X[is_test], y[is_test]
    legacy_data, legacy_X, legacy_y, legacy_feature_cols = make_features(df, include_calendar=False)
    legacy_train, legacy_val, legacy_test = chronological_split(legacy_data)
    calendar_data, calendar_X, calendar_y, calendar_feature_cols = make_calendar_features(df)
    cal_train, cal_val, cal_test = chronological_split(calendar_data)

    rows = []
    def record(name, split, yt, yp):
        rows.append({"model": name, "split": split, **evaluate(yt, yp)})

    # Baselines
    keys = ["route_id", "day_of_week", "hour"]
    hist = data[is_train].groupby(keys)["passengers"].mean().rename("pred").reset_index()
    for split, mask in [("validation", is_val), ("test", is_test)]:
        record("Baseline: seasonal naive (lag_168h)", split, y[mask], data.loc[mask, "lag_168h"])
        record("Baseline: historical mean", split, y[mask],
               data.loc[mask, keys].merge(hist, on=keys, how="left")["pred"].values)

    # Models
    fitted = {}
    calendar_fitted = {}
    candidates = candidate_models()
    for name, mdl in candidates.items():
        if name in {"Random Forest", "HistGradientBoosting"}:
            print(f"Training {name} with original features...", flush=True)
            legacy_model = clone(mdl)
            legacy_model.fit(legacy_X[legacy_train], legacy_y[legacy_train])
            fitted[("legacy", name)] = legacy_model
            record(f"{name} (legacy features)", "validation", legacy_y[legacy_val],
                   legacy_model.predict(legacy_X[legacy_val]))
            record(f"{name} (legacy features)", "test", legacy_y[legacy_test],
                   legacy_model.predict(legacy_X[legacy_test]))

        print(f"Training {name} with historical features...", flush=True)
        mdl.fit(X_tr, y_tr)
        fitted[("history", name)] = mdl
        record(name, "validation", y_va, mdl.predict(X_va))
        record(name, "test", y_te, mdl.predict(X_te))

        print(f"Training {name} with calendar-only features...", flush=True)
        calendar_model = clone(mdl)
        calendar_model.fit(calendar_X[cal_train], calendar_y[cal_train])
        calendar_fitted[name] = calendar_model
        record(f"{name} (calendar-only)", "validation", calendar_y[cal_val],
               calendar_model.predict(calendar_X[cal_val]))
        record(f"{name} (calendar-only)", "test", calendar_y[cal_test],
               calendar_model.predict(calendar_X[cal_test]))

    res = pd.DataFrame(rows)
    val = res[(res["split"] == "validation") & ~res["model"].str.startswith("Baseline:")]
    history_val = val[~val["model"].str.endswith("(calendar-only)")]
    calendar_val = val[val["model"].str.endswith("(calendar-only)")]
    best_label = history_val.sort_values("WAPE_%").iloc[0]["model"]
    is_legacy_model = best_label.endswith("(legacy features)")
    best_name = best_label[:-len(" (legacy features)")] if is_legacy_model else best_label
    best_variant = "legacy" if is_legacy_model else "history"
    best_calendar_name = calendar_val.loc[
        calendar_val["WAPE_%"].idxmin(), "model"
    ].replace(" (calendar-only)", "")

    print(res.round(3).to_string(index=False))
    print("\nBest history model on validation WAPE:", best_label)
    print("Best calendar-only model on validation WAPE:", best_calendar_name)

    test_row = res[(res["model"] == best_label) & (res["split"] == "test")].iloc[0]
    calendar_test_row = res[
        (res["model"] == f"{best_calendar_name} (calendar-only)") & (res["split"] == "test")
    ].iloc[0]
    calendar_flags = (
        df[["date", "is_holiday", "is_ramadan"]]
        .drop_duplicates("date")
        .set_index("date")
        .astype(int)
        .to_dict(orient="index")
    )
    artifact = {
        "model": fitted[(best_variant, best_name)],
        "model_name": best_label,
        "model_version": MODEL_VERSION,
        "training_time": datetime.now(timezone.utc)
        .replace(microsecond=0)
        .isoformat()
        .replace("+00:00", "Z"),
        "feature_columns": legacy_feature_cols if is_legacy_model else feature_cols,
        "calendar_model": calendar_fitted[best_calendar_name],
        "calendar_model_name": best_calendar_name,
        "calendar_feature_columns": calendar_feature_cols,
        "calendar_flags": {str(date.date()): flags for date, flags in calendar_flags.items()},
        "calendar_test_metrics": {
            k: round(float(calendar_test_row[k]), 4) for k in ["MAE", "RMSE", "R2", "WAPE_%"]
        },
        "data_source": "synthetic",
        "source_id": DATA_FILE.stem,
        "train_period": [str(data.loc[is_train, "date"].min().date()), str(data.loc[is_train, "date"].max().date())],
        "test_metrics": {k: round(float(test_row[k]), 4) for k in ["MAE", "RMSE", "R2", "WAPE_%"]},
        "test_mean_actual_count": float(np.mean(y_te)),
        "sklearn_version": sklearn.__version__,
        "crowding_percentiles": list(CROWDING_PERCENTILES),
        "crowding_thresholds": compute_thresholds(data[is_train]),   # TRAIN rows only
    }
    (ROOT / "models").mkdir(exist_ok=True)
    (ROOT / "results").mkdir(exist_ok=True)
    joblib.dump(artifact, MODEL_PATH, compress=3)
    res.round(4).to_csv(ROOT / "results" / "model_comparison.csv", index=False)
    with open(ROOT / "results" / "metrics.json", "w", encoding="utf-8") as f:
        json.dump(
            {k: v for k, v in artifact.items() if k not in {"model", "calendar_model", "calendar_flags"}},
            f, indent=2, ensure_ascii=False,
        )
    print("Saved:", MODEL_PATH)
    return artifact


if __name__ == "__main__":
    main()
