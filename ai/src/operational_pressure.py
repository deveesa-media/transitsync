"""Build and serve a schedule-derived operational pressure indicator."""
from collections import defaultdict
from datetime import date
from pathlib import Path

import joblib
import numpy as np
import pandas as pd

AI_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = AI_ROOT.parent
SOURCE_ROOT = REPO_ROOT / "Smart_Route_Planning_New" / "data"
GTFS_ROOT = SOURCE_ROOT / "raw"
HOLIDAYS_FILE = AI_ROOT / "data" / "egypt_holidays.csv"
DATASET_FILE = AI_ROOT / "data" / "operational_pressure_training.csv"
STATION_CATALOG_FILE = AI_ROOT / "data" / "operational_pressure_stations.csv"
MODEL_PATH = AI_ROOT / "models" / "operational_pressure_model.pkl"
WEEKDAYS = ("monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday")
SERVICE_HOURS = tuple(range(5, 24))
FEATURE_COLUMNS = [
    "scheduled_trips_per_hour",
    "station_pressure_band",
    "is_transfer",
    "is_peak",
    "is_holiday",
]
PRESSURE_LEVELS = ("low", "medium", "high")
LARGE_CITIES = {
    "Alexandria",
    "Aswan",
    "Asyut",
    "Banha",
    "Beni Suef",
    "Cairo",
    "Damanhur",
    "Giza",
    "Ismailia",
    "Luxor",
    "Mansoura",
    "Minya",
    "New Administrative Capital",
    "New Cairo",
    "Qena",
    "Shibin El-Qanater",
    "Shubra El-Kheima",
    "Sohag",
    "Suez",
    "Tanta",
    "Zagazig",
    "6th of October City",
}
GTFS_GIZA_STATIONS = {
    "Bohooth",
    "Cairo University",
    "Dokki",
    "El-Mounib",
    "Faisal",
    "Giza",
    "Omm El-Misryeen",
    "Sakiat Mekki",
}
RAIL_CITIES = {
    "ENR_RAMSES": "Cairo",
    "ENR_SHUBRA": "Shubra El-Kheima",
    "ENR_BANHA": "Banha",
    "ENR_TANTA": "Tanta",
    "ENR_DAMANHUR": "Damanhur",
    "ENR_SIDI_GABER": "Alexandria",
    "ENR_ALEXANDRIA": "Alexandria",
    "ENR_BASHTIL": "Giza",
    "ENR_GIZA": "Giza",
    "ENR_BENI_SUEF": "Beni Suef",
    "ENR_MINYA": "Minya",
    "ENR_ASYUT": "Asyut",
    "ENR_SOHAG": "Sohag",
    "ENR_QENA": "Qena",
    "ENR_LUXOR": "Luxor",
    "ENR_ASWAN": "Aswan",
    "ENR_MANSOURA": "Mansoura",
    "ENR_ZAQAZIQ": "Zagazig",
    "ENR_ISMAILIA": "Ismailia",
    "ENR_ADLY_MANSOUR": "Cairo",
    "ENR_SUEZ": "Suez",
    "ENR_23_JULY": "Cairo",
    "ENR_SHIBIN_QANATER": "Shibin El-Qanater",
}


def _gtfs_seconds(value):
    hours, minutes, seconds = (int(part) for part in str(value).split(":"))
    return hours * 3600 + minutes * 60 + seconds


def _date(value):
    return pd.Timestamp(value).date()


def _load_holidays(path=HOLIDAYS_FILE):
    holidays = pd.read_csv(path, parse_dates=["date"])
    required = {"date", "holiday_name", "source_url", "needs_verification"}
    if not required.issubset(holidays.columns):
        raise ValueError(f"{path} must contain {sorted(required)}")
    if holidays["date"].duplicated().any():
        raise ValueError(f"{path} contains duplicate dates.")
    if not holidays["source_url"].str.startswith("https://sis.gov.eg/").all():
        raise ValueError(f"{path} must cite the official Egyptian State Information Service.")
    if not holidays["needs_verification"].isin([True, False]).all():
        raise ValueError(f"{path} needs_verification values must be true or false.")
    return holidays


