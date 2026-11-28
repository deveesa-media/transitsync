
import pandas as pd

from transitsync.data_pipeline.gtfs_parser import GTFSParser


# 1. Create parser
parser = GTFSParser(
    "data/raw",
    service_date="2025-06-02"
)


# 2. Run parser
connections, stops = parser.parse()


# 3. Basic test results
print("\n===== TEST RESULTS =====")

print("Total stops:", len(stops))
print("Total connections:", len(connections))


# 4. Display first 5 connections
print("\n===== FIRST 5 CONNECTIONS =====")

for connection in connections[:5]:
    print(
        connection.dep_stop,
        "->",
        connection.arr_stop,
        "| Departure:", connection.dep_time,
        "| Arrival:", connection.arr_time,
        "| Route:", connection.route_id
    )


# 5. Read frequency data
print("\n===== FREQUENCY ANALYSIS =====")

frequencies = pd.read_csv(
    "data/raw/frequencies.txt",
    dtype=str,
    keep_default_na=False
)

print("Frequency columns:", frequencies.columns.tolist())
print("Total frequency records:", len(frequencies))


# 6. Find active trips
trips = pd.read_csv(
    "data/raw/trips.txt",
    dtype=str,
    keep_default_na=False
)

active_services = parser._get_active_services()

active_trips = trips[
    trips["service_id"].isin(active_services)
]

active_trip_ids = active_trips["trip_id"].tolist()


# 7. Filter active frequencies
active_frequencies = frequencies[
    frequencies["trip_id"].isin(active_trip_ids)
]

print("\n===== ACTIVE FREQUENCIES =====")

print(
    active_frequencies[
        ["trip_id", "start_time", "end_time", "headway_secs"]
    ].to_string(index=False)
)

print(
    "\nTotal active frequency records:",
    len(active_frequencies)
)


# 8. Connection analysis
print("\n===== CONNECTION ANALYSIS =====")

for connection in connections[:5]:
    print(
        "Trip:", connection.trip_id,
        "| Route:", connection.route_id,
        "| Departure:", connection.dep_time,
        "| Arrival:", connection.arr_time
    )

# 9. Generate departure times from frequency records

def gtfs_time_to_seconds(time_str):
    hours, minutes, seconds = map(int, time_str.split(":"))

    return hours * 3600 + minutes * 60 + seconds


print("\n===== GENERATED DEPARTURES ANALYSIS =====")

total_departures = 0

for trip_id, trip_frequencies in active_frequencies.groupby("trip_id"):

    trip_departures = []

    for row in trip_frequencies.itertuples(index=False):

        start = gtfs_time_to_seconds(row.start_time)
        end = gtfs_time_to_seconds(row.end_time)
        headway = int(row.headway_secs)

        departures = range(start, end, headway)

        trip_departures.extend(departures)

    trip_departures.sort()

    total_departures += len(trip_departures)

    print("\nTrip:", trip_id)
    print("Generated departures:", len(trip_departures))
    print("First departure (seconds):", trip_departures[0])
    print("Last departure (seconds):", trip_departures[-1])

print("\nTotal generated departures:", total_departures)

print("\n===== TRIP TEMPLATE ANALYSIS =====")

stop_times = pd.read_csv(
    "data/raw/stop_times.txt",
    dtype=str,
    keep_default_na=False
)

for trip_id in active_trip_ids:

    trip_data = stop_times[
        stop_times["trip_id"] == trip_id
    ].copy()

    trip_data["stop_sequence"] = pd.to_numeric(
        trip_data["stop_sequence"]
    )

    trip_data = trip_data.sort_values("stop_sequence")

    first_stop = trip_data.iloc[0]

    print("\nTrip:", trip_id)
    print("Number of stops:", len(trip_data))
    print("First stop:", first_stop["stop_id"])
    print("First departure:", first_stop["departure_time"])

print("\n===== AVAILABLE STATIONS =====")

for stop_id, stop_data in list(stops.items())[:15]:
    print(
        "ID:", stop_id,
        "| Name:", stop_data["name"]
    )

print("\n===== GTFS STOPS STRUCTURE =====")

stops_df = pd.read_csv(
    "data/raw/stops.txt",
    dtype=str,
    keep_default_na=False
)

print("Available columns:")
print(stops_df.columns.tolist())

print("\n===== IMPORTANT STATIONS =====")

selected_columns = [
    col for col in [
        "stop_id",
        "stop_name",
        "location_type",
        "parent_station",
        "platform_code"
    ]
    if col in stops_df.columns
]

important_stations = stops_df[
    stops_df["stop_name"].str.contains(
        "Shohadaa|Sadat|Attaba",
        case=False,
        na=False
    )
]

print(
    important_stations[selected_columns].to_string(index=False)
)

print("\n===== DUPLICATE STATION ANALYSIS =====")

# Map each trip to its route
trip_routes = dict(
    zip(trips["trip_id"], trips["route_id"])
)

