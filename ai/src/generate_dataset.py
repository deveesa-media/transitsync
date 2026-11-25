"""
TransitSync - Stage 1: Synthetic hourly demand dataset (Cairo Metro, 3 lines)

IMPORTANT: this data is SYNTHETIC. It is NOT a real measurement.
- Daily totals per line are calibrated on published aggregate figures.
- Hourly shapes, weekday effects, holiday/Ramadan effects and noise are
  ASSUMPTIONS made by the authors (see ASSUMPTIONS in the metadata file).

Run (from project root):  python src/generate_dataset.py
Needs: numpy, pandas
"""
import json
from pathlib import Path
from datetime import date, timedelta
import numpy as np
import pandas as pd

SEED = 42
OUT_DIR = Path(__file__).resolve().parent.parent / "data"
OUT_DIR.mkdir(exist_ok=True)
START, END = date(2024, 1, 1), date(2025, 12, 31)
HOURS = list(range(5, 24))                 # service hours 05:00-23:59

# ---- Calibration (published aggregates) -----------------------------------
# Annual ridership 2023 = 1,460 million  ->  ~4.0 million/day
TOTAL_DAILY = 1_460_000_000 / 365
# Relative size of the lines (old published daily figures, used only as SHARES)
LINE_SOURCE = {"M1": 1_300_000, "M2": 895_000, "M3": 620_000}
NAMES = {"M1": "Metro Line 1", "M2": "Metro Line 2", "M3": "Metro Line 3"}
_tot = sum(LINE_SOURCE.values())
TARGET_DAILY = {r: TOTAL_DAILY * v / _tot for r, v in LINE_SOURCE.items()}

# ---- Calendar (dates approximate; verify against official announcements) ---
FIXED = [(1, 7), (1, 25), (4, 25), (5, 1), (6, 30), (7, 23), (10, 6)]
MOVABLE = [
    date(2024, 4, 10), date(2024, 4, 11), date(2024, 4, 12),                    # Eid al-Fitr
    date(2024, 6, 16), date(2024, 6, 17), date(2024, 6, 18), date(2024, 6, 19), # Eid al-Adha
    date(2024, 7, 7), date(2024, 9, 15), date(2024, 5, 6),                      # Hijri NY, Mawlid, Sham el-Nessim
    date(2025, 3, 30), date(2025, 3, 31), date(2025, 4, 1),
    date(2025, 6, 6), date(2025, 6, 7), date(2025, 6, 8), date(2025, 6, 9),
    date(2025, 6, 26), date(2025, 9, 4), date(2025, 4, 21),
]
RAMADAN = [(date(2024, 3, 11), date(2024, 4, 9)), (date(2025, 3, 1), date(2025, 3, 29))]
HOLIDAYS = {date(y, m, d) for y in (2024, 2025) for m, d in FIXED} | set(MOVABLE)

# ---- Assumed behaviour -----------------------------------------------------
DOW_FACTOR = {0: 1.02, 1: 1.03, 2: 1.03, 3: 1.04, 4: 0.62, 5: 0.85, 6: 1.01}  # Mon=0, Fri=4
HOLIDAY_FACTOR, RAMADAN_FACTOR, GROWTH_PER_YEAR = 0.70, 0.88, 0.03

# Hourly shape = mix of Gaussians (center hour, sigma, weight)
WORKDAY = {
    "M1": [(7.7, 1.1, .30), (16.0, 1.7, .36), (13.0, 4.5, .34)],
    "M2": [(7.7, 1.1, .28), (16.5, 1.8, .42), (13.0, 4.5, .30)],
    "M3": [(7.4, 1.0, .38), (16.0, 1.6, .36), (13.0, 4.5, .26)],   # commuter-heavy
}
FRIDAY = [(13.5, 2.5, .45), (18.5, 2.5, .45), (10.0, 2.0, .10)]
RAMADAN_WORKDAY = [(8.5, 1.3, .22), (15.2, 1.3, .38), (21.5, 1.6, .25), (12.0, 3.0, .15)]


def shape(components):
    mid = np.array(HOURS) + 0.5
    w = sum(wt * np.exp(-0.5 * ((mid - c) / s) ** 2) / s for c, s, wt in components)
    return w / w.sum()