def _read_station_catalog():
    gtfs_stops = pd.read_csv(GTFS_ROOT / "stops.txt")
    transfer_ids = _load_transfer_ids()
    metro = pd.DataFrame({
        "station_id": gtfs_stops["stop_id"].astype(str),
        "station_name": gtfs_stops["stop_name"].astype(str),
        "mode": "metro",
        "schedule_usable": True,
        "source_file": "raw/stops.txt",
        "stop_lat": gtfs_stops["stop_lat"].astype(float),
        "stop_lon": gtfs_stops["stop_lon"].astype(float),
        "route_id": "",
        "stop_sequence": np.nan,
        "operational_status": "operational",
        "station_type": "station",
    })
    metro[["governorate", "city"]] = metro["station_name"].map(
        lambda name: (
            ("Qalyubia", "Shubra El-Kheima")
            if name == "Shubra El-Kheima"
            else ("Giza", "Giza")
            if name in GTFS_GIZA_STATIONS
            else ("Cairo", "Cairo")
        )
    ).apply(pd.Series)
    metro["geography_source"] = "GTFS stop name and location"
    metro["geography_needs_verification"] = True

    frames = [metro]
    source_specs = [
        ("rail", "rail/stations.csv", "stop_id", "stop_name"),
        ("monorail", "monorail/stations.csv", "stop_id", "stop_name"),
        ("brt", "brt/stations.csv", "stop_id", "stop_name"),
    ]
    for mode, relative_path, id_column, name_column in source_specs:
        source = pd.read_csv(SOURCE_ROOT / relative_path)
        entries = pd.DataFrame({
            "station_id": source[id_column].astype(str),
            "station_name": source[name_column].astype(str),
            "mode": mode,
            "schedule_usable": False,
            "source_file": relative_path,
            "stop_lat": source["stop_lat"].astype(float),
            "stop_lon": source["stop_lon"].astype(float),
            "route_id": source["route_id"].astype(str)
            if "route_id" in source
            else "",
            "stop_sequence": pd.to_numeric(source["stop_sequence"], errors="coerce")
            if "stop_sequence" in source
            else np.nan,
            "operational_status": source["operational_status"].astype(str)
            if "operational_status" in source
            else "operational",
            "station_type": source["station_type"].astype(str)
            if "station_type" in source
            else "station",
        })
        if mode == "rail":
            entries["governorate"] = source["governorate"].astype(str)
            entries["city"] = source[id_column].map(RAIL_CITIES)
            entries["geography_source"] = "rail/stations.csv governorate; station locality"
            entries["geography_needs_verification"] = True
        elif mode == "brt":
            qalyubia_ids = {
                "BRT_ALEX_AG",
                "BRT_SHARQAWIYA",
                "BRT_SHOUBRA_BENHA",
                "BRT_BAHTIM",
                "BRT_MOSTOROD",
                "BRT_KHOSOS",
            }
            giza_ids = {
                "BRT_BAHR_EL_AZAM",
                "BRT_OMRANEYA",
                "BRT_TALBEYA",
                "BRT_MARIOUTEYA",
                "BRT_MANSOURIYA",
                "BRT_SUN_CAPITAL",
            }
            entries["governorate"] = source[id_column].map(
                lambda station_id: (
                    "Qalyubia" if station_id in qalyubia_ids
                    else "Giza" if station_id in giza_ids
                    else "Cairo"
                )
            )
            entries["city"] = entries["governorate"].map(
                {
                    "Qalyubia": "Shubra El-Kheima",
                    "Giza": "Giza",
                    "Cairo": "Cairo",
                }
            )
            entries["geography_source"] = "BRT coordinates and Ring Road sequence estimate"
            entries["geography_needs_verification"] = True
        else:
            entries["governorate"] = source[id_column].map(
                lambda station_id: (
                    "Cairo" if station_id.startswith("MONO_E_")
                    else "Giza"
                )
            )
            entries["city"] = source[id_column].map(
                lambda station_id: (
                    "Cairo" if station_id in {f"MONO_E_{i:02d}" for i in range(1, 8)}
                    else "New Cairo" if station_id in {f"MONO_E_{i:02d}" for i in range(8, 15)}
                    else "New Administrative Capital" if station_id.startswith("MONO_E_")
                    else "Giza" if station_id in {f"MONO_W_{i:02d}" for i in range(1, 6)}
                    else "6th of October City"
                )
            )
            entries["geography_source"] = "monorail coordinates and route sequence estimate"
            entries["geography_needs_verification"] = True
        frames.append(entries)

    catalog = pd.concat(frames, ignore_index=True, sort=False)
    catalog["station_type"] = catalog["station_type"].fillna("station")
    catalog["governorate"] = catalog["governorate"].fillna("")
    catalog["city"] = catalog["city"].fillna("")
    catalog["is_transfer"] = catalog["station_id"].isin(transfer_ids)
    catalog["route_endpoint"] = False
    for _, route_stations in catalog[catalog["route_id"] != ""].groupby("route_id"):
        sequences = pd.to_numeric(
            route_stations.get("stop_sequence"), errors="coerce"
        )
        if sequences.notna().any():
            endpoints = sequences.isin([sequences.min(), sequences.max()])
            catalog.loc[route_stations.index[endpoints], "route_endpoint"] = True
    catalog["is_major"] = (
        catalog["station_type"].str.lower().isin({"hub", "terminal", "intercity"})
        | catalog["is_transfer"]
        | catalog["route_endpoint"]
    )
    catalog["is_large_city"] = catalog["city"].isin(LARGE_CITIES)
    catalog["data_source"] = np.where(
        catalog["schedule_usable"], "gtfs_real", "rule_estimated"
    )

    if catalog["station_id"].duplicated().any():
        duplicate_ids = sorted(catalog.loc[catalog["station_id"].duplicated(), "station_id"].unique())
        raise ValueError(f"Station IDs must be unique across source files: {duplicate_ids}")
    STATION_CATALOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    catalog.to_csv(STATION_CATALOG_FILE, index=False)
    return catalog


