"""Train the schedule-derived operational pressure classifier without replacing the legacy model."""
import json

import joblib
import pandas as pd
from sklearn.metrics import accuracy_score, classification_report
from sklearn.tree import DecisionTreeClassifier

from src.operational_pressure import (
    DATASET_FILE,
    FEATURE_COLUMNS,
    MODEL_PATH,
    build_training_data,
)


def main():
    data, metadata = build_training_data()
    unique_dates = sorted(data["date"].unique())
    split_index = int(len(unique_dates) * 0.8)
    train_dates = set(unique_dates[:split_index])
    train_mask = data["date"].isin(train_dates)
    test_mask = ~train_mask

    model = DecisionTreeClassifier(min_samples_leaf=1)
    model.fit(data.loc[train_mask, FEATURE_COLUMNS], data.loc[train_mask, "operational_pressure"])
    predictions = model.predict(data.loc[test_mask, FEATURE_COLUMNS])
    metrics = {
        "accuracy": float(accuracy_score(data.loc[test_mask, "operational_pressure"], predictions)),
        "classification_report": classification_report(
            data.loc[test_mask, "operational_pressure"],
            predictions,
            labels=["low", "medium", "high"],
            output_dict=True,
            zero_division=0,
        ),
        "train_dates": [str(unique_dates[0]), str(unique_dates[split_index - 1])],
        "test_dates": [str(unique_dates[split_index]), str(unique_dates[-1])],
        "target_definition": (
            "Schedule-derived proxy: per-station departure-count band "
            "(50th/85th percentiles), +1 for transfer, +1 for peak, -1 for holiday; "
            "zero scheduled departures always maps to low."
        ),
        "target_is_measured_passenger_crowding": False,
    }
    artifact = {
        **metadata,
        "model": model,
        "feature_columns": FEATURE_COLUMNS,
        "metrics": metrics,
        "dataset_path": str(DATASET_FILE),
        "data_source": "Cairo Metro GTFS v1.1.1 scheduled frequency tables and stop catalog",
        "target": "operational_pressure",
    }
    MODEL_PATH.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(artifact, MODEL_PATH, compress=3)
    metrics_path = MODEL_PATH.parent.parent / "results" / "operational_pressure_metrics.json"
    metrics_path.parent.mkdir(parents=True, exist_ok=True)
    with metrics_path.open("w", encoding="utf-8") as file:
        json.dump(metrics, file, indent=2, ensure_ascii=False)
    print("Training rows:", len(data))
    print("Stations:", data["station_id"].nunique())
    print("Holdout accuracy:", round(metrics["accuracy"], 4))
    print("Saved model:", MODEL_PATH)
    return artifact


if __name__ == "__main__":
    main()
