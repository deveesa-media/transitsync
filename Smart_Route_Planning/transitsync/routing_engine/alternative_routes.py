"""Alternative journey discovery, structural deduplication, and evaluation."""

from __future__ import annotations

from typing import Any, Dict, List, Optional, Set, Tuple, Union

from transitsync.routing_engine.journey_builder import JourneyBuilder
from transitsync.routing_engine.route_optimizer import RouteOptimizer
from transitsync.routing_engine.schedule_router import CSARouter, JourneyPlan


class JourneyEvaluator:
    """
    Finds, deduplicates, ranks, and formats multiple distinct journey alternatives.

    Combines earliest-arrival CSA with bottleneck-blocking (transfer stations and
    used routes) and next-departure waves to provide structurally diverse options.
    """

    def __init__(
        self,
        router: CSARouter,
        routes: Optional[Dict[str, dict]] = None,
        fare_lookup: Optional[Any] = None,
    ) -> None:
        self.router = router
        self.builder = JourneyBuilder(
            stops=router.stops,
            routes=routes,
            min_transfer_time_sec=router.MIN_TRANSFER_TIME,
        )
        self.optimizer = RouteOptimizer()
        self.fare_lookup = fare_lookup

    def get_alternatives(
        self,
        origin: Union[str, Dict[str, int]],
        destination: Union[str, Dict[str, int]],
        start_time_sec: int,
        preference: str = "fastest",
        max_alternatives: int = 3,
        min_transfer_time_sec: Optional[int] = None,
        allowed_modes: Optional[Set[str]] = None,
    ) -> List[Dict[str, Any]]:
        """
        Discover up to ``max_alternatives`` distinct journeys between ``origin``
        and ``destination`` starting at ``start_time_sec``.
        """
        if max_alternatives < 1:
            raise ValueError("max_alternatives must be at least 1")

        pref = self.optimizer.normalize_preference(preference)
        self.builder.min_transfer_time_sec = (
            self.router.MIN_TRANSFER_TIME
            if min_transfer_time_sec is None
            else int(min_transfer_time_sec)
        )

        # Direct identical-stop check when single stop string matches
        if isinstance(origin, str) and isinstance(destination, str) and origin == destination:
            if origin not in self.router.stops:
                return []
            plan = self.router.find_journey_plan(
                origins={origin: 0},
                destinations={destination: 0},
                start_time_sec=start_time_sec,
                min_transfer_time=self.builder.min_transfer_time_sec,
            )
            if plan is None:
                return []
            built = self._build_with_fare(plan, "Origin = Destination")
            return self.optimizer.rank_and_annotate([built], preference=pref)

        candidates: List[Tuple[str, JourneyPlan]] = []

        # 1. Primary earliest-arrival journey
        primary = self.router.find_journey_plan(
            origins=origin,
            destinations=destination,
            start_time_sec=start_time_sec,
            min_transfer_time=min_transfer_time_sec,
            allowed_modes=allowed_modes,
        )
        if primary is None:
            return []

        candidates.append(("Fastest", primary))

        # 2. Structural alternatives: block each transfer station used by primary
        primary_built = self._build_with_fare(primary, "Fastest")
        transfer_stations = primary_built["metrics"]["transfer_stations"]
        for station in transfer_stations:
            alt_plan = self.router.find_journey_plan(
                origins=origin,
                destinations=destination,
                start_time_sec=start_time_sec,
                min_transfer_time=min_transfer_time_sec,
                blocked_transfer_stations={station},
                allowed_modes=allowed_modes,
            )
            if alt_plan is not None:
                candidates.append((f"Alternative via different transfer (avoiding {station})", alt_plan))

        # 3. Structural alternatives: block individual transit routes used by primary
        used_routes = {c.route_id for c in primary.connections}
        if len(used_routes) >= 1:
            for route_id in sorted(used_routes):
                alt_route_plan = self.router.find_journey_plan(
                    origins=origin,
                    destinations=destination,
                    start_time_sec=start_time_sec,
                    min_transfer_time=min_transfer_time_sec,
                    blocked_routes={route_id},
                    allowed_modes=allowed_modes,
                )
                if alt_route_plan is not None:
                    candidates.append((f"Alternative avoiding route {route_id}", alt_route_plan))

        # 4. Next-departure and delayed-wave alternatives (if primary boards a vehicle)
        if primary.connections:
            first_board_dep = primary.connections[0].dep_time
            next_wave_start = first_board_dep + 1
            next_wave = self.router.find_journey_plan(
                origins=origin,
                destinations=destination,
                start_time_sec=next_wave_start,
                min_transfer_time=min_transfer_time_sec,
                allowed_modes=allowed_modes,
            )
            if next_wave is not None:
                # Preserve original query_time_sec so waiting time reflects actual wait from query
                next_wave.query_time_sec = start_time_sec
                candidates.append(("Next Scheduled Departure", next_wave))

            delayed_time = start_time_sec + 900
            if delayed_time > next_wave_start + 120:
                delayed = self.router.find_journey_plan(
                    origins=origin,
                    destinations=destination,
                    start_time_sec=delayed_time,
                    min_transfer_time=min_transfer_time_sec,
                    allowed_modes=allowed_modes,
                )
                if delayed is not None:
                    delayed.query_time_sec = start_time_sec
                    candidates.append(("Balanced / Later Departure", delayed))

        # Build, deduplicate, rank, and slice
        built_journeys: List[Dict[str, Any]] = []
        seen_signatures: Set[Tuple[Any, ...]] = set()
        seen_corridors: Set[Tuple[Tuple[str, ...], Tuple[str, ...]]] = set()

        for label, plan in candidates:
            built = self._build_with_fare(plan, label)
            sig = self._journey_signature(built)
            if sig in seen_signatures:
                continue

            corridor = self._corridor_signature(built)
            # Keep a later-departure wave only if we haven't already exceeded diversity options
            is_later_wave = label in ("Next Scheduled Departure", "Balanced / Later Departure")
            if is_later_wave and corridor in seen_corridors and len(built_journeys) >= max_alternatives:
                continue

            seen_signatures.add(sig)
            seen_corridors.add(corridor)
            built_journeys.append(built)

        ranked = self.optimizer.rank_and_annotate(built_journeys, preference=pref)
        return ranked[:max_alternatives]

    def _build_with_fare(self, plan: JourneyPlan, label: str) -> Dict[str, Any]:
        fare_info = None
        if self.fare_lookup and plan.connections:
            fare_info = self.fare_lookup(
                plan.connections[0].dep_stop, plan.connections[-1].arr_stop
            )
        return self.builder.build(plan, preference_label=label, fare_info=fare_info)

    @staticmethod
    def _corridor_signature(journey: Dict[str, Any]) -> Tuple[Tuple[str, ...], Tuple[str, ...]]:
        transit_legs = [leg for leg in journey["legs"] if leg["type"] == "transit"]
        routes = tuple(leg["route_id"] for leg in transit_legs)
        stops_key = tuple(
            (leg["from_stop_name"], leg["to_stop_name"]) for leg in transit_legs
        )
        return (routes, stops_key)

    @staticmethod
    def _journey_signature(journey: Dict[str, Any]) -> Tuple[Any, ...]:
        transit_legs = [leg for leg in journey["legs"] if leg["type"] == "transit"]
        return tuple(
            (
                leg["route_id"],
                leg["from_stop_id"],
                leg["to_stop_id"],
                leg["departure_time_sec"],
                leg["arrival_time_sec"],
            )
            for leg in transit_legs
        )

    def _is_distinct(self, route_a, route_b) -> bool:
        """Backward-compatible helper comparing two raw Connection lists."""
        if not route_a or not route_b:
            return True
        sig_a = {(c.route_id, c.dep_stop, c.arr_stop, c.dep_time) for c in route_a}
        sig_b = {(c.route_id, c.dep_stop, c.arr_stop, c.dep_time) for c in route_b}
        return len(sig_a.intersection(sig_b)) / max(len(sig_a), 1) < 0.8
