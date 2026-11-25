"""Turn predicted passengers into the 3 crowding levels shown in the TransitSync app.

IMPORTANT (scientific limits):
- We have NO vehicle-capacity or real occupancy data. The level is RELATIVE demand: where the
  predicted demand falls in the route's own historical (training-period) demand distribution.
- The percentiles (50, 85) are an assumption, not a measurement. Change CROWDING_PERCENTILES to tune.
- Only routes the model was trained on (currently Cairo Metro M1-M3, synthetic data) are covered.
"""
import numpy as np
import pandas as pd

from src.predict import load_model, predict_demand

LEVELS = ("plenty_of_room", "some_standing", "very_crowded")   # app labels are localised from these keys
CROWDING_PERCENTILES = (50, 85)


def compute_thresholds(train_data, percentiles=CROWDING_PERCENTILES):
    """Per-route demand thresholds from TRAINING rows only: {route_id: [t_low, t_high]}."""
    return {
        route: [float(np.percentile(g["passengers"], p)) for p in percentiles]
        for route, g in train_data.groupby("route_id")
    }


def crowding_level(route_id, predicted_passengers, thresholds):
    if route_id not in thresholds:
        raise ValueError(f"Route {route_id!r} is not covered by the demand model "
                         f"(covered: {sorted(thresholds)}). Crowding for other routes is not available.")
    low, high = thresholds[route_id]
    if predicted_passengers <= low:
        return LEVELS[0]
    if predicted_passengers <= high:
        return LEVELS[1]
    return LEVELS[2]


def predict_crowding(route_id, timestamp, history, artifact=None):
    """Dict ready to be returned by the API and shown in the app."""
    artifact = artifact or load_model()
    pred = predict_demand(route_id, timestamp, history, artifact)
    return {
        "route_id": route_id,
        "timestamp": str(pd.Timestamp(timestamp).floor("h")),
        "predicted_passengers": round(pred),
        "crowding_level": crowding_level(route_id, pred, artifact["crowding_thresholds"]),
        "estimated": True,                              # the app shows this as "estimated"
        "data_source": artifact["data_source"],         # "synthetic" until real data is used
    }