def _load_transfer_ids():
    transfers = pd.read_csv(SOURCE_ROOT / "interchanges" / "transfers.csv")
    return set(transfers["from_stop_id"].astype(str)) | set(transfers["to_stop_id"].astype(str))


def _build_service_patterns():
    trips = pd.read_csv(GTFS_ROOT / "trips.txt")
    stop_times = pd.read_csv(GTFS_ROOT / "stop_times.txt")
    frequencies = pd.read_csv(GTFS_ROOT / "frequencies.txt")
    patterns = defaultdict(lambda: defaultdict(lambda: defaultdict(int)))

    trips_by_id = trips.set_index("trip_id")["service_id"].to_dict()
    stops_by_trip = {
        trip_id: group.sort_values("stop_sequence")
        for trip_id, group in stop_times.groupby("trip_id", sort=False)
    }

    for frequency in frequencies.itertuples(index=False):
        service_id = trips_by_id[frequency.trip_id]
        trip_stops = stops_by_trip[frequency.trip_id]
        first_departure = _gtfs_seconds(trip_stops.iloc[0]["departure_time"])
        start = _gtfs_seconds(frequency.start_time)
        end = _gtfs_seconds(frequency.end_time)
        headway = int(frequency.headway_secs)
        if headway <= 0 or end <= start:
            raise ValueError(f"Invalid GTFS frequency row for {frequency.trip_id}.")

        for stop in trip_stops.itertuples(index=False):
            offset = _gtfs_seconds(stop.departure_time) - first_departure
            for departure in range(start + offset, end + offset, headway):
                hour = departure // 3600
                if hour in SERVICE_HOURS:
                    patterns[service_id][str(stop.stop_id)][hour] += 1

    calendar = pd.read_csv(GTFS_ROOT / "calendar.txt", dtype={"start_date": str, "end_date": str})
    calendar["start_date"] = pd.to_datetime(calendar["start_date"], format="%Y%m%d")
    calendar["end_date"] = pd.to_datetime(calendar["end_date"], format="%Y%m%d")
    feed_start = pd.to_datetime(pd.read_csv(GTFS_ROOT / "feed_info.txt")["feed_start_date"].iloc[0], format="%Y%m%d")
    feed_end = pd.to_datetime(pd.read_csv(GTFS_ROOT / "feed_info.txt")["feed_end_date"].iloc[0], format="%Y%m%d")

    service_calendar = []
    for row in calendar.itertuples(index=False):
        service_calendar.append({
            "service_id": row.service_id,
            "start_date": max(row.start_date, feed_start).date().isoformat(),
            "end_date": min(row.end_date, feed_end).date().isoformat(),
            "weekdays": [int(getattr(row, weekday)) for weekday in WEEKDAYS],
        })
    if not service_calendar or feed_start > feed_end:
        raise ValueError("The GTFS service calendar has no dates within feed validity.")

    return patterns, service_calendar, feed_start.date(), feed_end.date()


