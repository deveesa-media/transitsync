from transitsync.data_pipeline.gtfs_parser import time_to_seconds

print(time_to_seconds("08:00:00"))
print(time_to_seconds("08:30:00"))
print(time_to_seconds("25:30:00"))