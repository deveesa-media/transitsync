import csv

from import_metro_cairo import _read_unique_stops


def test_import_parser_filters_selected_trips_and_deduplicates_station_names(
    tmp_path,
):
    fields = [
        "TransportType",
        "TrainNumber",
        "From",
        "To",
        "StationName",
        "StationOrder",
        "ArrivalTime",
        "DepartureTime",
    ]
    rows = [
        {
            "TransportType": "Metro Line 1",
            "TrainNumber": "T_L1_N_summer_std",
            "From": "Helwan",
            "To": "New El-Marg",
            "StationName": "Helwan",
            "StationOrder": "1",
            "ArrivalTime": "05:15:00",
            "DepartureTime": "05:15:30",
        },
        {
            "TransportType": "Metro Line 2",
            "TrainNumber": "T_L2_S_winter_std",
            "From": "Shubra El-Kheima",
            "To": "El-Mounib",
            "StationName": "Cairo University",
            "StationOrder": "15",
            "ArrivalTime": "05:43:23",
            "DepartureTime": "05:43:53",
        },
        {
            "TransportType": "Metro Line 2",
            "TrainNumber": "T_L2_S_winter_std",
            "From": "Shubra El-Kheima",
            "To": "El-Mounib",
            "StationName": "Cairo University",
            "StationOrder": "16",
            "ArrivalTime": "05:43:54",
            "DepartureTime": "05:44:24",
        },
        {
            "TransportType": "Metro Line 1",
            "TrainNumber": "T_L1_N_summer_vac",
            "From": "Helwan",
            "To": "New El-Marg",
            "StationName": "Helwan",
            "StationOrder": "1",
            "ArrivalTime": "06:00:00",
            "DepartureTime": "06:00:30",
        },
    ]
    path = tmp_path / "metro.csv"
    with path.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)

    all_rows, stops, selected_count = _read_unique_stops(path)

    assert len(all_rows) == 4
    assert selected_count == 3
    assert len(stops) == 2
    university = next(stop for stop in stops if stop["name"] == "Cairo University")
    assert university["line"] == "Line 2"
    assert university["station_order"] == 15
    assert university["arrival_time"] == "05:43:23"
    assert university["departure_time"] == "05:43:53"
