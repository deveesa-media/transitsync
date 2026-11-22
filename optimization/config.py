"""TransitSync Optimization Engine Configuration.

This module defines operational constants, default parameters, and solver weights
used across the fleet allocation and scheduling pipeline.
"""

# Duration of each discrete operational time slot (in minutes)
TIME_SLOT_DURATION_MINUTES = 30

# Minimum layover / buffer time at depot between trips (in minutes)
LAYOVER_TIME_MINUTES = 10

# Optimization Objective Weights
# Prioritize serving passenger demand above fleet minimization
WEIGHT_UNSERVED_DEMAND = 1000
WEIGHT_ACTIVE_VEHICLES = 1
WEIGHT_TOTAL_DEPARTURES = 1

# Maximum solver time budget for CP-SAT
SOLVER_MAX_TIME_SECONDS = 30.0

# Passenger Queue Carryover Assumption:
# In high-frequency urban transit optimization, demand is modeled as slot-perishable.
# Passengers arriving in a given time slot expect service within that slot or immediate window.
# Excess unserved demand represents lost ridership / unserved demand for that slot.
# Surplus capacity in subsequent slots cannot retroactively or proactively serve
# demand from other time slots, preventing the optimizer from treating demand across
# different times of day as interchangeable.
ALLOW_QUEUE_CARRYOVER = False
