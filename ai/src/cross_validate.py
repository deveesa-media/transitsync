"""Rolling-origin (expanding-window) temporal cross-validation.

Run from project root:  python -m src.cross_validate
Each fold trains on ALL data before the test window and tests on the next `test_days` days,
so the model is always evaluated on the future of its training data (never random splits).
Some folds contain Ramadan / Eid days, which the single 70/15/15 split does not.
"""
import numpy as np
import pandas as pd
from sklearn.metrics import mean_absolute_error, mean_squared_error

# BEGIN CORE
def temporal_cv(data, X, y, make_models, min_train_days=240, test_days=60):
    """Returns one row per (fold, model) with MAE / RMSE / WAPE and calendar info of the test window."""
    dates = np.sort(data["date"].unique())
    n_folds = (len(dates) - min_train_days) // test_days
    keys = ["route_id", "day_of_week", "hour"]
    rows = []
    for k in range(n_folds):
        start = min_train_days + k * test_days
        d0, d1 = dates[start], dates[start + test_days - 1]
        tr = (data["date"] < d0).values
        te = ((data["date"] >= d0) & (data["date"] <= d1)).values
        assert data.loc[tr, "date"].max() < data.loc[te, "date"].min()          # leakage guard
        yt = y[te].to_numpy(float)
        test_days_df = data.loc[te].drop_duplicates("date")
        info = {"fold": k + 1, "test_start": str(pd.Timestamp(d0).date()), "test_end": str(pd.Timestamp(d1).date()),
                "ramadan_days": int(test_days_df["is_ramadan"].sum()), "holiday_days": int(test_days_df["is_holiday"].sum())}

        hist = data[tr].groupby(keys)["passengers"].mean().rename("pred").reset_index()
        preds = {
            "Baseline: historical mean": data.loc[te, keys].merge(hist, on=keys, how="left")["pred"].to_numpy(float),
            "Baseline: seasonal naive": data.loc[te, "lag_168h"].to_numpy(float),
        }
        for name, mdl in make_models().items():
            mdl.fit(X[tr], y[tr])
            preds[name] = mdl.predict(X[te])
        for name, p in preds.items():
            rows.append({**info, "model": name,
                         "MAE": mean_absolute_error(yt, p),
                         "RMSE": float(np.sqrt(mean_squared_error(yt, p))),
                         "WAPE_%": float(np.abs(yt - p).sum() / yt.sum() * 100)})
    return pd.DataFrame(rows)


def summarize_cv(cv, baseline="Baseline: historical mean"):
    """Mean/std over folds, mean improvement vs baseline, and in how many folds each model beats it."""
    base = cv[cv["model"] == baseline].set_index("fold")["MAE"]
    out = []
    for name, g in cv.groupby("model"):
        g = g.set_index("fold")
        gain = (1 - g["MAE"] / base) * 100
        out.append({"model": name, "MAE_mean": g["MAE"].mean(), "MAE_std": g["MAE"].std(),
                    "WAPE_%_mean": g["WAPE_%"].mean(), "gain_vs_baseline_%": gain.mean(),
                    "folds_beating_baseline": f"{int((g['MAE'] < base).sum())}/{len(g)}" if name != baseline else "-"})
    return pd.DataFrame(out).sort_values("MAE_mean").round(2).reset_index(drop=True)
# END CORE


def main():
    from src.features import ROOT, chronological_split, clean, load_data, make_features
    from src.train import candidate_models
    data, X, y, _ = make_features(clean(load_data()))
    cv = temporal_cv(data, X, y, candidate_models)
    summary = summarize_cv(cv)
    out = ROOT / "results"
    out.mkdir(exist_ok=True)
    cv.round(3).to_csv(out / "cv_folds.csv", index=False)
    summary.to_csv(out / "cv_summary.csv", index=False)
    print(cv[cv["model"].isin(["Baseline: historical mean", "HistGradientBoosting"])]
          .pivot(index=["fold", "test_start", "test_end", "ramadan_days", "holiday_days"], columns="model", values="MAE").round(0))
    print("\n", summary.to_string(index=False))


if __name__ == "__main__":
    main()