def profile(route, d):
    is_hol = d in HOLIDAYS
    in_ram = any(a <= d <= b for a, b in RAMADAN)
    dow = d.weekday()
    if in_ram and dow != 4 and not is_hol:
        return shape(RAMADAN_WORKDAY)
    if dow == 4 or is_hol:
        return shape(FRIDAY)
    if dow == 5:                                   # Saturday: blend
        return 0.5 * shape(WORKDAY[route]) + 0.5 * shape(FRIDAY)
    return shape(WORKDAY[route])


def ar1(rng, n, phi, sigma):
    x = np.zeros(n)
    for i in range(1, n):
        x[i] = phi * x[i - 1] + rng.normal(0, sigma)
    return x


def main():
    rng = np.random.default_rng(SEED)
    days = [START + timedelta(days=i) for i in range((END - START).days + 1)]
    n = len(days)
    city_shock = ar1(rng, n, 0.6, 0.03)            # shared by all lines
    rows = []
    for r in LINE_SOURCE:
        line_shock = ar1(rng, n, 0.6, 0.04)
        D = np.array([
            DOW_FACTOR[d.weekday()]
            * (HOLIDAY_FACTOR if d in HOLIDAYS else 1.0)
            * (RAMADAN_FACTOR if any(a <= d <= b for a, b in RAMADAN) else 1.0)
            * (1 + GROWTH_PER_YEAR * ((d - START).days / 365 - 1))
            * np.exp(city_shock[i] + line_shock[i])
            for i, d in enumerate(days)
        ])
        daily_total = TARGET_DAILY[r] * D / D.mean()   # mean daily == calibration target
        for i, d in enumerate(days):
            h_noise = ar1(rng, len(HOURS), 0.5, 0.05) + rng.normal(0, 0.06, len(HOURS))
            vals = daily_total[i] * profile(r, d) * np.exp(h_noise)
            for h, v in zip(HOURS, vals):
                rows.append((pd.Timestamp(d) + pd.Timedelta(hours=h), r, NAMES[r], d, h,
                             d.weekday(), int(d.weekday() in (4, 5)), int(d in HOLIDAYS),
                             int(any(a <= d <= b for a, b in RAMADAN)), max(0, int(round(v)))))
    df = pd.DataFrame(rows, columns=["timestamp", "route_id", "route_name", "date", "hour",
                                     "day_of_week", "is_weekend", "is_holiday", "is_ramadan",
                                     "passengers"])
    df["data_source"] = "synthetic"
    df.to_csv(OUT_DIR / "transitsync_synthetic_v1.csv", index=False)

    meta = {
        "data_type": "SYNTHETIC - not real measurements",
        "seed": SEED, "period": [str(START), str(END)], "service_hours": [HOURS[0], HOURS[-1]],
        "routes": NAMES, "target_mean_daily": {k: round(v) for k, v in TARGET_DAILY.items()},
        "calibration_sources": "Cairo Metro annual ridership 2023 (1,460M); relative line sizes from "
                               "published daily figures (L1 1.3M, L2 0.895M, L3 0.62M; different years).",
        "ASSUMPTIONS": ["Hourly peak shapes", "Day-of-week factors (Fri/Sat weekend)",
                        "Holiday factor 0.70, Ramadan factor 0.88, growth 3%/yr",
                        "AR(1) daily and hourly random shocks", "Holiday dates approximate",
                        "No weather or special events"],
    }
    with open(OUT_DIR / "transitsync_synthetic_v1_metadata.json", "w", encoding="utf-8") as f:
        json.dump(meta, f, ensure_ascii=False, indent=2)

    # ---- quick sanity report ----
    print("rows:", len(df), "| nulls:", int(df.isna().sum().sum()),
          "| duplicates:", int(df.duplicated(["timestamp", "route_id"]).sum()))
    daily = df.groupby(["route_id", "date"]).passengers.sum().groupby("route_id").mean()
    print("\nMean daily passengers (actual vs target):")
    for r in LINE_SOURCE:
        print(f"  {r}: {daily[r]:>12,.0f}  vs  {TARGET_DAILY[r]:>12,.0f}")
    wk = df[(df.is_weekend == 0) & (df.is_holiday == 0) & (df.is_ramadan == 0)]
    top = wk.groupby(["route_id", "hour"]).passengers.mean().groupby("route_id").idxmax()
    print("\nPeak hour on normal workdays:", {k: v[1] for k, v in top.items()})


if __name__ == "__main__":
    main()
