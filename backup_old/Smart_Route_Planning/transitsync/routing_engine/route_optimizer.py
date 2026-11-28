"""Multi-criteria route optimization, ranking, and trade-off explanation."""

from __future__ import annotations

from typing import Any, Dict, List, Tuple

from transitsync.utils.time_utils import format_duration

SUPPORTED_PREFERENCES = {
    "fastest",
    "least_transfers",
    "fewest_transfers",
    "least_walking",
    "balanced",
}


class RouteOptimizer:
    """
    Scores, ranks, and explains alternative public transit journeys according to
    configurable optimization preferences.
    """

    def normalize_preference(self, preference: str) -> str:
        pref = (preference or "fastest").strip().lower()
        if pref == "fewest_transfers":
            return "least_transfers"
        if pref not in SUPPORTED_PREFERENCES:
            raise ValueError(
                f"Unsupported optimization preference '{preference}'. "
                f"Choose from: {sorted(SUPPORTED_PREFERENCES)}"
            )
        return pref

    def score(self, journey: Dict[str, Any], preference: str = "fastest") -> Tuple[float, int, float, int]:
        """
        Compute a sortable cost tuple for ``journey`` under ``preference``.
        Lower scores are better.
        """
        pref = self.normalize_preference(preference)
        m = journey["metrics"]
        total_sec = float(m["total_duration_sec"])
        transfers = int(m["num_transfers"])
        walk_sec = float(m["walking_sec"])
        wait_sec = float(m["waiting_time_sec"])

        if pref == "fastest":
            return (total_sec, transfers, walk_sec, int(wait_sec))
        if pref == "least_transfers":
            return (total_sec + transfers * 1800.0, transfers, total_sec, int(walk_sec))
        if pref == "least_walking":
            return (total_sec + walk_sec * 8.0, transfers, total_sec, int(wait_sec))
        # balanced
        balanced_cost = total_sec + transfers * 300.0 + walk_sec * 1.5 + wait_sec * 0.25
        return (balanced_cost, transfers, walk_sec, int(total_sec))

    def rank_and_annotate(
        self,
        journeys: List[Dict[str, Any]],
        preference: str = "fastest",
    ) -> List[Dict[str, Any]]:
        """Sort journeys by ``preference`` and attach ranking & comparison explanations."""
        if not journeys:
            return []

        pref = self.normalize_preference(preference)
        ranked = sorted(journeys, key=lambda j: self.score(j, pref))

        best = ranked[0]
        best_m = best["metrics"]
        fastest_overall = min(ranked, key=lambda j: j["metrics"]["total_duration_sec"])
        fastest_sec = fastest_overall["metrics"]["total_duration_sec"]

        for idx, journey in enumerate(ranked):
            m = journey["metrics"]
            routes_seq = " -> ".join(
                leg["route_short_name"] for leg in journey["legs"] if leg["type"] == "transit"
            )
            transfer_desc = (
                "direct (0 transfers)"
                if m["num_transfers"] == 0
                else f"{m['num_transfers']} transfer(s) via {', '.join(m['transfer_stations'])}"
            )
            summary = (
                f"Total {format_duration(m['total_duration_sec'])} "
                f"({transfer_desc}, wait {format_duration(m['waiting_time_sec'])}, "
                f"ride {format_duration(m['in_vehicle_sec'])}"
                + (
                    f", walk {format_duration(m['walking_sec'])}"
                    if m["walking_sec"] > 0
                    else ""
                )
                + (f", lines: {routes_seq}" if routes_seq else "")
                + ")."
            )

            if idx == 0:
                journey["rank"] = 1
                journey["explanation"] = f"Recommended ({pref}): {summary}"
            else:
                diffs: List[str] = []
                dur_diff = m["total_duration_sec"] - best_m["total_duration_sec"]
                if dur_diff > 0:
                    diffs.append(f"+{format_duration(dur_diff)} total time vs top option")
                elif dur_diff < 0:
                    diffs.append(f"-{format_duration(-dur_diff)} shorter total time")

                xfer_diff = m["num_transfers"] - best_m["num_transfers"]
                if xfer_diff < 0:
                    diffs.append(f"{-xfer_diff} fewer transfer(s)")
                elif xfer_diff > 0:
                    diffs.append(f"{xfer_diff} more transfer(s)")

                wait_diff = m["initial_waiting_sec"] - best_m["initial_waiting_sec"]
                if wait_diff <= -60:
                    diffs.append(f"{format_duration(-wait_diff)} shorter initial wait")

                if journey["departure_time"] != best["departure_time"]:
                    diffs.append(f"departs at {journey['departure_time']}")

                if m["total_duration_sec"] == fastest_sec and idx > 0:
                    diffs.append("fastest overall arrival")

                diff_text = "; ".join(diffs) if diffs else "alternative schedule option"
                journey["rank"] = idx + 1
                journey["explanation"] = f"Alternative ({diff_text}): {summary}"

        return ranked