# Load stop times
stop_times = pd.read_csv(
    "data/raw/stop_times.txt",
    dtype=str,
    keep_default_na=False
)

# Select active trips only
stop_times = stop_times[
    stop_times["trip_id"].isin(active_trip_ids)
].copy()

# Stations to investigate
target_names = [
    "Al-Shohadaa",
    "Attaba",
    "Sadat"
]

for station_name in target_names:

    print("\nStation:", station_name)

    station_ids = stops_df[
        stops_df["stop_name"] == station_name
    ]["stop_id"].tolist()

    for station_id in station_ids:

        matches = stop_times[
            stop_times["stop_id"] == station_id
        ]

        print("\nStop ID:", station_id)

        if matches.empty:
            print("Not used by active trips")
            continue

        for _, row in matches.iterrows():

            trip_id = row["trip_id"]
            route_id = trip_routes.get(trip_id, "Unknown")

            print(
                "Route:", route_id,
                "| Trip:", trip_id,
                "| Sequence:", row["stop_sequence"],
                "| Arrival:", row["arrival_time"],
                "| Departure:", row["departure_time"]
            )

from collections import defaultdict, deque

print("\n===== BUILDING TRANSIT GRAPH =====")

# 1. Create an empty graph
graph = defaultdict(list)

# 2. Convert Stop IDs into station names
for connection in connections:

    departure_station = stops[connection.dep_stop]["name"]
    arrival_station = stops[connection.arr_stop]["name"]

    graph[departure_station].append({
        "station": arrival_station,
        "route": connection.route_id
    })


# 3. Display graph information
print("Total stations in graph:", len(graph))

total_edges = sum(
    len(neighbors)
    for neighbors in graph.values()
)

print("Total directed edges:", total_edges)


# 4. BFS route search
def find_route(start, destination):

    queue = deque([start])

    visited = {start}

    parent = {}

    while queue:

        current = queue.popleft()

        if current == destination:
            break

        for edge in graph[current]:

            neighbor = edge["station"]

            if neighbor not in visited:

                visited.add(neighbor)

                parent[neighbor] = (
                    current,
                    edge["route"]
                )

                queue.append(neighbor)

    if destination not in visited:
        return None

    # Reconstruct the path
    path = []
    current = destination

    while current != start:

        previous, route = parent[current]

        path.append((current, route))

        current = previous

    path.append((start, None))

    path.reverse()

    return path


# 5. Test route
start_station = "Ain Helwan"
destination_station = "Sadat"

result = find_route(
    start_station,
    destination_station
)

print("\n===== ROUTE SEARCH RESULT =====")

if result:

    for station, route in result:

        if route:
            print(station, "| Route:", route)
        else:
            print(station, "| Starting station")

else:

    print("No directed route found.")


def time_to_seconds(time_str):

    parts = list(map(int, time_str.split(":")))

    if len(parts) == 2:
        hours, minutes = parts
        seconds = 0

    elif len(parts) == 3:
        hours, minutes, seconds = parts

    else:
        raise ValueError(f"Invalid time format: {time_str}")

    return hours * 3600 + minutes * 60 + seconds




def calculate_waiting_time(arrival_time, headway):
    """
    Estimates waiting time using an average headway model.
    Assumes random passenger arrival.
    """
    average_wait = headway / 2
    return average_wait


# Test data
passenger_arrival = "07:00"
headway_seconds = 240

arrival_seconds = time_to_seconds(passenger_arrival)

waiting_seconds = calculate_waiting_time(
    arrival_seconds,
    headway_seconds
)

print("\n===== WAITING TIME TEST =====")
print("Passenger arrival:", passenger_arrival)
print("Headway:", headway_seconds, "seconds")
print("Estimated average waiting time:", waiting_seconds, "seconds")
print("Estimated average waiting time:", waiting_seconds / 60, "minutes")

import pandas as pd
from pathlib import Path


def get_headway(trip_id, passenger_time):

    frequencies_path = (
        Path("data") / "raw" / "frequencies.txt"
    )

    frequencies_df = pd.read_csv(
        frequencies_path,
        dtype=str
    )

    passenger_seconds = time_to_seconds(passenger_time)

    for _, row in frequencies_df.iterrows():

        if row["trip_id"] != trip_id:
            continue

        start = time_to_seconds(row["start_time"])
        end = time_to_seconds(row["end_time"])

        if start <= passenger_seconds < end:

            return int(row["headway_secs"])

    return None


# Test
trip = "T_L1_N_summer_std"
passenger_time = "07:00"

headway = get_headway(trip, passenger_time)

print("\n===== GTFS HEADWAY TEST =====")
print("Trip:", trip)
print("Passenger arrival:", passenger_time)

if headway is not None:

    print("GTFS Headway:", headway, "seconds")
    print("Estimated average waiting:", headway / 2, "seconds")
    print("Estimated average waiting:", headway / 120, "minutes")

else:

    print("No frequency record found.")