def _active_service_ids(day, service_calendar):
    weekday = day.weekday()
    return [
        entry["service_id"]
        for entry in service_calendar
        if entry["start_date"] <= day.isoformat() <= entry["end_date"]
        and entry["weekdays"][weekday]
    ]


def build_training_data(output_path=DATASET_FILE):
    """Create one station-hour row from the published metro frequency calendar."""
    catalog = _read_station_catalog()
    metro_catalog = catalog[catalog["mode"] == "metro"].copy()
    station_ids = metro_catalog["station_id"].tolist()
    transfer_ids = _load_transfer_ids()
    holidays = _load_holidays()
    holiday_dates = set(holidays["date"].dt.date)
    patterns, service_calendar, feed_start, feed_end = _build_service_patterns()

    dated_counts = defaultdict(int)
    days = pd.date_range(feed_start, feed_end, freq="D")
    for timestamp in days:
        service_date = timestamp.date()
        active = _active_service_ids(service_date, service_calendar)
        if len(active) != 1:
            raise ValueError(
                f"Expected exactly one GTFS service for {service_date}, found {len(active)}."
            )
        service_id = active[0]
        for station_id, hourly_counts in patterns[service_id].items():
            for hour, count in hourly_counts.items():
                dated_counts[(service_date, station_id, hour)] += count

    grid = pd.MultiIndex.from_product(
        [days.date, station_ids, SERVICE_HOURS],
        names=["date", "station_id", "hour"],
    ).to_frame(index=False)
    counts = pd.DataFrame(
        [(day, station_id, hour, count)
         for (day, station_id, hour), count in dated_counts.items()],
        columns=["date", "station_id", "hour", "scheduled_trips_per_hour"],
    )
    data = grid.merge(counts, on=["date", "station_id", "hour"], how="left")
    data["scheduled_trips_per_hour"] = data["scheduled_trips_per_hour"].fillna(0).astype(int)
    data["day_of_week"] = pd.to_datetime(data["date"]).dt.day_of_week
    data["is_holiday"] = data["date"].isin(holiday_dates).astype(int)
    data["is_transfer"] = data["station_id"].isin(transfer_ids).astype(int)

    quantiles = data.groupby("station_id")["scheduled_trips_per_hour"].quantile([0.50, 0.75, 0.85]).unstack()
    thresholds = {
        station_id: {
            "p50": float(row[0.50]),
            "p75": float(row[0.75]),
            "p85": float(row[0.85]),
        }
        for station_id, row in quantiles.iterrows()
    }
    data["station_pressure_band"] = data.apply(
        lambda row: (
            0 if row["scheduled_trips_per_hour"] <= thresholds[row["station_id"]]["p50"]
            else 1 if row["scheduled_trips_per_hour"] <= thresholds[row["station_id"]]["p85"]
            else 2
        ),
        axis=1,
    )
    data["is_peak"] = data.apply(
        lambda row: int(
            row["scheduled_trips_per_hour"] > 0
            and row["scheduled_trips_per_hour"] >= thresholds[row["station_id"]]["p75"]
        ),
        axis=1,
    )
    score = (
        data["station_pressure_band"]
        + data["is_transfer"]
        + data["is_peak"]
        - data["is_holiday"]
    )
    score = score.where(data["scheduled_trips_per_hour"] > 0, 0)
    data["operational_pressure"] = np.select(
        [score <= 0, score == 1],
        ["low", "medium"],
        default="high",
    )
    data = data.merge(metro_catalog[["station_id", "station_name"]], on="station_id", how="left")
    data = data.sort_values(["date", "station_id", "hour"]).reset_index(drop=True)
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    data.to_csv(output_path, index=False)
    return data, {
        "station_catalog": catalog.to_dict(orient="records"),
        "station_thresholds": thresholds,
        "service_patterns": {
            service_id: {
                station_id: {int(hour): int(count) for hour, count in hourly.items()}
                for station_id, hourly in stations.items()
            }
            for service_id, stations in patterns.items()
        },
        "service_calendar": service_calendar,
        "service_start_date": feed_start.isoformat(),
        "service_end_date": feed_end.isoformat(),
        "transfer_station_ids": sorted(transfer_ids),
        "candidate_holiday_dates": sorted(day.isoformat() for day in holiday_dates),
    }


