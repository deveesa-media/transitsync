
"""Main Optimization Orchestrator for TransitSync."""

from typing import Dict, Any

from pydantic import ValidationError

from optimization.models import (
    OptimizationRequest,
    OptimizationResponse,
)
from optimization.constraints import (
    validate_request,
    OptimizationError,
)
from optimization.allocator import allocate_vehicles
from optimization.scheduler import generate_schedule


def run_optimization(input_data: Dict[str, Any]) -> Dict[str, Any]:
    """
    Executes the complete TransitSync optimization pipeline.

    Pipeline:
        1. Schema validation.
        2. Operational validation.
        3. Fleet allocation using CP-SAT.
        4. Physical vehicle scheduling.
        5. Performance metrics calculation.
        6. Structured response generation.
    """

    try:
        # 1. Validate input schema
        request = OptimizationRequest(**input_data)

        # 2. Validate operational constraints
        validate_request(request)

        # 3. Optimize fleet allocation
        allocation = allocate_vehicles(request)

        solver_status = allocation.get("status")

        if solver_status not in ("OPTIMAL", "FEASIBLE"):
            return {
                "status": solver_status or "INFEASIBLE",
                "error": (
                    "The optimization solver could not find "
                    "a feasible fleet allocation."
                ),
            }

        # 4. Generate physical vehicle schedules
        schedule_data = generate_schedule(
            request,
            allocation,
        )

        # 5. Build structured response
        response = OptimizationResponse(
            status=solver_status,
            date=request.date,
            schedules=schedule_data["schedules"],
            max_simultaneous_fleet_usage=(
                schedule_data["max_simultaneous_fleet"]
            ),
            unique_vehicles_used=(
                schedule_data["unique_vehicles_used"]
            ),
            unused_vehicles=schedule_data["unused_vehicles"],
            metrics_optimized=schedule_data["metrics_optimized"],
            metrics_baseline=schedule_data["metrics_baseline"],
        )

        return response.model_dump()

    except OptimizationError as e:
        return {
            "status": "INFEASIBLE",
            "error": str(e),
        }

    except ValidationError as e:
        return {
            "status": "INFEASIBLE",
            "error": f"Schema Validation Error: {str(e)}",
        }

    except Exception as e:
        return {
            "status": "ERROR",
            "error": f"Internal Error: {str(e)}",
        }
