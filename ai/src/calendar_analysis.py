"""Calendar effects: day of week, holidays and Ramadan (passengers by route and time).

Run from project root:  python -m src.calendar_analysis
NOTE: the data is SYNTHETIC. The effects found here mostly reflect the assumptions written in
src/generate_dataset.py (they are NOT discoveries about real Cairo Metro riders).
"""
import numpy as np
import pandas as pd

# BEGIN CORE
DAY_NAMES = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]     # Python weekday(): Mon=0 ... Sun=6


def calendar_effects(df):
    """Returns dict of tables: by_day_of_week, day_type_index, days_counted, hourly_share."""
    daily = (df.groupby(["route_id", "date"], as_index=False)
               .agg(total=("passengers", "sum"), dow=("day_of_week", "first"),
                    hol=("is_holiday", "first"), ram=("is_ramadan", "first")))
    weekend = daily["dow"].isin([4, 5])                           # Fri, Sat

    by_dow = daily.groupby(["route_id", "dow"])["total"].mean().unstack(0).round(0)
    by_dow.index = [DAY_NAMES[i] for i in by_dow.index]

    groups = {
        "Normal workday (Sun-Thu)": (~weekend) & (daily.hol == 0) & (daily.ram == 0),
        "Friday": (daily.dow == 4) & (daily.hol == 0) & (daily.ram == 0),
        "Saturday": (daily.dow == 5) & (daily.hol == 0) & (daily.ram == 0),
        "Holiday on a workday": (~weekend) & (daily.hol == 1) & (daily.ram == 0),
        "Ramadan workday": (~weekend) & (daily.hol == 0) & (daily.ram == 1),
    }
    means = pd.DataFrame({name: daily[m].groupby("route_id")["total"].mean() for name, m in groups.items()})
    index = means.div(means["Normal workday (Sun-Thu)"], axis=0).mul(100).round(1)
    counts = pd.Series({name: int(daily[m & (daily.route_id == daily.route_id.iloc[0])].shape[0])
                        for name, m in groups.items()}, name="days_counted")

    # share of the day's passengers in each hour: normal workday vs Ramadan workday
    d = df.merge(daily[["route_id", "date", "total"]], on=["route_id", "date"])
    d["share"] = d["passengers"] / d["total"] * 100
    keep = (~d["day_of_week"].isin([4, 5])) & (d["is_holiday"] == 0)
    share = pd.concat({
        "normal": d[keep & (d.is_ramadan == 0)].groupby(["route_id", "hour"])["share"].mean(),
        "ramadan": d[keep & (d.is_ramadan == 1)].groupby(["route_id", "hour"])["share"].mean(),
    }, axis=1).round(2)
    return {"by_day_of_week": by_dow, "day_type_index": index, "days_counted": counts, "hourly_share": share}
# END CORE


def main():
    from src.features import ROOT, clean, load_data
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    res = calendar_effects(clean(load_data()))
    out = ROOT / "results"
    out.mkdir(exist_ok=True)
    res["by_day_of_week"].to_csv(out / "avg_daily_by_day_of_week.csv")
    res["day_type_index"].to_csv(out / "day_type_index.csv")
    for k in ("by_day_of_week", "day_type_index", "days_counted"):
        print(f"\n{k}:\n{res[k]}")

    fig, ax = plt.subplots(1, 3, figsize=(18, 5))
    res["by_day_of_week"].plot.bar(ax=ax[0]); ax[0].set_title("Average daily passengers by day of week")
    res["day_type_index"].T.plot.bar(ax=ax[1]); ax[1].set_title("Day type vs normal workday (=100)")
    s = res["hourly_share"].xs("M1", level="route_id")
    s.plot(ax=ax[2], marker="o"); ax[2].set_title("M1: share of daily passengers per hour")
    plt.suptitle("Calendar effects (SYNTHETIC data - reflects generator assumptions)")
    plt.tight_layout(); plt.savefig(out / "calendar_effects.png", dpi=120)


if __name__ == "__main__":
    main()