def load_operational_model(path=MODEL_PATH):
    path = Path(path)
    if not path.exists():
        raise FileNotFoundError(f"{path} not found. Run: python -m src.train_operational_pressure")
    return joblib.load(path)


def predict_operational_pressure(station_id, day, hour, day_of_week, is_holiday, artifact):
    requested_day = _date(day)
    if isinstance(hour, bool) or not isinstance(hour, (int, np.integer)) or hour not in SERVICE_HOURS:
        raise ValueError("hour must be an integer from 5 through 23.")
    if isinstance(day_of_week, bool) or int(day_of_week) != requested_day.weekday():
        raise ValueError("day_of_week must use Monday=0 through Sunday=6 and match date.")
    if bool(is_holiday) != (requested_day.isoformat() in artifact["candidate_holiday_dates"]):
        raise ValueError("is_holiday must match the holiday candidate calendar.")
    station_id = str(station_id).strip()
    thresholds = artifact["station_thresholds"]
    station_catalog = {
        entry["station_id"]: entry for entry in artifact["station_catalog"]
    }
    station = station_catalog.get(station_id)
    if station is None:
        raise ValueError(f"Unknown station {station_id!r}; it is not in the station catalog.")

    if station_id in thresholds:
        start = date.fromisoformat(artifact["service_start_date"])
        end = date.fromisoformat(artifact["service_end_date"])
        if not start <= requested_day <= end:
            raise ValueError(
                f"GTFS dates must be between {start} and {end}, the feed validity period."
            )
        service_ids = _active_service_ids(requested_day, artifact["service_calendar"])
        if len(service_ids) != 1:
            raise ValueError(f"No unique GTFS service is available for {requested_day}.")
        trips = int(
            artifact["service_patterns"]
            .get(service_ids[0], {})
            .get(station_id, {})
            .get(int(hour), 0)
        )
        station_thresholds = thresholds[station_id]
        band = (
            0 if trips <= station_thresholds["p50"]
            else 1 if trips <= station_thresholds["p85"]
            else 2
        )
        is_peak = int(trips > 0 and trips >= station_thresholds["p75"])
        is_transfer = int(station_id in artifact["transfer_station_ids"])
        features = pd.DataFrame([{
            "scheduled_trips_per_hour": trips,
            "station_pressure_band": band,
            "is_transfer": is_transfer,
            "is_peak": is_peak,
            "is_holiday": int(is_holiday),
        }], columns=FEATURE_COLUMNS)
        model = artifact["model"]
        pressure = str(model.predict(features)[0])
        probabilities = model.predict_proba(features)[0]
        leaf = int(model.apply(features)[0])
        leaf_support = min(int(model.tree_.n_node_samples[leaf]), 25)
        confidence = (
            float(np.max(probabilities)) * leaf_support + 1
        ) / (leaf_support + len(PRESSURE_LEVELS))
        data_source = "gtfs_real"
    else:
        is_peak = int(7 <= hour <= 9 or 16 <= hour <= 19)
        score = (
            int(bool(station["is_major"]))
            + int(bool(station["is_large_city"]))
            + is_peak
            - int(is_holiday)
        )
        pressure = (
            "high" if score >= 2
            else "medium" if score == 1
            else "low"
        )
        trips = None
        confidence = 0.55
        data_source = "rule_estimated"

    return {
        "station_id": station_id,
        "date": requested_day.isoformat(),
        "hour": int(hour),
        "scheduled_trips_per_hour": trips,
        "operational_pressure": pressure,
        "confidence": round(confidence, 4),
        "data_source": data_source,
    }
