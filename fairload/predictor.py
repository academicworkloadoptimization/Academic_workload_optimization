"""Legacy predictor placeholder.

The MySQL workload schema stores final hours on workload_allocations and has no
task effort weights or course enrollment columns. Scheduling therefore derives
hours from credits in optimizer.py instead of writing to a removed table.
"""
